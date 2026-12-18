import { loadScopes } from "./load-scopes.mjs";

export default {
  extends: ["@commitlint/config-conventional"],

  rules: {
    // Scope
    "scope-case": [2, "always", "kebab-case"],
    "scope-enum": [2, "always", loadScopes()],

    // Header / Description
    "header-max-length": [1, "always", 80],
    "header-full-stop": [2, "never", "."],
    "subject-case": [0],
    "subject-full-stop": [2, "never", "。"],

    // Body
    "body-leading-blank": [2, "always"],
    "body-max-line-length": [0],

    // Footer
    "footer-leading-blank": [2, "always"],
    "footer-max-line-length": [0],

    // Breaking Change
    "breaking-change-exclamation-mark": [2, "always"],
  },

  prompt: {
    skipQuestions: ["body"],
    markBreakingChangeMode: true,
    allowBreakingChanges: [],
    issuePrefixes: [
      { value: "Refs:", name: "Refs: 関連する課題・コミットを参照" },
      { value: "Closes:", name: "Closes: 課題を解決・終了" },
    ],
    allowCustomIssuePrefix: false,
  },
};
