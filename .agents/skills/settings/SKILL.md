---
name: settings
description: "Old name of /project-settings. Prints one line, then runs /project-settings."
---

> **Usage:** `/settings [key | key=value | --local key=value]`
# /settings — old name of /project-settings

Several AI tools keep `/settings` for a command of their own, so this skill is now
`/project-settings`.

1. Print this line exactly, as the first line of your reply:

   /settings is now /project-settings. Running /project-settings.

2. Run the `project-settings` skill with the skill instructions (`read_file` on `.agents/skills/<name>/SKILL.md`), passing these arguments unchanged
   (none, if this is empty): the user's arguments

Do nothing else here: `/project-settings` does the work.
