import { readFile, writeFile } from "node:fs/promises";
import { pathToFileURL } from "node:url";

const TOP_LEVEL_TYPES = ["Shows", "Series", "Events", "Moments", "Support requests"];
const EXCLUDED_AREA_PATHS = ["Studios\\Ops", "Studios\\Test", "Studios\\Service account"];
const PACIFIC_TIME_ZONE = "America/Los_Angeles";
const DEFAULT_REPORT_PATH = "reports/ado-wip.md";
const DEFAULT_NOTES_PATH = "reports/wip-notes.json";

const FIELDS = [
  "System.Id",
  "System.Title",
  "System.WorkItemType",
  "System.State",
  "System.AreaPath",
  "System.AssignedTo",
  "Custom.ExecutiveProducer",
  "Custom.FilmingLocation",
  "Custom.Eventstarttime",
  "Custom.Eventendtime",
  "Custom.Livestreamdateandtime",
  "Custom.Recordingstartdateandtime",
  "Custom.Recordingenddateandtime",
  "Custom.Episodepublishdate",
];

function requireEnvironment(name) {
  const value = process.env[name]?.trim();
  if (!value) {
    throw new Error(`Missing required environment variable: ${name}`);
  }
  return value;
}

function escapeWiql(value) {
  return value.replaceAll("'", "''");
}

function adoClient({ organization, project, token }) {
  const baseUrl = `https://dev.azure.com/${encodeURIComponent(organization)}/${encodeURIComponent(project)}`;
  const authorization = `Basic ${Buffer.from(`:${token}`).toString("base64")}`;

  async function request(path, options = {}) {
    const response = await fetch(`${baseUrl}${path}`, {
      ...options,
      headers: {
        Authorization: authorization,
        "Content-Type": "application/json",
        ...options.headers,
      },
    });

    if (!response.ok) {
      const detail = await response.text();
      throw new Error(`ADO request failed (${response.status} ${response.statusText}): ${detail}`);
    }

    return response.json();
  }

  async function queryIds(query) {
    const result = await request("/_apis/wit/wiql?api-version=7.1", {
      method: "POST",
      body: JSON.stringify({ query }),
    });
    return (result.workItems ?? []).map((item) => item.id);
  }

  async function getWorkItems(ids) {
    const workItems = [];
    for (let index = 0; index < ids.length; index += 200) {
      const result = await request("/_apis/wit/workitemsbatch?api-version=7.1", {
        method: "POST",
        body: JSON.stringify({
          ids: ids.slice(index, index + 200),
          fields: FIELDS,
          $expand: "Relations",
          errorPolicy: "Omit",
        }),
      });
      workItems.push(...(result.value ?? []));
    }
    return workItems;
  }

  return { getWorkItems, queryIds };
}

function identityName(value) {
  if (!value) return "";
  if (typeof value === "string") return value;
  return value.displayName ?? value.uniqueName ?? "";
}

function parseDate(value) {
  if (!value) return null;
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    throw new Error(`ADO returned an invalid date: ${value}`);
  }
  return date;
}

function formatDate(value) {
  const date = parseDate(value);
  if (!date) return "";
  return new Intl.DateTimeFormat("en-US", {
    timeZone: PACIFIC_TIME_ZONE,
    month: "numeric",
    day: "numeric",
    year: "numeric",
  }).format(date);
}

function formatDateTime(value) {
  const date = parseDate(value);
  if (!date) return "";
  return new Intl.DateTimeFormat("en-US", {
    timeZone: PACIFIC_TIME_ZONE,
    month: "numeric",
    day: "numeric",
    year: "numeric",
    hour: "numeric",
    minute: "2-digit",
    timeZoneName: "short",
  }).format(date);
}

function formatDateRange(startValue, endValue) {
  const start = formatDate(startValue);
  const end = formatDate(endValue);
  if (!start) return end;
  if (!end || start === end) return start;
  return `${start}–${end}`;
}

function planningDate(fields) {
  return (
    fields["Custom.Eventstarttime"] ??
    fields["Custom.Livestreamdateandtime"] ??
    fields["Custom.Eventendtime"] ??
    null
  );
}

function planningDateDisplay(fields) {
  const eventRange = formatDateRange(
    fields["Custom.Eventstarttime"],
    fields["Custom.Eventendtime"],
  );
  const livestream = formatDateTime(fields["Custom.Livestreamdateandtime"]);
  return [eventRange, livestream && `Livestream: ${livestream}`].filter(Boolean).join("; ") || "TBD";
}

function fiscalPeriod(value) {
  const date = parseDate(value);
  if (!date) return "Undated";

  const parts = Object.fromEntries(
    new Intl.DateTimeFormat("en-US", {
      timeZone: PACIFIC_TIME_ZONE,
      month: "numeric",
      year: "numeric",
    })
      .formatToParts(date)
      .filter((part) => part.type !== "literal")
      .map((part) => [part.type, Number(part.value)]),
  );
  const fiscalYear = parts.month >= 7 ? parts.year + 1 : parts.year;
  const quarter = Math.floor(((parts.month + 5) % 12) / 3) + 1;
  return `FY${String(fiscalYear).slice(-2)} - Q${quarter}`;
}

function normalizedType(type) {
  return {
    Shows: "Show",
    Series: "Series",
    Events: "Event",
    Moments: "Moment",
    "Support requests": "Support request",
  }[type] ?? type;
}

function displayState(state) {
  if (state === "New") return "In planning";
  return state || "TBD";
}

function markdown(value) {
  return String(value ?? "")
    .replaceAll("|", "\\|")
    .replaceAll("\r", " ")
    .replaceAll("\n", "<br>");
}

function workItemLink(organization, project, id, title) {
  const url = `https://dev.azure.com/${encodeURIComponent(organization)}/${encodeURIComponent(project)}/_workitems/edit/${id}`;
  const linkTitle = String(title ?? "")
    .replaceAll("\\", "\\\\")
    .replaceAll("[", "\\[")
    .replaceAll("]", "\\]");
  return `[${linkTitle}](${url})`;
}

function parentId(workItem) {
  const relation = (workItem.relations ?? []).find(
    (item) => item.rel === "System.LinkTypes.Hierarchy-Reverse",
  );
  const match = relation?.url?.match(/\/workItems\/(\d+)$/i);
  return match ? Number(match[1]) : null;
}

function reportNotes(notes, id) {
  const value = notes[String(id)];
  if (value === undefined) return "";
  if (typeof value !== "string") {
    throw new Error(`Note for work item ${id} must be a string`);
  }
  return value;
}

function planningRows(items, notes, organization, project) {
  return items
    .map((item) => {
      const fields = item.fields;
      const id = fields["System.Id"] ?? item.id;
      const note = reportNotes(notes, id);
      const missing = [
        !fields["Custom.ExecutiveProducer"] && "EP",
        !fields["Custom.FilmingLocation"] && "location",
        !planningDate(fields) && "relevant date",
      ].filter(Boolean);
      const gaps = missing.length ? `Missing in ADO: ${missing.join(", ")}` : "";
      const combinedNotes = [note, gaps].filter(Boolean).join(" — ");
      return {
        period: fiscalPeriod(planningDate(fields)),
        sortDate: parseDate(planningDate(fields))?.getTime() ?? Number.MAX_SAFE_INTEGER,
        cells: [
          workItemLink(organization, project, id, fields["System.Title"]),
          identityName(fields["Custom.ExecutiveProducer"]) || "TBD",
          normalizedType(fields["System.WorkItemType"]),
          planningDateDisplay(fields),
          fields["Custom.FilmingLocation"] || "TBD",
          displayState(fields["System.State"]),
          combinedNotes,
        ],
      };
    })
    .sort((left, right) => left.sortDate - right.sortDate || left.cells[0].localeCompare(right.cells[0]));
}

function productionRows(items, parents, notes, organization, project, now, reportDays) {
  const earliest = new Date(now);
  earliest.setUTCDate(earliest.getUTCDate() - 14);
  const latest = new Date(now);
  latest.setUTCDate(latest.getUTCDate() + reportDays);

  return items
    .filter((item) => {
      const fields = item.fields;
      if (fields["System.State"] === "Production") return true;
      const relevant = parseDate(
        fields["Custom.Recordingstartdateandtime"] ?? fields["Custom.Episodepublishdate"],
      );
      return relevant && relevant >= earliest && relevant <= latest;
    })
    .map((item) => {
      const fields = item.fields;
      const id = fields["System.Id"] ?? item.id;
      const parent = parents.get(parentId(item));
      const parentFields = parent?.fields ?? {};
      const parentWorkItemId = parentFields["System.Id"] ?? parent?.id;
      const parentCell = parent
        ? workItemLink(
            organization,
            project,
            parentWorkItemId,
            parentFields["System.Title"],
          )
        : "Parent not found";
      const ep =
        identityName(fields["Custom.ExecutiveProducer"]) ||
        identityName(parentFields["Custom.ExecutiveProducer"]) ||
        "TBD";
      const location =
        fields["Custom.FilmingLocation"] ||
        parentFields["Custom.FilmingLocation"] ||
        "TBD";
      const note = reportNotes(notes, id);
      const gaps = parent ? "" : "Missing parent relationship";
      return {
        sortDate:
          parseDate(fields["Custom.Recordingstartdateandtime"])?.getTime() ??
          parseDate(fields["Custom.Episodepublishdate"])?.getTime() ??
          Number.MAX_SAFE_INTEGER,
        cells: [
          parentCell,
          workItemLink(organization, project, id, fields["System.Title"]),
          ep,
          formatDateRange(
            fields["Custom.Recordingstartdateandtime"],
            fields["Custom.Recordingenddateandtime"],
          ) || "TBD",
          formatDate(fields["Custom.Episodepublishdate"]) || "TBD",
          location,
          fields["System.State"],
          [note, gaps].filter(Boolean).join(" — "),
        ],
      };
    })
    .sort((left, right) => left.sortDate - right.sortDate || left.cells[1].localeCompare(right.cells[1]));
}

function table(headers, rows) {
  const header = `| ${headers.map(markdown).join(" | ")} |`;
  const divider = `| ${headers.map(() => "---").join(" | ")} |`;
  if (!rows.length) return `${header}\n${divider}\n| ${headers.map((_, index) => (index === 0 ? "_None_" : "")).join(" | ")} |`;
  return [header, divider, ...rows.map((row) => `| ${row.cells.map(markdown).join(" | ")} |`)].join("\n");
}

export function renderReport({
  planningItems,
  productionItems,
  parentItems,
  notes = {},
  organization,
  project,
  generatedAt = new Date(),
  reportDays = 180,
}) {
  const planning = planningRows(planningItems, notes, organization, project);
  const parents = new Map(parentItems.map((item) => [item.fields["System.Id"] ?? item.id, item]));
  const production = productionRows(
    productionItems,
    parents,
    notes,
    organization,
    project,
    generatedAt,
    reportDays,
  );
  const generated = new Intl.DateTimeFormat("en-US", {
    timeZone: PACIFIC_TIME_ZONE,
    weekday: "long",
    year: "numeric",
    month: "long",
    day: "numeric",
    hour: "numeric",
    minute: "2-digit",
    timeZoneName: "short",
  }).format(generatedAt);

  const sections = [
    "# DevRel Studios Bird's Eye WIP",
    "",
    `> Automatically generated from Azure DevOps on ${generated}.`,
    ">",
    "> ADO remains the source of truth. Add persistent meeting notes in `reports/wip-notes.json`; do not edit generated tables directly.",
    "",
    "## Development & In Planning",
    "",
  ];

  const periods = [...new Set(planning.map((row) => row.period))];
  for (const period of periods) {
    sections.push(
      `### ${period}`,
      "",
      table(
        ["Project", "EP", "Type", "Relevant dates", "Location", "State", "Notes / action items"],
        planning.filter((row) => row.period === period),
      ),
      "",
    );
  }
  if (!periods.length) {
    sections.push("_No qualifying top-level projects._", "");
  }

  sections.push(
    "## In Production / Upcoming Episodes",
    "",
    table(
      ["Project", "Episode", "EP", "Recording", "Publish", "Location", "State", "Notes / action items"],
      production,
    ),
    "",
    "## Report rules",
    "",
    `- Planning includes top-level ${TOP_LEVEL_TYPES.join(", ")} work items in New or Active state.`,
    `- Production includes episodes in Production plus episodes with recording or publish dates from 14 days ago through ${reportDays} days ahead.`,
    `- Excluded area paths: ${EXCLUDED_AREA_PATHS.map((path) => `\`${path}\``).join(", ")}.`,
    "- Dates and times are displayed in Pacific Time.",
    "- Blank source fields are shown as `TBD`; the report does not guess missing information.",
    "",
  );

  return sections.join("\n");
}

async function loadNotes(path) {
  try {
    const value = JSON.parse(await readFile(path, "utf8"));
    if (!value || Array.isArray(value) || typeof value !== "object") {
      throw new Error("Notes file must contain a JSON object");
    }
    return value;
  } catch (error) {
    if (error.code === "ENOENT") return {};
    throw new Error(`Unable to read ${path}: ${error.message}`, { cause: error });
  }
}

export async function main() {
  const organization = process.env.ADO_ORGANIZATION?.trim() || "devrel";
  const project = process.env.ADO_PROJECT?.trim() || "Studios";
  const token = requireEnvironment("ADO_READ_PAT");
  const reportPath = process.env.ADO_REPORT_PATH?.trim() || DEFAULT_REPORT_PATH;
  const notesPath = process.env.ADO_NOTES_PATH?.trim() || DEFAULT_NOTES_PATH;
  const reportDays = Number.parseInt(process.env.ADO_REPORT_DAYS || "180", 10);
  if (!Number.isInteger(reportDays) || reportDays < 1) {
    throw new Error("ADO_REPORT_DAYS must be a positive integer");
  }

  const types = TOP_LEVEL_TYPES.map((type) => `'${escapeWiql(type)}'`).join(", ");
  const excludedAreas = EXCLUDED_AREA_PATHS.map(
    (path) => `[System.AreaPath] NOT UNDER '${escapeWiql(path)}'`,
  ).join(" AND ");
  const planningQuery = `
    SELECT [System.Id]
    FROM WorkItems
    WHERE [System.TeamProject] = @project
      AND [System.WorkItemType] IN (${types})
      AND [System.State] IN ('New', 'Active')
      AND ${excludedAreas}
    ORDER BY [System.ChangedDate] DESC
  `;
  const productionQuery = `
    SELECT [System.Id]
    FROM WorkItems
    WHERE [System.TeamProject] = @project
      AND [System.WorkItemType] = 'Episode'
      AND [System.State] NOT IN ('Completed', 'Cancelled')
      AND (
        [System.State] = 'Production'
        OR [Custom.Recordingstartdateandtime] >= @Today - 14
        OR [Custom.Episodepublishdate] >= @Today - 14
      )
    ORDER BY [Custom.Recordingstartdateandtime] ASC
  `;

  const client = adoClient({ organization, project, token });
  const [planningIds, productionIds, notes] = await Promise.all([
    client.queryIds(planningQuery),
    client.queryIds(productionQuery),
    loadNotes(notesPath),
  ]);
  const [planningItems, productionItems] = await Promise.all([
    client.getWorkItems(planningIds),
    client.getWorkItems(productionIds),
  ]);
  const parentIds = [...new Set(productionItems.map(parentId).filter(Boolean))];
  const parentItems = await client.getWorkItems(parentIds);
  const report = renderReport({
    planningItems,
    productionItems,
    parentItems,
    notes,
    organization,
    project,
    reportDays,
  });
  await writeFile(reportPath, report, "utf8");
  console.log(
    `Wrote ${reportPath}: ${planningItems.length} planning projects, ${productionItems.length} candidate episodes`,
  );
}

const invokedPath = process.argv[1] ? pathToFileURL(process.argv[1]).href : "";
if (import.meta.url === invokedPath) {
  main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });
}
