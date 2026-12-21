# Guides

Step-by-step guides for setting up and working with AI coding harnesses. Each guide describes the current method. Dated facts, such as product capabilities, belong in [`reference/`](../reference/).

## Catalog

### Setup

| Guide | Use it to |
|---|---|
| [`guide-lifecycle-migration.md`](guide-lifecycle-migration.md) | Migrate lifecycle records in one project or a selected batch using explicit mappings and preservation checks |
| [`guide-new-machine-setup.md`](guide-new-machine-setup.md) | Set up the shared instructions, skill hub, hooks, plugins and OpenCode configuration on a new machine |
| [`guide-rtk-setup.md`](guide-rtk-setup.md) | Install RTK and choose between automatic hooks and explicit `rtk` prefixes for each harness |
| [`guide-claude-mem-setup.md`](guide-claude-mem-setup.md) | Install and check claude-mem session memory |
| [`guide-agent-memory-selection.md`](guide-agent-memory-selection.md) | Choose capture and retrieval behavior, an observer model, or a local memory alternative |
| [`guide-trimming-claude-code-startup-context.md`](guide-trimming-claude-code-startup-context.md) | Measure and reduce how much context Claude Code uses before your first message |

### Working across harnesses

| Guide | Use it to |
|---|---|
| [`guide-cross-harness-project-instructions.md`](guide-cross-harness-project-instructions.md) | Share one project brief through `CLAUDE.md`, `AGENTS.md` and `GEMINI.md` |
| [`guide-harness-plugin-parity.md`](guide-harness-plugin-parity.md) | Match plugins, skills, MCP servers, hooks and browser tools across harnesses |
| [`guide-ai-model-and-effort-routing.md`](guide-ai-model-and-effort-routing.md) | Choose a model and effort level by task, cost, quota and escalation signals |
| [`guide-agy-model-and-quota-selection.md`](guide-agy-model-and-quota-selection.md) | Choose Antigravity models and manage its quota and sessions |
| [`guide-browser-automation-mcp-vs-cli.md`](guide-browser-automation-mcp-vs-cli.md) | Choose between Playwright MCP, the Playwright CLI and your own Chrome profile |
| [`guide-rea-web-workflow.md`](guide-rea-web-workflow.md) | Reverse engineer web apps with REA using a dedicated Chrome debug profile, HAR/trace captures, and macOS provider settings |
| [`guide-google-gemini-api-and-vertex-ai.md`](guide-google-gemini-api-and-vertex-ai.md) | Choose between the Gemini Developer API and Vertex AI, manage credits and multi-account OpenCode profiles, and deploy standalone agents or CI |
| [`guide-qmd-smoke-tests.md`](guide-qmd-smoke-tests.md) | Check project search scope, automatic searches across repositories and current-source verification |

### Running and reaching agents

| Guide | Use it to |
|---|---|
| [`guide-herdr-setup.md`](guide-herdr-setup.md) | Run many agents in terminals that stay alive and show their status; covers the Herdr app and TUI, remote machines, the phone app, agents that start other agents, and alternatives |
| [`guide-tailscale-setup.md`](guide-tailscale-setup.md) | Reach your agents' machines and MCP servers from a phone or laptop over a private network; covers SSH, Serve, Funnel, keeping a host awake, and alternatives |

### Project practices

| Guide | Use it to |
|---|---|
| [`guide-project-structure-and-conventions.md`](guide-project-structure-and-conventions.md) | Organize project documents, frontmatter, roadmaps and decision records |
| [`guide-lifecycle-documentation.md`](guide-lifecycle-documentation.md) | Use requirements, design, plan and retrospective templates with standalone technical prose, control/history and flexible entry routes; pick Mermaid diagrams and tables that carry a claim, with a visual minimum per document type |
| [`guide-creating-claude-code-skills.md`](guide-creating-claude-code-skills.md) | Design a skill: when it activates, its commands, instructions, file layout and failure behavior |
| [`guide-penmark-agent-integration.md`](guide-penmark-agent-integration.md) | Install and test the Penmark inline-comment workflow |

The CrossRev credentials guide now lives in the [CrossRev repository](https://github.com/carlosboeing/crossrev/blob/main/docs/credentials.md).

## Writing a guide

- Name the file `guide-<topic>.md`, so a copied file is still recognizable outside this repository.
- Start with YAML frontmatter: `title`, `type: guide`, `scope`, `last_reviewed`, `authors`, and any `related` links.
- Update `last_reviewed` only after following the procedure from start to finish.
- Follow the [documentation standard](../CONTRIBUTING.md#documentation-standard).
- Put point-in-time measurements and product snapshots in [`reference/`](../reference/).

## Sharing a guide

Copy the Markdown file or link to it on GitHub. Guides keep relative links to a minimum, so a single file still makes sense on its own.
