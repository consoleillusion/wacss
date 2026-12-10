// The loader: makes every island on the page live. Each island names its component, which is
// imported from beside this file and hydrated with the props the server drew it with, under the
// same id prefix, so that the two agree. A component drawn only in the browser is mounted.
import { hydrate, mount } from "svelte";
import Island from "./Island.svelte";

const base = new URL("../components/", import.meta.url);

for (const element of document.querySelectorAll<HTMLElement>("wacss-island")) {
  const { component, mode, id, props: data } = element.dataset;
  const { props, html } = JSON.parse(data!) as { props: Record<string, unknown>; html?: string };
  const url = new URL(`${component}/${component}.js`, base).href;
  import(/* @vite-ignore */ url).then(({ default: Component }) => {
    const options = { target: element, props: { component: Component, props, html }, idPrefix: id };
    if (mode === "render") mount(Island, options);
    else hydrate(Island, options);
  });
}
