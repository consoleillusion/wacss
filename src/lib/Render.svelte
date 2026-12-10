<script lang="ts" module>
  /** A component given as data: its title, its arguments, and the components it holds. */
  export type Item = { component: string; data?: Record<string, unknown>; children?: Item[] };
</script>

<script lang="ts">
  // Render: draws components given as data. Each item's component is found by its title in the
  // registry, given its data, and given its children, drawn the same way. A component that runs
  // in the browser (its schema's `browser`) is drawn as an island instead, which the page's
  // loader makes live.
  import { components, browser } from "wacss:components";
  import { island, enhanced } from "wacss:render";
  import Self from "./Render.svelte";

  let { items = [] }: { items?: Item[] } = $props();

  const find = (title: string) => {
    /** The component a title names; an unknown title is an error. */
    const Component = components[title];
    if (!Component) throw new Error(`wacss: there is no component named "${title}"`);
    return Component;
  };
</script>

{#each items as item}
  {@const mode = browser[item.component]}
  {#if mode === "hydrate" || mode === "render"}
    {@html island(item)}
  {:else}
    {@const Component = find(item.component)}
    {@const _ = mode === "enhance" && enhanced(item.component)}
    {#if item.children?.length}
      <Component {...item.data ?? {}}><Self items={item.children} /></Component>
    {:else}
      <Component {...item.data ?? {}} />
    {/if}
  {/if}
{/each}
