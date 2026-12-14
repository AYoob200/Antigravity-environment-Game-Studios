---
name: help
description: "Old name of /next-step. Prints one line, then runs /next-step."
---

> **Usage:** `/help [optional: what you just finished, e.g. 'finished design-review' or 'stuck on ADRs']`
# /help — old name of /next-step

Most AI tools keep `/help` for a command of their own, so this skill is now
`/next-step`.

1. Print this line exactly, as the first line of your reply:

   /help is now /next-step. Running /next-step.

2. Run the `next-step` skill with the skill instructions (`read_file` on `.agents/skills/<name>/SKILL.md`), passing these arguments unchanged
   (none, if this is empty): the user's arguments

Do nothing else here: `/next-step` does the work.
