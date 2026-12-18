import { homedir } from "node:os";
import { join } from "node:path";

export default {
  extends: [join(homedir(), ".config/git/commitlint/commitlint.config.mjs")],
};
