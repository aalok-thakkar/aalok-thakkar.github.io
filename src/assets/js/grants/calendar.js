// The month calendar: legend, day grid with deadline dots, and the jump
// from a day to its first card in the month list.
import { AUDIENCES, MONTH_NAMES, VIEWS, WEEKDAYS } from "./taxonomy.js";
import { daysInMonth, weekdayMon, ymd } from "./dates.js";
import { escapeHTML } from "./html.js";
import { expandedDeadlines } from "./filters.js";
import { state } from "./state.js";

const FLASH_MS = 1800;

function dotKeys(grant) {
  if (state.view === "ug") return grant.ugType ? [grant.ugType] : [];
  return (grant.audience || []).filter((a) => AUDIENCES.includes(a));
}

export function renderLegend() {
  const host = document.getElementById("cal-legend");
  if (!host) return;
  host.innerHTML = VIEWS[state.view].legend
    .map(([key, label]) => `<span><span class="cal-legend-dot" data-key="${key}" aria-hidden="true"></span> ${label}</span>`)
    .join("");
}

// Grants with a deadline on each day of the displayed month: day -> [grant].
function monthPins() {
  const pins = new Map();
  for (const { grant, date } of expandedDeadlines(true)) {
    if (date.getFullYear() !== state.year || date.getMonth() !== state.month) continue;
    const day = date.getDate();
    if (!pins.has(day)) pins.set(day, []);
    pins.get(day).push(grant);
  }
  return pins;
}

function dayCell(day, dayGrants, todayKey) {
  const date = new Date(state.year, state.month, day);
  const isToday = ymd(date) === todayKey;
  const keys = new Set();
  for (const grant of dayGrants) dotKeys(grant).forEach((key) => keys.add(key));
  const dots = VIEWS[state.view].legend
    .filter(([key]) => keys.has(key))
    .map(([key]) => `<span class="cal-dot" data-key="${key}"></span>`)
    .join("");
  const isPast = ymd(date) < todayKey;
  const cls = `cal-cell${isToday ? " is-today" : ""}${isPast ? " is-past" : ""}${dayGrants.length ? " has-pin" : ""}`;
  const inner = `<span class="cal-num">${day}</span>${dots ? `<span class="cal-dots" aria-hidden="true">${dots}</span>` : ""}`;
  const current = isToday ? ' aria-current="date"' : "";
  if (!dayGrants.length) return `<div class="${cls}"${current}>${inner}</div>`;
  const names = dayGrants.map((grant) => grant.name);
  const label = `${MONTH_NAMES[state.month]} ${day}, ${state.year}: ${names.length} deadline${names.length > 1 ? "s" : ""}. ${names.join("; ")}`;
  return `<button type="button" class="${cls}" data-grant-ids="${dayGrants.map((grant) => grant.id).join(",")}" data-ymd="${ymd(date)}" aria-label="${escapeHTML(label)}" title="${escapeHTML(names.join("\n"))}"${current}>${inner}</button>`;
}

export function renderCalendar() {
  const title = `${MONTH_NAMES[state.month]} ${state.year}`;
  document.getElementById("cal-title").textContent = title;
  document.getElementById("month-name").textContent = title;
  const pins = monthPins();
  const cells = WEEKDAYS.map((weekday) => `<div class="cal-wd" aria-hidden="true">${weekday}</div>`);
  const leading = weekdayMon(new Date(state.year, state.month, 1));
  for (let i = 0; i < leading; i++) cells.push('<div class="cal-cell is-blank" aria-hidden="true"></div>');
  const todayKey = ymd(state.today);
  for (let day = 1; day <= daysInMonth(state.year, state.month); day++) {
    cells.push(dayCell(day, pins.get(day) || [], todayKey));
  }
  document.getElementById("cal-grid").innerHTML = cells.join("");
}

function prefersReducedMotion() {
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
}

function endFlash(target) {
  target.classList.remove("is-flashing");
}

export function jumpToGrant(idsCsv, ymdKey) {
  const ids = (idsCsv || "").split(",").filter(Boolean);
  let target = null;
  for (const id of ids) {
    target = document.getElementById(`g-month-${id}-${ymdKey}`);
    if (target) break;
  }
  if (!target) return;
  target.scrollIntoView({ behavior: prefersReducedMotion() ? "auto" : "smooth", block: "center" });
  target.tabIndex = -1;
  target.focus({ preventScroll: true });
  target.classList.remove("is-flashing");
  // Force reflow so the animation restarts even if the class was just toggled.
  void target.offsetWidth;
  target.classList.add("is-flashing");
  setTimeout(endFlash, FLASH_MS, target);
}
