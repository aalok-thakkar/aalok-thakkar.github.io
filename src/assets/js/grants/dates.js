// Date helpers. YYYY-MM-DD is parsed as a local date, so a deadline does not
// move a day in timezones behind UTC.

export function parseISO(text) {
  if (!text) return null;
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(text);
  if (!match) return null;
  return new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]));
}

// Sortable day number: 20261204.
export function ymd(date) {
  return date.getFullYear() * 10000 + (date.getMonth() + 1) * 100 + date.getDate();
}

export function startOfToday() {
  const now = new Date();
  return new Date(now.getFullYear(), now.getMonth(), now.getDate());
}

// Monday-first weekday index: Mon = 0 ... Sun = 6.
export function weekdayMon(date) {
  return (date.getDay() + 6) % 7;
}

export function daysInMonth(year, month) {
  return new Date(year, month + 1, 0).getDate();
}

export function formatLong(date) {
  return date.toLocaleDateString(undefined, {
    weekday: "short", month: "short", day: "numeric", year: "numeric",
  });
}
