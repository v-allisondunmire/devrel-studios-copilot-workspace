# Call-sheet layout contract

Use this design for event, rehearsal, tech-check, and recording sheets. Content
changes by production; do not hard-code a crew roster or a show calendar.

## Page and text

- Editable DOCX, US Letter portrait, 0.5-inch margins, 7.5-inch usable width.
- Calibri; section headings 12 pt, bold, dark blue `14547A`.
- Production/date subtitle 10 pt, bold. Body/notes 8.5-9 pt; table text 8 pt.
- Compact, consistent paragraph spacing. Keep headings with their following
  content, but do not keep an entire long table on one page.
- Optional footer: production name, internal-production-use label, page number.
- State the confirmed time zone. Use the actual date's PST/PDT or the applicable
  local abbreviation; never hard-code a UTC offset year-round.

## Tables

- Full width: 10,800 twips (7.5 inches); fixed layout; top-aligned cells.
- Header: `14547A`, bold white text. Repeat headers on subsequent pages.
- First data row: `FFFFFF`; second: `F0F5F8`; alternate for every subsequent row.
  Restart the pattern after each header. Do not shade maps as a roster table.
- Use the native Word table style in [table-banding.xml](table-banding.xml),
  with Header Row and Banded Rows enabled and a one-row band size. Remove direct
  table/row/cell shading and stale conditional-row flags so adding or deleting
  rows automatically recalculates the stripes; never paint individual rows.
- Thin gray `CBD5DF` borders. Small uniform cell padding.
- Rows cannot break across pages. Allow natural table pagination.
- Preserve hyperlinks, emphasis, values, names, time-zone labels, and annotation
  content when changing formatting.

### Standard schemas and widths

Widths below are twips and sum to 10,800. Do not add a generic stage/location
column to either presenters or schedule.

| Section | Columns | Widths |
|---|---|---|
| Daily summary | Production leads; Daily call / wrap; Catering | 4000, 3500, 3300 |
| Logistics | Location & parking; Studio etiquette; Emergency information | 4000, 3500, 3300 |
| Production crew / content | Position; Name; Phone; Email; Call time (time zone) | 2500, 1700, 1700, 2560, 2340 |
| Hosts/support (optional) | Name; Role; Email; Call time (time zone) | 2300, 2300, 3700, 2500 |
| Event presenters | Name; Session day(s); Session code(s); Email; Call time (time zone) | 2376, 1296, 1944, 3564, 1620 |
| Event schedule | Time (time zone); Session code(s); Session / activity; Presenters / hosts; Type | 1944, 1056, 3912, 2592, 1296 |
| Recording presenters | Name; Role; Email; Call time (time zone) | 2300, 2300, 3700, 2500 |
| Recording schedule | Time (time zone); Action | 2400, 8400 |

Use the recording schema when no event day/session codes exist. Include roles
from the current recording brief/example. If a recording has real ROS codes or
multiple event days, use the event schema; never invent codes from Episode IDs.
An Episode reference belongs in the recording action/title when supplied.

For hosts/support, an approved existing `Phone` column may replace `Role`:
widths 2300, 2100, 3900, 2500. Presenter tables never have a phone column.
The formatter also accepts the older `GAL phone` header for crew/hosts without
changing its text; it does not permit that column in the presenter roster.
If no role is supplied, use `Name; Email; Call time (time zone)` with widths
3000, 4800, 3000 instead of inventing a role or retaining empty contact columns.
If combining a host and presenter roster for a recording, keep it under
**PRESENTERS** and retain each person's role.

For a new production, adapt emergency information to the confirmed venue.
Verify any hospital/contact details being carried forward. Do not replace
current recording roles with roles from a prior livestream.

## Call-time cells

- Preserve all calls, not just the earliest. One presenter per row.
- Use concise times, with meaningful qualifiers where needed:
  `7:30 AM (keynote)` then `9:00 AM` on another line.
- Preserve `Remote`, `Optional`, and `Not required` as supported by sources.
- Presenters with sessions on both event days show both day labels. Session
  codes must reflect only their own sessions, not all sessions in a group check.

## Production Notes

Add the stage-source note once:

> Refer to the Run of Show for the most up-to-date stage locations. Stage assignments may change.

For recordings without a ROS:

> Confirm the latest stage assignment with the production lead before the recording.

Include only operationally useful notes: confirmed break/catering arrangements,
approved overlaps, remote-join instructions, and production contact. Preserve
critical exceptions without filling the document with generation/source logs.
Do not reproduce long Teams join URLs in narrow table cells; direct remote
presenters to their specific invitation.

## Maps

- Use only supplied/approved venue maps. Keep private maps outside the repository.
- Place **BUILDING & PARKING MAPS**, the venue/address, then a borderless
  two-column table after Production Notes.
- Two equal 5,400-twip columns; captions and inline images in the same row.
  Top-align both cells. Keep this row together.
- Maximum image width 3.5 inches (3,200,400 EMU); preserve aspect ratio and
  existing parking arrows/labels. Do not stretch, crop, or drop annotations.
- Keep the heading/address with the map row. If insufficient space remains, move
  the whole block to the next page rather than orphaning the heading.
- Validate the saved Word layout: both images on the same page, matching top
  coordinates within 3 pt, right map to the right of the left map.
- If only one map is supplied, use one map without inventing a second; tell the
  user which map is missing. Omit the block if maps were not requested/provided.
