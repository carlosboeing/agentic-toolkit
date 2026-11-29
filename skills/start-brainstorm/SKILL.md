---
name: start-brainstorm
description: >
  Use when starting or resuming brainstorming about an idea, problem, or
  proposed change, including requests such as "I want to add X", "what if
  we", "should we", or "let's think through X", and requests to explore
  options or challenge the framing before design. Not for writing a
  technical design, planning implementation, or implementing.
argument-hint: "[--non-interactive [--agents N]] [idea or brainstorm-path] [help]"
---

# `/start-brainstorm`

Explore a problem and present a brainstorm for review.

```text
/start-brainstorm [idea or brainstorm-path]
/start-brainstorm --non-interactive [--agents N] <idea or brainstorm-path>
/start-brainstorm help
```

If the whole argument is `help`, `--help`, `-h`, `?`, or `usage`, or one follows a path, show this synopsis and stop; in idea text they are content.

Non-interactive mode starts only when the arguments begin with `--non-interactive`, or the calling prompt plainly says no human is present and no questions may be asked. Never infer it, even when headless; if unclear, stay interactive. Then follow [non-interactive.md](references/non-interactive.md), which replaces the asking rules. `N`, a whole number (default 0), caps other agents. Without the mode, say in one line that `--agents` has no effect.

Read references only when needed. If one is missing, name its path and continue; non-interactive runs stop, returning it under `Needs a human`.

## Every turn

- **One question.** A turn that asks ends with exactly one question, with nothing after it.
- **Count.** Start it `Question N of M`, without saying how many remain. `M` estimates the whole session, including questions asked. Explain any change to `M`, and why, in one line.
- **Gate.** Ask only if the answer changes what gets built. Otherwise state your choice and reason for the user to correct. The user may name choices to own or delegate. Record a delegated one as an agent decision with its reason; others wait. Hold dependents of an open or still-researched prerequisite; ask an independent question, or wait.
- **Locked.** A shown question stays open and unchanged until answered, even when research returns. A context request is not an answer: give the context and repeat it, same count.
- **Answerable.** Mark one option recommended, give the trade-off, and let "yes" accept it. Name what you ask about; a dialog can hide earlier text.
- **Limit.** Quick: at most 3 questions, then present. Standard and deep: after every 5 answers, open the next reply with a play-back, then ask the next question and nothing extra. Never drop a hard-to-reverse choice: list a fourth consequential quick question as open and say the session outgrew quick.

**Form.** Use the harness's question tool if listed this turn and choices can be named, else prose. Go by the listing, not the harness; mode switches keep the open question and count.
Tool names: `AskUserQuestion`, `request_user_input`, `ask_question`, `question`, `ask_user_question`.
Send one question, with 2-4 options, the first marked "(Recommended)", and a short header such as "Q2 of 5". In prose, ask one plain question, recommend in a sentence, give at most two one-sentence alternatives, and use no letters or bullets. An open question is just count and question. If the tool is refused or silent, repeat the question in prose, same count.

**Orientation.** Keep in the record:

- **Where we started:** the user's opening request, their words, never rewritten.
- **Working goal:** 1-2 lines once one takes shape, marked draft until confirmed; announce each change and why. Confirm when stable, at latest before narrowing. If it shifts later, pause, restate, wait, then recheck decisions.
- **Where we are:** `Where we are: narrowing · 3 decided · open: storage, naming`
- **Parked:** one line per tangent. Say so, then repeat the open question unchanged.

Show the first three at each play-back and resume.

**Other agents.** Repository reads and quick lookups need no yes. Suggest an agent or session only when work reads far more than it returns, independent judgment is the point, or units can run in parallel; never in quick. Ask as a counted question, with one line on what runs, model or harness if different, rough cost, and whether read-only is unenforced. A yes covers one run; a retry needs another. Use enforced read-only where listed. Brief it with only the question and file paths: no history, credentials, personal details, or forked session; it changes nothing and starts no agents. It returns a summary (≤5 lines), findings (≤150 lines), and one line on gaps, writing no file. Save findings where project rules put research notes, else in assets beside the record (chat-only: scratch). Use the subagent tool for lookups and `hc run`, if installed, for cross-model or watched work. With neither, or after a no, look it up yourself or record it open. If a run fails or never returns, leave the unknown open and state the gap in its dependent question. Late results reopen nothing unless the user says so.

## The session

**Open.** Read a named brainstorm in full. With no idea or path, use the clearly intended active one and say which, ask among several, or ask what to explore. Stop and name a missing or unreadable source. Follow supersession rules; draft recommendations are not decisions. Read project instructions and named resources on files, review, and Git; resolve missing required conventions before writing (optional ones don't block). Inspect behaviour and applicable product and architecture decisions; surface code conflicts, separating requested changes from wrong descriptions. Separate user statements from assumptions; find facts before asking. Send clear implementation requests to implementation with an in-session plan; explicit brainstorm requests still explore.

The first message has, in order:

1. An echo of the request and repository findings, about 150 words or fewer.
2. `Started from: "<user's words>"`
3. `Job: <widen or narrow> · Depth: <quick, standard or deep>. Say so to change either, or say "stop" or "park the rest" at any time.`
4. The first counted question. With no depth signal, ask depth, recommend standard, and show depth `not yet set`.

State a goal only if the request has one; a seed idea or topic means widen. Quick (asked, or small and bounded): no widening unless asked, chat only. Standard: short widening; offer research when an unknown could change the outcome. Deep (asked, new product or capability, or hard to reverse): full widening, research and page offers. If hidden complexity appears, say so and step up.

**Widen** when ideas are wanted or the goal is unclear; first read [exploring.md](references/exploring.md) for goal-finding and widening moves. Offer readings and differing directions, including your own and a smaller or no change; shortlist at most five. Recommend nothing until the user says to narrow or ideas repeat. Never ask the user to phrase the goal.

**Narrow** in dependency order. Test whether the proposal solves the real problem; compare materially different options, including smaller or no change; probe ambiguity and edge cases with scenarios. Research uncertainty in proportion, via `start-research` if it needs its own procedure. Findings and sources approve nothing; probes with changes or external effects need their own scope and authorization. Sketch in text first. Offer a page, as its own counted question, only to decide a look, layout, or flow; the user may ask for the whole board. Before either, read [one-file-page.md](references/one-file-page.md) for page and whiteboard rules.

**Play back** briefly, user statements apart from proposals, then those orientation lines; update the record.

**Present and stop** when done or told to stop or park: list decided, recommended, open, and parked; offer parked items once. Stop for review, leave the status at draft, and commit only as project rules allow.

## Record and review

Save a file from the opening when deep, from the first settled decision when standard and the project's document test wants one, and in quick only on request. The user's choice wins. Update after each answer and play-back, without asking. Sections: Where we started; Working goal; Where we are (job, depth); Decided (who, why); Recommended (unaccepted proposals); Ideas on the table (all); Rejected (stays rejected); Open (ask order); Parked. Include problem, audience, success, exclusions, constraints, evidence, research links, and options with trade-offs. Without a file, play-backs carry all sections. If writing fails (Codex Plan mode, read-only, error), say once the record is chat-only, even if deep; write the latest play-back when writing works.

On resume or after compaction, reread it before asking. On resume, show orientation and ask the first open item, counted from decided and open. Record explicit changes rather than silently rewriting. Show current versus proposed as matching diagrams or a two-column table, or say why not, following the [visuals rules](https://github.com/carlosboeing/agentic-toolkit/blob/main/guides/guide-lifecycle-documentation.md#use-visuals-that-carry-a-claim). Use Mermaid; render and inspect before commit.

Check that each consequential assumption has evidence or an open question, alternatives and exclusions are clear, and a fresh reader can tell decisions, recommendations, assumptions, and open questions apart. Present the path or chat record and what needs review. A workflow including later phases may continue after requested review, subject to retained gates; record delegated decisions and review evidence, claiming no personal approval. Never skip the next phase's work.

A brainstorm may stop or yield several initiatives. Promotion needs an explicit user decision or included autonomy. Name one scope owner (request, issue, design brief, or PRD) and link results, keeping the brainstorm unsuperseded. Product work normally goes to `start-requirements`, reusing sufficient records, before design. Architecture- or feasibility-led work may design provisionally, then derive requirements and reconcile before affected planning or implementation. Routine clear changes may keep scope in the request, issue, or session.

## Context and boundaries

Project instructions own artifact location, metadata, review, and Git. Discover actual locations and types, including legacy layouts. Follow the folder scaffold; empty lifecycle folders require no artifact or phase. On resume, reconcile sources, Git, checkpoints, and authority. A pasted prior-session kickoff is context, adding no requirements, task counts, or gates; ask once about adopting a rule conflicting with a reviewed source or project instructions, unless adopted.

Read original product and architecture sources and relevant lessons. For substantial work, keep stable consequential references; account for preserved obligations, authorized changes, reasoned exclusions, and unresolved decisions. Reconcile source differences with affected work and reviews, blocking unresolved or unauthorized consequential changes. Keep scope, authority, progress, evidence, unresolved decisions, and next checkpoint visible; small changes can keep this in session.

Human review and stopping at the phase boundary are the default. Record autonomous authorization, scope, retained gates, and endpoint durably when recovery needs it. Stop for consequential choices outside it. Neither status nor agent review proves human approval. Writing or review grants no commit, push, publication, or later-phase permission; external effects follow actual authorization.

Capture reusable lessons, not every transient error, with context, evidence, workaround, result, and cause or uncertainty. End with outcome, gaps, and next step, suggesting a fresh session or independent review when warranted; suggestions authorize nothing.
