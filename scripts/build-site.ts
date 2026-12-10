// Builds dist/site/ from the components, for the wacss binary: server.js, every component compiled
// for the server in one ES module that QuickJS runs, and client/, the code the browser runs: the
// loader, a module for each component whose schema's browser is hydrate or render, with the files
// it loads from beside its module, such as Globe's relief.webp, and the script of each whose
// browser is enhance. Which components those are is read from dist/tokens.json, so
// generate:tokens runs first. Generated files must not be edited.
import { copyFile, readdir, rm, unlink } from "node:fs/promises";
import { compile, compileModule } from "svelte/compiler";
import type { BunPlugin } from "bun";

const ROOT = new URL("..", import.meta.url).pathname;
const SITE = `${ROOT}dist/site/`;

type Components = Record<string, { browser?: "hydrate" | "render" | "enhance" }>;
const { components } = (await Bun.file(`${ROOT}dist/tokens.json`).json()) as { components: Components };
const titles = Object.keys(components).sort();
const runs = (mode: string) => titles.filter((t) => components[t]!.browser === mode);

const registry = (side: "server" | "client") => {
  /** The wacss:components module: every component by title, with what it runs in the browser. */
  if (side === "client") return "export const components = {};\nexport const browser = {};\n";
  const imports = titles.map((t) => `import ${t} from "${ROOT}src/components/${t}/${t}.svelte";`).join("\n");
  const browser = Object.fromEntries(titles.flatMap((t) => (components[t]!.browser ? [[t, components[t]!.browser]] : [])));
  return `${imports}\nexport const components = { ${titles.join(", ")} };\nexport const browser = ${JSON.stringify(browser)};\n`;
};

const plugin = (side: "server" | "client"): BunPlugin => ({
  name: `wacss-${side}`,
  setup(build) {
    // The registry, and the half of Render's helpers that belongs to this side.
    build.onResolve({ filter: /^wacss:components$/ }, () => ({ path: "components", namespace: "wacss" }));
    build.onLoad({ filter: /.*/, namespace: "wacss" }, () => ({ contents: registry(side), loader: "js" }));
    build.onResolve({ filter: /^wacss:render$/ }, () => ({ path: `${ROOT}src/lib/render-${side}.ts` }));
    // Svelte components and Svelte modules, compiled for this side. wacss's components have no
    // styles of their own, but a library's may, such as LayerChart's: in the browser, a
    // component's styles are imported beside it, so they join the stylesheet of each module that
    // uses it.
    const styles = new Map<string, string>();
    build.onResolve({ filter: /\?svelte-css$/ }, ({ path }) => ({ path, namespace: "svelte-css" }));
    build.onLoad({ filter: /.*/, namespace: "svelte-css" }, ({ path }) => ({ contents: styles.get(path)!, loader: "css" }));
    build.onLoad({ filter: /\.svelte$/ }, async ({ path }) => {
      const { js, css } = compile(await Bun.file(path).text(), { filename: path, generate: side, css: "external", dev: false });
      if (side === "server" || !css?.code) return { contents: js.code, loader: "js" };
      styles.set(`${path}?svelte-css`, css.code);
      return { contents: `import ${JSON.stringify(`${path}?svelte-css`)};\n${js.code}`, loader: "js" };
    });
    build.onLoad({ filter: /\.svelte\.(js|ts)$/ }, async ({ path }) => {
      const source = new Bun.Transpiler({ loader: path.endsWith(".ts") ? "ts" : "js" }).transformSync(await Bun.file(path).text());
      return { contents: compileModule(source, { filename: path, generate: side, dev: false }).js.code, loader: "js" };
    });
  },
});

const check = (result: Awaited<ReturnType<typeof Bun.build>>, what: string) => {
  /** Stop the build with the bundler's messages if a bundle failed. */
  if (result.success) return;
  for (const log of result.logs) console.error(log);
  throw new Error(`wacss: the ${what} bundle failed`);
};

await rm(SITE, { recursive: true, force: true });

// The server: one ES module with no imports, for QuickJS. Svelte resolves to its server build.
check(
  await Bun.build({
    entrypoints: [`${ROOT}src/lib/server.ts`],
    outdir: SITE,
    target: "node",
    format: "esm",
    conditions: ["svelte"],
    minify: true,
    plugins: [plugin("server")],
  }),
  "server",
);

// Styles that components import are for the browser; the server bundle's copy is not kept.
await rm(`${SITE}server.css`, { force: true });

// The browser: the loader and each component's module, sharing one Svelte runtime.
const entrypoints = [
  `${ROOT}src/lib/islands.ts`,
  ...[...runs("hydrate"), ...runs("render")].map((t) => `${ROOT}src/components/${t}/${t}.svelte`),
  ...runs("enhance").map((t) => `${ROOT}src/components/${t}/${t}.client.ts`),
];
check(
  await Bun.build({
    entrypoints,
    root: `${ROOT}src`,
    outdir: `${SITE}client/`,
    naming: { entry: "[dir]/[name].[ext]", chunk: "chunks/[name]-[hash].js", asset: "assets/[name]-[hash].[ext]" },
    target: "browser",
    format: "esm",
    splitting: true,
    conditions: ["svelte"],
    minify: true,
    plugins: [plugin("client")],
  }),
  "client",
);

// Each component's stylesheet, whole: the code-split build gives styles shared by several
// components to only one of them, so each component's own are built on their own, unsplit.
for (const t of [...runs("hydrate"), ...runs("render")]) {
  const own = `${SITE}client/components/${t}/${t}.css`;
  await unlink(own).catch(() => {});
  const result = await Bun.build({
    entrypoints: [`${ROOT}src/components/${t}/${t}.svelte`],
    target: "browser",
    format: "esm",
    conditions: ["svelte"],
    minify: true,
    plugins: [plugin("client")],
  });
  check(result, `${t} stylesheet`);
  const css = result.outputs.find((o) => o.path.endsWith(".css"));
  if (css) await Bun.write(own, css);
}

// Files a component loads at run time from beside its module (new URL("./…", import.meta.url)):
// everything in its folder that is not its schema, its source or its script.
for (const t of [...runs("hydrate"), ...runs("render")])
  for (const file of await readdir(`${ROOT}src/components/${t}/`))
    if (!/\.(svelte|ts|dhall)$/.test(file)) await copyFile(`${ROOT}src/components/${t}/${file}`, `${SITE}client/components/${t}/${file}`);

console.log(`wacss: site bundles for ${titles.length} components; ${runs("hydrate").length} hydrate, ${runs("render").length} render, ${runs("enhance").length} enhance`);
