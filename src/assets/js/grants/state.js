// The page state shared by the grants modules.
import { PAGE } from "./taxonomy.js";

export const state = {
  grants: [],
  view: "grants",
  filter: "all",
  disc: "all",
  query: "",
  shown: { upcoming: PAGE, rolling: PAGE },
  year: 0,
  month: 0,
  today: null,
};
