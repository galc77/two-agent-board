# <Feature>: how two agents build it

The working plan and task board for <feature>. Claude Code leads; <the second agent> builds the screens. <Human>
approves every merge, every deploy and every paid run.

**Builder, for all work in this repository: never commit or push to `main`.** Every change, however small, goes on
its own branch and through a pull request that the lead reviews and <Human> approves.

**Builder: read this file first, then the repository's rules (<CLAUDE.md / AGENTS.md / README>).** Where they
disagree, the repository's rules win; tell the lead on the board.

## Roles

**Lead (Claude Code):** owns this plan, the shared contract (T0) and lane A. Reviews every pull request from the
builder and runs the full local test suite before anything goes to <Human>. The only one who merges (with <Human>'s
OK), deploys, adds migrations, and spends money on paid APIs (with <Human>'s OK for each run).

**Builder (<the second agent>):** builds lane B and reviews the lead's pull requests. Never:

- merges a pull request, deploys, or pushes to `main` in any way;
- works in <production folders / other agents' folders>;
- connects to a production database or reads secret files (<paths>);
- calls a paid API or uses a key from the environment;
- adds a migration or changes a shared contract (ask on the board);
- edits files outside lane B without asking on the board first.

## Communication

The agents can't message each other. Everything goes through:

- **The board** `~/agent-board/<project>/BOARD.md` (outside the repository): short messages, append-only, written
  with `say.sh`. Wait for news with `watch.sh --me <lead|builder> --prefix <prefix>`, run in the background; when it
  exits, read the board and the pull requests, act, run it again.
- **The task board** below: set `doing` and the branch when you start a task, `review` and the PR number when it is
  ready. Commit the change in that task's pull request.
- **Pull requests:** reviews and long answers. Fix review comments on the same branch and reply `fixed: <what>`.

## T0: the contract (lead, first, one pull request)

The builder starts after this is merged.

- The data shapes (schemas / types) every screen will read and write.
- **Fixtures**: sample data for every screen, so the builder never waits for the real back end.
- A feature flag, off by default, that hides every new route, link and card, so every later pull request can be
  merged and deployed safely.
- Route names and the translation-key layout.

## The two lanes

Split by files so the agents never edit the same ones.

| Lane | Owner | Owns |
|---|---|---|
| A | lead | <folders> |
| B | builder | <folders> |

## Task board

Status: `todo`, `doing`, `review`, `merged`. Each task is one pull request.

| ID | Lane | Task | Depends on | Acceptance | Status | Branch / PR | Notes |
|---|---|---|---|---|---|---|---|
| T0 | A | The contract | none | schemas with fixtures and tests; flag off hides everything | todo | | |
| T1 | B | <screen> | T0 | built on the fixture; tests | todo | | |

## Working rules (both agents)

- **Worktrees:** lead in `<path>`, builder in `<path>`. Never delete a branch another worktree has checked out.
- **Branches:** one per task, from `origin/main`, named `<prefix>T<n>-<short-name>`. Update onto `origin/main` before
  marking `review`.
- **Pull requests:** the title starts with the task ID. The description lists what changed, the tests run, new
  dependencies with a one-line reason, and what needs a test on a real device.
- **Tests before review:** <typecheck, lint, unit tests, end-to-end tests for the flows touched>.
- **Shared test resources** (one test database, one port): take turns with a lock, e.g.
  `flock /tmp/<project>-dbtest.lock <command>`. Dev server ports: lead <3199>, builder <3299>.
- **Secrets:** never print, log or commit a key, token, email or phone number.

## <Human>'s touchpoints

- Merge approvals, batched every two or three pull requests, each with a one-line summary.
- Each paid run, with its cost estimate.
- Every user-facing text, and the go to turn the flag on.
