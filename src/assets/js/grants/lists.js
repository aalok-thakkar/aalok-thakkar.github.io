// The deadline lists (this month, upcoming, rolling), their cards, and the
// result summary.
import { AUDIENCE_LABEL, PAGE, UG_TYPE_LABEL, VIEWS } from "./taxonomy.js";
import { formatLong, ymd } from "./dates.js";
import { escapeHTML, safeURL } from "./html.js";
import {
  countMatching, disciplineText, expandedDeadlines, filtersActive, lastDeadline, rollingGrants, viewTotal,
} from "./filters.js";
import { renderCalendar } from "./calendar.js";
import { state } from "./state.js";

const DAY_MS = 86400000;
const NO_FIXED_DATE = '<p class="grants-empty">These grants have no fixed date. See the list below.</p>';

function daysUntil(date) {
  return Math.round((date - state.today) / DAY_MS);
}

function relativeLabel(date) {
  const n = daysUntil(date);
  if (n < 0) return { text: "closed", cls: "is-closed" };
  if (n === 0) return { text: "today", cls: "is-soon" };
  if (n === 1) return { text: "tomorrow", cls: "is-soon" };
  if (n <= 7) return { text: `in ${n} days`, cls: "is-soon" };
  if (n <= 60) return { text: `in ${n} days`, cls: "" };
  return null;
}

function deadlineHTML(date) {
  if (!date) return '<span class="grant-deadline grant-rolling">no fixed date</span>';
  if (daysUntil(date) < 0) return `<span class="grant-deadline grant-rolling">closed ${formatLong(date)}</span>`;
  const rel = relativeLabel(date);
  const badge = rel ? ` <span class="grant-rel ${rel.cls}">${rel.text}</span>` : "";
  return `<span class="grant-deadline">${formatLong(date)}${badge}</span>`;
}

function grantCard(grant, withDeadline, section) {
  const audience = (grant.audience || []).map((a) => AUDIENCE_LABEL[a] || a).join(", ");
  const metaParts = [
    state.view === "ug" && grant.ugType ? UG_TYPE_LABEL[grant.ugType] : null,
    state.view !== "ug" && grant.type === "hackathon" ? "Hackathon" : null,
    grant.funder,
    grant.region,
    grant.amount,
    grant.duration,
    audience ? `for ${audience}` : null,
  ].filter(Boolean).map(escapeHTML);
  return `
      <article id="g-${section}-${grant.id}${withDeadline ? "-" + ymd(withDeadline) : ""}" class="grant-card">
        <div class="grant-row">
          <h4 class="grant-name"><a href="${safeURL(grant.url)}" target="_blank" rel="noopener">${escapeHTML(grant.name)}</a></h4>
          ${deadlineHTML(withDeadline)}
        </div>
        <p class="grant-meta">${metaParts.join(" &middot; ")}</p>
        <p class="grant-disc">${escapeHTML(disciplineText(grant))}</p>
        ${grant.description ? `<p class="grant-desc">${escapeHTML(grant.description)}</p>` : ""}
        ${grant.deadlineNote ? `<p class="grant-note-line">${escapeHTML(grant.deadlineNote)}</p>` : ""}
      </article>
    `;
}

function moreButton(section, remaining) {
  if (remaining <= 0) return "";
  const n = Math.min(PAGE, remaining);
  const all = remaining > PAGE
    ? `<button type="button" class="grants-more" data-more="${section}" data-all="1">Show all ${remaining}</button>`
    : "";
  return `<div class="grants-more-row"><button type="button" class="grants-more" data-more="${section}">Show ${n} more <span class="grants-more-rest">(${remaining} remaining)</span></button>${all}</div>`;
}

function renderMonthList() {
  const host = document.getElementById("month-list");
  const items = expandedDeadlines(true).filter(({ date }) =>
    date.getFullYear() === state.year && date.getMonth() === state.month);
  if (!items.length) {
    host.innerHTML = state.filter === "rolling"
      ? NO_FIXED_DATE
      : '<p class="grants-empty">No deadlines this month for the selected filters.</p>';
    return;
  }
  host.innerHTML = items.map(({ grant, date }) => grantCard(grant, date, "month")).join("");
}

export function renderUpcomingList() {
  const host = document.getElementById("upcoming-list");
  const all = expandedDeadlines(false);
  const items = all.slice(0, state.shown.upcoming);
  if (!items.length) {
    host.innerHTML = state.filter === "rolling"
      ? NO_FIXED_DATE
      : '<p class="grants-empty">No upcoming fixed deadlines for the selected filters.</p>';
    return;
  }
  host.innerHTML = items.map(({ grant, date }) => grantCard(grant, date, "upcoming")).join("") +
    moreButton("upcoming", all.length - items.length);
}

export function renderRollingList() {
  const host = document.getElementById("rolling-list");
  const all = rollingGrants();
  const items = all.slice(0, state.shown.rolling);
  if (!items.length) {
    host.innerHTML = '<p class="grants-empty">No grants without a fixed date for the selected filters.</p>';
    return;
  }
  host.innerHTML = items.map((grant) => grantCard(grant, lastDeadline(grant), "rolling")).join("") +
    moreButton("rolling", all.length - items.length);
}

function renderSummary() {
  const textEl = document.getElementById("grants-summary-text");
  const clearEl = document.getElementById("grants-clear");
  if (!textEl) return;
  const total = viewTotal(state.view);
  const noun = VIEWS[state.view].noun;
  const text = filtersActive()
    ? `Showing ${countMatching()} of ${total} ${noun}.`
    : `Showing all ${total} ${noun}.`;
  if (textEl.textContent !== text) textEl.textContent = text;
  if (clearEl) clearEl.hidden = !filtersActive();
}

export function renderMonth() {
  renderCalendar();
  renderMonthList();
}

export function renderAll() {
  renderSummary();
  renderCalendar();
  renderMonthList();
  renderUpcomingList();
  renderRollingList();
}
