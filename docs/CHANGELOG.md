# Changelog

All notable changes to this project are recorded here, newest first.

## 2026-12-22: Tiered REA extraction skill (/rea-extract)

- Add the [`rea-extract`](../skills/rea-extract/README.md) skill (`skills/rea-extract/SKILL.md`) defining a reusable, domain-agnostic Tier 1/2/3 reverse-engineering methodology built on `reverse-engineer-anything`, complementary local capture tools (Playwright CDP, HAR 1.2, WABT, offline parsers), and `start-research`. Enforces neutral, unbiased capture (strictly separated from downstream product design/adoption), lossless preservation of raw captures and screenshots in a sibling archive outside Git (`../<repo>-research-captures/<YYYY-MM-DD>-<target-slug>/{raw,screens}/`), archetype sampling, scripted offline spec extraction, a mandatory cost-benefit Deferral Gate, parallel-session isolation, and optional neutral domain profiles.
- Update [the REA web workflow guide](../guides/guide-rea-web-workflow.md) with durable local capture archive and close-out rules (never delete raw captures; delete only `/tmp/rea-browser-profile-<target-slug>`), parallel-session port allocation (`9223`, `9224`, ...), verified REA 7.2 CLI output field paths, autoplay unlock gates, and strict library-signature verification guidance.
- Add a short `/rea-extract` pointer to [the shared brief](../instructions/CLAUDE.md#reverse-engineering-web-apps-rea) and register the skill in [the skills catalog](../skills/README.md).

## 2026-12-22: Parallel Ubuntu CI and runner cost-benefit house standard

- Migrate [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) off `macos-latest` to parallel `ubuntu-latest` jobs (`lint-and-fast`, `drift-guard`, and a 2-shard `python-tests` matrix) with `required` also on `ubuntu-latest`. Isolate the macOS-only `schedule-resume` suite (which requires `/usr/bin/lockf`) into a path-filtered `macos-latest` job that runs only when `skills/schedule-resume/**` changes or on `workflow_dispatch`.
- Export default Git author/committer identity env vars in `git-hooks/drift-guard/test-housekeep.sh` so temp-repo tests are hermetic on clean Linux runners.
- Update [the OSS house standard](../reference/reference-oss-standards.md), [`repo-standards`](../skills/repo-standards/SKILL.md), [the shared brief](../instructions/CLAUDE.md#oss-house-standard), and both project template `CLAUDE.md` files to default CI runners to `ubuntu-latest`, justify macOS VMs on cost-benefit, group fast checks (<30s), and parallelize heavy suites (>60s).

## 2026-12-21: REA web reverse-engineering workflow guide

- Add [the REA web workflow guide](../guides/guide-rea-web-workflow.md) documenting dedicated Chrome remote-debugging profiles for REA, how REA stays separate from Playwright and `browser-profile`, passive CDP body redaction vs HAR/trace inspection, and macOS setup (`REA_BROWSER_EXECUTABLE`, WABT, JDK 25+ override, symlinked skill-hub updates, and Linux-only Wakaru/`mitmdump` workarounds).
- Add a short [REA web workflow pointer](../instructions/CLAUDE.md#reverse-engineering-web-apps-rea) in the shared brief so every harness remembers to use a dedicated debug Chrome profile instead of the default Chrome profile's `chrome://inspect/#remote-debugging` socket.
- Register the new guide in [the guides catalog](../guides/README.md).

## 2026-11-29: browser-profile sessions clean up after themselves

- `browser-profile.sh close` now closes the tabs of a session that started from a blank tab. A session the user handed tabs to keeps every tab, because the helper cannot tell the user's tabs from the agent's. `--keep-tabs` leaves the tabs open, and `--close-tabs` still closes all of them. Before, `close` kept the tabs unless the agent passed `--close-tabs`, and agents rarely did.
- Add `browser-profile.sh run <session> <command>` and run every Playwright CLI call from one fixed folder. The CLI finds a session by working directory, so a command sent from another directory reported that the browser was not open. `open` now prints a `run:` line that goes through the helper.
- The next `open` names each session that ended without `close`, so the agent can tell the user that its tabs may still be open. This replaces the silent removal of session folders older than a day.
- [The skill](../skills/browser-profile/SKILL.md) makes the finish step required, and adds rules for the session: send commands through `run`, open a tab in two steps, never click a file input, and set files in page JavaScript.
- [The browser automation guide](../guides/guide-browser-automation-mcp-vs-cli.md#idle-mcp-servers-are-not-a-leak) explains idle Playwright MCP server processes and gives a read-only command to list them.
- Not covered: tabs of a session that timed out or crashed, and the connect page of a connection nobody approved, still need closing by hand.

## 2026-11-29: interactive brainstorming

- Rework [`start-brainstorm`](../skills/start-brainstorm/README.md). It used to send every independent question in one reply and move to an answer without exploring. It now asks one question per turn, labelled `Question N of M`, recaps after every five answers (a quick session asks at most three), and widens first when you want ideas or the goal is unclear.
- Other agents start only after a yes. The record is written during the session, with where it started, the working goal, and the open and parked items, so another session can resume from it.
- Add `--non-interactive [--agents N]` for calling agents: no questions, stated assumptions, and a draft record with fixed headings and a four-line result block.
- Move detail for [exploring](../skills/start-brainstorm/references/exploring.md), [one-file pages](../skills/start-brainstorm/references/one-file-page.md) and [the non-interactive mode](../skills/start-brainstorm/references/non-interactive.md) into reference files. The rules for every turn stay at the start of `SKILL.md`, and `tests/test-skill-size.sh` keeps that file under 12,000 bytes with its record section starting within the first 8,000.
- Credit each source of an adopted rule in the skill's README, and update the third-party notice. No upstream text is copied.

## 2026-11-26: phone cannot find the host over Tailscale

- Add a row to [the Tailscale guide's troubleshooting table](../guides/guide-tailscale-setup.md#troubleshooting) for a phone that cannot look up the host's `.ts.net` name (`No address associated with hostname`). The cause is Tailscale switched off on the phone, which looks like a sleeping host. Android's Always-on VPN keeps Tailscale on.

## 2026-11-18: CodeGraph routing in the shared brief

- Add the managed [CodeGraph section](../instructions/CLAUDE.md#codegraph) (`<!-- CODEGRAPH_START -->` / `<!-- CODEGRAPH_END -->`) to the shared brief so harnesses with deferred MCP loading and CLI-only harnesses prefer `codegraph_explore` / `codegraph explore` in `.codegraph/`-indexed repositories and skip it elsewhere.

## 2026-11-18: context in follow-up replies

- Ask agents to briefly restate relevant changes, name the exact action, and distinguish evidence from inference in diagnoses.

## 2026-11-18: plain-English agent replies

- Replace the generated CopyDesk block with [toolkit-owned writing rules](../instructions/CLAUDE.md#reply-behavior-and-tone). Use descriptive names in replies and summaries, keep acronym reuse local to the conversation, and lead longer replies with a short TLDR.

## 2026-11-18: "what's next?" replies lead with a TL;DR and the next action

- Rework [the `next` skill](../skills/next/README.md)'s reply after first use. It now opens with a one-line TL;DR, then What's next with its reason, then one progress line through the SDLC phases with the current phase in bold, and optional Watch out and Needs you lines, as plain Markdown under about 80 words.
- Drop the fixed label block inside a code block, which turned off bold and bullets, and the phase statuses that confused readers, such as `chat`. The progress line allows only `done`, `draft`, `skipped` and `(now)`.
- Make the gap check a required step before writing. In one Codex test the skill loaded but left out a draft requirements record and a skipped design.

## 2026-11-18: "what's next?" answers with the SDLC big picture

- Add [the `next` skill](../skills/next/README.md). It loads on "what's next?", "where are we?", "what now?" or a status question, or by name as `/next`, and answers in about ten lines: workstream, SDLC phase strip, last step, next action and why, gaps between the work and its records, and decisions waiting on you. It uses session context first and reads at most five sources in a fresh session.
- Rewrite the global brief's multi-turn rule. Replies open with their SDLC phase and step, as in "Implementation, task 3 of 5", instead of a bare step count, and "what's next" questions use the `next` skill. The old rule's ban on listing finished work is gone, because a progress view needs the last step done.

## 2026-11-18: record session handoffs before the first reply

- `/resume-session` records the new destination before its first substantive reply, including chat-only sessions. Listing, report-only runs, and repository-only runs leave resume notes untouched.
- Serialize updates from `resume` and `mark`. A retry from the recorded destination reuses an unexpired marker, including while the source is busy. A different destination requires confirmation of the current marker. Each write gets a new token. A confirmed retry uses the exact source ID and retains any transcript path the user selected. A failed write pauses the handoff before project changes. If the note is recorded and printing fails, the reader reports how to recover the summary. See [the resume-session README](../skills/resume-session/README.md#the-reader) and [PR 51](https://github.com/carlosboeing/agentic-toolkit/pull/51).

## 2026-11-18: drift-guard hooks in new repo scaffolding

- Update [`/repo-standards scaffold`](../skills/repo-standards/SKILL.md#scaffold) and [its README](../skills/repo-standards/README.md) to install `scripts/githooks` (`housekeep`, `pre-push`, `post-merge`) and configure `core.hooksPath = scripts/githooks` before the initial commit, using `scripts/sync-toolkit.sh` when a local toolkit checkout exists or `degit` of `git-hooks/drift-guard` otherwise.
- Add the same pre-commit hook installation steps and per-clone `core.hooksPath` note to [the templates README](../templates/README.md#start-a-new-project) and [the project conventions guide](../guides/guide-project-structure-and-conventions.md#step-3-initial-commit).

## 2026-11-18: stale working-memory records after a merge

- Log each post-merge sweep to `housekeep-records.log` in the local Git directory, so the check's usefulness can be measured from real merges. The log is never committed.
- Skip closed records (`shipped`, `resolved`, `superseded`, `abandoned`) that only name a changed path or the branch, and print how many were skipped. On its first real merge, the list for a change to `housekeep` held 16 old records that name the file; 12 were closed and are now skipped. A closed record that links the pull request is still listed.
- `housekeep check`, which runs after every merge or pull, now also lists working-memory records that refer to a merged pull request and last changed before the merge. A record matches on the pull request URL, `owner/repo#N`, the head branch, or a path the merge changed. A linked design, plan or requirements record still in progress also shows "status not shipped". The list is a report: it edits nothing and blocks nothing.
- Record folders are found by any name: the `housekeep.recordRoot` git setting, the Project Map `Working memory` line, or any top-level folder holding a lifecycle folder, such as `docs/` or `.docs/` in the same repository, or a nested private repository.
- Add `housekeep records <n>...` and `/housekeeping records <n>` to sweep named pull requests again after edits, or after a merge on GitHub with no local pull.
- The global brief now asks for the pull request URL in each record it delivers, and for each listed record to be resolved after a merge.
- Refresh this repository's own `scripts/githooks/housekeep`, which had fallen behind the canonical drift-guard copy and lacked `audit` and `fix`.
- See [the drift-guard README](../git-hooks/drift-guard/README.md#what-the-merge-check-lists-in-working-memory-records).

## 2026-11-18: keep a Mac awake for remote sessions

- Add [`scripts/mac-stay-awake.sh`](../scripts/mac-stay-awake.sh) with `on`, `off` and `status`. `on` saves the current AC sleep timer before it sets it to never, and `off` restores that value, so turning it back is one command. Display sleep, battery settings and lid sleep are unchanged.
- Document the script, what it leaves unchanged and its costs in the [Tailscale guide](../guides/guide-tailscale-setup.md#turn-idle-sleep-off-and-on-again-with-the-toolkit-script), and link it from the Herdr guide's phone app section.
- Tests use a fake `pmset` and `sudo`. The real `sudo` step was not run in CI.

## 2026-11-17: visual standards for technical docs

- Add [Use visuals that carry a claim](../guides/guide-lifecycle-documentation.md#use-visuals-that-carry-a-claim) to the lifecycle documentation guide: a content-to-visual table that names the Mermaid type per row, a six-point quality bar, a minimum visual per lifecycle document type, a render check with `mmdc`, and a skim test for review. Image files are for content Mermaid cannot express, such as UI layouts.
- Make the minimums comply-or-explain. A document shows its minimum, or one sentence in its place says why the visual adds nothing. Review blocks only when both are missing, so agents do not add filler diagrams to pass.
- State each minimum and the quality bar in the brainstorm, research, requirements, design, planning and retrospective skills. Installed skills cannot follow a relative link into `guides/`, so each one carries the rule and the guide's URL. The design and plan contract examples now show their diagrams.
- Add the skim test and the visual check to `start-review` and `penmark-comments`. The pinned Penmark format contract is unchanged.
- Reduce sections 5.7 and 5.9 of the conventions guide to the Mermaid default and the mockup steps, linking to the new section. Point both project templates and the guides index at it.
- Merge the global brief's Mermaid section into its documentation block and add the render command. The UI mockup and human-readability rules keep their wording. The brief is 23,991 bytes.
- Correct the recorded Antigravity limit from 24,023 characters to the documented 24,000 bytes per rule file, plus the 20,000-token budget shared by always-on rules.

## 2026-11-17: Herdr and Tailscale guides

- Add [`guides/guide-herdr-setup.md`](../guides/guide-herdr-setup.md) and [`guides/guide-tailscale-setup.md`](../guides/guide-tailscale-setup.md), index them under a new "Running and reaching agents" section in [`guides/README.md`](../guides/README.md), and link them from the [README](../README.md).
- Herdr: why a session runtime helps, the app versus the TUI (they do not share agents), common uses, install and update, agent status, restart behavior, macOS permissions, worktrees against the toolkit's `.worktrees/<harness>/<branch>` convention, remote machines, the phone app, agents that start other agents with `hc` and templates, how it relates to the toolkit's sync, resume and worktree skills, alternatives, troubleshooting and telemetry.
- Tailscale: what a tailnet is, common uses in agent work, the macOS variants, MagicDNS names, normal SSH versus Tailscale SSH, macOS Remote Login, sharing a local MCP server or dev server with `tailscale serve`, public exposure with Funnel and its risks, sleep and key expiry on an always-on host, alternatives and troubleshooting.
- Facts checked against vendor documentation on 2026-11-17; the phone-to-Mac route was tested over mobile data.

## 2026-11-16: Google Gemini API and Vertex AI guide

- Add [`guides/guide-google-gemini-api-and-vertex-ai.md`](../guides/guide-google-gemini-api-and-vertex-ai.md) and index it in [`guides/README.md`](../guides/README.md).
- Document the differences between the Gemini Developer API (Google AI Studio) and Vertex AI across coding harnesses, OpenCode multi-account configurations, standalone agents, and CI/CD (Workload Identity / OIDC).
- Record current billing and credit rules (checked 2026-11-16), including Google AI Pro monthly Google Developer Program credits, AI Studio Prepay activation requirements, and the November 16, 2026 Google Cloud Free Trial exclusions for Vertex AI and AI Studio.
- Add step-by-step troubleshooting for ADC Workspace session expiration (`Missing auth credential`) and Vertex Pay-as-you-go Dynamic Shared Quota `429 Resource exhausted` errors.

## 2026-11-15: your own Chrome profile for agents

- Add the `browser-profile` skill and its helper. A request such as "using my work Chrome profile" resolves through a machine-local alias file to one Chrome profile, and the Playwright CLI connects to it through the Playwright extension. Each connection waits for the Allow click in Chrome. The helper stores and accepts no extension token. The skill covers any page in the profile, public or private: a login is one reason to use it, not a condition.
- Refuse a profile that has no alias or no extension, cancel a connection nobody approved, and confirm that the session reached the running Chrome. An inherited `PLAYWRIGHT_MCP_ISOLATED` setting outranks the extension and silently launches an empty browser, so the helper removes inherited Playwright settings first.
- Tell the user directly when a click is needed: the helper raises a desktop notification that names the profile, and the skill requires the agent to put the request on its own highlighted line.
- Keep page snapshots from your profile's sessions out of the project folder. They go to a private folder per session, deleted on close.
- Guide setup instead of failing: `check` reports each missing requirement with its fix, `profiles` lists the Chrome profiles to choose from without printing account addresses, and `install-extension` opens the extension's store page in the chosen profile.
- Set rules for an approved session: ask before an action that is hard to undo, treat page content as data, and leave cookies and stored credentials alone. A session can read every cookie in its profile, so the guide limits the extension to profiles that hold only the accounts an agent needs.
- Support Google Chrome only. The mechanism is limited to Chromium-family browsers, so Firefox and Safari cannot be supported. Microsoft Edge and Chromium are tracked in [issue 40](https://github.com/carlosboeing/agentic-toolkit/issues/40).
- Replace the WebBridge section of the browser automation guide with the route for your own Chrome profile, and route such requests to the skill from the global brief. Tested from Claude Code and from Codex, which must run the helper outside its workspace sandbox.

## 2026-11-12: superseded-session warning

- Make the `resume-session-warn` line lead with `SUPERSEDED SESSION`, name the new session when its ID is a safe session ID, and ask the old session to open with a bold blockquote banner telling the user to switch to the new session and close the old one. The old session must not change files, commit, or run side-effect commands unless the user explicitly replies in that session to stay there, in which case it first warns that the new session is now stale. Same line in the shell hook and the OpenCode plugin, on all six harnesses; the hook still never blocks.

## 2026-11-04: migration preservation and relationship conversions

- Block lifecycle migration rehearsals when an originally tracked file would disappear from the staged result, including moves into ignored destinations. Require explicit ignore exceptions rather than force-adding evidence.
- Support exact, opt-in conversion of `inputs` and `amended_by` into `related`. Preserve other metadata and document bodies, retain provenance guards, and document relationship coverage checks.
- Cover blocked preview/apply, binary content and executable-mode preservation, relationship conversion, unsafe edits and repeat runs through the migration CLI.

## 2026-11-03: additive requirements extraction in migrations

- Assess requirements ownership in every lifecycle migration preview. Support requested extraction into additional draft briefs or PRDs using the SDD requirements contract and template.
- Preserve original brainstorms, designs and plans apart from separately previewed structural repairs. Trace explicit and inferred requirements to fixed source revisions, retain source authority and record conflicts without inventing approval or delivery.
- Rehearse the exact authored additions after the deterministic structural target. Verify source preservation and record both target trees for interrupted-run recovery; the structural runner remains unchanged.

## 2026-11-03: lifecycle consumer consistency

- Align session recovery with file-relative relationships and root-level lifecycle folders. Resolve numeric-only commit abbreviations without treating numeric counts as commits.
- Make the Python link checker reject absolute local frontmatter relationships while retaining root-relative Markdown body links.
- Name the authoritative lifecycle sources and require discovery/search coverage in migration previews, including existing collection patterns.

## 2026-11-03: reliable toolkit synchronization

- Add a `sync-toolkit` skill and script catalog, with one hook-installation implementation shared by rollout and repository-standards guidance.
- Add explicit repository rollout audits and resumable reports that include newly created hooks, preserve conflicting work and distinguish installed, tested, committed and published states. Publication checks query the configured remote branch and inspect expected contents and executable modes.
- Smoke-test installed metadata validation in disposable repositories. Preserve existing CLI paths, private companion handling and custom privacy hooks.
- Report missing installation sources and failed settings registration as incomplete. Optional registration JSON preserves exact settings writes and manual follow-up actions. Installation success does not imply publication or runtime readiness.
- Include command wrappers for newly selected skills in harness previews, and reject existing registration-report paths before installation starts.
- Complete the selected repository hook rollout with remote-content verification, validator smoke tests and repeat-apply checks. Preserve unrelated local work and remove verified merged implementation worktrees.

## 2026-11-02: lifecycle docs in the first search across project layouts

- Discover document roots from project instructions, the Project Map and disk, regardless of repo visibility or Git boundaries. Include working-memory records in the first lookup, whether they belong to a nested private clone, the same repo, `docs/` or another declared layout. Search unindexed roots natively from the start.
- Test ordinary questions without retrieval hints in the prompts across split repos, single repos and custom layouts. Inspect tool activity afterward for initial lifecycle coverage, reuse of prior work and discovery of related repositories. Keep CLI diagnostics separate from everyday tests.

## 2026-11-02: QMD search scope and smoke tests

- Start unfamiliar document searches with the current project's main and private collections. Include related repositories for dependencies, integrations, shared tooling and prior solutions; broaden automatically when local context is insufficient. Collection filters control scope, not the working directory.
- Keep personal or client collections excluded from default engineering searches available through explicit selection. Cross-project decisions inform the answer without overriding the owning project's accepted requirements and current decisions.
- Add a smoke-test guide for project scope, automatic cross-project discovery, reuse of prior work, excluded collections and current-source verification.

## 2026-11-02: optional QMD document discovery

- The shared brief uses bounded lexical QMD results for unfamiliar document topics when QMD is installed and collections are registered. Exact identifiers and code still use native search. Agents read current source files to establish facts, status and approval, since indexed content can be stale.
- Keep index refresh to one writer and register canonical corpus roots explicitly. The lexical pilot does not authorize model downloads, semantic search, MCP servers or daemons. No automatic installation or harness hook is added.

## 2026-11-02: file-relative frontmatter relationship links and validation

- Specify in the conventions guide, project templates and global agent brief that paths in frontmatter `related`, `supersedes` and `superseded_by` fields are relative to the file's own directory, matching Markdown body links. Convert the 14 repo-root frontmatter entries in `guides/` and `reference/` to file-relative paths.
- Extend `scripts/check-relative-links.py` and `drift-guard/housekeep` (`_check_frontmatter`) to verify that local paths in `related`, `supersedes` and `superseded_by` resolve from the file's directory, unquoting YAML strings before stripping `#` comments so quoted `#` fragments and issue references remain intact.
- Add the `validate-frontmatter` harness hook (`hooks/validate-frontmatter/validate-frontmatter.sh` for Claude Code `PostToolUse` on `Write|Edit` and `opencode-validate-frontmatter.ts` for OpenCode 2.x and 1.x `execute.before`), wired into `scripts/sync-toolkit.sh` and `scripts/register_hooks.py`. When a path fails to resolve from the file's directory but exists at a parent root, the hook suggests the exact file-relative replacement.

## 2026-11-02: RTK rewrite in Codex, Antigravity and OpenCode

- `scripts/register_hooks.py` registers `rtk hook codex` in `~/.codex/hooks.json` (`PreToolUse`, `Bash`) by the full path of `rtk`, when `rtk hook --help` lists it. RTK's own `rtk init --codex` is not used: it also writes into `AGENTS.md`, which here links to the shared instruction file, and refuses `--hook-only`. The Codex trust reminder now covers every hook it registers.
- Antigravity and OpenCode use RTK's own plugins, installed with `rtk init -g --agent antigravity` and `rtk init -g --opencode --hook-only`. Sync reports a missing plugin with that command and writes neither, so RTK's fixes reach them through RTK.
- Sync generates RTK's current agent text in a throwaway home and reports when it differs from `scripts/rtk-awareness.snapshot.md`, the text the brief's RTK section follows.
- The brief's RTK section follows RTK 1.1's agent text: treat condensed output as complete, batch related commands, and re-run with `rtk bypass` (the 1.0 name for `rtk proxy`) only when output is unusable or a test verdict is missing. Kimi Code, Grok and Muse keep the prefix, on each command in a chain. `cat` and `rtk read` are byte-exact in RTK 1.1, so exact-byte reads need no bypass.
- Live probes with RTK 1.1.0 confirmed the rewrite in Codex 0.166.0, Antigravity CLI 1.4.12 (project hooks file and RTK's plugin) and OpenCode 2.1.4. Muse 1.4.14 applies a rewrite only with `permissionDecision: "allow"`, and Grok could not be tested. The RTK setup guide, the harness hooks reference and the capability map record the results.

## 2026-11-02: narrower `rtk proxy` rule

- The global brief keeps `rtk proxy` for exact bytes, test runs and filter debugging, and sends `git`, `gh`, `rg`, `grep`, `find` and `ls` through the plain `rtk` prefix. It also asks for a line range instead of a whole large file. In a 14-day Codex sample, 89% of shell calls used `rtk proxy`; whole-file reads averaged 29,000 characters and made up half of the measured output.

## 2026-11-02: privacy guard home-path match

- The public pre-commit guard matches the macOS home-directory prefix case-sensitively, so a lowercase `users` path segment such as `/api/users/42` is accepted. The workbench, repository-name and commercial terms still match in any case. Tests cover both.

## 2026-11-01: resume sessions from four more harnesses

- `resume-session` reads OpenCode (2.x and 1.x database tables, opened read-only), Antigravity CLI, Grok Build and Muse Code sessions, with the same summary sections as Claude Code and Codex. Subagent sessions are left out of `list`. Grok sessions get a running check from `~/.grok/active_sessions.json`.
- `list` leaves out the session it runs in, found from each harness's shell variables, and says so. Each candidate shows the harness's title, or its first request when the title is missing or a placeholder, and a line with its last request. No model call is made.
- `resume-session-warn` covers Muse Code (plugin `UserPromptSubmit`), Antigravity CLI (`PreInvocation`), Grok Build (`PreToolUse`) and OpenCode (a dual-API plugin that adds the line next to the latest user turn and names the running session for `list`). Probes on each installed version are recorded in the harness hooks reference.
- `sync-toolkit.sh --harness` registers the toolkit's hooks in Claude Code, Codex, Grok, Antigravity and Muse settings through `scripts/register_hooks.py`: idempotent, backed up once, `--dry-run` aware, and leaving any file it cannot parse alone. It reports the one manual step, trusting the Codex hook in `/hooks`.

## 2026-11-01: resume an interrupted session

- Add the `resume-session` skill. It continues an interrupted Claude Code or Codex session in a fresh session of any harness from a summary built with no model call: live Git state for the root, worktrees and nested repositories; ranked project documents with their scope section, first open item and latest dated section; and, from the transcript, every request, short approvals with the message they answered, the last completion claim, files changed, side-effect commands and test verdicts.
- Find project records by generic layers that need no documentation method, and apply the toolkit's SDLC conventions from a data profile that only adds and reorders results. A contract test fails when the profile drifts from the plan checker or the conventions guide.
- Add `mark` and the optional `resume-session-warn` prompt hook for Claude Code and Codex. The hook adds one line to a resumed session's context asking the agent to confirm with the user before changing files, and never blocks. `sync-toolkit.sh` copies it beside `validate-mermaid` and registers neither.
- Record the probed hook facts in the harness hooks reference, and add a fresh-session resume row to the capability map.

## 2026-11-01: lifecycle document templates

- Add original requirements, technical design, implementation plan and retrospective templates alongside their quality contracts, packaged with the corresponding skills. Use readable acceptance tables, standalone technical prose and concise document control/history while preserving project overrides and proportionate detail.
- Support provisional design-first work for architecture and feasibility constraints, with derived requirements and design reconciliation before affected delivery planning or implementation. Retain requirements-first product work, routine clear-change routes and actual review authority.
- Add retrospective guidance for evidence, successes, problems, contextual lessons and owned improvement actions with later success checks. Preserve the distinction from artifact review, incident analysis and instruction authority. Brainstorm and research formats remain open.

## 2026-11-01: lifecycle folders and requirements capture

- Include all seven numbered lifecycle folders in bootstrap templates and migration previews/applications, with `.gitkeep` in empty folders. Retain working-memory routing, collision checks and idempotent reruns. Folder presence requires no phase or artifact.
- Clarify vague new ideas through recorded brainstorming, and persist new capability requirements before technical design. Ask focused questions about consequential gaps, reuse existing authoritative records, preserve explicit lighter routes and avoid retrospective paperwork for approved work.
- Add a requirements quality contract with suggested structure and examples, alongside the existing design and plan contracts. Keep product scope changes traceable to the same owner without adding a separate specification phase or approval ceremony.

## 2026-11-01: migration kickoff instructions

- Add copyable preview and apply prompts, fresh-session instructions, bounded batch selection examples and dated harness/model recommendations to the migration runbook. Distinguish routing recommendations from measured migration results and retain installation and publication boundaries.

## 2026-10-31: lifecycle migration entry

- Add a requested migration skill and runbook for one project or an explicitly selected batch. Keep classification decisions separate from deterministic execution and retain public/private repository boundaries.
- Add a manifest-driven runner with disposable rehearsal, preview by default, explicit staged apply, exact file moves and counted replacements, metadata conversion, source checks and target-tree verification. Continue independent batch entries when one is blocked; recognize exact reruns.
- Refuse unsafe paths, collisions, changed sources, unknown manifest fields and provenance edits. Compare supported Markdown references against the baseline; bare-text and custom metadata references still need integrated review. No installation or publication is automatic.

## 2026-10-31: briefing document recency

- Resolve document recency from frontmatter `updated`, falling back to Git author history with rename following. Never use filesystem modification times; report missing or invalid recency explicitly. Keep saved briefing logs on their event-date schema.

## 2026-10-31: harness hooks reference

- Add `reference/reference-harness-hooks.md` for Claude Code, Codex, Gemini CLI, Antigravity, Kimi Code, Grok Build, OpenCode, Cursor and Muse Code: configuration and trust, blocking, added context, rewriting tool calls, payload keys and session ID fields, which event does each common job, failure behavior, and open questions.
- Make the capability map the index of detail references. Fill in its Codex and Antigravity hook rows and add a row for context added on each prompt.
- Point the hooks catalog and the plugin parity guide at the reference instead of restating hook facts. Add a process to "Writing a hook": read the row, re-check stale sources, probe, adapt per harness, and write findings back.
- Record that Grok's documentation names `PreToolUse` as its only blocking event, which disputes this repository's 2026-08-17 record.
- Point the global brief at the reference before a hook is created or ported.

## 2026-10-31: lifecycle frontmatter migration

- Define `created` and `updated` for lifecycle records, with legacy `date` input accepted during transition. Keep review dates and review authority distinct from edit dates.
- Add a frontmatter migration CLI with preview, explicit apply, a fixed Git source revision, historical path mapping, and explicit mechanical-commit exclusions. Preserve prose, comments, other metadata, file modes and existing update dates; normalize the legacy research type and stop on conflicting or unsupported fields.
- Check canonical calendar dates and ordering in both hook copies while preserving legacy layouts and metadata. Include migration tests in the existing CI unit-test discovery.

## 2026-10-29: composable lifecycle workflow

- Add `/start-research`, `/start-requirements`, `/start-review`, and `/start-retrospective`. Keep `/research` as a compatibility entry, with adapted provenance and MIT notices.
- Distinguish accepted requirements from delivered scope. Identify one owner of accepted product scope, preserve original intent and architecture obligations across handoffs, and reconcile changed sources with affected work. Planning combines builder specifications, acceptance proof, tasks, dependencies, and integration without a mandatory intermediate spec document.
- Preserve selectable phases, optional documents, context kept in session for small work, native in-session plans, authorized autonomous progression, and retained human gates. Clarify artifact-specific review checks and proportionate integrated review without claiming agent review as personal human approval.
- Publish the target lifecycle layout with distinct requirements, review, and retrospective locations and continuous lessons. Support legacy layouts and historical document types; keep draft lessons out of delivery-work counts while retaining actionable follow-ups. New records use existing locations until an authorized migration; existing projects are not migrated automatically.
- Extend advisory graph checks for self-dependencies and cycles, preserving newline-separated fields, ignoring ordinary dependency prose, and reporting unsupported formats honestly. Align metadata validation, templates, packaging checks, and public documentation. Briefing scans the declared working-memory root and stops if it is missing. Mechanical checks and reader walkthroughs do not establish runtime reliability across harnesses.

## 2026-10-25: Superpowers parity and lifecycle skill trimming

- **Debugging:** add `/start-debugging`. It builds a failing feedback loop before any theory, minimises the repro, tests 3 to 5 ranked falsifiable hypotheses with tagged logs, and hands the fix to `/start-implementation` with a regression test at a correct seam. It stops after a third failed fix, offers an investigate-only mode, and drafts a blameless incident review when real users are affected. Written from Matt Pocock's `diagnosing-bugs` and Superpowers `systematic-debugging`.
- **Copied skills:** add `tdd`, `research` (Matt Pocock) and `receiving-code-review` (Superpowers), byte-identical to upstream apart from two link edits in `tdd`, with their MIT notices. Add `handoff`, adapted to save into the project's working-memory notes.
- **Lifecycle skills:** size the work in plain words, ask which build choices the user wants to own, and run a builder check on designs. `/start-planning` uses the plan contract as its method instead of defaulting to `writing-plans`; plans record decisions, not code. `/start-implementation` adds worker, reviewer and re-review prompts, one whole-branch review before delivery, and a handoff to `/start-debugging`. The four lifecycle skills shrink from 7,877 to 5,345 words without dropping a permission or safety rule.
- **Worktrees:** `git-worktrees` states its own creation procedure instead of correcting an upstream skill.
- **Superpowers removal:** `plugins/install-superpowers.sh uninstall` removes Superpowers through each harness's own command and prints the manual steps. The global brief drops the Superpowers bootstrap rule, and guides and references stop telling readers to install it.
- **Status after removal:** `install-superpowers.sh status` reports Claude Code as absent once `claude plugin uninstall` has run, instead of reading the version from the cache that the uninstall leaves behind.
- **Tests:** CI fails when a `SKILL.md` reaches 20,000 bytes, the point where Claude Code cuts skills after compaction; `briefing` and `learn` are listed exceptions. The sync suite checks the new skills reach the hub.

## 2026-10-21: flexible lifecycle skills

- **Skills:** add `/start-brainstorm` and `/start-design` as self-contained entry points. Brainstorming presents options, settled points, and open questions for review; design reads durable sources and current architecture, writes a complete draft, and reaches the applicable review checkpoint.
- **Contract:** package a shared design quality contract beside `/start-design`, with project presentation overrides, proportional research, acceptance methods, visible blockers, and compact and substantial examples.
- **Documentation:** document the four lifecycle entry points and review checkpoints and attribute adapted Matt Pocock techniques with MIT notices carried in each new skill directory. No upstream skill installation or chain call is required.
- **Flexible entry:** write a document only when it records a decision worth keeping, needs review across people or sessions, or supports large, risky or complex work. Bounded work gets a short design in chat and an in-session plan. The agent states its route in one line, asks when unsure, and follows a route the user picks after one stated risk.
- **Autonomy:** retain human review gates by default while allowing explicitly authorized full or partial autonomous workflows, with their included reviews, retained human gates, and stopping points. Record the run's authorization in a durable project record a fresh session can read. Commit drafts, and record review in `status` and `reviewed_by` with the accountable human's GitHub username, marking delegated agent review as such.
- **Decision context and approval:** identify applicable product and architecture decisions, account for their treatment in designs, and establish the actual authority for the reviewed revision. Distinguish personal human approval from readiness under explicitly delegated review.
- **Packaging:** verify both skill entry points, the installed design contract, license notices, and OpenCode command wrappers in the disposable sync suite.

## 2026-10-03: consistent SDLC artifacts, first increment

- **Delivery:** [PR 6](https://github.com/carlosboeing/agentic-toolkit/pull/6) integrates the shared plan quality contract, advisory plan checker, `/start-implementation` controller, and corrected progress and worktree guidance described in the September 24 entries.
- **Tracking:** consolidate the SDLC roadmap into one delivery record and retain `/start-brainstorm` and `/start-design` as subsequent work.

## 2026-09-30: agent memory selection guidance

- **Guide:** add a selection method for cross-harness memory, observer quality checks and migration verification.
- **Reference:** compare claude-mem, Engram, Basic Memory and MCP Memory Service, with dated observer API rates and evidence limits.
- **Setup:** distinguish MCP connectivity, existing-memory search and new observation capture; replace obsolete worker-file checks with the upstream status command.

## 2026-09-24: review fixes for checker classification and fixture links

Corrections found by the final independent review of this increment.

- **Checker classification:** requirement IDs now anchor outside YAML frontmatter (author lines can no longer become phantom requirements), coverage is credited only from mapping-shaped lines instead of prose mentions (a plan that maps nothing reports `absent design coverage` rather than a false clean), and a design requirement ID inside a dependency phrase is no longer flagged as an unresolved dependency. The verification keyword heuristic is stated in `--help`.
- **Link scanning:** `scripts/check-relative-links.py` excludes `tests/fixtures/`, so the intentional broken-link fixture no longer fails the required CI step while remaining a live negative fixture for the checker suite.

## 2026-09-24: advisory plan checker

A mechanical checker for plan artifacts, wired into the planning self-check and CI. Advisory only.

- **Checker:** new `skills/start-planning/scripts/check-plan.py` reports missing frontmatter, broken local design links, duplicate task IDs, unresolved dependency IDs, tasks without verification evidence and absent design coverage. It recognizes bullet, table, heading (`Task N`) and bare-ID task forms, and requirement IDs anchor to their line's identifier so prose noise never becomes a phantom requirement. Presentations it cannot parse report `unable to check` instead of claiming a field is missing. Finding reports exit 0; usage or file-read errors exit 2. Not wired to any push hook.
- **Skill:** `start-planning` runs the checker before presenting the draft; the checker's `--help` states what it checks. The plan contract is unchanged.
- **Tests:** `tests/test_plan_checker.py` runs 21 tests over synthetic fixtures in `tests/fixtures/sdlc/` — substantial and compact valid plans plus one labeled omission per finding class — and joins the CI test job.

## 2026-09-24: start-implementation controller skill

One controller skill for the implementation phase, with two entry scopes plus direct work.

- **Skill:** new `skills/start-implementation/SKILL.md` covers whole-plan and single-task scope and direct small work through five readiness questions. It reconciles plan status, design revision, local and remote git, workspaces, effect markers and plan-writer ownership before touching anything, keeps the five delivery states (verified local work, committed work, PR review, merge, rollout) apart, and never infers merge or deploy permission. Non-repeatable effects need a durable checkpoint first; an effect marker no committed checkpoint explains halts its task; competing plan-writer evidence freezes plan writes and is never self-reconciled.
- **Tests:** new `tests/sdlc-controller-fixture.py` builds disposable code and plan repositories for 14 cases — ready work, unmet predecessors, blocked tasks, parallel file collisions, missing worker facilities, dirty designs, competing writers, withheld commit authorization, performed effects, interrupted runs, direct fixes and simulated squash merges — with `setup`, `state` and `assert` commands. Assertions bind ticked SHAs to the task's own change and order plan ticks after their code commits.
- **Catalog:** `skills/README.md` lists the new entry.

## 2026-09-24: corrected progress and worktree guidance

Two guidance defects fixed where they misstated Git behavior.

- **Plan progress:** the global brief no longer asks a commit to record its own SHA. The rule is now a verified code commit first, then a plan-repository commit that ticks the task and records that code SHA — two repositories in a split setup, two commits in one. One controller owns plan writes, and PR and merge SHAs are recorded separately after a real merge.
- **Worktrees:** `git-worktrees` no longer claims that creating a branch moves other worktrees' HEAD or reverts their edits; a disposable two-worktree fixture disproved both. The worktree requirement stays, for session isolation.

## 2026-09-24: shared plan quality contract

`/start-planning` now plans against a written artifact contract, so two sessions planning the same approved design reach the same standard.

- **Contract:** new `skills/start-planning/references/plan-contract.md` fixes what a plan must answer (source and scope, current state, tasks, execution contract, completion) and the conditional detail rule, with substantial and compact examples. It explicitly rejects fixed task counts, per-task commit subjects, a universal failing-test rule and a single Markdown layout.
- **Discovery:** the skill reads a project-named contract or template first (it may replace presentation, not minimum answers), then the shared contract resolved relative to the installed `SKILL.md`, then the project's planner. Recent plans are examples only, and a missing optional project pointer never blocks planning.
- **Handoff authority:** a pasted prior-session prompt is context, not a specification. A handoff rule that conflicts with the approved design or project contract draws one clarification unless the user adopts it in the session.

## 2026-09-23: OpenCode 2.x plugin compatibility

OpenCode 2.0 replaced the plugin API, which left the Mermaid validator plugin failing to load with `Plugin must export a default definition`.

- **Plugin:** `hooks/validate-mermaid/opencode-validate-mermaid.ts` now default-exports one definition that serves both APIs: `id` and `setup` for OpenCode 2.x, `server()` for 1.x from 1.18.29. Guard behavior and messages are unchanged.
- **Tests:** `tests/assert-opencode-plugin.mjs`, wired into `tests/test-sync-toolkit.sh`, asserts the shape of the installed plugin against both APIs and exercises the guard through both hook shapes.
- **Compatibility:** verified 2026-09-23 against OpenCode 2.0.14 and 1.18.32. Command wrappers, the skill hub links and `AGENTS.md` keep working on 2.x. Two 2.x changes are documented: the `CLAUDE.md` fallback is gone, and the `instructions` config array is not loaded.
- **Docs:** the validator README, hooks catalog, plugin parity guide, capability map and README record the version matrix, the hook mapping and the tools the guard does not cover.

## 2026-09-23: initial public release

The first public version of the toolkit.

- **Skills:** `briefing`, `learn`, `schedule-resume`, `repo-standards` (with the `oss-standards` alias), `housekeeping`, `penmark-comments`, `git-worktrees`, `start-planning`, `capture-meeting` and `externalize-deliverable`.
- **Git hooks:** drift guard (`housekeep`, `post-merge`, `pre-push`) and the private-workbench guard (`pre-commit`).
- **Harness hooks:** Mermaid validation for Claude Code and OpenCode.
- **Synchronizer:** `scripts/sync-toolkit.sh` copies authored skills into the shared skill hub and repairs the harness links to it.
- **Guides and references:** project structure and conventions, model and effort routing, cross-harness instructions, plugin parity, browser automation, skill authoring, and repository house standards.
- **Templates:** default and open-source project scaffolds, and a lean Claude Code settings template.
- **Governance:** code of conduct, contributing guide, security policy, support guide, third-party notices, issue templates and CI.
- **Documentation standard:** every public document follows the standard in `CONTRIBUTING.md`: purpose first, plain English, tables and diagrams where they help, and dated sources for anything that changes.
