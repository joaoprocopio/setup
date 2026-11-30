import { type CapturedRequest, headerPairs } from "./http.ts";

// Loose shapes of the Messages API request body; the default case renders anything else.
type Fields = { [field: string]: unknown };

interface Block extends Fields {
  type: string;
}

interface Tool extends Fields {
  name: string;
  description?: string;
  input_schema?: unknown;
}

interface Message extends Fields {
  role: string;
  content: string | Block[];
}

interface MessagesRequest extends Fields {
  system?: string | Block[];
  tools?: Tool[];
  messages: Message[];
}

const SECRET_HEADERS = new Set(["authorization", "proxy-authorization", "x-api-key", "cookie"]);

export function renderMarkdown(request: CapturedRequest): string {
  const body = parseJson(request.body);

  const sections = [
    `# ${request.method} ${request.url}`,
    `Received at ${request.receivedAt.toISOString()} with ${count(request.body.length, "byte")} of body.`,
    "## Headers",
    fence(renderHeaders(request.rawHeaders), "http"),
    ...(isMessagesRequest(body) ? renderMessagesRequest(body) : renderBody(request.body, body)),
  ];

  return `${sections.join("\n\n")}\n`;
}

function renderHeaders(rawHeaders: string[]): string {
  return headerPairs(rawHeaders)
    .map(([name, value]) => `${name}: ${SECRET_HEADERS.has(name.toLowerCase()) ? redact(value) : value}`)
    .join("\n");
}

function renderBody(raw: Buffer, json: unknown): string[] {
  if (raw.length === 0) return [];
  if (json === undefined) return ["## Body", "The body is not JSON. The .http file next to this one has its bytes."];
  return ["## Body", fence(stringify(json), "json")];
}

function renderMessagesRequest({ system, tools, messages, ...parameters }: MessagesRequest): string[] {
  return [
    "## Parameters",
    fence(stringify(parameters), "json"),
    ...renderSystem(system),
    ...renderTools(tools),
    ...renderMessages(messages),
  ];
}

function renderSystem(system: MessagesRequest["system"]): string[] {
  if (system === undefined) return [];
  const blocks = typeof system === "string" ? [{ type: "text", text: system }] : system;

  return [`## System (${count(blocks.length, "block")})`, ...blocks.flatMap((block, i) => renderBlock(block, 3, i + 1))];
}

function renderTools(tools: Tool[] = []): string[] {
  if (tools.length === 0) return [];

  return [`## Tools (${count(tools.length, "tool")})`, ...tools.flatMap(renderTool)];
}

function renderTool({ name, description, input_schema, ...rest }: Tool, index: number): string[] {
  return entry(heading(3, index + 1, name), rest, [
    ...(description === undefined ? [] : [fence(description)]),
    ...(input_schema === undefined ? [] : [fence(stringify(input_schema), "json")]),
  ]);
}

function renderMessages(messages: Message[]): string[] {
  return [`## Messages (${count(messages.length, "message")})`, ...messages.flatMap(renderMessage)];
}

function renderMessage({ role, content, ...rest }: Message, index: number): string[] {
  const body =
    typeof content === "string" ? [fence(content)] : content.flatMap((block, i) => renderBlock(block, 4, i + 1));

  return entry(heading(3, index + 1, role), rest, body);
}

function renderBlock(block: Block, level: number, position: number): string[] {
  switch (block.type) {
    case "text": {
      const { type, text, ...rest } = block as Block & { text: string };
      return entry(heading(level, position, type), rest, [fence(text)]);
    }

    case "thinking": {
      const { type, thinking, ...rest } = block as Block & { thinking: string };
      return entry(heading(level, position, type), rest, [fence(thinking)]);
    }

    case "tool_use":
    case "server_tool_use": {
      const { type, id, name, input, ...rest } = block as Block & { id: string; name: string; input: unknown };
      return entry(heading(level, position, type, name, id), rest, [fence(stringify(input), "json")]);
    }

    case "tool_result": {
      const { type, tool_use_id, content, ...rest } = block as Block & {
        tool_use_id: string;
        content?: string | Block[];
      };
      const body =
        content === undefined
          ? []
          : typeof content === "string"
            ? [fence(content)]
            : content.flatMap((nested, i) => renderBlock(nested, level + 1, i + 1));
      return entry(heading(level, position, type, tool_use_id), rest, body);
    }

    case "image":
    case "document": {
      const { type, source, ...rest } = block as Block & { source: Fields };
      return entry(heading(level, position, type), rest, [renderSource(source)]);
    }

    default: {
      const { type, ...rest } = block;
      return entry(heading(level, position, type), rest, []);
    }
  }
}

// Base64 payloads stay out, because they are bytes rather than text; the .http file has them.
function renderSource(source: Fields): string {
  if (source.type === "base64" && typeof source.data === "string") {
    return `${source.media_type}, ${count(source.data.length, "base64 character")}, left out here.`;
  }
  if (source.type === "text" && typeof source.data === "string") {
    return fence(source.data);
  }
  return fence(stringify(source), "json");
}

/** A heading, then any fields the body does not show, then the body. */
function entry(title: string, rest: Fields, body: string[]): string[] {
  const details = Object.keys(rest).length > 0 ? [fence(stringify(rest), "json")] : [];
  return [title, ...details, ...body];
}

function heading(level: number, position: number, ...labels: string[]): string {
  return `${"#".repeat(level)} ${position}. ${labels.join(" · ")}`;
}

/** Fences content with one backtick more than its longest run, so no content can close the fence early. */
function fence(content: string, language = "text"): string {
  const longestRun = Array.from(content.matchAll(/`+/g)).reduce((longest, [run]) => Math.max(longest, run.length), 0);
  const marker = "`".repeat(Math.max(3, longestRun + 1));
  return `${marker}${language}\n${content}\n${marker}`;
}

function isMessagesRequest(body: unknown): body is MessagesRequest {
  return typeof body === "object" && body !== null && Array.isArray((body as Fields).messages);
}

function parseJson(body: Buffer): unknown {
  try {
    return JSON.parse(body.toString("utf8"));
  } catch {
    return undefined;
  }
}

function stringify(value: unknown): string {
  return JSON.stringify(value, null, 2);
}

function redact(value: string): string {
  return `<redacted, ${count(value.length, "character")}>`;
}

function count(amount: number, noun: string): string {
  return `${amount.toLocaleString("en-US")} ${noun}${amount === 1 ? "" : "s"}`;
}
