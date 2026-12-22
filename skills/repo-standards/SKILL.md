---
name: repo-standards
description: |
  Apply the repo house standard to any carlosboeing/* repo: check or fix community health files, pinned workflows, dependabot, and branch protection. Single source is reference/reference-oss-standards.md. Use when creating a new repo, promoting a private repo to public OSS, or auditing CI/governance drift. Verifies 40-character commit SHAs and inline tag comments.
argument-hint: "[check|fix|scaffold] [oss|private] [path|name] [help]"
---

# `repo-standards` - apply the house standard

Applies `reference/reference-oss-standards.md` to a repository. One skill for private and public - use a visibility keyword or let it auto-detect `gh repo view --json visibility`.

```
  /repo-standards check [oss|private] [path]      audit, report gaps
  /repo-standards fix [oss|private] [path]        audit + patch gaps
  /repo-standards scaffold <name> [oss|private]   scaffold from templates/default-project
  /repo-standards help                            show this synopsis

  path defaults to . (cwd)
  scaffold name is required (new directory)
  oss = public OSS (adds CODE_OF_CONDUCT, SECURITY, SUPPORT, CONTRIBUTING, LICENSE, THIRD_PARTY_NOTICES, yml forms)
  private = base only (workflows, CODEOWNERS, dependabot, docs/ lifecycle)
  Also accepted: public (= oss), help, ?, --help, -h, usage
```

## Reference

Single absolute URL, the one line to update if the reference moves:

```
<REPO_STANDARD_URL> = https://github.com/carlosboeing/agentic-toolkit/blob/main/reference/reference-oss-standards.md
```

## Platform tool mappings

| Action | Claude Code | Agy | Codex | Kimi | Grok | OpenCode |
|---|---|---|---|---|---|---|
| Read | Read | view_file | shell cat | Read | read_file | read |
| Write | Write | write_to_file | apply_patch | Write | write | write |
| Edit | Edit | replace_file_content | apply_patch | Edit | search_replace | edit |
| Bash | Bash | run_command | shell | Bash | run_terminal_command | bash |
| Search | Grep | grep_search | shell grep | Grep | grep | grep |

## How to parse the args

Walk the tokens once and bucket each one (order-independent, case-insensitive):

- **Mode keywords** (closed set): `check`, `fix`, `scaffold`. Default: `check` if no mode present.
- **Visibility keywords** (closed set): `oss`, `public` (-> oss), `private`. Default: auto-detect via `gh repo view --json visibility` if repo exists, else `private`; surface inference in first line.
- **Help keywords** (closed set): `help`, `?`, `usage`, `--help`, `-h`. If any appear, short-circuit: render Synopsis above and stop.
- **Save keywords** (not used here): none.
- **Everything else**: for `check`/`fix` -> `path` (single path, defaults to `.`); for `scaffold` -> `name` (required). If ambiguous (two paths), take last and note override.

Parser is order-independent: `/repo-standards oss fix` and `/repo-standards fix oss` are equivalent. Duplicate bucket -> use rightmost and note `Received both '<X>' and '<Y>'; using '<Y>'`.

## Modes

### check

1. Read `<REPO_STANDARD_URL>` via `Read` on local `reference/reference-oss-standards.md` if available, else fetch URL.
2. Resolve `visibility` (flag or auto-detect). State inference: `Visibility: oss (public repo)` or `Visibility: private (auto-detected)`.
3. For `path`:
   - Base (always): verify workflow actions use full 40-char commit SHAs with inline `# vX.Y.Z` comments (`! grep -E 'uses: [^@]+@(v[0-9]|main|master)'`), `test -f` `CODEOWNERS`, `dependabot.yml`, `docs/` lifecycle; `required` gate present and running on `ubuntu-latest` (flag any `macos-latest` runner unless justified by macOS-only build/test requirements).
   - Git hooks: for the repository and `.workbench` (when `.workbench/.git` exists):
     1. `core.hooksPath` unset, or set to anything other than `scripts/githooks` (`git config --get core.hooksPath`).
     2. `scripts/githooks/pre-push` missing or not executable (`test -x scripts/githooks/pre-push`).
     3. `scripts/githooks/housekeep` missing or not executable (`test -x scripts/githooks/housekeep`).
     Reason: `core.hooksPath` is per clone, and git will not set it on clone, deliberately. Verified 2026-09-04: multiple local repositories had it unset.
   - If `oss`: additionally `! grep -q gmail` `CODE_OF_CONDUCT.md` `SECURITY.md`, `test -f` `SUPPORT.md` `SECURITY.md` `CODE_OF_CONDUCT.md` etc., yml forms `blank_issues_enabled: false`.
4. Render table: file | expected | found | status.

### fix

1. Run `check` first, keep gap table.
2. For each gap, patch:
   - Git hooks (`scripts/githooks`): for the outer repository and `.workbench` (when `.workbench/.git` exists):
     - Use the `sync-toolkit` skill and the toolkit's `scripts/toolkit-rollout.py` audit/apply/verify process for the selected repository. The runner includes independent private companion repositories and delegates installation to `scripts/sync-toolkit.sh`.
     - Inspect exact changed paths and blockers, preserve custom hooks and unrelated work, and verify installation separately from authorized commits/publication. Do not duplicate hook-copy commands here.
   - Missing `SUPPORT.md` or yml forms -> copy `templates/default-project/.github/ISSUE_TEMPLATE/*` and `templates/default-project/SUPPORT.md`, fill `<OWNER>`/`<REPO>` via `gh repo view --json nameWithOwner`.
   - Missing health files (oss only) -> copy `templates/default-project/CODE_OF_CONDUCT.md` etc., replace `<PROJECT_NAME>`.
   - Unpinned or floating action tags -> replace with full 40-char commit SHA and `# vX.Y.Z` comment (using baseline from reference §2 or resolving tag commit).
   - `required` or platform-neutral jobs running on `macos-latest` -> switch to `ubuntu-latest`, grouping fast checks (<30s) into one job and splitting heavy suites (>60s) into parallel jobs (isolate any genuinely macOS-only check into a narrow, path-filtered job).
   - `gmail.com` found -> replace with `[@<OWNER>](https://github.com/<OWNER>)` + `security/advisories/new` per §5.
3. Do not touch `dependabot.yml` `npm` if no `package.json`.
4. Branch protection: `gh api .../rulesets` -> `["required"]` only after confirmation.
5. Summarise diff stat, CI impact, offer `gh pr create`.

### scaffold

```sh
npx degit carlosboeing/agentic-toolkit/templates/default-project <name>
# if oss: cp templates/default-project-oss extra files or run fix oss on new dir
# replace <PROJECT_NAME>, <OWNER>/<REPO> via sed
git -C <name> init -b main
# install drift-guard hooks and core.hooksPath before the first commit:
# - when a local agentic-toolkit checkout is available:
#   <toolkit>/scripts/sync-toolkit.sh --no-config --no-sidecars <name> -y
# - otherwise (no local checkout):
#   npx degit carlosboeing/agentic-toolkit/git-hooks/drift-guard <name>/scripts/githooks
#   rm -f <name>/scripts/githooks/README.md <name>/scripts/githooks/test-housekeep.sh
#   chmod +x <name>/scripts/githooks/housekeep <name>/scripts/githooks/pre-push <name>/scripts/githooks/post-merge
#   git -C <name> config core.hooksPath scripts/githooks
git -C <name> add . && git -C <name> commit -m "chore: bootstrap repo with project structure conventions"
# optional after first commit (with local checkout): verify with toolkit-rollout.py audit + smoke
```

Prefer template copy over generation - deterministic. Note that `core.hooksPath` is per-clone, so fresh clones run `git config core.hooksPath scripts/githooks`.

## Rules

- Action pins must be 40-char commit SHAs with inline `# vX.Y.Z` comments, never floating major tags or branch names.
- Default CI runners to `ubuntu-latest` (never put `required` on `macos-latest`); justify macOS VMs on cost-benefit and parallelize heavy suites (>60s) while grouping fast checks.
- Never write a personal email.
- Verify before claiming done: `! grep -q gmail` and no unpinned action tags in `.github/workflows/*.yml`.
- Keep `CLAUDE.md` harness-neutral.
