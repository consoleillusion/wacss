// Builds the demo site as one JSON document, dist/site.json, from dist/tokens.json and the sample
// data in src/site/samples.json. Every page is a title, a description, a header and a main, each
// an ordered list of wacss components given as data ({ component, data, children }); the single
// Astro route renders it and adds nothing of its own. tokens.json is copied to public/ so the
// TokenGraph can read it in the browser.
import { copyFile, mkdir, writeFile } from "node:fs/promises";

const ROOT = new URL("..", import.meta.url).pathname;
const tokens = await Bun.file(`${ROOT}dist/tokens.json`).json();
const samples: Record<string, Record<string, any>> = await Bun.file(`${ROOT}src/site/samples.json`).json();

type Item = { component: string; data?: Record<string, unknown>; children?: Item[] };
type Page = { title: string; description: string; header: Item[]; main: Item[] };

const components: Record<string, any> = tokens.components;
const titles = Object.keys(components).sort();
const vocabulary = tokens.vocabulary as {
  levels: { name: string }[];
  functions: { name: string }[];
  variants: { name: string; meaning: string }[];
};

const pathOf = (title: string) => {
  /** Purpose: the URL of a component's page, /component/ and its name in kebab case. */
  return `/component/${title.replace(/([a-z0-9])([A-Z])/g, "$1-$2").toLowerCase()}`;
};

const words = (items: string[]) => {
  /** Purpose: join items as a sentence does: a, b and c. */
  return items.length < 2 ? items.join("") : `${items.slice(0, -1).join(", ")} and ${items.at(-1)}`;
};

const prose = (heading: string | undefined, paragraphs: string[] = [], level = "2", links?: { href: string; label: string }[]): Item => {
  /** Purpose: a Prose item. */
  return { component: "Prose", data: { ...(heading ? { heading, level } : {}), paragraphs, ...(links ? { links } : {}) } };
};

const table = (columns: [string, string][], rows: Record<string, string>[]): Item => {
  /** Purpose: a Table item from [key, label] pairs and rows. */
  return { component: "Table", data: { columns: columns.map(([key, label]) => ({ key, label })), rows } };
};

const themeSwitcher: Item = {
  component: "ThemeSwitcher",
  data: {
    themes: tokens.themes.themes.map((t: { name: string; palette: string }) => ({ name: t.name, palette: t.palette })),
    palettes: tokens.colors.palettes.map((p: { name: string }) => p.name),
  },
};

const sample = (title: string): Item => {
  /**
   * Purpose: one instance of a component with its sample data. A ThemeSwitcher is given the
   * themes and palettes wacss ships; a Page is the document's body and cannot be shown inside
   * another page, so it is described instead.
   */
  if (title === "Page") return prose(undefined, ["This page is a Page: the document's body, on the palette's base."]);
  if (title === "ThemeSwitcher") return themeSwitcher;
  const { children, ...data } = samples[title] ?? {};
  return { component: title, data, ...(children ? { children } : {}) };
};

const header = (current: string): Item[] => [{
  component: "NavBar",
  data: {
    title: "wacss",
    href: "/component",
    current,
    links: [{ href: "/component", label: "Component" }],
    end: [themeSwitcher],
  },
}];

const gridPage = (): Page => ({
  title: "Component",
  description: "Every component, in its default variant, filtered by level and function.",
  header: header("/component"),
  main: [
    prose("Component", ["Every component, in its default variant, filtered by level and function."], "1"),
    {
      component: "FilterGrid",
      data: {
        filters: [
          { name: "level", label: "Level", values: vocabulary.levels.map((l) => l.name) },
          { name: "function", label: "Function", values: vocabulary.functions.map((f) => f.name) },
        ],
        items: titles.map((title) => ({
          label: title,
          tags: { level: components[title].level, function: components[title].function },
          ...sample(title),
        })),
      },
    },
  ],
});

const componentPage = (title: string): Page => {
  /** Purpose: a component's page, in the order of its chapter in the book. */
  const s = components[title];
  const list = (key: string): any[] => s[key] ?? [];
  const channelNames = (condition: string): string[] =>
    ((s.channels as Record<string, string[]>)[condition] ?? []).map((p) => `--${condition}-${p}`);
  const isChild = (a: any) => a && typeof a === "object" && "component" in (a.properties ?? {});
  const typeCell = (a: any, required: boolean) => {
    /** Purpose: an argument's type, its choices or shape, then its default and whether it is required. */
    let t = a.enum ? a.enum.join(" · ") : isChild(a) && a.type === "object" ? "{ component, data }"
      : Array.isArray(a.type) ? a.type.join(" or ") : a.type ?? "any";
    if (a.default !== undefined) t += `; ${typeof a.default === "object" ? JSON.stringify(a.default) : a.default}`;
    return required ? `${t}; required` : t;
  };
  const meaning = (a: any) =>
    `${a.description ?? ""}${isChild(a) || isChild(a.items) ? " Another component, given as data." : ""}`;
  const required = new Set<string>(s.required ?? []);
  const argumentRows = Object.entries(s.arguments as Record<string, any>).flatMap(([key, a]) => [
    { argument: key, type: typeCell(a, required.has(key)), meaning: meaning(a) },
    ...Object.entries((a.items?.properties ?? {}) as Record<string, any>)
      .filter(([, p]) => p.description)
      .map(([k, p]) => ({ argument: `${key}[].${k}`, type: typeCell(p, (a.items.required ?? []).includes(k)), meaning: meaning(p) })),
  ]);
  const variants: string[] = s.variants;
  const states = (s.states as string[]).filter((x) => x !== "static");
  const pseudo = Object.entries((s.pseudoElements ?? {}) as Record<string, any>).filter(([, p]) => p.themeableProperties.length);
  const instance = sample(title);

  const main: Item[] = [
    prose(title, [
      s.description,
      ...list("details"),
      s.element
        ? `It is an element component: its rules select ${words(s.element)}, so every such element on a wacss page is styled as ${title}, whatever rendered it.`
        : `It is a class component: its rules select .${s.name}, the class it sets on its root.`,
      `Level: ${s.level}. Function: ${s.function}.`,
      `Categories: ${words(s.categories)}.`,
    ], "1"),
    prose("Variants and states"),
    {
      component: "Specimen",
      data: {
        component: instance.component,
        data: instance.data ?? {},
        variants: instance.component === title ? variants : ["tertiary"],
        states: s.states,
        channels: s.channels,
        selector: s.element ? s.element.join(", ") : `.${s.name}`,
        ...(instance.children ? { children: instance.children } : {}),
      },
    },
    table([["variant", "Variant"], ["channel", "Channel"], ["meaning", "Meaning"]], variants.map((v) => ({
      variant: v,
      channel: channelNames(v).join(", ") || "none",
      meaning: vocabulary.variants.find((x) => x.name === v)?.meaning ?? "",
    }))),
    states.length
      ? table([["state", "State"], ["channel", "Channel"], ["effect", "Effect"]], states.map((x) => ({
          state: x,
          channel: channelNames(x).join(", ") || "structural only",
          effect: s.stateEffects?.[x] ?? "",
        })))
      : prose(undefined, ["It has no state other than static."]),
    ...(list("stateNotes").length ? [prose(undefined, list("stateNotes"))] : []),
    prose("Token graph", ["Every token this component depends on, laid out from the tokens it references. Choose another component to open its page."]),
    { component: "TokenGraph", data: { component: title, tokens: "/tokens.json" } },
    prose("Arguments"),
    table([["argument", "Argument"], ["type", "Type and default"], ["meaning", "Meaning"]], argumentRows),
    ...(list("argumentNotes").length ? [prose(undefined, list("argumentNotes"))] : []),
    ...list("sections").flatMap((section: any) => [
      prose(section.heading, section.text),
      ...(section.columns.length
        ? [table(section.columns.map((label: string, i: number) => [String(i), label]),
            section.rows.map((r: string[]) => Object.fromEntries(r.map((c, i) => [String(i), c]))))]
        : []),
      ...(section.notes.length ? [prose(undefined, section.notes)] : []),
    ]),
    prose("Themable properties", [
      `${s.themeableProperties.join(", ")}.`,
      ...pseudo.map(([name, p]) => `On ${name}${p.on ? `, drawn when the element matches ${p.on}` : ""}: ${p.themeableProperties.join(", ")}.`),
    ]),
    prose("Example"),
    ...list("usage").map((code: string) => ({ component: "CodeBlock", data: { code, lang: "astro" } })),
    ...(list("planned").length || list("related").length
      ? [prose(undefined, list("planned").map((p: string) => `Planned: ${p}`), "2",
          list("related").length ? list("related").map((r: string) => ({ href: pathOf(r), label: r })) : undefined)]
      : []),
  ];
  return { title, description: s.description, header: header(pathOf(title)), main };
};

const site = {
  title: "wacss",
  description: "A data-driven component library with one global, token-driven stylesheet.",
  lang: "en",
  pages: {
    "/component": gridPage(),
    ...Object.fromEntries(titles.map((title) => [pathOf(title), componentPage(title)])),
  } as Record<string, Page>,
};

await writeFile(`${ROOT}dist/site.json`, `${JSON.stringify(site, null, 2)}\n`);
await mkdir(`${ROOT}public`, { recursive: true });
await copyFile(`${ROOT}dist/tokens.json`, `${ROOT}public/tokens.json`);
console.log(`site: ${Object.keys(site.pages).length} pages`);
