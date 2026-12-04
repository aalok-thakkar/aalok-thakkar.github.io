// Which grants match the current view, tab, discipline and search.
import { AUDIENCES, DISC_GROUPS, DISC_LABEL, WILDCARD, WILDCARD_LABEL } from "./taxonomy.js";
import { parseISO, ymd } from "./dates.js";
import { state } from "./state.js";

export function isHackathon(grant) {
  return grant.type === "hackathon";
}

function deadlinesOf(grant) {
  return Array.isArray(grant.deadlines) ? grant.deadlines : [];
}

// No deadline on or after today: rolling, to be announced, or closed.
export function isRolling(grant) {
  const todayKey = ymd(state.today);
  return !deadlinesOf(grant).some((text) => {
    const date = parseISO(text);
    return date && ymd(date) >= todayKey;
  });
}

export function lastDeadline(grant) {
  const dates = deadlinesOf(grant).map(parseISO).filter(Boolean);
  return dates.length ? dates.reduce((a, b) => (a > b ? a : b)) : null;
}

function grantDisciplines(grant) {
  if (Array.isArray(grant.disciplines) && grant.disciplines.length) return grant.disciplines;
  return ["all"];
}

// Set of specific slugs an entry covers, with wildcards expanded.
function coveredSlugs(grant) {
  if (!grant._covered) {
    const covered = new Set();
    for (const tag of grantDisciplines(grant)) {
      if (WILDCARD[tag]) WILDCARD[tag].forEach((slug) => covered.add(slug));
      else covered.add(tag);
    }
    grant._covered = covered;
  }
  return grant._covered;
}

export function discMatchValue(grant, value) {
  if (value === "all") return true;
  const covered = coveredSlugs(grant);
  if (value.startsWith("group:")) {
    const group = DISC_GROUPS.find((x) => x.id === value.slice(6));
    return group ? group.items.some(([slug]) => covered.has(slug)) : false;
  }
  return covered.has(value);
}

export function disciplineText(grant) {
  return grantDisciplines(grant)
    .map((tag) => WILDCARD_LABEL[tag] || DISC_LABEL[tag])
    .filter(Boolean)
    .join(", ");
}

function searchText(grant) {
  if (!grant._text) {
    grant._text = [grant.name, grant.funder, grant.region, grant.amount,
      grant.description, grant.deadlineNote, disciplineText(grant)]
      .filter(Boolean).join(" ").toLowerCase();
  }
  return grant._text;
}

function queryMatch(grant) {
  if (!state.query) return true;
  const haystack = searchText(grant);
  return state.query.split(/\s+/).every((word) => haystack.includes(word));
}

export function inView(grant, view) {
  const audience = Array.isArray(grant.audience) ? grant.audience : [];
  if (view === "ug") return audience.includes("undergrads");
  return AUDIENCES.some((a) => audience.includes(a));
}

export function filterMatch(grant) {
  if (!inView(grant, state.view)) return false;
  if (!queryMatch(grant)) return false;
  if (!discMatchValue(grant, state.disc)) return false;
  const tab = state.filter;
  if (tab === "all") return true;
  if (tab === "rolling") return isRolling(grant);
  if (state.view === "ug") return grant.ugType === tab;
  if (tab === "hackathons") return isHackathon(grant);
  // Audience tabs exclude hackathons.
  if (isHackathon(grant)) return false;
  return Array.isArray(grant.audience) && grant.audience.includes(tab);
}

// Sorted [{grant, date}] for matching grants, with dates from today on
// (or all dates if includePast).
export function expandedDeadlines(includePast) {
  const items = [];
  const todayKey = ymd(state.today);
  for (const grant of state.grants) {
    if (!filterMatch(grant)) continue;
    for (const text of deadlinesOf(grant)) {
      const date = parseISO(text);
      if (!date) continue;
      if (!includePast && ymd(date) < todayKey) continue;
      items.push({ grant, date });
    }
  }
  items.sort((a, b) => ymd(a.date) - ymd(b.date));
  return items;
}

export function rollingGrants() {
  return state.grants
    .filter((grant) => filterMatch(grant))
    .filter((grant) => isRolling(grant))
    .slice()
    .sort((a, b) => a.name.localeCompare(b.name));
}

export function viewTotal(view) {
  let count = 0;
  for (const grant of state.grants) if (inView(grant, view)) count++;
  return count;
}

export function countMatching() {
  let count = 0;
  for (const grant of state.grants) if (filterMatch(grant)) count++;
  return count;
}

export function filtersActive() {
  return state.query || state.disc !== "all" || state.filter !== "all";
}

export function countFor(value) {
  let count = 0;
  for (const grant of state.grants) if (inView(grant, state.view) && discMatchValue(grant, value)) count++;
  return count;
}

export function discLabel(value) {
  if (value === "all") return "All disciplines";
  if (value.startsWith("group:")) {
    const group = DISC_GROUPS.find((x) => "group:" + x.id === value);
    return group ? group.label : "All disciplines";
  }
  return Object.prototype.hasOwnProperty.call(DISC_LABEL, value) ? DISC_LABEL[value] : "All disciplines";
}
