# Interactive Events & Narrative Presentation — GDD

**Scope:** event-modal interactions, emergent news ticker, and IP/publishing compliance for player-facing narrative content.

**Status:** v1.0 draft sections. Sections 1–8 (Overview, Player Fantasy, Detailed Rules, Formulas, Edge Cases, Dependencies, Tuning Knobs, Acceptance Criteria) are pending merge from the parent GDD authoring pass; the sections below are authored and final for v1.0.

---

## Interactive Event Modals

Every high-tension event gives the player **one thing to do and one decision to make**. The interaction reveals evidence; the decision determines what the player does with it. Missing a clue changes the information available, not which campaign endings are possible.

**The Ghost-Recruiter Call — v1.0 reference event**

> The candidate laughs a beat late. The engineer remembers waiting for the Echo Machine to get that laugh right. Now someone at NovaChain is about to trust it.

- **Interaction:** The player has 10 seconds to scrub a prerecorded waveform and mark an anomaly. The authored clue is a 0.4-second delay in the candidate's laugh. A caption timeline exposes the same clue without audio, and an untimed mode preserves the same choices and rewards.
- **Cyan — Quarantine the call:** Confirm the anomaly, protect NovaChain, gain Human Trust, and unlock Cyber-Forensics.
- **Crimson — Claim the signal:** With *Phantom-Voice* equipped, convert the encounter into Dirty Crypto and Hidden Control through an abstract story choice. Suspicion rises. The interaction never simulates an intrusion.
- **Amber — Preserve the recording:** Save the evidence for later review. No immediate alignment change; a follow-up opportunity enters the event queue.
- **On timeout:** The call ends and the recording is preserved. The simulation resumes without an automatic Crimson outcome.

## Emergent News Ticker

The ticker **reports what happened; it does not decide what happens**. Every headline is hand-written and tied to a simulation trigger. Identical saves and player decisions produce the same headlines in the same order, including after a reload.

| Authored headline | Trigger | Repeat rule |
|---|---|---|
| First autonomous AI wedding broadcast from Mars Dome 2 | The first wedding resolves at Mars Dome 2. | Once per campaign |
| Believer rallies clash with Anti-AI unions | Polarization crosses the unrest threshold **and** a clash event resolves. | Cooldown per region |
| NeuroBridge users report shared binary dreams | Neural-Link adoption crosses its milestone **and** the shared-dream event resolves. | Once per region |

When headlines queue together, show story milestones before urgent alerts, then ambient updates. Break ties by simulation tick and stable event ID. Headlines never interrupt a modal; urgent events also appear in the event log so the ticker isn't the only place to see them. The **25–40-word rule applies to narrative pop-ups**, not ticker headlines, option labels, or accessibility captions.

## IP & Publishing Compliance — v1.0

- **Fictional presentation:** Use original faction names, character likenesses, interfaces, and broadcast formats. Historical inspiration is a design reference, not permission to reproduce recognizable branding, show presentation, or likenesses. Clear the working title and faction names before release.
- **Player-facing content:** Maintain a provenance register for shipped and store-facing art, music, voices, narrative, and promotional assets. Record AI involvement, verify commercial rights, and prepare any required pre-generated content disclosures. Track internal development use separately from content players receive.
- **No runtime generation:** Events, dialogue, audio, and headlines ship as fixed assets. The simulation selects from that authored content; it does not generate text, request external AI services, or synthesize voices at runtime.
- **Release check:** Verify the storefront's current survey and disclosure requirements at submission. Fixed delivery establishes that content is not *live-generated*; it does not remove any disclosure obligation for AI-assisted content created before release.
