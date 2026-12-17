---
name: fabric-delivery
description: >
  Use when the user asks for the Fabric delivery skill, says "run Fabric
  delivery", or confirms an approved final file for a Fabric ADO Episode
  or requests final file delivery for Fabric Tech Talk Fridays or Fabric
  Executive Insights. Resolve the approved Frame.io asset, obtain and proofread
  captions, require actual media verification, attach VTT/SRT/TTML to the
  Episode, track the handoff in ADO, and save an unsent delivery email with
  caption and thumbnail attachments in the requesting user's own mailbox.
  After verified sending, post the email to the Episode discussion with user
  and Sara Finkelstein mentions and notify the Fabric Teams chat. Complete
  final deliveries; keep explicitly requested provisional handoffs on Hold
  pending customer final approval.
---

# Fabric Delivery

This is a user-triggered Copilot workflow, not an unattended service. A saved
checklist does not establish that Frame.io, transcription, audio review, or
mailbox drafting is available. Verify capabilities when executing.

## Starting request and scope

> The final file is approved for ADO [Episode ID]. Prepare the Fabric delivery.

Or explicitly invoke the skill:

> Use the Fabric delivery skill for ADO [Episode ID] - the final file is approved.

The user must explicitly approve the final file before delivery execution,
except for the explicitly requested provisional handoff below.
If the request is only to plan, explain, or configure the workflow, do not
create Episode delivery items, upload captions, or draft a real email.

Supported shows and their persistent show-level checklists:

| Show | Parent ADO item | Delivery checklist |
|------|-----------------|--------------------|
| Fabric Tech Talk Fridays FY27 | [236193](https://dev.azure.com/devrel/Studios/_workitems/edit/236193) | [252787](https://dev.azure.com/devrel/Studios/_workitems/edit/252787) |
| Fabric Executive Insights FY27 | [236171](https://dev.azure.com/devrel/Studios/_workitems/edit/236171) | [252788](https://dev.azure.com/devrel/Studios/_workitems/edit/252788) |

Use organization `devrel`, project `Studios`. Verify current parentage rather
than inferring membership from a title containing "Fabric". Ask before expanding
to another show or fiscal-year parent.

### Provisional delivery only when explicitly requested

- Confirm the exact version the user wants packaged provisionally. Approval
  for packaging or caption QA is not customer final approval. Do not infer a
  provisional request merely because customer feedback is missing.
- Keep every asset, caption/media-QA, attachment, mailbox, and sent-message
  verification requirement. Sending still needs explicit authorization.
- Use subject `Provisional delivery | ADO [Episode ID] | [Episode name]`.
  Replace the template's approval sentence with `This is a provisional
  delivery for [linked ADO Episode ID - Episode name].` Add a separate paragraph:
  `These files are provisional. Please use them only if and when the customer
  provides final approval. Do not use or publish these files before that
  approval is received.` Do not retain contradictory claims of final approval.
- After verified sending, copy the actual conditional email into Episode
  discussion with both required mentions and post/read back the Fabric Teams
  notice with the same restriction. Record customer approval as pending,
  preserve the Episode's current state, and keep the delivery child on `Hold`;
  skip automatic completion even when email and Teams posting succeed.
- Resume only when customer final approval is verified and the user requests
  closure. Confirm it covers the same asset/caption revision; changed media
  requires renewed QA. Reuse existing sent-message, comment, and Teams records
  rather than repeating successful notifications.

## 1. Resolve the Episode and delivery tracking

1. Read the supplied work item, fields, relations, and relevant approval
   comments. Confirm its ID, title, type, project, and supported parent show.
   If the ID identifies a production task rather than an Episode, resolve its
   parent and confirm the intended Episode before writing.
2. Read the Episode's existing General children. Reuse a matching
   `Final file delivery` child; do not create duplicates on retries. Ask if
   multiple delivery items make ownership ambiguous.
3. If none exists, create one **General** child titled `Final file delivery`
   directly under the Episode. Inherit the Episode's area and iteration paths;
   do not move it to `Studios\Ops` or parent it under the show checklist.
4. Use this child for the approval reference, approved asset/version, links,
   caption filenames, QA evidence, blockers, and saved draft identifier.
   Update its description/checklist without discarding user edits. Use the
   current revision for optimistic concurrency when updating.

Keep the show-level checklists as reusable instructions. Do not duplicate or
complete existing Editing, Uploading, Publishing, Shorts, or Thumbnails tasks,
change show states, or assign owners/deadlines without instruction. Change the
Episode state only at the verified post-send completion step below.

## 2. Find the exact approved final file in Frame.io

- Start with the Episode's `Custom.FrameIO`, description, links, and relevant
  linked Editing/Uploading items. Use the parent show's Frame.io location only
  if the Episode lacks a direct asset link.
- In the authenticated Frame.io project, search for the exact Episode ADO
  number. Confirm against the Episode title and approval/version evidence.
  The newest upload, a filename containing "final", or a project-level review
  link alone is not proof of the approved asset.
- Record the asset/version ID or other stable version identifier, filename,
  duration, and asset-specific link. Resolve conflicting approval evidence or
  multiple plausible files with the user.
- Access the approved video/audio and its transcript through available approved
  tools. If Frame.io access, download, or transcript export is unavailable, ask
  for the approved video and timecoded transcript export. Do not bypass sign-in,
  permissions, or download restrictions.
- Never upload project media to an unapproved external transcription service.
  Use an available approved organizational/local transcription capability if
  captions do not exist. If none is available, report the blocker and request
  a transcript export or approved transcription route; never invent captions.

## 3. Proofread and verify against the media

Load and follow [transcript-proofread](../transcript-proofread/SKILL.md).
Reuse its glossary, parser, correction, cleaning, and conversion helpers.
Do not duplicate that implementation or invoke metadata/YouTube publishing
workflows as a side effect.

1. Ensure the source captions belong to the exact approved edit, not a prior
   review cut. Read and proofread every cue, prioritizing Fabric/product names,
   names confirmed from authoritative sources, spelling, and light punctuation.
   Preserve spoken meaning and filler words. Ask about ambiguous wording.
2. Verify the **entire caption track against the actual approved audio/video**
   using a capability that can genuinely inspect the media, or obtain a human
   full-pass verification of that exact asset and caption revision. Record the
   method, coverage, date, and unresolved issues. Text-only review, identical
   output formats, or spot checks are not a full media pass.
3. Check missing/extra speech, repeated or garbled cues, incorrect names and
   technical terms, synchronization, drift, truncation, and readability.
   Inspect opening, transitions, and ending as part of the full pass. Confirm
   timestamps are valid, chronological, have positive duration, and fit within
   the actual media duration. Resolve unintended overlaps and missing speech;
   silence is not a caption gap that needs invented text.
4. Flag audible/visible file defects encountered (for example audio dropouts,
   missing sections, or a wrong edit) with timestamps. Do not silently fix or
   replace an approved video. A material video defect requires the user to
   resolve or reconfirm approval before proceeding.
5. Caption edits affecting timing/content must be rechecked against the media.
   If audio/video review is unavailable, record **Media QA blocked**, identify
   what is missing, and stop before final attachment/draft delivery. Do not
   describe text-proofread captions as video-verified or error-free.

Keep source media, transcripts, QA notes, and deliverables in the user-approved
production location or private session files, not in this repository.

## 4. Generate the synchronized caption package

Default to English **VTT, SRT, and TTML**. Confirm if the actual audio language
differs. Generate other caption formats only if requested and supported by a
validated converter; renaming an extension does not convert a caption file.

- Produce one corrected, clean master with no rolling duplicates or inline
  word-timing tags. Preserve legitimate multi-line cues.
- Generate all three formats from that master with the existing
  `convert_transcript.py` helper. Its validation must succeed with matching
  cue counts, timestamps, and text across outputs. This does not replace
  media QA.
- Use a common filename stem containing the Episode ID, approved asset
  version, language, and caption revision, for example
  `ADO-123456_final-v3_en_caps-r1.vtt`, plus `.srt` and `.ttml`.
  Do not overwrite another approved asset/caption revision.
- Record the final filenames and file hashes in private delivery records
  for retry/content checks. Recheck any changed caption content against the
  approved media before treating a new caption revision as verified.

## 5. Attach the captions to the Episode

The user's delivery approval authorizes these caption attachments, not email
sending or publishing. Verify the target is the resolved Studios Episode.

Use the transcript-proofread ADO attachment helper or available authenticated
ADO attachment tools. If the helper's Azure CLI authentication is unavailable,
follow its authentication guidance; never request or embed a PAT.

- Attach the actual VTT, SRT, and TTML files to the **Episode**, not just the
  General tracking child.
- Inspect existing attachments before a retry. The existing helper skips
  duplicate filenames; a filename match alone is insufficient. Verify matching
  content, downloading for a hash comparison when necessary. Reuse verified
  matches; use a new caption revision filename for different content. Preserve
  prior attachments rather than deleting them.
- Read back Episode attachment relations and verify all three expected files
  are linked and retrievable with the expected content. On partial failure,
  report exactly which files succeeded and resume only missing work.

## 6. Resolve delivery links and email recipients

Resolve links from the Episode's fields, description, attachments, and relevant
linked production items:

- **Final video:** the exact approved video asset, not a raw recording,
  earlier cut, expiring download token, or generic project folder.
- **Thumbnail:** the actual thumbnail file for this Episode, not an unrelated
  show graphic or generic Figma/project folder. Retrieve the actual final
  thumbnail file(s) for email attachment, preserving the original filenames
  and formats. A thumbnail link alone does not satisfy delivery.
- **Social video:** include the actual social clip file link(s) if listed in
  ADO or relevant linked Shorts/Editing items. A Shorts toggle is not a file.
  Otherwise record `No social video file listed in ADO` in delivery tracking
  and omit the social-video line from the email; do not claim no clip exists.

Validate link targets against the intended assets. Ask about missing/conflicting
required video or thumbnail links, or unavailable thumbnail file downloads,
before preparing a ready-for-review draft.
Do not change sharing permissions. If recipient access cannot be established,
report it explicitly rather than claiming the links work for everyone.

Resolve these To recipients from the organizational directory at execution:

- Terence O'Shea
- Swetha Mannepalli
- Alyssa Phillips (ITalent Corporation)
- Sara Finkelstein

CC the requesting user, resolving their actual mailbox identity. Confirm
ambiguous directory matches, especially Alyssa's vendor identity; never
guess aliases or infer addresses from names. Keep resolved addresses out of
the skill and repository.

## 7. Save an unsent draft in the requesting user's mailbox

Use an authenticated mail capability or approved Outlook UI to create the
draft in **the requesting user's own Outlook mailbox**, with that user's
verified email address as From. Do not use `drstudios@microsoft.com` or send
on its behalf. Check draft and file-attachment support before writing.
Do not use a send-only operation.

Use this body wording, substituting only verified values. Make the combined
`ADO [Episode ID] - [Episode name]` text a hyperlink to the Episode:

```text
Subject: Final files ready | ADO [Episode ID] | [Episode name]

Hi Terence, Swetha, Alyssa, and Sara,

This final version has been approved and is here for delivery for [ADO Episode ID - Episode name, linked to the Episode].

Caption files are attached (VTT, SRT, TTML) to this email, along with thumbnail files.

Final file: [final video file link]
Thumbnail: [Thumbnail file link]
LinkedIn thumbnail: [LinkedIn thumbnail file link]

Thank you,
[Approved sender signature]
```

Keep the greeting, approval sentence, attachment sentence, link block, and
closing in separate paragraphs. In HTML, use paragraph elements for these
sections and line breaks between the labeled links. Include the LinkedIn
thumbnail line only when that asset is available. If an actual social video
link is listed, add `Social video: [Social file link(s)]` to the link block;
otherwise omit that line rather than adding a missing-file notice.

Attach the actual three caption files **and the final thumbnail file(s)**;
links alone do not satisfy this requirement. Use the same verified caption
bytes as the Episode attachments and verify thumbnail bytes against the
resolved final thumbnail assets. Missing thumbnail attachments block a
ready-for-review draft. Use the user's approved signature if available;
do not invent one.

Before creating another draft on retry, check the tracking child's draft ID
and matching Episode/version drafts. Preserve user edits; ask before replacing
a user-edited draft or when multiple candidates exist. A changed approved
asset invalidates the previous QA/package; regenerate and reverify before
updating the draft.

Reopen/read back the persisted draft to verify the user's owning mailbox and
From address, unsent
status, To/CC identities, subject, Episode ID/title, all required body links,
all three readable caption attachments, and every intended thumbnail
attachment with matching filenames/content.

If draft creation or attachment verification fails, report **Draft blocked**
and keep tracking incomplete. Offer a local draft file only with user agreement
and label it as a fallback, not a saved Outlook draft.

**Never send the email, publish the video, or update YouTube captions without
a separate explicit instruction.** The configured post-send step below
authorizes Episode completion only after verified sending and discussion posting.
The post-send workflow also includes the verified Fabric Teams notice below.

## 8. Record and report draft readiness

- Record verified outcomes and any blocker in the Episode's delivery child.
  Use `In progress` while executing, `Hold` for a blocker, and `In review`
  only after the package and unsent draft are verified. Preserve completed
  history; ask before reopening an already completed delivery.
- A ready draft is not proof of sending or completed delivery. Do not mark
  the delivery child `Completed` at the drafting stage.
- Return the Episode and tracking-item links, approved asset/version, caption
  filenames, media-QA status, and saved draft link/ID. Explicitly say **not sent**.
- Keep any confirmation comments concise and outcome-focused. Do not include
  internal reasoning, approval history, or API verification details in tagged
  stakeholder notifications. Do not send notifications merely to report setup.

## 9. After sending, post the email, notify Teams, and complete the Episode

This step is authorized for both supported shows once the delivery email has
actually been sent, including the Teams delivery notice. It does not authorize
sending a draft. If the user sends
the draft themselves, resume when they report it sent; this workflow does not
monitor the mailbox in the background.

1. Retrieve the actual sent message from the user's mailbox or other verifiable
   sent-message evidence. Match its Episode, approved asset/version, sender,
   recipients, links, and caption/thumbnail attachments to the verified package.
   Record its stable message identifier and sent timestamp in the delivery
   tracking child. Use the actual sent body, including any user edits, not
   the original draft template. A saved draft, send-button click, or queued
   send request is not sufficient. If sending or the delivery contents cannot
   be verified, report the blocker and do not post a sent confirmation or
   complete the Episode.
2. Resolve the requesting user and Sara Finkelstein to their actual **ADO
   identities**. Add one comment to the **Episode discussion**, not merely its
   delivery child, containing real ADO @mentions for both, the sent email's
   subject, sent time, delivery body with asset links, and caption/thumbnail
   attachment filenames. Include a sent-message link when available; the link
   alone is not a copy of the email. Exclude unrelated quoted email threads.
   Do not add internal reasoning or verification details to the tagged comment.
3. Use supported ADO mention markup or the authenticated ADO UI mention picker,
   not plain-text names masquerading as tags. Read back the saved comment and
   verify both identity mentions and the email content. If mentions cannot be
   created/verified, report the blocker and leave the Episode uncompleted.
   Record the comment ID and sent-message ID in the delivery child. On retry,
   check these records and existing Episode discussion to avoid duplicate
   comments or notifications for the same sent message.
4. Resolve the group chat named **Fabric Video Series (Tech Talk Fridays +
   Fabric Executive Insights)** using the requesting user's authenticated
   Teams capability. Verify the current chat topic and identity; do not guess
   a chat ID, substitute a channel, or post to a similarly named chat. Ask if
   multiple chats match. Post one concise delivery notice identifying the
   Episode ID/title and confirming the delivery email was sent with captions
   and thumbnail attachments. Include the Episode, approved final video, and
   available final thumbnail links from the verified sent email. Honor any
   user-approved narrower scope; do not add omitted assets or unrelated links.
   Do not claim publication, reattach media, or tag people unless requested.
5. Read back the saved Teams message and verify the intended chat, Episode,
   links, and sent-delivery wording. Record the chat identity, message ID/link,
   and sent-message ID in the delivery child. Before posting on retry, inspect
   these records and existing chat messages for the same Episode/version and
   sent email; reuse a verified notice rather than posting duplicates.
   If chat access, posting, or read-back verification fails, report the exact
   blocker and retain successful email/discussion work. Keep delivery tracking
   incomplete and retry only the missing Teams step; never resend the email
   merely to retry a notification.
6. For a provisional handoff with customer final approval pending, retain the
   Episode state and delivery `Hold` as described above; do not perform the
   completion transitions below. Otherwise, only after the discussion comment
   and Teams notice succeed, re-read the Episode and verify
   its current state/revision and the supported `Completed` transition.
   Update `System.State` to **`Completed`** with a revision test and read back
   the persisted state. Do not reopen an already completed Episode, overwrite
   concurrent changes, bypass workflow rules, or manually close unrelated
   production children. If completion fails, retain the successful comment,
   report the exact partial outcome, and retry only the incomplete step.
7. Record the verified post-send outcome in the delivery child and mark it
   `Completed` only after all post-send steps succeed. Report the Episode link,
   discussion comment link/ID, Teams message link/ID, and verified `Completed` state.
   A completed delivery handoff does not assert the video has been published.

## Setup versus execution acceptance

Configuration is complete when this skill and the two show checklists persist
with the intended hierarchy. A real Episode run is complete only when media QA,
all three Episode caption attachments, and the saved unsent draft in the
requesting user's mailbox with the same three caption attachments and final
thumbnail file(s) have each been verified. Report untested integrations and
partial results honestly. Post-send closure is complete only after the actual
sent email, Episode discussion copy with both mentions, and persisted Episode
`Completed` state have also been verified, together with the saved Fabric Teams
delivery notice and completed delivery child. A failed Teams notice does not
reopen an already completed Episode; record and resolve the remaining delivery
step without discarding completed history.
An explicitly requested provisional handoff is verified when the same package,
sent email, Episode discussion and Teams notice are verified with consistent
conditional-use wording, while customer approval remains pending and delivery
tracking stays on `Hold`; it is not final delivery completion.
