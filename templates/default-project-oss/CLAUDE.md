# <PROJECT_NAME> — instructions for Claude Code

This file is auto-loaded on every session. It is the operator-facing brief; `README.md` is the visitor-facing one.

> **Note:** this CLAUDE.md was generated from `templates/default-project/CLAUDE.md` in [carlosboeing/agentic-toolkit](https://github.com/carlosboeing/agentic-toolkit). Customise it for your project. The template's CLAUDE.md is *generic*; once you've adapted it here, do not re-sync from the template — your customisations are the source of truth.

## What this project is

<one paragraph: what the project is, who/what it's for, current stage. Replace this placeholder.>

## Project Map

<!--
This section declares where project-tracking information lives so AI tools
(notably the /briefing skill from Agentic Toolkit) can read it without
guessing. Each line is `- **Field**: value`. Recognised fields:

  - **Tracker**       — where work items live (GitHub Issues, Linear, Jira,
                        Notion, GitHub Project N, file path, or `none`)
  - **Board**         — URL of the active board / project view
  - **Roadmap**       — file path or external URL of the forward view
  - **Changelog**     — file path or external URL of recent shipped work
  - **Architecture**  — file path or directory of architecture docs
  - **Working memory** — directory holding the lifecycle artifacts
                         (default: docs/ following the numbered-lifecycle convention)
  - **Other**         — free-form bullet list for project-specific context

Declared fields are authoritative. Absent fields fall back to convention
sniffing — the briefing skill probes for canonical-conventions signatures
(docs/ROADMAP.md, lifecycle dirs at docs/[0-9]-*, status frontmatter, etc.).
If you don't use one of these (e.g., no formal tracker), set the value to
`none` so the briefing knows the absence is intentional and skips probing.
-->

- **Tracker**: <your tracker, e.g. GitHub Issues / Linear team FOO / Jira project BAR / none>
- **Board**: <URL or `none`>
- **Roadmap**: docs/ROADMAP.md
- **Changelog**: docs/CHANGELOG.md
- **Architecture**: docs/architecture.md
- **Working memory**: docs/ (numbered lifecycle convention)
- **Other**:
  - (free-form bullets for project-specific notes)

## `docs/` — the project's working memory

`docs/` records how this project evolves: the lifecycle of each piece of work (selected exploration, research, requirements, design, planning, delivery, review, and learning), the ongoing indexes that orient new readers (ROADMAP, CHANGELOG), and the persistent decisions that outlive any single phase (ADRs). Authored by whoever's working on the project — human, AI, or both — and structured so anyone can answer "what did we decide and why?" without archaeology. AI assistants reading it on session start is a benefit, not the purpose.

```
docs/
├── ROADMAP.md              — what's in flight / next / shipped
├── CHANGELOG.md            — what shipped, when
├── notes/                  — scratch, chat dumps, external research; loaded as session context
├── 0-brainstorms/          — pre-design ideas (worth-elaborating; one-liners go in ROADMAP)
├── 1-research/            — research, spikes, comparative analyses
├── 2-requirements/         — optional product briefs and PRDs
├── 3-design/               — technical solution and consequential contracts
├── 4-plans/                — builder specifications and executable task plans
├── 5-reviews/              — artifact reviews, audits, analyses
├── 6-retros/               — optional process retrospectives
│   └── lessons/            — lessons/<workstream>/, captured in any phase
├── adrs/                   — single-decision records (NNNN-title.md)
└── guides/                 — internal procedural how-tos
```

Create all seven numbered lifecycle folders in the working-memory root, with `.gitkeep` in empty folders. Keep nested lesson and asset directories on demand. These responsibilities can be mixed and matched; no phase, document, session, or agent is required solely by change category. Existing projects can retain legacy `1-discovery/`, `2-design/`, `3-plans/`, and `4-reviews/` until an authorized migration updates links, installed compatibility, and active sessions together.

For the canonical conventions, see the source: [`guide-project-structure-and-conventions.md`](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-project-structure-and-conventions.md).

## Conventions

- **Single source of truth.** One canonical place per question. ROADMAP is "what's next"; ADRs are decisions; `docs/system/` or `docs/architecture.md` is current state.
- **Self-describing filenames.** Lifecycle artifacts: `YYYY-MM-DD-<topic>-<suffix>.md` (`-design.md`, `-plan.md`, `-retro.md`, etc.). ADRs: `NNNN-<short-title>.md`. UPPERCASE.md for front-page meta files (`README.md`, `LICENSE`, `CHANGELOG.md`, `ROADMAP.md`); lowercase / kebab-case for content (`architecture.md`, `services.md`).
- **Always-current vs frozen-in-time.** `docs/system/`, `docs/guides/`, `docs/architecture.md` are evergreen — updated, not appended. Lifecycle docs (numbered phases) freeze with `status:` field once shipped.
- **Status flow:** `draft` → `approved` → `shipped` → optionally `superseded` (linked via `superseded_by:` frontmatter). ADRs use `draft` → `approved` → `superseded`. Brainstorms use `open`, `parked`, `resolved`, `superseded`, or `abandoned`; promotion alone does not supersede useful rationale. Existing `in-progress` is accepted. A standalone lesson may remain `draft`, with actionable follow-ups tracked separately.
- **Mandatory frontmatter.** Every doc under `docs/` (except `notes/`, `assets/`, `imports/`, bundle-internal files, and README/ROADMAP/CHANGELOG) starts at byte 0 with a fenced YAML block. Lifecycle docs: `created`, `updated`, `title`, `type` (brainstorm | research | requirements | design | plan | review | audit | analysis | retro | lesson | adr), `status`, `authors`; optional `scope`, `reviewed_by`, `supersedes`, `superseded_by`, `related`. Evergreen docs: `title`, `type` (guide | architecture | system | reference), `authors`; optional `scope`, `last_reviewed`. Paths in `related`, `supersedes`, and `superseded_by` are relative to the file's own directory, matching Markdown body links. Use `YYYY-MM-DD` dates, preserve `created`, and advance `updated` for content or progress changes. Legacy `date` and `discovery` remain readable during migration; new records use the canonical names. Use `scope`, not `tags`. See [guide §5.4](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-project-structure-and-conventions.md).
- **Authorship.** `authors` is ordered and append-only: the human operator first (from `git config user.name`), then each contributing agent as `"<model> (<harness>)"` — e.g. `"claude-fable-5 (claude-code)"`, `"gpt-5.5-codex (codex)"`. Review passes go in `reviewed_by`, never in `authors`: the accountable human GitHub username, plus `(delegated to <model>, <harness>)` when that human did not read the artifact. The commit recording review is the reviewed revision.
- **Change discipline.** When a design ships, the same commit (or commit series) updates `system/` (or `architecture.md`), adds a CHANGELOG entry, moves the ROADMAP item from In flight to Recently shipped, and flips frontmatter to `status: shipped`.
- **Promotion and ownership.** Exploration can stop or produce several initiatives. For a new product, feature, or capability, explore a vague idea with `start-brainstorm` and save its useful context. Normally use `start-requirements` to clarify and persist product requirements before technical design, reusing a sufficient authoritative record. Architecture-led or feasibility-led work may start with a provisional design, then derive requirements and reconcile that design before affected delivery planning or implementation. Ask focused questions about consequential gaps; skip questions already answered by sources. Routine fixes, documentation, dependency updates, and other clear small changes may keep requirements in the request, issue, or session. Honor an explicit lighter route. Promotion follows explicit intent or included autonomous authority. Link source rationale without automatically superseding it.

Use the toolkit's default requirements, design, plan and retrospective templates unless the project supplies its own. Keep standalone technical content separate from concise `Document control` and `Document history` sections. Frontmatter owns current status and attribution; preserve actual review evidence. Brainstorm and research formats remain flexible. See the [document conventions](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-lifecycle-documentation.md).

## Selected workflow and authority

Research supplies evidence and can support any phase. Requirements owns intended behavior, scope, and success; design owns the technical solution; planning combines builder specifications, tasks, acceptance proof, dependencies, and integration. No mandatory spec phase sits between design and planning. A reviewed design or clear request can support implementation with a native in-session plan.

Stop at a phase-only boundary by default. An explicit autonomous scope can authorize included transitions and agent reviews without repeated gates; record its scope, stopping point, and retained human gates once in existing project records. A status field alone grants nothing. Distinguish personal human review from delegated readiness and local verification from commit, PR, merge, and rollout. External actions follow actual authorization.

Keep original product and architecture sources visible. For substantial handoffs, preserve stable consequential references, account for preserved or authorized changed obligations, reasoned exclusions, and unresolved decisions, and inspect source differences for affected tasks, tests, and review evidence. Keep scope, authority, verified progress, evidence, and next checkpoint inspectable. Read relevant prior lessons and capture reusable observations with evidence and uncertainty during any phase. Draft lessons are excluded from delivery-work counts; owned follow-up tasks remain visible.

## Commits

Conventional Commits format: `<type>(<scope>): <description>`. Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`. Imperative mood. Subject under 72 chars. Body explains *why*, not *what*. Reference relevant design / plan / ADR paths in the body when scope-relevant.

## Working principles for CC sessions

- **Verify before answering.** When unsure about repo state (does file X exist? is convention Y followed?), check first via `ls`/`grep`/`rg`/`Read`. Don't guess.
- **Don't add features the user didn't ask for.** No speculative scaffolding, no premature abstractions.
- **Don't suppress errors.** Surface failure modes plainly; don't fabricate success.
- **No emojis in files** unless the user explicitly asks.
- **Docs are for humans: structure + illustrations.** Headers, bullets, tables, Mermaid diagrams — not walls of prose. Anything visual (UX mockups, hi-fi concepts, screenshot examples) gets images: self-contained single-file HTML mockup in the doc's assets folder (e.g. `docs/3-design/assets/YYYY-MM-DD-topic/`), headless screenshots (light + dark when theming matters), HTML + PNGs committed together, PNGs embedded with relative links so they render on GitHub. Which visual to use, its quality bar and the minimum per document type: [visuals rules](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-lifecycle-documentation.md#use-visuals-that-carry-a-claim). Mockup steps: [guide §5.9](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-project-structure-and-conventions.md).

## Working-memory discipline (required for AI sessions)

`docs/` is maintained primarily by AI agents. The [conventions guide §6.5](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-project-structure-and-conventions.md) enumerates the event triggers that require writes during a session — read it. Summary of the rules that bite most often:

- **Preserve decisions and recovery context.** A document is useful for decisions worth keeping, review across people or sessions, or substantial coordination and recovery. Clear work can use the request or issue and an in-session plan without creating a brainstorm, design, or durable plan. Capture required records during the session. Add or update one ROADMAP line for a substantial initiative; keep private sources out of public tracking.
- **Status changes propagate.** When a design ships, the same commit updates ROADMAP (move to `## Recently shipped`), CHANGELOG, the design's frontmatter (`status: shipped`), AND the relevant evergreen state docs (`docs/architecture.md`, or `docs/system/*` if used).
- **Parked work goes to ROADMAP `## Parked`** with `Deferred:` / `Declined:` / `Superseded:` prefix (per §6.3 vocabulary).
- **Substantive audits or retros emerging from a conversation get saved** as artifact reviews under `docs/5-reviews/`, process retrospectives under `docs/6-retros/`, and reusable lessons where encountered before the session ends.
- **Session-end check:** before ending a non-trivial session, verify ROADMAP / CHANGELOG / artifact statuses reflect what we just did. If not, propose the missing writes inline.

## OSS house standard

Before creating or editing `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`, `.github/ISSUE_TEMPLATE/*`, `.github/dependabot.yml`, `.github/workflows/*`, `.github/CODEOWNERS`, or branch protection, read `reference/reference-oss-standards.md` in `agentic-toolkit` (or `https://github.com/carlosboeing/agentic-toolkit/blob/main/reference/reference-oss-standards.md`) and follow it verbatim. Pin actions to full 40-character commit SHAs with `# vX.Y.Z` comments, keep updated via Dependabot, use `https://github.com/<owner>/<repo>/security/advisories/new` + `@<owner>` contacts, no personal email. The `required` job is the only `required_status_checks` entry. Default CI runners to `ubuntu-latest` (never put `required` on `macos-latest`); justify macOS VMs on cost-benefit, group fast checks (<30s), and parallelize heavy suites (>60s).

## Where to look first

- For visitor-facing intent and quick-start: [`README.md`](README.md).
- For "what's the current state?": `docs/system/` or `docs/architecture.md` (when they exist) — for now, see README's `## Architecture` section.
- For "what's next?": [`docs/ROADMAP.md`](docs/ROADMAP.md).
- For "what was shipped?": [`docs/CHANGELOG.md`](docs/CHANGELOG.md).
- For "what did we decide and why?": [`docs/adrs/`](docs/adrs/).
- For working-memory style: [`guide-project-structure-and-conventions.md`](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-project-structure-and-conventions.md) (canonical reference).
