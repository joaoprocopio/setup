---
name: research
description: Investigate a question against high-trust primary sources and capture the findings as a Markdown file in the repo. Use when the user wants a topic researched, docs or API facts gathered, or reading legwork delegated to a background agent.
---

Spin up a **background agent** to do the research, so you keep working while it reads. Start it with a fresh context window.

Its job:

1. Investigate the question against **primary sources** (official docs, source code, specs, first-party APIs, the paper itself), not a secondary write-up of them. Follow every claim back to the source that owns it.
2. Write the findings to a single Markdown file, citing each claim's source.
3. **Verify** each claim against the source text you have open: every number, sample, and direction of effect matches a passage you read, not your memory of the source or a summary of it. When the publisher's page is paywalled, look for an open copy first: the author's site, a university repository, or the DOI on Unpaywall. A claim you still cannot read in the source gets `[unverified]` beside it, with the reason. Done when every claim in the file matches a passage you read or carries `[unverified]`.
4. Save it where the repo already keeps such notes; match the existing convention, and if there is none, put it somewhere sensible and say where.
5. Report each `[unverified]` claim and its reason.
