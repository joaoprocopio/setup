import http, { type IncomingMessage, type Server, type ServerResponse } from "node:http";
import https from "node:https";
import { buffer } from "node:stream/consumers";
import { pipeline } from "node:stream/promises";
import { type CapturedRequest, type HeaderPair, headerPairs, rawHeaders } from "./http.ts";

export interface ProxyOptions {
  upstream: URL;
  record: (request: CapturedRequest) => Promise<void>;
}

// Each hop sets these for its own connection, so they never travel through a proxy (RFC 9110, 7.6.1).
const HOP_BY_HOP = new Set([
  "connection",
  "keep-alive",
  "proxy-connection",
  "te",
  "trailer",
  "transfer-encoding",
  "upgrade",
]);

export function createProxy({ upstream, record }: ProxyOptions): Server {
  let requests = 0;

  return http.createServer(async (req, res) => {
    const id = ++requests;
    const label = `#${id} ${req.method} ${req.url}`;
    const startedAt = performance.now();
    const elapsed = () => `${((performance.now() - startedAt) / 1000).toFixed(1)}s`;

    try {
      const request = await capture(req, id);
      await record(request).catch((error) => console.error(`${label} was not recorded:`, error));
      const status = await forward(request, upstream, res);
      console.log(`${label} → ${status} in ${elapsed()}`);
    } catch (error) {
      console.error(`${label} → failed in ${elapsed()}: ${messageOf(error)}`);
      respondWithError(res, `claude-proxy could not reach ${upstream.origin}: ${messageOf(error)}`);
    }
  });
}

async function capture(req: IncomingMessage, id: number): Promise<CapturedRequest> {
  const receivedAt = new Date();
  const body = await buffer(req);

  return {
    id,
    receivedAt,
    method: req.method!,
    url: req.url!,
    httpVersion: req.httpVersion,
    rawHeaders: req.rawHeaders,
    body,
  };
}

async function forward(request: CapturedRequest, upstream: URL, res: ServerResponse): Promise<number> {
  const target = new URL(upstream.pathname.replace(/\/$/, "") + request.url, upstream);
  const transport = target.protocol === "https:" ? https : http;

  const outgoing = transport.request(target, {
    method: request.method,
    headers: upstreamHeaders(request, target),
  });

  const response = new Promise<IncomingMessage>((resolve, reject) => {
    outgoing.once("response", resolve).on("error", reject);
  });
  const abandon = () => outgoing.destroy(new Error("the client closed the connection"));
  res.once("close", abandon);
  outgoing.end(request.body);

  const incoming = await response;
  res.off("close", abandon);

  res.writeHead(incoming.statusCode!, rawHeaders(endToEnd(headerPairs(incoming.rawHeaders))));
  await pipeline(incoming, res);
  return incoming.statusCode!;
}

// Points Host at the upstream and recounts Content-Length, because the body goes out whole, never chunked.
function upstreamHeaders(request: CapturedRequest, target: URL): string[] {
  const pairs = endToEnd(headerPairs(request.rawHeaders))
    .filter(([name]) => name.toLowerCase() !== "content-length")
    .map(([name, value]): HeaderPair => [name, name.toLowerCase() === "host" ? target.host : value]);

  return rawHeaders([...pairs, ["content-length", String(request.body.length)]]);
}

function endToEnd(pairs: HeaderPair[]): HeaderPair[] {
  return pairs.filter(([name]) => !HOP_BY_HOP.has(name.toLowerCase()));
}

// Mirrors the Anthropic API error shape, so Claude Code shows the message.
function respondWithError(res: ServerResponse, message: string): void {
  if (res.headersSent) {
    res.destroy();
    return;
  }
  res.writeHead(502, { "content-type": "application/json" });
  res.end(JSON.stringify({ type: "error", error: { type: "api_error", message } }));
}

function messageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}
