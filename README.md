# two-agent-board

A Claude Code skill for running two coding agents as one team on the same repository: Claude Code as the lead,
a second agent (for example Gemini in Google Antigravity) as the builder. They talk through an append-only board file
and pull requests; a human approves every merge.

Install:

```bash
mkdir -p ~/.claude/skills
cp -r two-agent-board ~/.claude/skills/
chmod +x ~/.claude/skills/two-agent-board/scripts/*.sh
```

Then, in Claude Code: `/two-agent-board` and one sentence about the feature.

Needs git, a GitHub remote, the `gh` CLI signed in, and bash (on Windows: WSL).
The full guide, in Hebrew: `GUIDE.he.md`.
