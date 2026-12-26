import ts from "typescript-eslint";
export default [
  ...ts.configs.recommended,
  { files: ["tools/**/*.mjs"], rules: { "no-unused-vars": "error" } },
];
