// Fixed vocabularies of the grants page: audiences, undergraduate types,
// the two views, calendar labels and the discipline taxonomy.

export const AUDIENCES = ["students", "postdocs", "faculty"];
export const AUDIENCE_LABEL = {
  undergrads: "undergraduates", students: "graduate students", postdocs: "postdocs", faculty: "faculty",
};
export const UG_TYPE_LABEL = {
  internship: "Research internship", scholarship: "Scholarship", competition: "Competition", school: "School or workshop",
};

// The page has two views over one data file. Each view sets its tabs, the
// calendar dot legend and the noun used in the result count.
export const VIEWS = {
  grants: {
    noun: "grants",
    tabs: [["all", "All"], ["students", "Graduate students"], ["postdocs", "Postdocs"],
      ["faculty", "Faculty"], ["hackathons", "Hackathons"], ["rolling", "No fixed date"]],
    legend: [["students", "graduate students"], ["postdocs", "postdocs"], ["faculty", "faculty"]],
  },
  ug: {
    noun: "undergraduate opportunities",
    tabs: [["all", "All"], ["internship", "Internships"], ["scholarship", "Scholarships"],
      ["competition", "Competitions"], ["school", "Schools and workshops"], ["rolling", "No fixed date"]],
    legend: [["internship", "internships"], ["scholarship", "scholarships"],
      ["competition", "competitions"], ["school", "schools and workshops"]],
  },
};

export const WEEKDAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
export const MONTH_NAMES = [
  "January", "February", "March", "April", "May", "June",
  "July", "August", "September", "October", "November", "December",
];

// Discipline taxonomy. Entries carry `disciplines`: specific slugs, or the
// wildcards 'all' (every discipline), 'stem' or 'hss' (every slug in those groups).
export const DISC_GROUPS = [
  { id: "natural", label: "Natural sciences", kind: "stem", items: [
    ["physics", "Physics and astronomy"],
    ["chemistry", "Chemistry and materials"],
    ["life-sciences", "Life sciences"],
    ["earth-environment", "Earth, environment and climate"]] },
  { id: "computing", label: "Mathematics and computing", kind: "stem", items: [
    ["mathematics", "Mathematics"],
    ["computer-science", "Computer science"]] },
  { id: "applied", label: "Engineering and medicine", kind: "stem", items: [
    ["engineering", "Engineering and technology"],
    ["medicine-health", "Medicine and public health"]] },
  { id: "social", label: "Social sciences", kind: "hss", items: [
    ["economics", "Economics"],
    ["politics-law-policy", "Politics, law and policy"],
    ["sociology-anthropology", "Sociology and anthropology"],
    ["psychology-cognitive", "Psychology and cognitive science"],
    ["education", "Education"]] },
  { id: "humanities", label: "Humanities and arts", kind: "hss", items: [
    ["history-archaeology", "History and archaeology"],
    ["philosophy-religion", "Philosophy and religion"],
    ["languages-literature", "Languages and literature"],
    ["arts-design", "Arts and design"],
    ["area-studies", "Area studies"]] },
];

function disciplineLabels(groups) {
  const labels = {};
  for (const group of groups) {
    for (const [slug, label] of group.items) labels[slug] = label;
  }
  return labels;
}

function wildcardSlugs(groups) {
  const wildcard = { all: [], stem: [], hss: [] };
  for (const group of groups) {
    for (const [slug] of group.items) {
      wildcard.all.push(slug);
      wildcard[group.kind].push(slug);
    }
  }
  return wildcard;
}

export const DISC_LABEL = disciplineLabels(DISC_GROUPS);
export const WILDCARD = wildcardSlugs(DISC_GROUPS);
export const WILDCARD_LABEL = {
  all: "All disciplines", stem: "All sciences", hss: "All humanities and social sciences",
};

// Cards shown per list before "Show more".
export const PAGE = 20;
