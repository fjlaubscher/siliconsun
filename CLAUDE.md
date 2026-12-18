# Claude Code instructions

`AGENTS.md` is the canonical instruction set for every agent. The files are
imported here so Claude receives their rules at the start of a session. Do not
repeat those rules in this file.

@AGENTS.md
@code/AGENTS.md
@manual/AGENTS.md

## Skills

Shared skills live in `.agents/skills/`, which Codex reads directly. Claude
Code reads only `.claude/skills/`, so each skill there is a stub that repeats
the shared skill's frontmatter and points to its `SKILL.md`. When a shared
skill's `name` or `description` changes, update its stub to match.
