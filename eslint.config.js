// Lint for the site's browser scripts and the build/check scripts.
import js from "@eslint/js";
import globals from "globals";

export default [
  { ignores: ["_site/", "node_modules/", "tmp/", "src/grants/grants.js", "src/webpage_files/"] },
  js.configs.recommended,
  {
    files: ["src/assets/js/**/*.js"],
    languageOptions: { sourceType: "module", globals: globals.browser },
  },
  {
    files: ["*.js", "lib/**/*.js", "scripts/**/*.mjs", "src/**/*.11ty.js"],
    languageOptions: { sourceType: "module", globals: globals.node },
  },
];
