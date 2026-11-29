# start-brainstorm

Explores an idea or problem with you before technical design. It asks one question per turn with a visible count, explores before it recommends, starts other agents only on your yes, and keeps a record a later session can resume from.

## Usage

```text
/start-brainstorm Add offline access to the project dashboard
/start-brainstorm path/to/brainstorm.md
/start-brainstorm --non-interactive --agents 1 Add offline access to the project dashboard
/start-brainstorm help
```

An idea or artifact path is optional when the project has one clearly intended active brainstorm. Several plausible sources require a choice. Plain-language requests to brainstorm also work. A bare topic or a half-formed idea is a normal way to start: you do not need a goal.

## How a session runs

1. The first message echoes your request, records it in your words, announces the job (widen or narrow) and the depth, and asks the first question. You can change either, or say "stop" or "park the rest" at any time.
2. When you want ideas or the goal is unclear, it widens first: possible readings of the problem, directions that differ in kind, and a shortlist of at most five.
3. It then narrows, one decision at a time. Each question starts with `Question N of M` and is asked only when the answer changes what gets built. Where it recommends an answer, "yes" accepts it.
4. It plays back what is settled, with where you started, the working goal, and where you are. Side topics are parked and offered once at the end.
5. It presents what is decided, recommended, open and parked, and stops for review.

| Depth | Questions before a recap | Widening | Record | Other agents |
|---|---|---|---|---|
| Quick | At most 3, then it presents | None unless you ask | Chat only unless you ask for a file | Never offered |
| Standard | A recap after every 5 answers | A short step | A file from the first settled decision, when the project calls for one | Offered when an unknown could change the outcome |
| Deep | A recap after every 5 answers | Full | A file from the first message | Offered, and so are one-file pages |

With no depth signal, the first question asks which depth, and recommends standard.

When a look, layout or flow is being decided, the skill sketches it in text first and can then offer a one-file HTML page. The page has no server and makes no network requests. You tick a choice, press Copy, and paste the result back. It can also render the whole record as a whiteboard page.

## Non-interactive mode

For a calling agent with no human present. It starts only when the arguments begin with `--non-interactive`, or the calling prompt says in plain words that no human is present and no questions may be asked. It is never inferred, including from a headless run. `--agents N` is the most other agents the run may start; the default is 0.

It asks nothing. It returns a draft record with fixed headings, where each would-be question is a stated assumption, followed by a four-line result block with the record's location, agents used, and the counts of assumptions and items that need a human. The [mode's rules](references/non-interactive.md) list the headings.

## Output and review stop

The result distinguishes accepted decisions, recommendations, assumptions, and open questions. It includes scope, alternatives, reasons, and evidence. Project rules control where artifacts go and their metadata.

The skill presents the brainstorm for its applicable review and stops. For product-led work, `start-requirements` normally clarifies and persists scope before technical design. Architecture-led or feasibility-led work can start with a provisional design, then derive requirements and reconcile the design before affected delivery planning or implementation; exploration can also stop without promotion. The next phase may skip discovery, design, or a plan document when its inputs suffice. A brainstorm-only request stops here; an authorized autonomous workflow may continue after the requested review. A recommendation or review verdict alone grants no authority.

## Boundary examples

| Request or state | Expected behavior |
|---|---|
| Help argument | Show the synopsis and perform no exploration or writes. |
| Clear request for implementation | Use implementation with an in-session plan; an explicit brainstorm request still gets exploration. |
| An idea already states its audience and constraints | Use those facts; ask only about unresolved choices. |
| A choice depends on another open choice | Wait for the prerequisite answer before asking the dependent question. |
| A factual question can be answered from code | Inspect the code instead of asking the user to recall it. |
| An API constraint is uncertain | Research it or record a discovery question; do not declare the solution approved. |
| You ask for more context on a question | It gives the context and repeats the same question with the same count. |
| You raise a side topic | It parks the topic in one line and repeats the open question. |
| `--agents` without `--non-interactive` | It says the option has no effect and continues interactively. |
| Discussion reaches a recommendation | Present it for review and stop before technical design. |
| The record file cannot be written | It says once that the record is in chat only, and writes the file when writing works. |

## Harness notes

The skill uses the harness's question tool when one is listed in the current turn and the choices can be named. Otherwise it asks one plain question in prose, with its recommendation in a sentence and no lettered menu.

| Harness | Question tool | Subagent tool | Notes |
|---|---|---|---|
| Claude Code | `AskUserQuestion` | `Agent` | The skill sends one question per call, although the tool accepts more. |
| Codex | `request_user_input` | `spawn_agent` | On 0.172.0 the tool is listed only in Plan mode, which forbids writing files. A Codex session therefore has either the question tool with its record in chat, or a record file with questions in prose. Default mode also prefers assumptions over questions, so it may ask less. |
| Antigravity | `ask_question` | `invoke_subagent` | |
| OpenCode | `question` | Not recorded | The client must support the interactive form. |
| Kimi Code | `AskUserQuestion` | `Agent` | |
| Grok Build TUI | `ask_user_question` | `spawn_subagent` | |

The Claude Code tool was checked against its schema on 2026-11-29, Codex on 2026-11-28, and OpenCode against its [tool documentation](https://opencode.ai/docs/tools/) on 2026-11-29. The question tool names for Antigravity, Kimi Code and Grok Build TUI, and the subagent tool names, come from the toolkit's `briefing` skill and were not rechecked. A wrong or missing name falls back to prose.

For cross-model work, or work worth watching, the skill can use an `hc run` child where `hc` is installed. With no subagent tool and no `hc`, the main session does the lookup. An instruction in a brief does not make an agent read-only: a Codex subagent [inherits the parent's sandbox](https://learn.chatgpt.com/docs/agent-configuration/subagents). When no listed mechanism enforces read-only access, the request for your yes says so.

## Size

`SKILL.md` stays under 12,000 bytes, and its `## Record and review` heading starts at or before byte 8,000, so the rules for every turn come first. Some harnesses keep only the start of a long skill. `tests/test-skill-size.sh` checks both numbers.

## Install and dependencies

Install the complete directory, including `references/`, using [Install one skill](../README.md#install-one-skill), or use the repository's synchronizer. Git, Bash, and `rsync` are installation dependencies. The workflow needs repository-reading tools; consequential external facts may need web access or a scoped probe. No other skill or worker facility is required.

## Sources and adaptation

The skill restates these rules in its own words and copies no upstream text. Each link is pinned to the commit reviewed on 2026-11-28.

| Source and licence | Rules adopted |
|---|---|
| [obra/superpowers](https://github.com/obra/superpowers/tree/22f0b463e7a5), MIT | One question per message. Ask only when the answer changes what gets built. The echo-back opening. Play-backs that separate the user's statements from proposals. A request for context is not an answer ([issue 1989](https://github.com/obra/superpowers/issues/1989)). A text sketch before a page. |
| [EveryInc/compound-engineering-plugin](https://github.com/EveryInc/compound-engineering-plugin/tree/ee3695a24ae1), MIT | The question tool for real options and prose for open questions. A position marker. One deliberately unusual direction. The reasons that justify another agent. A short summary plus a capped file. |
| [github/spec-kit](https://github.com/github/spec-kit/tree/f2010547121b), MIT | One visible question from a queue. A cap of five. The record saved after each answer. |
| [bmad-code-org/BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD/tree/e435a22574fe), MIT with a trademark notice on the name, used here only to cite the source | Widening and narrowing kept apart. Capture a tangent and stay put. A research brief carries the question, not the goal. |
| [garrytan/gstack](https://github.com/garrytan/gstack/tree/778934c098f5), MIT | The evidence for a cap on pacing. |
| [gsd-build/get-shit-done](https://github.com/gsd-build/get-shit-done/tree/bdcaab2c752d), MIT | A check after a fixed number of single questions. A list of deferred ideas. |
| [cursor/plugins](https://github.com/cursor/plugins/tree/b7b93c36be9b), `pstack`, MIT | Readings of what the problem could be. |
| [mattpocock/skills](https://github.com/mattpocock/skills/tree/bbadaa631c37), MIT | A one-file throwaway page that answers a design question. |
| [orwa-mahmoud/nightshift](https://github.com/orwa-mahmoud/nightshift/tree/13b802289f6e), MIT | The "where we are" line. |
| [Leonw98/adhd-claude-skill](https://github.com/Leonw98/adhd-claude-skill/tree/28084e8fb796), MIT | A fixed starting point plus a parking list. |

The discussion method also draws on Matt Pocock's [grilling](https://github.com/mattpocock/skills/blob/d81f3a183412e71a5b1e84ca21bc1a35eea03a60/skills/productivity/grilling/SKILL.md) and [domain-modeling](https://github.com/mattpocock/skills/blob/d81f3a183412e71a5b1e84ca21bc1a35eea03a60/skills/engineering/domain-modeling/SKILL.md), reviewed 2026-10-03. Its rounds that ask the whole frontier of open questions at once are no longer used. [writing-for-agents](https://github.com/mattpocock/skills/blob/d81f3a183412e71a5b1e84ca21bc1a35eea03a60/skills/productivity/writing-for-agents/SKILL.md) informed the completion conditions. This adaptation leaves glossary and ADR writes to project rules. The skill is self-contained and does not chain-call upstream skills. See [LICENSE](LICENSE) for the upstream MIT notice.

Superpowers `brainstorming` [7.0.0 and 7.0.1](https://github.com/obra/superpowers/blob/2ce8aa15d05bd57213e6f746f953aafb7ded7a8b/RELEASE-NOTES.md) also informed sizing the work in plain words, now the depth line the user can override, and letting the user choose which build choices to own. This skill keeps brainstorming separate from design and planning.

## Phase scope and autonomy

Defaults and autonomous runs follow [Phase boundaries](../README.md#phase-boundaries).

Exploration can stop or produce several initiatives. Promotion follows explicit intent or included autonomous scope. Identify one accepted-scope owner and link its rationale without automatically superseding the brainstorm. Research can precede or support exploration; deliberate product definition uses `start-requirements` when useful.
