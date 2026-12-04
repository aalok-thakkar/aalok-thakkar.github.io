// Grant text comes from grants.json; escape it before inserting as HTML.

export function escapeHTML(value) {
  return String(value == null ? "" : value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

export function safeURL(url) {
  return /^https?:\/\//i.test(url || "") ? escapeHTML(url) : "#";
}
