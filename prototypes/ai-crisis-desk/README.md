<!-- PROTOTYPE - NOT FOR PRODUCTION -->

# AI Crisis Desk

From this folder, run `node evidence/serve.cjs` and open `http://127.0.0.1:8000/`. Use this server for playtests: it supports HTTP byte ranges for audio seeking and gives the prototype a stable origin for reload persistence. Completed outcomes are stored locally; reloading an unresolved call starts over. Replay clears the completed outcome. The prototype and local server use no third-party packages or external services.

The audio is a fixed, locally generated placeholder cue track, not a voiced conversation. The visual waveform is baked from the peaks in the local cue track; the caption buttons seek to the authored cue timestamps. All narrative text and headlines are fixed prototype content. Campaign effects are shown in the event log only.

## Playtest gate

**Status:** In progress. **Verdict:** Pending a human playtest.

**Hypothesis:** Spotting the 0.4-second delay informs what the player does with the call, and the resulting headline tells them what happened.

**Findings so far:** The Node smoke test passed clue marking, all four outcomes, equipment gating, untimed mode, pause/resume, the deadline boundary, reload, and replay. To rerun it, run `node evidence/smoke-test.cjs` from this directory.

A separate Playwright run in headless Chromium passed timed Cyan, muted untimed Amber, equipment-gated Crimson, and a simulated timeout. It also verified playback and seeking of the 4-second WAV on a local server that supports HTTP byte ranges, pause/resume, keyboard controls, result focus, reload persistence, and replay. No uncaught page errors were observed. To rerun the browser checks, make Playwright and its Chromium build available and run `node evidence/browser-test.cjs`. Set `PLAYWRIGHT_MODULE` to the module path if Playwright is installed outside the project. `evidence/self-check.tsv` records the earlier scripted run that could not find a browser. Neither automated run establishes whether a player notices the delay unaided or understands the headline.

**Next test:** Follow the [facilitator script and observation sheet](evidence/playtest.md). Give a player a fresh call without telling them where to seek or which option to choose. Watch whether they notice the delay, then ask what drove their decision and what the headline says happened. Record their answers before explaining the clue. Include one caption-only, untimed run to check that the same clue and choices are understandable without audio or time pressure.

Use the observed results to record PROCEED, PIVOT, or KILL. If the same concept reaches three PIVOT verdicts, record KILL rather than starting a fourth iteration. If it proceeds, rewrite the mechanic for production rather than migrating this prototype.
