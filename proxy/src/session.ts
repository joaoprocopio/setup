import { randomBytes } from "node:crypto";
import { mkdir, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { type CapturedRequest, serialize } from "./http.ts";
import { renderMarkdown } from "./markdown.ts";

export interface Session {
  dir: string;
  record: (request: CapturedRequest) => Promise<void>;
}

// Requests carry the API key or OAuth token, so only the current user may read them.
const PRIVATE_DIR = 0o700;
const PRIVATE_FILE = 0o600;

export async function createSession(now = new Date()): Promise<Session> {
  const dir = join("/tmp", `claude-proxy-${compactTimestamp(now)}-${randomBytes(4).toString("hex")}`);
  await mkdir(dir, { mode: PRIVATE_DIR });

  return {
    dir,
    async record(request) {
      const stem = join(dir, fileStem(request));
      await Promise.all([
        writeFile(`${stem}.http`, serialize(request), { mode: PRIVATE_FILE }),
        writeFile(`${stem}.md`, renderMarkdown(request), { mode: PRIVATE_FILE }),
      ]);
    },
  };
}

/** 2026-11-30T14:25:30.123Z becomes 20261130T142530Z. */
function compactTimestamp(date: Date): string {
  return date.toISOString().replace(/\.\d+/, "").replaceAll(/[-:]/g, "");
}

/** #3 POST /v1/messages?beta=true becomes 0003-post-v1-messages. */
function fileStem({ id, method, url }: CapturedRequest): string {
  const { pathname } = new URL(url, "http://localhost");
  const slug = `${method} ${pathname}`.toLowerCase().replaceAll(/[^a-z0-9]+/g, "-").replace(/-$/, "");
  return `${String(id).padStart(4, "0")}-${slug}`;
}
