export interface CapturedRequest {
  id: number;
  receivedAt: Date;
  method: string;
  url: string;
  httpVersion: string;
  /** Alternating names and values, in the order and casing the client sent them. */
  rawHeaders: string[];
  body: Buffer;
}

export type HeaderPair = [name: string, value: string];

export function headerPairs(rawHeaders: readonly string[]): HeaderPair[] {
  const pairs: HeaderPair[] = [];
  for (let i = 0; i < rawHeaders.length; i += 2) {
    pairs.push([rawHeaders[i]!, rawHeaders[i + 1]!]);
  }
  return pairs;
}

export function rawHeaders(pairs: readonly HeaderPair[]): string[] {
  return pairs.flat();
}

/** Rebuilds the request as it crossed the wire: request line, headers and body, separated by CRLF. */
export function serialize(request: CapturedRequest): Buffer {
  const lines = [
    `${request.method} ${request.url} HTTP/${request.httpVersion}`,
    ...headerPairs(request.rawHeaders).map(([name, value]) => `${name}: ${value}`),
  ];
  const head = Buffer.from(`${lines.join("\r\n")}\r\n\r\n`, "latin1");
  return Buffer.concat([head, request.body]);
}
