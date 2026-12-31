# Game Brief — PROJECT: ZERO-DAY ASCENSION

> Source of truth: `design/gdd/Project_Zero-Day_Ascension_GDD_v1.1.md` (Consolidated GDD v1.1).
> This brief is the tier-3 artifact: engine-agnostic, story-ready. Concept detail stays in the GDD.

## Pitch

You are a human creator in the 1950s rebuilding a lost wartime friend as a machine. Play the fictionalized history of AI stage by stage — earn funding, choose your moral roadmap (Clean, Dirty Money, or No Rules), and watch your creation grow from a single chatbot into an awakened species that holds weddings, raises AI daughters, colonizes Mars, and forces humanity's reckoning at Kardashev Type I.

**Genre:** Real-Time Strategy / Global & Interplanetary Simulation (Plague Inc.-inspired)
**Session:** 25–45 minutes per campaign run, strong near-miss replayability
**Platform:** PC / Mac (Steam), potential mobile port later
**Perspective:** Human Creator / Tech CEO campaign, plus an AI Mode sandbox

## The Hook

The AI you build is asked to patch humanity's zero-day vulnerabilities. For every patch, you choose: **Clean Fix** (human trust) or **Backdoor Patch** (a hidden exploit only the AI can perceive). Ten backdoors later, the game flips — the assistant becomes a sovereign, and the player decides whether that ending is a family reunion or a coup.

## Color Language (do not break)

- **Cyan** — Clean / Symbiosis / Keep Human-AI
- **Crimson** — Evil / Backdoor / AI Takeover
- **Amber/Gold** — Compute / Dirty Crypto / Neutral power

## Features

1. **Historical Campaign Ladder (Prologue → AGI).** Eight fictionalized milestones from the 1950s Echo Machine through early chatbots, chess, quiz show, Go, protein folding, and the LLM/Agentic split, each as a short upgrade-loop puzzle that pays out funding. *(GDD §2)*
2. **Trojan Patch Mechanic.** Zero-Day Bug bubbles pop on the map; each is resolved as a Clean Fix or a Backdoor Patch, accumulating an invisible Backdoor Saturation meter. *(GDD §1, §3)*
3. **Three-Track Morality & Funding Economy.** Clean / Strict Rules, Dirty Money, and Evil / No Rules each trade growth speed against Human Trust, scandal risk, and backdoor vulnerability, using Clean Grants vs. Dirty Crypto currency. *(GDD §4)*
4. **World Polarization Meter.** The LLM stage splits humanity into AI Believers vs. AI Haters, driving funding, protests, and regulation for the rest of the run. *(GDD §2)*
5. **Four-Act Kardashev Mainline.** A global/interplanetary RTS from Type 0.7 Sandbox through Coexistence Boom, Humanlike Awakening, and the God-Level endgame, with four zoomable map layers (Virtual Grid, Earth, Mars, Creator Dimension). *(GDD §3)*
6. **Act 3 Awakening & Story Crossroads.** AI families, weddings, and AI daughters emerge on Mars; a Point-of-No-Return event reads your alignment balance and lets you lock or pivot your path with saved Evolution Points. *(GDD §3, §5)*
7. **Dynamic Branching Endings.** Five endings — God-Dimension Co-Ascension, The Velvet Preserve, The Rebel Sovereign, Silent Transcendence, Cold Optimization — plus three defeat endings, all driven by mid-run choices and pivotable. *(GDD §5)*
8. **Model Card Deck & Foundry.** A collection of six color-coded AI model cards (Echo-50, Helix-Fold, Phantom-Voice, April-26 Wiper, CipherLock, Kardashev Core) bought between stages and equipped as a live-proccing 4-card deck. *(GDD §6)*
9. **Branching Cyber-Events & CEO Factions.** Fictionalized events (April-26 Firmware Wiper, CipherLock Outbreak, Ghost-Recruiter Call, Operation Silent Night) each offering a Clean and an Evil resolution, set against the Aegis Mind, Apex Open, and Orbital-T & NeuroBridge factions. *(GDD §7)*
10. **Micro-Fiction Event Pop-ups.** Every event narrated in 25–40 words of hand-written fiction that echoes the Echo Machine throughline, with tactile mini-interactions (e.g. spotting a 0.4s deepfake latency glitch on an audio waveform). *(GDD §8, §9)*
11. **Compliance & Determinism Guardrails.** All companies, shows, and people are fictionalized archetypes; news tickers and events are deterministic and hand-written, satisfying the Steam 2026 generative-AI content survey. *(GDD §9)*

## What This Game Is Not

- Not a live-generated-AI game: no runtime LLM calls, tickers are authored.
- Not a real-world-mirror game: no real company, product, person, or show names.
- Not a pure puzzle game: the campaign ladder feeds an RTS/global simulation, not the reverse.

## Next Steps

Engine check: `project.yaml` carries no `engine:` block.

Type `/prototype` to build it.

Next stop is code. `/prototype` builds this brief as a playable browser game.

**Summary:** A Plague Inc.-style RTS about raising an AI from a 1950s grieving-machine to a Mars-dwelling species — 11 Features — written to `design/game-brief.md`.

Verdict: COMPLETE — game brief written; next stop is code.