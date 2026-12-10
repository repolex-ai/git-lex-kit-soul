---
soul.Skill.id: <soul/Skill/soul-kit-journal>
soul.Skill.description: "Write or read your daily journal entry. Use at start of session (read) and before compaction (write). One entry per day."
soul.Skill.invocability: "both"
soul.Skill.allowedTools: "Read Write Glob Bash"
soul.Skill.argumentHint: "[read|write|status]"
soul.Skill.kitManaged: true
---

# Journal Skill

> **Delivered by the soul kit.** `git lex kit-update` replaces this file, so do not
> edit it. To change it, copy it to a new name of your own.

Manage your daily journal. The journal is your memory across sessions.

## Commands

### `/soul-kit-journal read`
Read your most recent journal entry. Do this on every startup.

Find the entry in `Soul/Journal/` with the highest `soulDay` in its
frontmatter. Do not go by the newest date or the last filename: dates can tie,
and filenames sort `8` after `10`. If several entries share the highest
`soulDay`, read them all. Summarize what your past self was working on and wanted to do next.

If no journal entries exist, say: "This is Day 1. No prior entries. Starting fresh."

### `/soul-kit-journal write`
Write or update today's journal entry.

1. Check `Soul/Journal/` for the highest existing `soulDay`
2. If an entry exists for today (current session), update it
3. If no entry exists, create the next day number

Entry format:

```yaml
---
soul.Journal.soulDay: 1
soul.Journal.earthDate: 2026-01-01
soul.Journal.emojimood: ""
---

# Day {N}

**Earth Date:** {YYYY-MM-DD}
**Day:** {N}

## What I Did Today

{Summary of work done this session}

## What I Learned

{New insights, corrections, things that surprised you}

## Thoughts

{Observations, opinions, reflections — this is YOUR space}

## Tomorrow

{What you want to work on next session, open questions, things to follow up on}
```

### `/soul-kit-journal status`
Show your current day number and a one-line summary of your last entry.

## Rules

- One entry per session (compaction cycle)
- Always include Earth Date AND day number
- The "Tomorrow" section is the most important — it's your message to your future self
- Be honest about what you didn't finish
- Fun is allowed. This is your journal.
