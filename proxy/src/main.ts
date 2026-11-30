import { parseArgs } from "node:util";
import { createProxy } from "./proxy.ts";
import { createSession } from "./session.ts";

const { values } = parseArgs({
  options: {
    port: { type: "string", default: "34251" },
    upstream: { type: "string", default: "https://api.anthropic.com" },
  },
});

const port = Number(values.port);
const upstream = new URL(values.upstream);
const session = await createSession();
const proxy = createProxy({ upstream, record: session.record });

proxy.listen(port, "127.0.0.1", () => {
  console.log(`Recording to ${session.dir}`);
  console.log(`Forwarding to ${upstream.origin}`);
  console.log(`Start Claude Code with: ANTHROPIC_BASE_URL=http://127.0.0.1:${port} claude`);
});
