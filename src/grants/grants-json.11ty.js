// Publishes src/_data/grants.json at /grants/grants.json for the page script.
export const data = {
  permalink: "/grants/grants.json",
  eleventyExcludeFromCollections: true,
};

export function render({ grants }) {
  return JSON.stringify(grants);
}
