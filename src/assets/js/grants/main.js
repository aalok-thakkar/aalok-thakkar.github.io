// /grants/ page: loads grants.json and renders the view switch, tabs,
// discipline filter, calendar and deadline lists. The "last updated" date
// is rendered at build time.
import { startOfToday } from "./dates.js";
import { viewTotal } from "./filters.js";
import { readHash, renderDiscFilter, syncControls, wireControls } from "./controls.js";
import { renderAll } from "./lists.js";
import { state } from "./state.js";

const DATA_URL = "/grants/grants.json";
const LOAD_ERROR = "Could not load the grants data. Please reload the page or try again later.";

function showLoadError(error) {
  console.error(error);
  const summary = document.getElementById("grants-summary-text");
  if (summary) summary.textContent = LOAD_ERROR;
  const grid = document.getElementById("cal-grid");
  if (grid) grid.innerHTML = `<p class="grants-empty">${LOAD_ERROR}</p>`;
  for (const id of ["grants-count", "ug-count"]) {
    const element = document.getElementById(id);
    if (element) element.textContent = "-";
  }
}

function init(data) {
  state.grants = Array.isArray(data.grants) ? data.grants : [];
  state.today = startOfToday();
  state.year = state.today.getFullYear();
  state.month = state.today.getMonth();
  document.getElementById("grants-count").textContent = String(viewTotal("grants"));
  const ugCount = document.getElementById("ug-count");
  if (ugCount) ugCount.textContent = String(viewTotal("ug"));
  readHash();
  renderDiscFilter();
  syncControls();
  wireControls();
  const panel = document.getElementById("disc-panel");
  if (panel && window.matchMedia("(min-width: 701px)").matches) panel.open = true;
  renderAll();
}

function parseResponse(response) {
  if (!response.ok) throw new Error("Failed to load grants.json");
  return response.json();
}

fetch(DATA_URL, { cache: "no-cache" }).then(parseResponse).then(init).catch(showLoadError);
