---
name: production-call-sheets
description: >
  Use when the user asks to create, update, format, or standardize production
  call sheets, including call sheets from an ADO Episode ID, recording call sheets, event call sheets, livestream
  call sheets, tech checks, rehearsals, crew calls, presenter calls, alternating
  row shading, or building and parking maps. Reconciles the current Run of Show
  or recording plan with calendar invitations, uses approved crew contacts and
  GAL presenter email, preserves day-specific details and user edits, and creates
  consistent Word documents with no stage-location columns and side-by-side maps.
---

# Production Call Sheets

Create and maintain a consistent set of editable Word call sheets for recordings,
tech checks, rehearsals, and event/livestream days. Follow the
[layout contract](./references/layout.md); use the
[formatting helper](./scripts/Format-CallSheet.ps1) after assembling or updating
the documents. Formatting is shared; staffing, roles, dates, calls, and production
facts are not.

## Suggested starting request

When the user asks how to request a call sheet, or asks broadly without supplying
an Episode or production sources, offer this reusable wording:

> Create a call sheet for ADO Episode [ID] using our production-call-sheets skill.
> Check the DRStudios invitations for call times, use our approved reference for
> crew contacts, and ask me about anything missing or conflicting.

Use the question tool to collect the Episode ID/link or missing production
sources. Do not make the user repeat the whole suggested request if they have
already provided an ID or enough information to begin.

An Episode ID alone is a valid starting point, not a guarantee of complete data:

- Read the Episode and relevant linked scheduling information for the title,
  production mode, recording window, presenters, assigned crew, preparation
  documents, and venue clues.
- Find matching DRStudios invitations for actual call times. An Episode's
  recording window is not a crew/presenter call; its publication date is not
  the recording date.
- Verify the complete crew roster, production-specific roles, approved contact
  reference, catering/breaks, maps, and output folder from available sources.
  Additional invitees are not automatically crew or presenters.
- Ask only about missing or conflicting details, including past recording dates
  or disagreement between structured fields and the description.
- For multi-day events, also resolve the current authoritative ROS.

## Resolve inputs

Use explicit attachments and the current conversation first. Ask only for
missing information or a real conflict:

- Production/show name, date(s), day labels, time zone, and output folder.
- Production type for each sheet: recording, tech check, rehearsal, or event.
- Current ROS for events, or current recording plan/brief and Episode details
  for recordings. Confirm which copy is authoritative if versions differ.
- Current crew, presenter, host, rehearsal, and tech-check calendar invitations.
- An approved call-sheet example or crew contact list. Prefer the latest sheet
  the user has edited for styling, not an older reference.
- Catering and break arrangements, optional/remote crew, and any confirmed
  exceptions to invitation times.
- Approved building and parking maps, if wanted. Never substitute web images,
  guess parking entrances, or embed another venue's directions.

If the user supplies a recording example while requesting this skill, learn its
structure without editing that recording or treating its people/calls as defaults.
Do not require a ROS, session code, or event day for an ordinary recording.

## Source precedence and privacy

1. Explicit, current user confirmations override the affected field only. Keep
   an override scoped to its date/person/session; do not spread a Friday call
   time or catering choice to every day.
2. The current ROS controls on-air windows, titles, session codes, session types,
   day assignments, and playback/transition blocks. A recording plan controls
   setup, technical checks, shooting blocks, and wrap for a recording.
3. Current invitations control crew, host, and presenter **call times**. A
   presenter call is not the on-air/shoot start. Use exact invitation values;
   never reconstruct calls from a standard buffer when the invitation exists.
4. Crew phone numbers and approved crew contact details come from the supplied
   examples/contact list when requested. Preserve those values exactly. Verify
   roles for this production; the same person can have a different role on
   another show.
5. Resolve presenter email through the GAL using names plus known invitation or
   ROS email aliases. Match the actual person, not a same-name guest account.
   Recordings may have external presenters absent from the GAL; use a supplied
   invite/contact, and mark unresolved email explicitly rather than guessing.
6. Examples provide formatting and explicitly approved reusable logistics, not
   current schedules, catering, staffing, hospital information, or availability.

Use authenticated organizational tools for calendar and GAL reads. Keep personal
contacts, meeting URLs, maps, source exports, and finished sheets in the
user-approved production location or private session workspace, never in this
skill or repository. Do not query unrelated calendars or people. Do not change
invitations, ADO items, or the ROS as a side effect of making a call sheet.

## Workflow

### 1. Read and reconcile before writing

- Read the latest saved target documents before every update. Never regenerate
  them from a previous session snapshot over new edits.
- Read all relevant ROS worksheets, including keynote details when they add a
  presenter missing from the main row. Retain source IDs verbatim; do not assume
  session codes encode a day or reuse an earlier numbering scheme.
- Include all relevant slate, transition, prerecorded, live, rehearsal, setup,
  mic/camera-check, and wrap blocks. Prerecorded presenters need no on-site call
  unless separately invited.
- Match invitations to sessions using date, normalized title, presenters, and
  actual windows/IDs together. Title changes, combined checks, and renamed
  sessions need reconciliation, not fuzzy matching alone.
- Combine repeated presenters into one row, preserving **every** distinct call.
  Keep meaningful qualifiers such as `(keynote)`, `(rehearsal)`, or `(tech check)`.
  List codes only for sessions the person actually presents; do not assign all
  codes in a combined check to every attendee.
- Determine event day(s) from the worksheet/date for each session code. Show
  `Day 1`, `Day 2`, or both as applicable, even on a tech-check sheet.
- Distinguish presenters, hosts, crew, content owners, and support attendees.
  Attending rehearsal does not automatically make someone a keynote presenter.
- Preserve optional, remote, and not-required statuses. Do not invent a numeric
  call for someone whose invitation/status only says remote or optional.

Ask about conflicts before finalizing: roster versus schedule calls, overlapping
slates/keynotes, simultaneous checks/rehearsals, missing crew calls, ambiguous
same-name GAL matches, or discrepancies between workbook copies. Report approved
overlaps without changing the calendar. Do not silently omit a conflicting row.

### 2. Assemble the shared layout

Use the section order and table schemas in the layout contract:

1. Show/production title and date.
2. Production leads, daily call/wrap summary, and catering.
3. Venue/parking, quiet-studio etiquette, and verified emergency information.
4. Combined **PRODUCTION CREW / CONTENT** roster.
5. Hosts or rehearsal support when applicable.
6. **PRESENTERS**, with event day(s) directly before session code(s) when present.
7. **SCHEDULE**, in chronological order with a dedicated session-code column
   when codes exist.
8. **PRODUCTION NOTES**.
9. Approved building and parking maps, side by side after Production Notes.

Do not include a stage/location column in presenter or schedule tables. Add:

> Refer to the Run of Show for the most up-to-date stage locations. Stage assignments may change.

For a recording with no ROS, replace this with a truthful direction to the
confirmed recording plan or production lead; never point to a nonexistent ROS.
Retain the venue address and remote connection instructions separately from
mutable stage assignments.

Do not invent an official lunch break. Ask about catering and breaks; do not
copy an old lunch row. If confirmed, state `No scheduled lunch break.` Catering
may differ between tech checks and event days. If wrap is inferred from the last
scheduled activity instead of an explicit crew booking, label that distinction.

### 3. Apply changes safely across a set

When a user edits one sheet and asks for consistency:

- Compare it with the other current sheets. Identify shared wording, roles,
  contact corrections, section structure, shading, and spacing separately from
  day-specific calls, catering, staffing, session codes, and stages.
- Confirm ambiguous behavioral changes rather than copying all values.
- Apply only approved shared changes. Preserve source-specific calls, recording
  roles, presenter roles, day/code associations, and necessary exception notes.
- Use Word's automatic table-style banding for **all data rows**, not painted
  cell fills: inserting or deleting rows must recalculate the white/light-blue
  pattern. Remove direct shading and stale conditional-row overrides that mask
  the style. Keep navy headers and leave the borderless map table unshaded.
- Save to staged copies. Check source hashes/versions before replacing existing
  sheets; if a file is open/locked or changes during work, ask the user to save
  and close it. Never kill their Word process or discard unsaved changes.

### 4. Format and validate

The helper takes prepared DOCX files; it is not a ROS/calendar ingestion tool,
does not delete columns, and never overwrites an existing file:

```powershell
& '.github\skills\production-call-sheets\scripts\Format-CallSheet.ps1' `
  -Path 'C:\Production\Drafts\Example_CallSheet.docx' `
  -OutputDirectory 'C:\Production\Formatted' `
  -ValidateWithWord
```

Resolve the script relative to this skill's location if the working directory is
elsewhere. Use `-ValidateWithWord` on Windows with Word installed. Without it,
the helper verifies package structure and styling only; explicitly report that
Word pagination and rendered map placement remain unverified. If Word is
unavailable, use another approved document renderer or ask for a manual review;
do not claim a visual/layout pass from XML checks alone.

For a shading-only repair to a user-edited sheet, add `-BandingOnly` to preserve
its existing widths, typography, spacing, page settings, and maps. The output
still goes to a new file; verify the source version before replacing an original.

Before delivery, verify:

- All required dates, blocks, presenters, crew, and repeat calls are present.
- Every call matches an invitation or scoped user confirmation; every live
  window and code/day association matches the authoritative current source.
- Recording-role and call conflicts are resolved. No example's times or event's
  contacts leaked into another production.
- Presenter phone columns and presenter/schedule stage columns are absent.
- Shared tables use the same typography, widths, headers, and alternating fills.
- On a disposable copy, insert and delete a data row and verify that Word
  recalculates the colors of the following rows without rerunning the formatter.
- No lunch break or catering arrangement was invented.
- Tables repeat headers; rows do not split; no blank/orphaned heading pages.
- Maps retain their captions/annotations and aspect ratios, share one page and
  top edge, and remain with their heading/address after Production Notes.
- Reopen the saved files. Verify final destination and content/hash after copy.

Do not auto-commit, push, email, or distribute call sheets. Deliver short links
to the finished documents plus material unresolved issues, if any.

## Invocation examples

- "Create recording call sheets using this example and the crew/presenter invites."
- "Build tech-check, rehearsal, and event-day call sheets from this ROS."
- "Use my edited first sheet to make the other call sheets consistent."
- "Apply our call-sheet style, alternating shading, and side-by-side maps."

## Maintainer checks

Run the dependency-free formatter regression tests:

```powershell
& '.github\skills\production-call-sheets\scripts\Format-CallSheet.Tests.ps1'
```

Keep fixtures synthetic. Do not bundle finished production documents, GAL
exports, phone numbers, private maps, or local OneDrive paths.
