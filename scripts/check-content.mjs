// Checks the content files: each data file in src/_data and each course
// <name>.11tydata.yaml must match its JSON Schema in schemas/, each page's
// front matter must name a layout, and no content (data values or Markdown
// bodies) may carry design: no style= attributes, no <font>, <script>,
// <style> or <center>, and no classes outside ALLOWED_CLASSES.
//   node scripts/check-content.mjs

import { readFileSync, readdirSync } from "node:fs";
import { basename, extname, join } from "node:path";
import Ajv from "ajv";
import { load as loadYaml, JSON_SCHEMA } from "js-yaml";

const SOURCE = "src";
const DATA_DIR = "src/_data";
const SCHEMA_DIR = "schemas";
const SKIP_DIRS = new Set(["_includes", "_data", "assets"]);
// Classes content may use; each is styled in src/assets/css.
const ALLOWED_CLASSES = new Set(["bold-text"]);
const DESIGN_MARKUP = [
  [/\sstyle\s*=/i, "style attribute"],
  [/<\s*(font|script|style|center)\b/i, "presentational or script tag"],
];
const CLASS_ATTRIBUTE = /\sclass\s*=\s*["']([^"']*)["']/gi;

function loadSchema(ajv, name) {
  const schema = JSON.parse(readFileSync(join(SCHEMA_DIR, `${name}.schema.json`), "utf8"));
  return ajv.compile(schema);
}

function parseData(path) {
  const text = readFileSync(path, "utf8");
  return extname(path) === ".json" ? JSON.parse(text) : loadYaml(text, { schema: JSON_SCHEMA });
}

// Splits a Markdown page into its front matter (parsed) and body.
function splitPage(path) {
  const text = readFileSync(path, "utf8");
  const match = text.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!match) return { data: {}, body: text };
  return { data: loadYaml(match[1], { schema: JSON_SCHEMA }) || {}, body: match[2] };
}

function walkFiles(dir, test) {
  const files = [];
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) {
      if (!SKIP_DIRS.has(entry.name)) files.push(...walkFiles(path, test));
    } else if (test(entry.name)) {
      files.push(path);
    }
  }
  return files;
}

function schemaErrors(validate, value, where) {
  if (validate(value)) return [];
  return validate.errors.map((error) => `${where}: ${error.instancePath || "/"} ${error.message}`);
}

function collectStrings(value, out) {
  if (typeof value === "string") out.push(value);
  else if (Array.isArray(value)) value.forEach((item) => collectStrings(item, out));
  else if (value && typeof value === "object") Object.values(value).forEach((item) => collectStrings(item, out));
  return out;
}

function markupErrors(text, where) {
  const errors = [];
  for (const [pattern, label] of DESIGN_MARKUP) {
    if (pattern.test(text)) errors.push(`${where}: ${label}: ${text.match(pattern)[0].trim()}`);
  }
  for (const [, classes] of text.matchAll(CLASS_ATTRIBUTE)) {
    for (const name of classes.split(/\s+/).filter(Boolean)) {
      if (!ALLOWED_CLASSES.has(name)) errors.push(`${where}: class "${name}" is not in ALLOWED_CLASSES`);
    }
  }
  return errors;
}

function duplicateGrantIds(grants) {
  const seen = new Set();
  const errors = [];
  for (const grant of grants.grants) {
    if (seen.has(grant.id)) errors.push(`${DATA_DIR}/grants.json: duplicate id "${grant.id}"`);
    seen.add(grant.id);
  }
  return errors;
}

function checkDataFiles(ajv) {
  const errors = [];
  for (const file of readdirSync(DATA_DIR).filter((name) => /\.(ya?ml|json)$/.test(name))) {
    const path = join(DATA_DIR, file);
    const data = parseData(path);
    errors.push(...schemaErrors(loadSchema(ajv, basename(file, extname(file))), data, path));
    errors.push(...collectStrings(data, []).flatMap((text) => markupErrors(text, path)));
    if (file === "grants.json") errors.push(...duplicateGrantIds(data));
  }
  return errors;
}

function checkDirectoryData(ajv) {
  const validate = loadSchema(ajv, "course-data");
  const errors = [];
  for (const path of walkFiles(SOURCE, (name) => name.endsWith(".11tydata.yaml"))) {
    const data = parseData(path);
    errors.push(...schemaErrors(validate, data, path));
    errors.push(...collectStrings(data, []).flatMap((text) => markupErrors(text, path)));
  }
  return errors;
}

function checkPages(ajv) {
  const validate = loadSchema(ajv, "page");
  const errors = [];
  for (const path of walkFiles(SOURCE, (name) => name.endsWith(".md"))) {
    const { data, body } = splitPage(path);
    errors.push(...schemaErrors(validate, data, path));
    errors.push(...collectStrings(data, []).flatMap((text) => markupErrors(text, path)));
    errors.push(...markupErrors(body, path));
  }
  return errors;
}

function main() {
  const ajv = new Ajv({ allErrors: true });
  const errors = [...checkDataFiles(ajv), ...checkDirectoryData(ajv), ...checkPages(ajv)];
  for (const error of errors) console.log(error);
  if (errors.length) {
    console.log(`${errors.length} content problems`);
    process.exit(1);
  }
  console.log("Content files match their schemas and carry no design markup.");
}

main();
