# Automated ADO WIP Report

The [Bird's Eye WIP report](./ado-wip.md) is regenerated from the DevRel Studios Azure
DevOps project every Thursday. It can also be refreshed manually from GitHub Actions.

## One-time setup

### 1. Create a read-only ADO token

1. Sign in to Azure DevOps and open **User settings > Personal access tokens**.
2. Select **New Token**.
3. Name it `GitHub WIP report`.
4. Select the `devrel` organization.
5. Choose the shortest practical expiration period allowed by team policy.
6. Under **Scopes**, choose **Custom defined**, then enable only
   **Work Items > Read**.
7. Create the token and copy it immediately. Azure DevOps will not display it again.

### 2. Save the token in GitHub

1. Open this repository on GitHub.
2. Select **Settings > Secrets and variables > Actions**.
3. Select **New repository secret**.
4. Enter `ADO_READ_PAT` as the name.
5. Paste the token as the secret, then select **Add secret**.

The token is encrypted by GitHub and is supplied only to the report workflow. Never put
the token in a file, issue, chat message, workflow input, or report.

### 3. Run the first refresh

1. Open the repository's **Actions** tab.
2. Select **Update ADO WIP report**.
3. Select **Run workflow**, then **Run workflow** again.
4. When the run finishes, open [ado-wip.md](./ado-wip.md).

The workflow runs at 14:00 UTC every Thursday, which is 6:00 AM Pacific Standard Time or
7:00 AM Pacific Daylight Time.

## Persistent meeting notes

The generated tables are replaced on each refresh. To preserve meeting notes, add them
to [wip-notes.json](./wip-notes.json), using the ADO work-item ID as the key:

```json
{
  "230864": "Confirm the final recording schedule.",
  "182227": "Waiting for the guest list."
}
```

Notes may be attached to a top-level project ID or an Episode ID. Keep the file as one
JSON object with quoted IDs and text values. The next workflow run inserts those notes
into the report.

## What the report includes

- **Development & In Planning:** top-level Shows, Series, Events, Moments, and Support
  requests in `New` or `Active`.
- **In Production / Upcoming Episodes:** Episodes in `Production`, plus open Episodes
  with recording or publish dates from the previous 14 days through 180 days ahead.
- Executive producer, relevant dates, filming location, state, publish dates, ADO links,
  data gaps, and persistent meeting notes.

The workflow only reads ADO. It does not change work items.

## Token renewal

When the token expires, the workflow will fail with an authentication error. Create a
new token with the same **Work Items > Read** scope and replace the `ADO_READ_PAT`
repository secret. No workflow or report changes are required.
