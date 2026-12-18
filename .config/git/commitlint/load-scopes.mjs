import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

// Scopeの命名形式
export const scopePattern = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;

// 対象リポジトリのルートディレクトリを取得
function getRepositoryRoot() {
  return execFileSync("git", ["rev-parse", "--show-toplevel"], {
    encoding: "utf8",
  }).trim();
}

// Scope定義ファイルの読み込みと検証
function readScopes(filePath, { optional = false } = {}) {
  let content;

  try {
    content = readFileSync(filePath, "utf8");
  } catch (error) {
    if (optional && error.code === "ENOENT") {
      return [];
    }

    throw error;
  }

  const config = JSON.parse(content);

  if (
    !Array.isArray(config?.scopes) ||
    !config.scopes.every(
      (scope) =>
        typeof scope === "string" &&
        scope.trim() === scope &&
        scopePattern.test(scope),
    )
  ) {
    throw new Error(`Invalid scope definition: ${filePath}`);
  }

  if (!optional && config.scopes.length === 0) {
    throw new Error(`Common scopes must not be empty: ${filePath}`);
  }

  return config.scopes;
}

// 共通Scopeとリポジトリ固有Scopeを結合
export function loadScopes(repositoryRoot = getRepositoryRoot()) {
  const commonScopesPath = fileURLToPath(
    new URL("./common-scopes.json", import.meta.url),
  );

  const repositoryScopesPath = join(repositoryRoot, "commit-scopes.json");

  const commonScopes = readScopes(commonScopesPath);

  const repositoryScopes = readScopes(repositoryScopesPath, { optional: true });

  return [...new Set([...commonScopes, ...repositoryScopes])].sort();
}
