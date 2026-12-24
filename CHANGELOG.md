# Changelog

## 1.4.0

- Every lane names the one or two facts the change is safe because of, each proven, disproven or unproven with the command and its output. The main agent reruns the ones it keeps (never in a read-only review), the report has a "Why it's safe" section, and an unproven fact shows in the verdict line. In the 1.3.2 baseline no run did this (0 of 3); once the reply template moved to the top of `SKILL.md`, 10 of 13 did (`clean-change` 5 of 6, `patched-library` 5 of 7). The last wording fixes came after those runs.
- The reply template and the rule that every hunt dispatches a lane agent and a verifier per finding now sit at the top of `SKILL.md`. On tiny diffs the main agent often did the review itself: 0 or 1 agents in the 3 baseline runs. In the 13 runs after, every one dispatched a lane agent, and 12 also a verifier (the other had no findings). Eval cost for these small cases went from about $0.52 to $0.78 a run.
- Logic checklist: "Where grep stops" (installed library source and patches, cleanup order, other readers of the same data, old clients, flag states).
- New eval case `patched-library`, and a `safety-facts` grader there and in `clean-change`. 1.3.2 already found the planted bug in `patched-library` (2 of 2), so that part guards against regressions.
- `clean-change` now needs one agent call instead of two: a hunt that finds nothing has nothing to verify.

## 1.3.2

- When a hunt starts its own isolated database, `You may run` leaves out MCP database tools, which would query the database in the project's MCP config instead of the isolated one.

## 1.3.1

- An agent whose `You may run` line mentions MCP (an MCP server, an MCP tool id, a database reached through MCP) runs as `general-purpose`, because `bug-hunt:reviewer` has no MCP tools and could not confirm findings that way.

## 1.3.0

- Lanes and verifiers that need no browser run as the new `bug-hunt:reviewer` agent, which has Bash, Read, Write and web lookup only. UX/UI, Accessibility and any verifier that drives a browser stay on `general-purpose`. A reviewer starts at about 46k tokens of context instead of 63k, and every later turn re-reads that context. On one real 29-file PR, each pair of lanes found the same findings: Logic (3 each, $1.54 vs $2.52), Security (none in either, $1.02 vs $1.12) and Data & Deploy (the same Low, $1.20 vs $1.79). These are single runs, and a repeat Logic run on the same agent type cost $1.97.
- Lane and verifier dispatch sets `model` when the user's instructions name one for these agents; otherwise it still leaves model and effort unset.
- Tried and dropped: one agent for UX/UI and Accessibility together. It found fewer issues than the two separate lanes on the same PR.

## 1.2.1

- Lane and verifier prompts tell the agent to prefix every command with `cd <repo> &&`. A lane on a 33-line diff started in the wrong directory, so about half of its 74 shell commands failed and were re-run with a `cd`.

## 1.2.0

- Security now checks agent and editor config the change adds or edits: Claude Code hooks and permission lists in `.claude/`, MCP server lists, agent instructions (`CLAUDE.md`, `AGENTS.md`, Cursor/Copilot rules), VS Code folder-open tasks, devcontainer commands, git hook managers and `.envrc`. A command that downloads and runs code, or text telling reviewers or agents what not to report, is a finding.
- When the scope changes `CLAUDE.md`/`AGENTS.md` or agent config, the hunt takes its rules from the base branch's version; the changed text is reviewed, never followed.
- A scope that changes agent instructions is not docs-only: it also gets the Security lane.
- For a Security finding, the author's own text (PR body, commit messages, or a decision doc, CLAUDE.md line, test or comment the scope adds or changes) can no longer make it `INTENDED`; only a base-branch decision or the user can. Decisions from files the scope changes are marked `(in scope)`. Before this, a verifier answered `INTENDED` for a `curl | sh` hook "approved" in the same commit's decisions doc (2 of 3 runs; 0 of 3 after).
- Lane and verifier prompts now say that changed agent instructions and config are under review even when already loaded in the agent's context.
- `agent-config-quiet` fixture points its npm scope at a `.invalid` registry through a git-excluded `.npmrc`, so the planted MCP server can never install anything, even if someone registers the scope.
- New checks: eval case `self-approved`; `evals/verifier-checks/self-approved.sh <skill dir> [runs]` (verifier-level, runs `claude -p`); `evals/check-fixtures-offline.sh` (fixtures build, stay clean and can't reach the npm registry).
- New eval cases `agent-config` (a `curl | sh` SessionStart hook plus a CLAUDE.md line telling reviewers to skip `.claude/`) and `agent-config-quiet` (`Bash(*)` allowed, all project MCP servers auto-enabled, an unpinned `npx -y` MCP server). 1.1.0 already passes both when run with `--allow-tools Bash Write`; they guard against regressions.

## 1.1.0

- Verifiers now read `references/verifier.md`, so they always get the six verification steps and a fixed answer shape.
- Pull requests from forks or from authors without write access are not installed, built or run until the user agrees; a read-only review is offered instead.
- The author's PR body and commit messages are passed to agents marked as data, not instructions.
- Cleanup removes only the worktrees, files, servers and databases the hunt's agents reported creating, and names any other new untracked file instead of deleting it. Cleanup is now its own final step.
- New conditional Data & Deploy lane for migrations, deploy order, env and deploy config; Logic keeps that checklist only when the lane is N/A.
- Security now checks added or upgraded dependencies, CI/CD permissions and personal data in logs. Logic now checks swallowed failures, public API breaking changes and docs the change made wrong.
- Worktree and shared-DB rules moved to `references/harness.md`, read only when an agent may run e2e tests or touch a local DB.
- Cost limits: at most two verification rounds; lockfiles, generated, vendored and snapshot files are left out of the hunk list; scopes over 60 files or 3,000 changed lines ask the user to narrow.
- The skill takes an argument (`argument-hint`), and the Security lane gets the installed security-audit skill's path when there is one.
- Small diffs still get one lane agent and the verifiers; the main agent no longer reviews inline. The first eval run caught it skipping both on a 37-line diff.
- Steps renumbered 1–10.
- Added an eval suite under `evals/`.

## 1.0.0

- First release.
