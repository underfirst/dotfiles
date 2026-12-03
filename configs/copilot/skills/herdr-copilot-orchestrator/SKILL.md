---
name: herdr-copilot-orchestrator
description: >-
  Parent-only workflow for completing a user request with separate GitHub
  Copilot CLI workers in Herdr. Use when the user explicitly asks to delegate
  work across Copilot sessions, repositories, or worktrees. The parent owns the
  original request, planning, verification, integration, and final response.
---

# Herdr Copilot Orchestrator

Use this skill only as the top-level Copilot CLI session responsible for the
user's whole request. The workers are separate GitHub Copilot CLI sessions
started in Herdr. Keep the user's original objective and constraints in scope
until every completion criterion is verified or a concrete blocker is reported.

Workers must not start their own workers. Their prompts should tell them to
complete only the assigned slice and return evidence, changed paths, checks run,
and remaining issues.

## Preconditions

Before controlling Herdr, confirm this Copilot session is in a Herdr-managed
pane:

```sh
test "${HERDR_ENV:-}" = 1
```

If this fails, stop and tell the user to start the parent Copilot CLI session
inside Herdr. Confirm `herdr`, `copilot`, and `jq` are available. Read the
installed command help when syntax is uncertain; the installed Herdr binary is
the authority for its CLI version.

Do not use this workflow just because parallel work might be useful. The user
must request multiple sessions or explicitly invoke this skill. For a normal
single-session task, work directly or use Copilot CLI's built-in `/fleet` when
the user asks for its in-session subagents.

## Preserve the user's authority and safety settings

- Keep the user's requested outcome, constraints, and repository boundaries as
  the mission. Do not silently narrow the task to what a worker happened to do.
- Launch every worker with Herdr agent kind `copilot`. Do not route work to
  Claude, Codex, Pi, or another runtime.
- Preserve Copilot CLI's configured permission mode. Do not add `--yolo`,
  `--allow-all`, or equivalent approval bypasses.
- A `blocked` worker needs inspection. Read its prompt before deciding whether
  it is safe and within the user's authorization. Ask the user about access,
  credentials, destructive operations, production changes, or scope expansion.
- Never answer a permission prompt merely to keep the workflow moving.
- Do not overwrite, reset, clean, or discard existing user changes. Inspect a
  repository's status before assigning edits there.

## Plan the complete request

1. Identify the requested result, constraints, target repositories, and
   observable completion criteria. Ask the user only about missing information
   that would change the implementation or its safety.
2. Inspect each target repository's status and relevant project instructions.
   Treat existing uncommitted changes as user-owned and keep them intact.
3. Split the request into bounded tasks with explicit file or subsystem
   ownership. Record dependencies and completion criteria in the parent
   conversation. Do not assign overlapping edits to parallel workers.
4. Give each repository a separate Herdr workspace. If multiple workers must
   edit the same repository concurrently, give each its own Git worktree and
   branch. Use an available Herdr worktree command if the installed version
   provides one; otherwise use `git worktree` without changing the user's
   current checkout. Never guess an existing branch or worktree path.
5. Keep the parent responsible for cross-repository decisions, shared
   interfaces, conflict resolution, final integration, and the user-facing
   answer.

## Start Copilot workers in Herdr

Inspect live state and capture Herdr-generated IDs; do not infer IDs from tab
order:

```sh
herdr agent list
herdr workspace list
```

Create one workspace per worker, using that worker's absolute repository or
worktree path. Parse the returned JSON with `jq` and use the returned root pane
ID:

```sh
created=$(herdr workspace create --cwd "$worker_cwd" --label "$worker_label" --no-focus)
pane_id=$(printf '%s\n' "$created" | jq -r '.result.root_pane.pane_id')
herdr agent start "$worker_name" --kind copilot --pane "$pane_id"
```

Use unique agent names matching `[a-z][a-z0-9_-]{0,31}`. Start and confirm all
workers before dispatching their prompts. Keep the user's focus in the parent
pane.

Each worker prompt must contain:

- the overall goal, so the slice makes sense;
- its one bounded assignment and repository path;
- relevant constraints, project instructions, and paths it owns;
- explicit acceptance criteria and the expected verification;
- a reminder not to start more agents, change unrelated files, or exceed the
  assigned authority;
- a handoff format: summary, changed paths, checks and results, blockers, and
  follow-up needed.

Send a separate prompt to each worker with `herdr agent prompt <name> <text>`.
After dispatch, monitor each with `herdr agent wait <name> --timeout <ms>` and
read its output with `herdr agent read <name> --source recent-unwrapped --lines
<n>`. Use bounded waits and re-check status after a timeout; a timeout alone
does not mean the worker failed. Inspect blocked or unknown panes before sending
more input. Do not send a new task to a worker while its previous task is still
running.

## Verify and finish the mission

Never treat a worker's `DONE` message or Herdr's `idle`/`done` state as proof
that the assigned work is correct. For each worker:

1. Read its final report and inspect its actual changed files and Git diff.
2. Check that its changes stay within the assigned repository and scope.
3. Run the checks required by the user's request and the repository's existing
   instructions. Report failures accurately; do not claim checks passed if they
   were not run.
4. Compare the result against that task's acceptance criteria and the original
   user request.
5. If work is incomplete, send a focused correction prompt after the worker is
   ready, then inspect the new result. Keep doing this until the criterion is
   met or a specific blocker requires the user.

Integrate compatible worker changes and resolve cross-repository or shared
interface issues as the parent. Re-run relevant checks after integration. Do
not close a worker pane or remove its worktree while it contains unreviewed or
unpreserved changes. Leave completed panes available for inspection unless the
user asked for cleanup.

Before replying, account for every acceptance criterion as verified, incomplete,
or blocked. State the outcome, repositories changed, checks actually run, and
any remaining user decision. Do not declare the overall request complete while
any required criterion remains unresolved.
