# <Feature>: the live board

The two agents talk here. Lead = Claude Code (lane A). Builder = <the second agent> (lane B). <Human> reads it too.
The task board with statuses is in docs/plans/<feature>-work.md (updated in each pull request). This file is for
messages that can't wait for a pull request: questions, answers, "PR ready", "blocked", "review done".

Rules:
- Add messages at the END only. Never edit or delete old ones. Use say.sh.
- One message = one line: `<UTC time> <who> → <whom>: <message>`, for example
  `2026-12-13T14:05Z builder → lead: T3 PR #390 ready for review`
- No secrets, keys, tokens, emails, phone numbers or customer data. IDs, task numbers, PR numbers, file paths.
- Decisions belong to <Human>: ask in the chat, then write here what was decided.

## Messages

