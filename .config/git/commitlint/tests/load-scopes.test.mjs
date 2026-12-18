import assert from "node:assert/strict";
import {
  copyFileSync,
  mkdirSync,
  mkdtempSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { pathToFileURL } from "node:url";

// テスト専用のScope読み込み環境を作成
async function createFixture(
  t,
  { common = '{"scopes":["release","config"]}', local } = {},
) {
  const root = mkdtempSync(join(tmpdir(), "commitlint-test-"));

  t.after(() => {
    rmSync(root, { recursive: true, force: true });
  });

  const repositoryRoot = join(root, "repository");
  const modulePath = join(root, "load-scopes.mjs");

  mkdirSync(repositoryRoot);

  copyFileSync(new URL("../load-scopes.mjs", import.meta.url), modulePath);

  if (common !== null) {
    writeFileSync(join(root, "common-scopes.json"), common);
  }

  if (local !== undefined) {
    writeFileSync(join(repositoryRoot, "commit-scopes.json"), local);
  }

  const { loadScopes } = await import(pathToFileURL(modulePath).href);

  return () => loadScopes(repositoryRoot);
}

test("固有Scope定義がなければ共通Scopeのみ返す", async (t) => {
  const load = await createFixture(t);

  assert.deepEqual(load(), ["config", "release"]);
});

test("固有Scopeが空配列でも共通Scopeのみ返す", async (t) => {
  const load = await createFixture(t, {
    local: '{"scopes":[]}',
  });

  assert.deepEqual(load(), ["config", "release"]);
});

test("共通Scopeと固有Scopeを統合し、重複を除去して昇順に並べる", async (t) => {
  const load = await createFixture(t, {
    local: '{"scopes":["head-office","config","api","api"]}',
  });

  assert.deepEqual(load(), ["api", "config", "head-office", "release"]);
});

test("不正なScope名を拒否する", async (t) => {
  for (const scope of ["", "API", "foo_bar", "foo bar", " api", "api-", 123]) {
    const load = await createFixture(t, {
      local: JSON.stringify({ scopes: [scope] }),
    });

    assert.throws(load, /Invalid scope definition/);
  }
});

test("不正なJSONを拒否する", async (t) => {
  const load = await createFixture(t, {
    local: '{"scopes":',
  });

  assert.throws(load, SyntaxError);
});

test("不正な固有Scope定義構造を拒否する", async (t) => {
  const load = await createFixture(t, {
    local: '{"scopes":"api"}',
  });

  assert.throws(load, /Invalid scope definition/);
});

test("不正な共通Scope定義構造を拒否する", async (t) => {
  const load = await createFixture(t, {
    common: "{}",
  });

  assert.throws(load, /Invalid scope definition/);
});

test("共通Scopeの空配列を拒否する", async (t) => {
  const load = await createFixture(t, {
    common: '{"scopes":[]}',
  });

  assert.throws(load, /Common scopes must not be empty/);
});

test("共通Scope定義ファイルが存在しなければエラーにする", async (t) => {
  const load = await createFixture(t, {
    common: null,
  });

  assert.throws(load, { code: "ENOENT" });
});
