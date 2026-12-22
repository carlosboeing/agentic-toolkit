---
name: rea-extract
description: >
  Run a tiered, pragmatic reverse-engineering extraction of a web, desktop, mobile, or packaged application using REA (`reverse-engineer-anything`) and `start-research`. Covers Tier 1 lightweight benchmarks, Tier 2 pragmatic deep extractions (~90-95% of distinct features, archetypes, and technical contracts with a mandatory cost-benefit Deferral Gate), and Tier 3 exhaustive audits, with optional project-local domain profiles and parallel-session isolation. Skip for ordinary source-repository architecture analysis or casual browsing.
argument-hint: "[target] [tier-1|tier-2|tier-3] [domain <profile-path>] [resume] [help]"
---

# `/rea-extract`

Extract features, UX workflows, UI, data, technical contracts, and design tokens from a shipped application using a neutral, lossless, cost-aware methodology built on `reverse-engineer-anything` and `start-research`.

## Synopsis

```text
/rea-extract [target] [tier-1|tier-2|tier-3] [domain <profile-path>] [resume]
/rea-extract help
```

If any standalone token is `help`, `--help`, `-h`, `?`, or `usage`, display this synopsis and stop.

## Core principles: neutral, lossless extraction

- **Neutral, unbiased capture:** extract and document everything the source application actually does, exactly as it works — features, UX/UI, flows, games, reward loops, streaks, rankings, timers, tracking, APIs, assets, and architecture — with zero destination-product bias, zero pre-filtering, zero editorializing, and zero premature redesigning or replacement ideas.
- **Strict phase separation:** `/rea-extract` stays agnostic and documents the target application faithfully as-is; any downstream comparison, adoption matrix, or product-design use of the findings is a separate phase left to the operator's judgment. Project instructions that govern what ships in a future product must not filter, censor, or reshape factual observations during `/rea-extract`.
- **Lossless local raw archive:** preserve all captured raw evidence unmodified and intact in a durable local directory outside Git (`../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/` by default). Never delete raw captures, traffic logs, exported scripts/styles/WASM, DOM dumps, or screenshots at close-out. Delete only the ephemeral Chrome login profile (`/tmp/rea-browser-profile-<slug>`).
- **Tool pragmatism:** use `reverse-engineer-anything` (REA) as the structured inspection, bundle, WASM, and evidence driver, and freely pair it with complementary local tools on the same isolated debug port (for example a Playwright CDP recorder for long authenticated walkthroughs, HAR 1.2 exports, WABT, and offline Python/Node parsers) whenever they yield more complete, reliable raw captures.

## 1. Parse arguments

Walk the tokens once and bucket them into closed keyword sets (order-independent):

- **Depth tier** (default: `tier-2`):
  - `tier-1` or `quick` — lightweight benchmark (~65-75% breadth): top-level surface, architecture, auth/privacy posture, and core loop summary.
  - `tier-2` or `standard` — pragmatic deep extraction (~90-95% of distinct features, archetypes, and technical contracts) governed by the mandatory Deferral Gate.
  - `tier-3` or `deep` — exhaustive audit (~98-99%): relaxes volume deferrals. Before starting Tier 3, explicitly state the 4-5x marginal cost cliff for diminishing returns and wait for user confirmation.
- **Mode** (default: fresh run):
  - `resume` or `gap-closure` — read the existing research report, evidence ledger, and any handoff note first; extract only uncovered gaps without repeating completed captures.
- **Domain profile**:
  - `domain <profile-path>` — load the specified project-local domain checklist.
  - If omitted, auto-discover `docs/guides/guide-rea-*-profile.md` or `guides/guide-rea-*-profile.md` in the active repository and load it if exactly one matches (if multiple match, ask which to apply).
- **Target**: all remaining tokens (URL, app name, binary/bundle path, or handoff file path). If no target is clear, ask once for the target and scope before launching tools.

## 2. Pre-flight: cost-benefit, safety, and isolation gate

1. **Load tool instructions.** Read the `reverse-engineer-anything` skill (the tool driver) and `guides/guide-rea-web-workflow.md` (operational quirks, macOS setup, CDP boundaries). Never edit REA's managed skill directory directly, because `rea setup` and `rea update` overwrite it.
2. **State tier, cost, and safety boundaries.** Before touching the target, state the chosen tier, expected effort/trade-off, and operational safety boundaries:
   - Exclude billing, subscription changes, payment methods, credential/password edits, account deletion, and outbound support or marketing messages unless explicitly authorized.
   - Never bypass CAPTCHAs, anti-bot gates, authentication controls, DRM/licensing/copy-protection mechanisms, or sandbox boundaries; pause and report if encountered.
   - Stay agnostic about downstream use: capture how the target application actually behaves and its contracts without pre-filtering or omitting mechanisms (such as streaks, rankings, timers, or trackers), and keep raw local archives outside Git so third-party dumps are never committed or published.
   - Confirm whether live interaction (mutating state on a trial or disposable account) is authorized; default to read-only until granted.
3. **Isolate the browser.** For web targets, launch a dedicated Chrome profile on an unused loopback port (`9223`, `9224`, ...; leave `9222` untouched when a personal Chrome debug socket exists) with `--user-data-dir=/tmp/rea-browser-profile-<slug>`. Ask the user to sign in once when authentication is required. Never attach `--remote-debugging-port` to the user's personal Chrome profile.
4. **Isolate Git state and archive path for parallel runs.** Run `git worktree list` before branching or writing into a shared repository. If another session is active, verify `.worktrees/` is gitignored and create an isolated worktree per `git-worktrees` with disjoint output paths so concurrent extractions never collide. Resolve the canonical sibling capture root `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/` relative to the main repository checkout (`git rev-parse --git-common-dir`), never inside `.worktrees/` or `/tmp/`, so `git worktree remove` and `git clean` can never destroy raw evidence or screenshots.

## 3. Tier 2 pragmatic deep-extraction protocol

Run Steps 1-6 in order for `tier-2`. For `tier-1`, run Step 1 and high-level summaries of Steps 2 and 5 (note skipped depth in Material Gaps). For `tier-3` (after user confirmation), widen Step 3 beyond one sample per archetype and relax volume deferrals while retaining safety and server-boundary deferrals.

### Step 1 — Surface, routes, and privacy inventory

- Map page routes, API/RPC route manifests, locales, navigation hierarchy, and auth/role switching.
- Inventory shipped JavaScript chunks, CSS bundles, WebAssembly artifacts, media/font assets, and lazy-loaded loaders.
- Audit third-party hosts, analytics, ad pixels, session-replay agents, feature-flag SDKs, and client-side exposure risks (such as answers, secrets, or plain-text credentials visible in the browser or DOM).

### Step 2 — Complete core loops end-to-end

- Execute at least one primary workflow from start to finish across every relevant role: entry -> happy path -> validation, error, and help/hint paths -> mid-flow exit and checkpoint resume -> completion/celebration -> downstream state, mastery, or reporting propagation.
- Capture both positive and negative outcomes (for example right and wrong inputs, or passing and failing thresholds) so branching and reward/persistence rules are verified rather than assumed.

### Step 3 — Archetype sampling (never brute-force volume)

- Group screens, widgets, editors, manipulatives, or games into distinct mechanical archetypes.
- Capture one thorough live interaction plus its lazy-loaded code chunk per archetype instead of exhaustively walking hundreds of repetitive instances sharing the same template.
- Apply the active project-local domain profile's archetype checklist when one is loaded.

### Step 4 — Multi-viewport, accessibility, and comfort audit

- Capture desktop (`1440x900`) and narrow/tablet (`768x1024`) viewports across key screens.
- Inspect keyboard operability, ARIA labels, focus handling, alt text, color-only signals, `prefers-reduced-motion` coverage, audio/media controls, and user-facing comfort or display settings.

### Step 5 — Scripted offline spec extraction

- Write all raw artifacts (`*.evidence.json`, HAR 1.2 or full request/response logs, exported JS/CSS/WASM/JSON bundles, DOM/HTML snapshots, and capture scripts) into `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/raw/` and all screenshots into `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/screens/`. Preserve raw captures unmodified and intact; never discard traffic logs or page sources at close-out (exclude live auth cookies, passwords, Authorization headers, and other users' personal data or IP addresses from saved logs by default).
- Write and run deterministic Python or Node scripts offline to parse captured files into structured companion specs — routes, API/RPC/WebSocket request and response schemas, state-machine event types, catalog/curriculum graphs, feature flags, and CSS design tokens — instead of dumping raw minified JavaScript into model context.
- Confirm third-party library presence using strict import, runtime-global, or AST/API signatures, never bare substring grep (which triggers false positives on minifier identifiers and localized copy).
- When inspecting web network bodies, capture HAR 1.2, attach a Playwright CDP recorder to the same debug port, or enable response-body capture inside scenario runs, since passive CDP captures redact raw bodies and headers.

### Step 6 — Mandatory Deferral Gate

Stop and defer an item immediately rather than burning time or tokens whenever it triggers any rule:

- **(a) Server-only black box:** backend database schemas, server-side scoring/recommender logic, cron jobs, or webhook handlers unreachable from the client.
- **(b) Volume repetition:** remaining items, lessons, levels, or records that repeat an already-captured template/archetype.
- **(c) Broken or hanging asset:** an asset, game, or endpoint that fails or hangs past a 30-second timeout on one bounded retry.
- **(d) Gated or excluded flow:** features behind unavailable account tiers, org/admin roles, disabled email flows, or excluded safety boundaries.
- **(e) Low marginal ROI:** any single minor sub-feature estimated to take more than 15 minutes of manual probing or setup.

Record every skipped item in a **Deferred Items** table inside the research deliverable:

| Item | Reason | Est. Cost to Unlock | Decision Impact |
|---|---|---|---|

## 4. Evidence labels, redaction, and deliverables

- **Evidence labels:** tag every factual claim with `Observed`, `Static-bundle`, `Documented`, `Reported`, `Inferred`, `Deferred`, or `Unknown`. Never promote an inference or static-bundle reference to observed runtime behavior.
- **Private local archive vs tracked Git docs:**
  - Private local archive (`../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/`, outside Git): holds complete, unmodified raw captures, evidence bundles, traffic logs, exported scripts/styles/WASM, DOM dumps, and screenshots. Never deleted at close-out. Exclude live auth cookies, Authorization headers, and third-party users' personal data or IP addresses from saved logs by default.
  - Tracked Git docs (`docs/1-research/`): strip real user PII and credentials (account emails, real user/child names, plain-text passwords, family/account/trip/session IDs, cookies, tokens, API keys) using neutral placeholders (such as `Profile A` / `Profile B`), while preserving complete, factual descriptions of how the source application works. Record the local archive path and contents in `rea-evidence-ledger.md`.
- **Deliverable layout:** follow the active project's declared research layout. Default when unspecified:
  - Main report: `docs/1-research/YYYY-MM-DD-<target-slug>-research.md` (strictly factual, neutral record of the source application plus the Deferred Items table; omit any comparison, adoption, or redesign matrix unless the user explicitly requests a separate downstream evaluation phase).
  - Companion assets: `docs/1-research/assets/YYYY-MM-DD-<target-slug>/` containing `README.md`, `rea-evidence-ledger.md`, and `specs/*.md` (script-extracted technical specs).
- **Verification before finishing:** validate YAML frontmatter relationship paths, relative links, and any Mermaid diagrams (claim sentence, <=12 nodes, validated and visually rendered where tooling is available).

## 5. Close-out

1. Close the dedicated debug Chrome window and delete **only** `/tmp/rea-browser-profile-<slug>` (confirm the debugging port is no longer listening). Never kill the user's personal Chrome process, and **never** delete `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/` or any captured logs, bundles, DOM dumps, or screenshots.
2. Verify `git status` shows no tracked binaries, screenshots, raw bundles, or PII leaks.
3. Report: verified coverage by tier step, companion spec files produced, local raw archive path with file counts/sizes, material unknowns, the **Deferred Items** table, and the recommended next action (do not push or merge unless asked).
