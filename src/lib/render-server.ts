// The server's half of rendering: draws one page of a site at a time, and records what the page
// needs in the browser. Render reaches island and enhanced as wacss:render.
import "./intl";
import { messages } from "./console";
import { render } from "svelte/server";
import { components, browser } from "wacss:components";
import Render, { type Item } from "./Render.svelte";
import Island from "./Island.svelte";

type Drawn = { head: string; body: string };

/** What the page being drawn needs: its head, its islands' components, its enhancers. */
let page = { heads: [] as string[], islands: new Set<string>(), enhance: new Set<string>(), count: 0 };

const prefix = () => `w${++page.count}-`;

const draw = (component: any, props: Record<string, unknown>, idPrefix: string): string => {
  /** Draw a component on its own, keeping its head for the page. */
  const out = render(component, { props, idPrefix }) as Drawn;
  if (out.head) page.heads.push(out.head);
  return out.body;
};

const VOID = new Set(["area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr"]);

const withoutTopComments = (html: string): string => {
  /**
   * The html without the comments at its top level. Inside an island, html is placed with
   * {@html}, whose hydration takes the nodes up to the first empty comment at that level as its
   * own; Svelte's own markers would end it early. Comments inside elements are kept, so an
   * island within the html keeps the markers it is hydrated by.
   */
  let out = "";
  let depth = 0;
  let i = 0;
  while (i < html.length) {
    if (html.startsWith("<!--", i)) {
      const end = html.indexOf("-->", i + 4) + 3;
      if (depth > 0) out += html.slice(i, end);
      i = end;
      continue;
    }
    if (html[i] === "<") {
      // A tag: read to its closing >, outside any quoted attribute value.
      let j = i + 1;
      let quote = "";
      while (j < html.length && (quote || html[j] !== ">")) {
        if (quote) { if (html[j] === quote) quote = ""; }
        else if (html[j] === '"' || html[j] === "'") quote = html[j]!;
        j++;
      }
      const tag = html.slice(i, j + 1);
      const name = /^<\/?([a-zA-Z][\w-]*)/.exec(tag)?.[1]?.toLowerCase() ?? "";
      if (tag.startsWith("</")) depth--;
      else if (!VOID.has(name) && !tag.endsWith("/>")) depth++;
      out += tag;
      i = j + 1;
      continue;
    }
    const next = html.indexOf("<", i);
    const end = next < 0 ? html.length : next;
    out += html.slice(i, end);
    i = end;
  }
  return out;
};

const fragment = (items: Item[]): string =>
  /** Draw items on their own, as html that an island places with {@html}. */
  withoutTopComments(draw(Render, { items }, prefix()));

const isChild = (value: unknown): value is Item =>
  typeof value === "object" && value !== null && typeof (value as Item).component === "string";

const withHtml = (value: unknown): unknown => {
  /** The value with every component given as data in it drawn, as its html. */
  if (Array.isArray(value)) return value.map(withHtml);
  if (isChild(value)) return { ...value, html: fragment([value]) };
  if (typeof value === "object" && value !== null)
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, withHtml(v)]));
  return value;
};

const attribute = (text: string) =>
  text.replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;").replace(/>/g, "&gt;");

export function island(item: Item): string {
  /** An island: the item drawn on its own, wrapped with what the loader needs to make it live. */
  const name = item.component;
  const mode = browser[name]!;
  const Component = components[name];
  if (!Component) throw new Error(`wacss: there is no component named "${name}"`);
  // Each argument's components are drawn; the data itself is the island's own, even when it
  // has a field named component, as a TokenGraph's does.
  const props = Object.fromEntries(Object.entries(item.data ?? {}).map(([k, v]) => [k, withHtml(v)]));
  const html = item.children?.length ? fragment(item.children) : undefined;
  const id = prefix();
  page.islands.add(name);
  const body = mode === "render" ? "" : draw(Island, { component: Component, props, html }, id);
  const data = attribute(JSON.stringify({ props, html }));
  return `<wacss-island data-component="${name}" data-mode="${mode}" data-id="${id}" data-props="${data}">${body}</wacss-island>`;
}

export function enhanced(name: string): true {
  /** Record that the page holds a component whose script binds to its markup. */
  page.enhance.add(name);
  return true;
}

export function renderPage(itemsJson: string): string {
  /** Draw one page's items; return its head, its body, the browser code it needs and the console's messages, as JSON. */
  page = { heads: [], islands: new Set(), enhance: new Set(), count: 0 };
  messages.length = 0;
  const body = draw(Render, { items: JSON.parse(itemsJson) as Item[] }, "w0-");
  return JSON.stringify({
    head: page.heads.join(""),
    body,
    islands: [...page.islands].sort(),
    enhance: [...page.enhance].sort(),
    messages: [...messages],
  });
}
