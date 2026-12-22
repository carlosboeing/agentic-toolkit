---
title: Web application reverse engineering with REA
type: guide
scope: [reverse-engineering, rea, browser-automation, chrome, cdp, wasm, mcp, harness-tooling]
authors:
  - "Carlos Boeing"
  - "gemini (antigravity)"
last_reviewed: 2026-12-22
related:
  - guide-browser-automation-mcp-vs-cli.md
  - guide-harness-plugin-parity.md
  - ../skills/rea-extract/SKILL.md
---

# Web application reverse engineering with REA

Use REA (`rea-agents` MCP/CLI) when inspecting how a live web application or shipped JavaScript bundle actually works without full source access. For ordinary browser automation or working inside your own signed-in Chrome profile, use Playwright or `browser-profile` instead.

## When to use REA vs Playwright vs `browser-profile`

| Tool | Browser session | Best for | Boundaries |
|---|---|---|---|
| Playwright MCP / CLI (`--isolated`) | Ephemeral isolated profile | General browsing, UI checks, test automation, repeatable scripts | No logins from your profile; not a bundle/binary analyzer |
| `browser-profile` skill | Your own visible Chrome profile via Playwright extension + per-session Allow click | Tasks that need your logins, cookies, or extensions | Never uses `--remote-debugging-port`; no cookie/storage export |
| REA (`rea-agents`) | Dedicated debug Chrome profile over loopback CDP (or temporary launch profile) | Reverse engineering web apps: DOM, scripts, source maps, V8 execution coverage, event listeners, endpoint reconciliation, WASM, offline HAR/SAZ/Playwright traces | Passive CDP redacts raw headers, credentials, storage values, and raw JSON/WebSocket bodies |

## Launching Chrome for REA

Start a separate Chrome profile with an explicit loopback debugging port and temporary user data directory:

```bash
# macOS
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --remote-debugging-port=9222 \
  --user-data-dir=/tmp/rea-browser-profile \
  https://target.example

# Linux
google-chrome \
  --remote-debugging-port=9222 \
  --user-data-dir=/tmp/rea-browser-profile \
  https://target.example
```

Close that Chrome window and remove `/tmp/rea-browser-profile` when the investigation ends. Never bind the debugging port to a non-loopback interface.

### Why a dedicated profile matters (Chrome 136+ / 144+)

- Chrome 136+ ignores `--remote-debugging-port` on the default profile.
- Chrome 144+ `chrome://inspect/#remote-debugging` writes `DevToolsActivePort` and exposes only the browser WebSocket (`ws://127.0.0.1:9222/devtools/browser/<id>`). That socket works for passive REA tools (`list_browser_targets`, `inspect_web_page`, `observe_web_session`, `observe_web_execution`, `analyze_web_bundle`, and related read-only tools), but not for `capture_browser_scenario` in `connect` mode, which requires HTTP `/json/list` discovery.
- Using a dedicated `--user-data-dir` keeps your main logged-in profile untouched, aligns with `browser-profile`'s rule against attaching remote-debugging ports to personal profiles, and supports both passive observation and `capture_browser_scenario` connect mode.

## Full HTTP bodies and traffic capture boundaries

- Passive CDP captures intentionally redact raw header collections, credential headers, storage values, and raw JSON/WebSocket bodies, keeping URLs, statuses, initiators, timing, and optional value-free JSON shapes.
- To inspect full request/response bodies or protobuf/gRPC payloads, export **HAR 1.2** from Chrome DevTools or Playwright and inspect offline with `inspect_web_network_capture` (`format: "har"`), inspect Playwright v10 `.zip` traces offline with `inspect_playwright_trace`, or run `capture_browser_scenario` with `capture.network.response_body: true` (note: scenario network records omit initiator stacks).
- Add Fiddler Everywhere (`.saz` offline in REA, or its separate MCP server for live traffic) only when inspecting decrypted streams or WebSocket/gRPC payloads for your own local session requires it.

## Durable local capture archive and close-out rules

- Store all raw captures (`*.evidence.json`, HAR 1.2 or full request/response logs, exported JS/CSS/WASM/JSON bundles, DOM dumps, and capture scripts) and screenshots in a sibling folder outside Git: `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/`, resolved relative to the main repository checkout (`git rev-parse --git-common-dir`).
- Never store the only copy of raw captures or gitignored screenshots inside `.worktrees/` (where `git worktree remove` deletes them) or inside `/tmp/`.
- Never delete raw captures, traffic logs, exported scripts, DOM snapshots, or screenshots at close-out. Close only the dedicated Chrome process launched for your port and delete only `/tmp/rea-browser-profile-<target-slug>`.
- For long multi-step authenticated walkthroughs requiring continuous traffic recording, pair REA (`list_browser_targets`, `inspect_web_page`, `analyze_web_bundle`, `inspect_wasm_artifact`) with a Playwright CDP recorder attached to the same isolated loopback debug port, saving raw logs directly into `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/raw/`.

## Parallel sessions and port allocation

When inspecting multiple web apps concurrently, give each session its own loopback debugging port and temporary Chrome user data directory so sessions never collide:

- Leave port `9222` untouched if a personal Chrome debug socket is already running there.
- Allocate distinct ports per target (`9223`, `9224`, `9225`, ...) with matching directories (`/tmp/rea-browser-profile-<target-slug>`).
- When two parallel sessions write into the same repository, verify `.worktrees/` is gitignored and run each session in its own worktree (`git-worktrees`) with disjoint output paths, while writing raw captures and screenshots to `../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/` outside `.worktrees/`.
- Shut down only the dedicated Chrome process launched for your port and delete only its `/tmp/rea-browser-profile-<target-slug>` folder at close-out.

## REA 7.2 CLI field paths and common pitfalls

- **`rea export-web-scripts`** expects an individual capture record (`bundle.records[0]`), not the outer evidence bundle wrapper JSON.
- **`rea capture-browser-scenario`** stores captured HTTP response bodies at `entry.body.content` (alongside `encoding`, `media_type`, and `bytes`), and restricts Playwright selector roles to standard interactive ARIA roles (`button`, `checkbox`, `combobox`, `dialog`, `link`, `listbox`, `menuitem`, `option`, `radio`, `slider`, `spinbutton`, `switch`, `tab`, `textbox` — not `heading`).
- **`rea capture-web-screenshot`** stores base64-encoded PNG bytes at `normalized_result.artifact.data_base64`.
- **`rea inspect-wasm-artifact`** requires `REA_WABT_BIN_DIRECTORY` and does not accept `--detail summary`.
- **Autoplay audio-unlock gates:** media-rich web apps often block cold-loaded routes behind a single `Continue` button until a user gesture unlocks audio. Click `Continue` as the first scenario step to avoid false navigation timeouts.
- **Library detection false positives:** never rely on bare substring grep against minified JS bundles (for example, short names match minifier identifiers or localized copy). Verify third-party libraries using strict import, package, or runtime-API signatures.
- **Tiered extraction methodology:** for Tier 1/2/3 scope discipline, archetype sampling, offline spec extraction, and the mandatory cost-benefit Deferral Gate, invoke [`/rea-extract`](../skills/rea-extract/SKILL.md).

## macOS host setup and prerequisites (REA 7.2+)

- **Node.js:** REA 7.2+ requires Node.js `22.x (>=22.23.4)`, `24.x (>=24.22.1)`, or `>=26.12.1`. Installing `rea-agents` globally (`npm install --global rea-agents`) and running `rea setup` registers clients using unversioned runtime and script paths and unlocks `rea config`, `rea doctor`, and `rea update`.
- **`REA_BROWSER_EXECUTABLE`:** Set this to Chrome's executable path (for example `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`) in MCP client `env` to enable `native-literal-resolution` in `trace_web_module_imports`. It is not persistable via `rea config`.
- **`REA_WABT_BIN_DIRECTORY`:** Install WABT `>=1.0.42 <1.1.0` (`brew install wabt`) and persist with `rea config --set REA_WABT_BIN_DIRECTORY=/opt/homebrew/opt/wabt/bin` to enable `inspect_wasm_artifact`.
- **`JAVA_HOME`:** Environment variables override `~/.config/rea/rea.json`. If your shell profile exports an older JDK (such as Java 17), pass a JDK 25+ `JAVA_HOME` explicitly when running `rea setup` or `rea doctor` so Ghidra (`12.x >=12.2`) and JADX receive a supported JDK.
- **Symlinked skill hubs:** If `~/.agents/skills` and `~/.gemini/config/skills` symlink to `~/.claude/skills`, run `rea setup --yes --skill=false` for client configs and then run `rea setup --skill-client claude_code --skill --yes` once so REA does not try to write the same skill directory three times in one transaction.
- **Linux-only engines inside REA:** Minified JS recovery (`recover_javascript_sources` via Wakaru) and native `.mitm` decoding (`mitmdump`) require Linux inside REA. On macOS, export scripts with `export_web_scripts`, run Wakaru manually if needed, and point `analyze_javascript_application` at the output directory (or export HAR 1.2 from proxy tools).
- **Do not edit REA's managed skill directly:** `rea setup` and `rea update` overwrite managed files inside `reverse-engineer-anything/`. Keep local workflow rules in this guide and in `instructions/CLAUDE.md`.
