# Skills

Reusable prompts and workflows for common tasks. Skills come in two formats:

- **Single-file skills** — a `.md` file with a structured prompt you paste into Copilot (e.g. `setup-interview.md`).
- **Folder-based skills** — a directory with a `SKILL.md` (with YAML frontmatter) plus supporting scripts/references. These are auto-invoked by Copilot when your task matches the skill's description (e.g. `transcript-proofread/`).

## How to Use a Skill

**Single-file skill:**

1. Open the skill file
2. Copy the prompt (or reference it by name if Copilot has context)
3. Paste into Copilot CLI or VS Code Copilot Chat
4. Fill in any `[placeholders]` with your specifics

**Folder-based skill:**

Just describe your task (e.g. "proofread this transcript"). Copilot auto-loads the skill from its `SKILL.md` when the request matches the skill's `description`.

## Production Call Sheets

The workspace-discoverable [production-call-sheets skill](../.github/skills/production-call-sheets/SKILL.md)
creates and updates recording, tech-check, rehearsal, and event/livestream call
sheets. It includes a shared Word layout, source-reconciliation rules, alternating
row shading, side-by-side maps, and a tested formatting helper.

Try: **"Create call sheets using this ROS, these invitations, and this example."**
For recordings: **"Create a recording call sheet using this brief and the crew
and presenter invites."** You can also ask to make a set consistent with your
edited reference sheet.

Event-specific contacts, schedules, and maps stay outside the skill. See the
skill for required inputs, formatting commands, and validation steps.

## Fabric Delivery

The workspace-discoverable [Fabric delivery skill](../.github/skills/fabric-delivery/SKILL.md)
covers Fabric Tech Talk Fridays and Fabric Executive Insights. It finds the
approved Frame.io asset, requires caption verification against the actual media,
attaches synchronized VTT/SRT/TTML to the ADO Episode, and saves an unsent
delivery email in the requesting user's own mailbox, from their email address,
with the caption and final thumbnail files attached.

Try: **"The final file is approved for ADO [Episode ID]. Prepare the Fabric delivery."**
Or: **"Use the Fabric delivery skill for ADO [Episode ID] - the final file is approved."**

Each approved Episode gets one reusable General delivery-tracking child.
Frame.io, transcription/audio review, directory, and user-mailbox access
must be verified during execution; this skill is not a background automation.
Email remains an unsent draft until separately authorized. After sending is
verified, the workflow copies the sent email to the Episode discussion, tags
the requesting user and Sara Finkelstein, and marks the Episode `Completed`.
If the user sends the email themselves, they must report it sent to resume
this step; there is no background mailbox monitoring. No video is published.

## How to Create a Single-File Skill

Create a new `.md` file in this directory with:

```markdown
# Skill Name

## What it does
[One-line description]

## When to use it
[What situation triggers this skill]

## Prompt
[The actual prompt to give Copilot — include placeholders for variable parts]

## Example
[A filled-in example so people can see how it works]
```

## How to Create a Folder-Based Skill

Create a subdirectory with a `SKILL.md` that has YAML frontmatter:

```markdown
---
name: my-skill
description: >
  What the skill does and when to trigger it. Be specific — Copilot uses this
  text to decide when to auto-invoke the skill. Include trigger phrases.
---

# Skill Title

Step-by-step instructions, workflow, and edge cases go here.
```

Add any supporting files (scripts, reference data) in subfolders like `scripts/` or `references/`, and document them inside `SKILL.md`. See `transcript-proofread/` for a working example.

## Contributing to Team Skills

If you build a skill that others would find useful, add it to the [studio-copilot-skills](TODO) repo so the whole team can use it.
