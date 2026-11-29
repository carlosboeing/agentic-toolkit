# Non-interactive mode

Read this only when the caller declares the mode, as [SKILL.md](../SKILL.md) defines it. These rules replace the rules about asking. The same exploration runs with no human present, and the result is a draft the caller can parse.

## Behaviour

- **Ask no questions.** This includes the question tool and requests for confirmation. A would-be question becomes an assumption with its reason. When the choice is hard to reverse, or defines the goal, also list it under `Needs a human`.
- **Infer the depth.** Use standard when there is no signal.
- **Widen as the depth calls for,** using [exploring.md](exploring.md). Moves that would ask the user become assumptions.
- **Other agents:** start them only within the caller's limit `N`, given as `--agents N` or in prose as "you may start up to N agents". The default is 0. A retry counts against `N`. The brief, read-only, return and findings-file rules in SKILL.md apply. Within `N`, no further yes is needed. With none left, look the fact up yourself or leave the unknown open.
- **Mark every decision** as an agent decision under delegation.
- **Never claim a person's approval.** Never set a status other than draft, and never record a reviewer.
- **Stop at the brainstorm boundary** unless the caller's workflow authorizes a later phase. Commits follow the caller's authorization and project rules.

## Missing input

- No idea and no brainstorm path: ask nothing and do not explore. Return `## Needs a human` with one entry, what to brainstorm, then the result block with `Needs a human: 1`, and stop.
- A named source is missing or unreadable: stop and name the path.
- A reference file is missing: stop and return its path under `Needs a human`.

## Hand-back

The result is a brainstorm record with these headings, in this order, so a caller can find them:

1. `## Where we started`
2. `## Working goal (agent draft)`
3. `## Assumptions`: a table with the assumption, its reason, and what changes if it is wrong
4. `## Agent decisions under delegation`
5. `## Options considered`
6. `## Needs a human`: for each entry, the question, the recommended answer, and why a person must decide
7. `## Parked`

Keep a heading even when its section is empty, and write "None" under it.

Write the record to a file when the project's rules give brainstorms a location or the caller names a path. Otherwise, or when the file cannot be written, put the record in the reply and say why.

The reply always ends with this block, and nothing follows it. `<k>` is the number of agent runs started, and `<N>` is the limit.

```text
Result: <path, or "in this reply">
Mode: non-interactive, agents used <k> of <N>
Assumptions: <count>
Needs a human: <count>
```
