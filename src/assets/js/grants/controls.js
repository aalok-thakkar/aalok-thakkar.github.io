// The controls: view switch, tabs, discipline chips, search, "show more",
// clear, month navigation and the URL hash that records the filters.
import { DISC_GROUPS, DISC_LABEL, PAGE, VIEWS } from "./taxonomy.js";
import { startOfToday, ymd } from "./dates.js";
import { countFor, discLabel, viewTotal } from "./filters.js";
import { jumpToGrant, renderLegend } from "./calendar.js";
import { renderAll, renderMonth, renderRollingList, renderUpcomingList } from "./lists.js";
import { state } from "./state.js";

const SEARCH_DELAY_MS = 150;
let searchTimer = null;

function setPressed(button, on) {
  button.classList.toggle("is-active", on);
  button.setAttribute("aria-pressed", on ? "true" : "false");
}

function writeHash() {
  const params = new URLSearchParams();
  if (state.query) params.set("q", state.query);
  if (state.disc !== "all") params.set("d", state.disc);
  if (state.view !== "grants") params.set("v", state.view);
  if (state.filter !== "all") params.set("a", state.filter);
  const hash = params.toString();
  history.replaceState(null, "", hash ? "#" + hash : location.pathname + location.search);
}

function isKnownDiscipline(value) {
  return value === "all" || Object.prototype.hasOwnProperty.call(DISC_LABEL, value) ||
    (value.startsWith("group:") && DISC_GROUPS.some((x) => "group:" + x.id === value));
}

export function readHash() {
  const params = new URLSearchParams(location.hash.slice(1));
  const disc = params.get("d") || "all";
  const tab = params.get("a") || "all";
  state.query = (params.get("q") || "").trim().toLowerCase();
  state.disc = isKnownDiscipline(disc) ? disc : "all";
  state.view = params.get("v") === "ug" ? "ug" : "grants";
  state.filter = VIEWS[state.view].tabs.map(([key]) => key).includes(tab) ? tab : "all";
}

function renderTabs() {
  const host = document.getElementById("audience-tabs");
  if (!host) return;
  host.setAttribute("aria-label", state.view === "ug" ? "Filter by type" : "Filter by audience");
  host.innerHTML = VIEWS[state.view].tabs.map(([key, label]) => {
    const on = key === state.filter;
    return `<button type="button" class="tab${on ? " is-active" : ""}" aria-pressed="${on}" data-filter="${key}">${label}</button>`;
  }).join("");
}

function discChip(value, label, count, extraClass) {
  const on = state.disc === value;
  return `<button type="button" class="disc-chip${extraClass ? " " + extraClass : ""}${on ? " is-active" : ""}" data-disc="${value}" aria-pressed="${on}" title="${count} ${VIEWS[state.view].noun} in total">${label}<span class="disc-count"><span class="visually-hidden">, </span>${count}</span></button>`;
}

// Toggle state on the existing chips so keyboard focus stays where it is.
function updateDiscFilter() {
  document.querySelectorAll("#disc-filter .disc-chip").forEach((chip) => setPressed(chip, chip.dataset.disc === state.disc));
  const label = document.getElementById("disc-current");
  if (label) label.textContent = discLabel(state.disc);
}

export function renderDiscFilter() {
  const host = document.getElementById("disc-filter");
  if (!host) return;
  const rows = [`<div class="disc-row">${discChip("all", "All disciplines", viewTotal(state.view), "disc-all")}</div>`];
  for (const group of DISC_GROUPS) {
    const chips = group.items.map(([slug, label]) => discChip(slug, label, countFor(slug))).join("");
    rows.push(`<div class="disc-row">${discChip("group:" + group.id, group.label, countFor("group:" + group.id), "disc-group")}<div class="disc-items">${chips}</div></div>`);
  }
  host.innerHTML = rows.join("");
  updateDiscFilter();
}

export function syncControls() {
  const input = document.getElementById("grants-search");
  if (input && input.value.trim().toLowerCase() !== state.query) input.value = state.query;
  document.querySelectorAll(".view-switch button").forEach((button) => setPressed(button, button.dataset.view === state.view));
  renderTabs();
  renderLegend();
  renderDiscFilter();
}

function resetPaging() {
  state.shown = { upcoming: PAGE, rolling: PAGE };
}

function onFiltersChanged() {
  resetPaging();
  writeHash();
  renderAll();
}

function onDiscClick(event) {
  const chip = event.target.closest(".disc-chip");
  if (!chip) return;
  const value = chip.dataset.disc;
  state.disc = (value === state.disc && value !== "all") ? "all" : value;
  updateDiscFilter();
  onFiltersChanged();
}

function onTabClick(event) {
  const tab = event.target.closest(".tab");
  if (!tab || tab.dataset.filter === state.filter) return;
  state.filter = tab.dataset.filter;
  event.currentTarget.querySelectorAll(".tab").forEach((other) => setPressed(other, other === tab));
  onFiltersChanged();
}

function onViewClick(event) {
  const view = event.currentTarget.dataset.view;
  if (view === state.view) return;
  state.view = view;
  state.filter = "all";
  syncControls();
  onFiltersChanged();
}

function applySearch(input) {
  state.query = input.value.trim().toLowerCase();
  onFiltersChanged();
}

function onSearchInput(event) {
  clearTimeout(searchTimer);
  searchTimer = setTimeout(applySearch, SEARCH_DELAY_MS, event.currentTarget);
}

function showMore(button) {
  const section = button.dataset.more;
  const before = document.querySelectorAll(`#${section}-list .grant-card`).length;
  state.shown[section] = button.dataset.all ? Infinity : state.shown[section] + PAGE;
  if (section === "upcoming") renderUpcomingList(); else renderRollingList();
  const next = document.querySelectorAll(`#${section}-list .grant-card`)[before];
  if (next) {
    next.tabIndex = -1;
    next.focus();
  }
}

function clearFilters() {
  state.query = "";
  state.disc = "all";
  state.filter = "all";
  syncControls();
  onFiltersChanged();
  const input = document.getElementById("grants-search");
  if (input) input.focus();
}

function onDocumentClick(event) {
  const more = event.target.closest(".grants-more");
  if (more) {
    showMore(more);
    return;
  }
  if (event.target.closest("#grants-clear")) clearFilters();
}

function onPrevMonth() {
  state.month -= 1;
  if (state.month < 0) {
    state.month = 11;
    state.year -= 1;
  }
  renderMonth();
}

function onNextMonth() {
  state.month += 1;
  if (state.month > 11) {
    state.month = 0;
    state.year += 1;
  }
  renderMonth();
}

function onCalendarClick(event) {
  const cell = event.target.closest("button.cal-cell");
  if (!cell) return;
  jumpToGrant(cell.dataset.grantIds, cell.dataset.ymd);
}

function onHashChange() {
  readHash();
  syncControls();
  resetPaging();
  renderAll();
}

// Keep "today" current for tabs left open across midnight.
function onVisibilityChange() {
  if (document.visibilityState !== "visible") return;
  const now = startOfToday();
  if (ymd(now) === ymd(state.today)) return;
  state.today = now;
  renderAll();
}

export function wireControls() {
  const discHost = document.getElementById("disc-filter");
  if (discHost) discHost.addEventListener("click", onDiscClick);
  document.getElementById("audience-tabs").addEventListener("click", onTabClick);
  document.querySelectorAll(".view-switch button").forEach((button) => button.addEventListener("click", onViewClick));
  const input = document.getElementById("grants-search");
  if (input) input.addEventListener("input", onSearchInput);
  document.addEventListener("click", onDocumentClick);
  document.getElementById("cal-prev").addEventListener("click", onPrevMonth);
  document.getElementById("cal-next").addEventListener("click", onNextMonth);
  window.addEventListener("hashchange", onHashChange);
  document.addEventListener("visibilitychange", onVisibilityChange);
  document.getElementById("cal-grid").addEventListener("click", onCalendarClick);
}
