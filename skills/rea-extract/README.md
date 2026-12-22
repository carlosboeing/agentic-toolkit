# rea-extract

Run a neutral, lossless, tiered reverse-engineering extraction of a web, desktop, mobile, or packaged application using REA (`reverse-engineer-anything`), complementary local capture tools, and `start-research`.

Run `/rea-extract [target] [tier-1|tier-2|tier-3] [domain <profile-path>] [resume]` or `/rea-extract help` for the synopsis. The complete procedure lives in [SKILL.md](SKILL.md).

## Extraction tiers

| Tier | Keywords | Target coverage | Typical cost | Trade-off |
|---|---|---|---|---|
| **Tier 1** | `tier-1`, `quick` | ~65-75% breadth | 1x | Fast benchmark: routes, architecture, auth/privacy posture, and core loop summary. Skips deep archetype sampling and full spec extraction. |
| **Tier 2** (default) | `tier-2`, `standard` | ~90-95% of distinct features, archetypes, and contracts | 2-3x | Best ROI for faithful source extraction: end-to-end loops, one sample per mechanical archetype, multi-viewport audit, scripted offline spec extraction, and mandatory Deferral Gate. |
| **Tier 3** | `tier-3`, `deep` | ~98-99% (server internals remain unreachable) | 8-15x | Exhaustive audit that relaxes volume deferrals; requires explicit confirmation because the final 5-8% hits diminishing returns. |

## Neutral extraction and raw archive

- **Unbiased capture:** `/rea-extract` documents the source application exactly as it works — features, UX/UI, flows, games, reward loops, streaks, rankings, timers, tracking, APIs, and architecture — without destination-product bias or premature redesigning. Any downstream comparison, adoption, or build decisions belong to a separate phase left to the operator's judgment.
- **Lossless sibling archive:** raw captures (evidence JSONs, HAR/traffic logs, exported JS/CSS/WASM, DOM dumps, capture scripts) and screenshots are stored outside Git in `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/`, resolved from the main repository checkout so worktree cleanup and `git clean` never delete them. Close-out deletes only `/tmp/rea-browser-profile-<slug>`.
- **REA plus complementary tooling:** pair REA (`inspect_web_page`, `analyze_web_bundle`, `inspect_wasm_artifact`, `export_web_scripts`) with Playwright CDP recorders, HAR 1.2 exports, WABT, and offline Python/Node parsers whenever they yield more complete raw data on the same isolated debug port.

## Domain profiles

`/rea-extract` stays generic and project-agnostic. Repositories that research multiple applications in one domain (for example education apps, fintech tools, or collaborative editors) can drop a neutral checklist profile at `docs/guides/guide-rea-<domain>-profile.md` or `guides/guide-rea-<domain>-profile.md` — or pass `domain <profile-path>` explicitly — to define domain archetypes and naming conventions without modifying the global skill or introducing downstream product bias.

## Dependencies and installation

- Requires the `reverse-engineer-anything` skill and `rea-agents` CLI/MCP (plus optional Playwright, WABT for WebAssembly inspection, and Python 3 or Node.js for offline spec scripts). See [the REA web workflow guide](../../guides/guide-rea-web-workflow.md) for host setup, Chrome isolation, and durable archive rules.
- Install the complete directory using the [shared instructions](../README.md#install-one-skill).

## Design note

`rea-extract` intentionally wraps rather than edits REA's managed `reverse-engineer-anything/` skill directory, because `rea setup` and `rea update` overwrite managed files. Tool-level mechanics and pitfalls stay in `guides/guide-rea-web-workflow.md`; methodology, neutral lossless capture, cost-benefit gating, and deferral discipline stay here.
