# Current Projects

<!-- Track what you're working on. Copilot uses this to stay relevant when you ask about priorities or next steps. -->

## Active

### Veolia caption-only delivery
- **Latest update (2026-12-09):** Approved V1 captions for [Episode 250833](https://dev.azure.com/devrel/Studios/_workitems/edit/250833) are verified in SRT, VTT, and TTML. The caption-only threaded reply draft remains unsent; [delivery child 252881](https://dev.azure.com/devrel/Studios/_workitems/edit/252881) is In review.
- **Next step:** Await separate send authorization or confirmation of sending. Preserve the Episode's pre-existing Completed state; this narrowed handoff requires no thumbnail or asset links.

### GitHub Copilot Day 2026 calendar and ADO reconciliation
- **Latest update (2026-12-08):** Outlook account visibility needs review following account setup; some accounts were reported missing. No diagnostics or corrective changes have been performed, and the cause is unverified. Recipient additions and Teams links remain pending.
- **Latest update (2026-12-07):** Reconciled and verified ten December 15 session holds against the revised ROS; removed the obsolete session hold. All nine existing session Episodes now have verified ROS live-session recording windows, without calendar call-time buffers.
- **Status:** calendar content and ADO timing aligned; all session invitations remain unsent
- **Due:** livestream December 15; resume account-access checks December 8
- **What:** Keep the revised ROS, shared-calendar templates, recipient roles, and [Event 249804](https://dev.azure.com/devrel/Studios/_workitems/edit/249804) Episodes aligned.
- **Next step:** Inspect Outlook account/profile configuration and resolve the account-visibility issue before verifying shared-mailbox Teams scheduling capability. Then finish the requested required/optional recipients and add approved Teams links. Recipient additions have not been saved; do not send without separate approval.
- **Notes:** Hybrid GHCD107-H and remote GHCD107 remain separate holds; GHCD107-H is a calendar-only label with an Event link, not a separate Episode. Do not generate Teams links using a personal account. The available Teams account menu did not establish that mailbox permissions were lost; private recipient details and invitation bodies remain outside the repository.

### .NET Conf 2026 production call sheets
- **Latest update (2026-11-06):** November 9 tech checks/keynote rehearsal sheet now uses automatic Word row banding. Insertion behavior verified in all five data tables; text, page layout, row positions, and maps preserved. Other existing sheets were not changed by this repair.
- **Status:** four Word call sheets created and refined through 2026-11-05; ready for final production review
- **Due:** tech checks November 6 and 9; livestreams November 10 and 11
- **What:** Separate sheets for Friday tech checks, Monday tech checks/keynote rehearsal, and both event days, saved in the event's Call Sheets folder.
- **Next step:** Recheck current ROS and invitations for late changes before distributing; preserve date-specific calls and confirmed overlaps.
- **Notes:** Presenter rows include ROS day/session codes and no phone column. Presenter and schedule tables omit stage locations and direct readers to the current ROS. All sheets use alternating shading and side-by-side approved maps. No official lunch break; tech-check catering is none and event-day catering remains TBD. No invitations or ADO items were changed by the call-sheet workflow.

<!-- ### Project Name
- **Status:** in progress
- **Due:** [date or "ongoing"]
- **What:** [one-line description]
- **Next step:** [what's next]
- **Notes:** [optional context] -->

### .NET Conf 2026 live-session invitation reconciliation
- **Status:** revised calendar invitations and ADO metadata verified through 2026-11-04
- **Due:** live sessions November 10 and 11
- **What:** Keep the live-session invitations, attendee roles, Teams links, body templates, and Episode production metadata aligned with the latest ROS and presenter changes.
- **Next step:** Monitor responses and reconcile any additional presenter, timing, or production-format changes against both Outlook and ADO.
- **Notes:** The first five Day 2 sessions use revised times. Episode 250564 has a new verified in-studio invitation for Daniel Roth. Day 1 Keynote Episode 250549 includes the expanded presenter and production-attendee list. Episode 250584's live session and tech check were replaced with verified Teams NDI meetings containing server-side attendees, native HTML bodies, response tracking, and unique Teams links.

### .NET Conf 2026 tech-check follow-up
- **Status:** invitation batch sent and verified on 2026-10-30; later calendar reads informed the production call sheets
- **Due:** tech checks November 6 and 9; live sessions November 10 and 11
- **What:** Combined repeat-presenter tech checks and a Monday keynote rehearsal; use current invitations rather than the original batch's day assignments/counts.
- **Next step:** Monitor responses and availability conflicts, then reconcile any new changes with the current call sheets and ROS.
- **Notes:** Call-sheet source reads showed Monday rehearsal at 2-4 PM, with an approved concurrent tech check. There is no official lunch break. Those reads were not a fresh calendar reconciliation at session wrap-up; recheck current invitations before production.

### Weekly WIP tracker automation
- **Latest update (2026-11-16):** Created the private **DevRel Studios WIP Tracker** Microsoft List, imported and verified 16 active ADO projects, configured four public views, and created two validated shared ADO queries. The Power Automate draft now has a daily 6:00 AM Pacific trigger and the active-project query connected through Microsoft Entra ID in the approved Default Environment.
- **Status:** in progress — tracker foundation complete; synchronization flow under construction
- **Due:** ongoing
- **What:** Replace the recurring OneNote WIP table with a Microsoft List synchronized one way from top-level Studios ADO projects while preserving manual meeting fields.
- **Next step:** Finish the SharePoint upsert loop, cleanup/archive logic, Episode date enrichment, view filters, and end-to-end validation.
- **Notes:** Match on ADO ID, never title. Automation owns source metadata only and must never overwrite Health, Roadblock, Decision Needed, Next Action, Action Owner, Action Due Date, or Meeting Notes. Inactive projects are archived, not deleted. Draft OneNote preview skill: [`skills/wip-onenote-update/`](../skills/wip-onenote-update/).

## On Hold

## Recently Completed

### Fabric final-file delivery
- **Latest update (2026-12-09):** Completed Sitecore [250834](https://dev.azure.com/devrel/Studios/_workitems/edit/250834) V1/r1 delivery and [delivery child 253163](https://dev.azure.com/devrel/Studios/_workitems/edit/253163). Verified full-track human caption approval, three Episode caption attachments, the sent email with captions and final thumbnail, the Fabric Teams notice, and the Episode discussion copy with both required mentions.
- **Workflow update:** The [Fabric delivery skill](../.github/skills/fabric-delivery/SKILL.md) now requires one verified, deduplicated Fabric Teams delivery notice after verified email sending for both supported shows. Sending still needs separate authorization; delivery completion does not assert publication.
- **Latest update (2026-12-04):** Completed the Bosch [250832](https://dev.azure.com/devrel/Studios/_workitems/edit/250832) V1/r3 delivery and the RBC [249904](https://dev.azure.com/devrel/Studios/_workitems/edit/249904) V2/r3 delivery. Both Episodes and their delivery children, [252878](https://dev.azure.com/devrel/Studios/_workitems/edit/252878) and [252791](https://dev.azure.com/devrel/Studios/_workitems/edit/252791), are Completed.
- **Result:** Full-track human approval and all three Episode caption attachments verified for each package. Actual sent emails and all five attachments per email (VTT/SRT/TTML and both thumbnails) verified; copied the sent email bodies into Episode discussion with real requesting-user and Sara mentions.
- **Notes:** No publishing or unrelated production-task closure. The [Fabric delivery skill](../.github/skills/fabric-delivery/SKILL.md) retains the approved paragraph/link-block formatting for this workspace. Production files, mailbox identifiers, and detailed delivery evidence remain outside the repository.

### Reusable production call-sheet skill
- **Latest update (2026-11-06):** Native table-style banding now adjusts after row insertions/deletions. Added a shading-only repair mode that preserves user layout; Word regression tests verify insertion, deletion, saving, and reopening.
- **Completed:** 2026-11-05
- **What:** Added [production-call-sheets](../.github/skills/production-call-sheets/SKILL.md) for recordings, tech checks, rehearsals, and event days, including an ADO Episode-ID starting prompt.
- **Result:** Shared layout, source-reconciliation rules, safe formatting helper, and synthetic regression tests. Word validation passed for recording/event fixtures and private copies of the rehearsal/livestream sheets; original production documents were not changed by skill testing.
- **Usage:** Start with an Episode ID or production sources; the workflow checks invitations and approved references, then asks only for missing or conflicting information. Contacts, maps, and finished call sheets stay outside the skill.

### .NET Conf 2026 Day 2 calendar placeholders
- **Completed:** 2026-10-28
- **What:** Created and verified all 15 currently qualifying attendee-free DRStudios calendar placeholders from the latest Day 2 ROS for November 11, 2026.
- **Result:** A 2026-10-28 reconciliation of all 32 Day 1 and Day 2 appointments passed with zero mismatches. All 32 ADO Episodes have verified Live production mode, filming location, generic Stage A for In Studio sessions, Teams NDI settings for remote sessions, UTC recording windows derived from the ROS live times, Kaitlin McKinnon as Associate Producer, Matt Scholz as Technical Director, and Chris Sfanos as Content Owner. Session 202 uses the revised title; Sessions 203 and 206 use In Studio templates and 30-minute buffers; Session 207 uses Teams NDI for both presenters and links to Episode 250576. The `.NET and Azure` invitations link to Episodes 251430 and 251431.

### .NET Conf 2026 Day 1 calendar placeholders
- **Completed:** 2026-10-27
- **What:** Created 17 attendee-free DRStudios calendar placeholders from the Day 1 ROS and mapped Sessions 101-117 to their ADO Episodes.
- **Result:** Full In Studio and Teams NDI bodies use Aptos, 10pt DRStudios contact text, non-bold blue headers, zero-gap bullets, correct Building 25 locations, and no embedded images or attachments.
- **Follow-up:** Reuse the updated [`skills/live-show-calendar/`](../skills/live-show-calendar/) workflow and visually spot-check one invite per template type.
