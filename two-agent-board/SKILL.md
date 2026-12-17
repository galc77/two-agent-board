---
name: two-agent-board
description: Run two coding agents on one repository as a team - Claude Code as the lead and a second agent (for example Gemini in Google Antigravity) as the builder - talking through an append-only board file and pull requests, with a human approving every merge. Use when the user says "two agents", "work with the Gemini agent", "set up a builder", "agent board", "split this feature between agents", or invokes /two-agent-board. Also use to resume the lead's loop ("check the board", "any news from the builder").
---

# two-agent-board

Two agents can't message each other. They can both read and write files and pull requests. So the team runs on
four things:

1. **Two worktrees.** Each agent works in its own folder of the same repository, on its own branches.
2. **Two lanes split by files.** Each agent owns a list of folders. They never edit the same file.
3. **One board file** outside the repository. Append-only, one message per line: `<UTC time> <who> → <whom>: <msg>`.
4. **One watcher script** that blocks until the board or the pull requests change, then exits so the agent wakes up.

The human approves every merge, every deploy and every paid run. The lead is the only one who merges.

Files in this folder:

- `scripts/watch.sh` - waits for a change on the board or in the pull requests, prints it, exits.
- `scripts/say.sh` - appends one correctly formatted line to the board.
- `templates/PLAN.md` - the working plan: roles, lanes, task board, rules. Lives in the repository.
- `templates/BOARD.md` - the board's header.
- `templates/BUILDER-PROMPT.md` - what the user pastes into the second agent.

## Setup (once per project or feature)

Ask the user, in one message, only what you can't find in the repository:

- the feature or project, in a sentence;
- which agent is the builder (default: Gemini in Google Antigravity);
- the branch prefix (default `agents/`);
- anything the builder must never touch (production folders, secrets, paid APIs, the main branch is always on this
  list).

Then do it yourself, without asking again:

1. **Read the repository** (README, CLAUDE.md / AGENTS.md, the folder tree) and propose the two lanes **by folder**:
   - lane A (lead): shared contracts (schemas, migrations, types, feature flag), back end, AI pipelines, infra;
   - lane B (builder): screens, pages, UI components, copy keys, marketing pages.
   Show the table and get a yes before writing anything.
2. **Break the work into tasks**, one pull request each, with IDs (`T0`, `T1`...), lane, dependencies and acceptance
   criteria. `T0` is always the lead's **contract**: the data shapes, sample data (fixtures) for every screen, a
   feature flag that hides everything, and route names. The builder starts after `T0` is merged and builds every
   screen on the fixtures first, never waiting for the real back end.
3. **Write the plan**: copy `templates/PLAN.md` to `docs/plans/<feature>-work.md`, fill it in, commit it in the `T0`
   pull request.
4. **Create the board** outside the repository, so it is never committed:
   `mkdir -p ~/agent-board/<project> && cp templates/BOARD.md ~/agent-board/<project>/BOARD.md`, and copy
   `scripts/watch.sh` and `scripts/say.sh` next to it (`chmod +x`).
5. **Create the builder's worktree**:
   `git worktree add ../<repo>-builder -b <prefix>T1-<name> origin/main`.
6. **Write the builder's prompt**: fill `templates/BUILDER-PROMPT.md` with the real paths and save it as
   `~/agent-board/<project>/BUILDER-PROMPT.md`. Tell the user to open the builder's worktree folder in the other
   agent (in Antigravity: open the folder, start an agent in the Agent Manager) and paste it.
7. **Post the first board line** with `say.sh`, then start your loop.

Recommend, don't require: branch protection on `main` (require a pull request), so the builder physically can't
push there.

## The lead's loop

After every action:

```bash
~/agent-board/<project>/watch.sh --me lead    # run it in the background
```

When it exits:

1. Read the last lines of the board and the changed pull requests (`gh pr view N --comments`, `gh pr diff N`).
2. **A question** - answer on the board in one line, or on the pull request if it is long.
3. **"PR ready"** - review it for real: check out the branch in your own worktree, run the full local test suite,
   read the diff against the plan and the repository's rules. Leave comments on the pull request; post one board line
   ("reviewed #N: approved" or "reviewed #N: 2 fixes, see PR").
4. **Approved pull requests** - batch two or three and ask the user for the merge, each with a one-line summary.
   Merge only after an explicit yes for those pull requests. Then tell the builder which branch to update next
   (shared files like translations conflict; merge one at a time and update the next one onto `main`).
5. **Your own pull requests** - post "PR #N ready for your review" on the board. The builder's review often catches
   real bugs; fix them on the same branch and say so.
6. Update the task board in the plan inside the next pull request, not on `main` directly.
7. Run `watch.sh` again.

## Board rules

- Append at the end only. Never edit or delete a line. Use `say.sh`, which gets the format right.
- One line per message, IDs and numbers, not essays: task IDs, PR numbers, file paths.
- No secrets, keys, tokens, emails, phone numbers or customer data on the board, ever.
- The human's decisions are the human's: ask them in the chat, then write on the board what they decided.

## What the builder never does

Merge, deploy, push to `main`, touch production folders or databases, read secret files, call paid APIs, or edit
files outside its lane without asking on the board first. All of this is in the builder prompt; repeat it in the
plan.

## When things go wrong

- **The builder went silent**: check `ps` for its watcher; ask the user to nudge it with "read the board".
- **Both edited the same file**: the lane table was wrong. Fix the table in the plan, then rebase one branch.
- **The board grows long**: it's fine. Agents read only the tail. Start a new board per feature.
- **The builder pushed to `main`**: revert with a pull request, add the rule at the top of the plan in bold, turn on
  branch protection.
