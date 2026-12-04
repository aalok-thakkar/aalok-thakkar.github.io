// Eleventy configuration. Content lives in src/_data and in page bodies;
// design lives in src/_includes and src/assets. See docs/EDITING.md.

// Files copied to the site unchanged, at the same path. Hand-written .html
// pages are copied as-is until they are converted to templates.
const PASSTHROUGH_EXTENSIONS = [
  "html", "pdf", "key", "bib", "txt", "json",
  "jpg", "jpeg", "png", "webp", "gif", "svg", "ico", "woff2",
];

export default function configure(eleventyConfig) {
  eleventyConfig.addPassthroughCopy(`src/**/*.{${PASSTHROUGH_EXTENSIONS.join(",")}}`);
  // Browser scripts; *.11ty.js files are build templates, not site files.
  eleventyConfig.addPassthroughCopy("src/**/!(*.11ty).js");
  eleventyConfig.setServerPassthroughCopyBehavior("passthrough");
}

export const config = {
  dir: { input: "src", output: "_site", includes: "_includes", data: "_data" },
  templateFormats: ["njk", "md", "11ty.js"],
  markdownTemplateEngine: "njk",
  htmlTemplateEngine: "njk",
};
