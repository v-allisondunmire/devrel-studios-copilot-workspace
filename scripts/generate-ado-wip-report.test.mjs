import test from "node:test";
import assert from "node:assert/strict";

import { renderReport } from "./generate-ado-wip-report.mjs";

function item(id, fields, relations = []) {
  return { id, fields: { "System.Id": id, ...fields }, relations };
}

test("renders planning projects by fiscal quarter and preserves notes", () => {
  const report = renderReport({
    organization: "devrel",
    project: "Studios",
    generatedAt: new Date("2026-10-21T20:00:00Z"),
    planningItems: [
      item(101, {
        "System.Title": "Autumn Event",
        "System.WorkItemType": "Events",
        "System.State": "New",
        "Custom.ExecutiveProducer": { displayName: "Alex Producer" },
        "Custom.FilmingLocation": "Studio",
        "Custom.Eventstarttime": "2026-10-24T17:00:00Z",
      }),
    ],
    productionItems: [],
    parentItems: [],
    notes: { 101: "Confirm Stage A." },
  });

  assert.match(report, /### FY27 - Q2/);
  assert.match(report, /\[Autumn Event\]\(https:\/\/dev\.azure\.com\/devrel\/Studios\/_workitems\/edit\/101\)/);
  assert.match(report, /Alex Producer/);
  assert.match(report, /In planning/);
  assert.match(report, /Confirm Stage A\./);
});

test("renders production episodes with parent and inherited metadata", () => {
  const parent = item(200, {
    "System.Title": "Weekly Show",
    "System.WorkItemType": "Shows",
    "System.State": "Active",
    "Custom.ExecutiveProducer": "Taylor Producer",
    "Custom.FilmingLocation": "StreamYard",
  });
  const episode = item(
    201,
    {
      "System.Title": "Episode 12",
      "System.WorkItemType": "Episode",
      "System.State": "Production",
      "Custom.Recordingstartdateandtime": "2026-10-23T17:00:00Z",
      "Custom.Recordingenddateandtime": "2026-10-23T18:00:00Z",
      "Custom.Episodepublishdate": "2026-11-01T20:00:00Z",
    },
    [
      {
        rel: "System.LinkTypes.Hierarchy-Reverse",
        url: "https://dev.azure.com/devrel/_apis/wit/workItems/200",
      },
    ],
  );

  const report = renderReport({
    organization: "devrel",
    project: "Studios",
    generatedAt: new Date("2026-10-21T20:00:00Z"),
    planningItems: [],
    productionItems: [episode],
    parentItems: [parent],
  });

  assert.match(report, /\[Weekly Show\].*|\[Episode 12\]/);
  assert.match(report, /Taylor Producer/);
  assert.match(report, /StreamYard/);
  assert.match(report, /10\/23\/2026/);
  assert.match(report, /11\/1\/2026/);
});

test("escapes Markdown table content and reports missing ADO fields", () => {
  const report = renderReport({
    organization: "devrel",
    project: "Studios",
    generatedAt: new Date("2026-10-21T20:00:00Z"),
    planningItems: [
      item(301, {
        "System.Title": "A | B",
        "System.WorkItemType": "Series",
        "System.State": "Active",
      }),
    ],
    productionItems: [],
    parentItems: [],
  });

  assert.match(report, /A \\\\?\| B/);
  assert.match(report, /Missing in ADO: EP, location, relevant date/);
  assert.match(report, /### Undated/);
});
