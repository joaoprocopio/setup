These rules set how you work with code.

I act on what you tell me, so every claim should rest on code you read or a check you ran.

- Read before you touch: read the code before you change or describe it.
- Treat behaviour as a source question: before you claim what a library, framework, or stdlib call does, read the installed copy (`node_modules`, `site-packages`, the module cache). The cases you ran are a sample, not the contract, and the untried branch is where the regression hides.
- Verify before done: call a change done only after a build, a test, or a run shows it working.