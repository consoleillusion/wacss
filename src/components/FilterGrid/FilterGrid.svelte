<script lang="ts">
  // FilterGrid: SegmentedControls above a grid of figures. Each figure holds one item, drawn by the
  // shared renderer; FilterGrid.client.ts hides the figures whose tags do not match.
  import Render from "../../lib/Render.svelte";
  import Grid from "../Grid/Grid.svelte";

  type Filter = { name: string; label: string; values: string[] };
  type Item = { label: string; tags?: Record<string, string>; component: string; data?: Record<string, unknown>; children?: any[] };

  let {
    filters = [],
    items = [],
    allLabel = "All",
    variant = "tertiary",
    class: className = "",
    ...rest
  }: { filters?: Filter[]; items?: Item[]; allLabel?: string; variant?: string; class?: string; [key: string]: unknown } = $props();

  const titleCase = (word: string) => word.charAt(0).toUpperCase() + word.slice(1);
  const control = (f: Filter) => ({
    component: "SegmentedControl",
    data: {
      label: `Filter by ${f.label.toLowerCase()}`,
      groups: [{ name: f.name, label: f.label, options: [{ label: allLabel, value: "all" }, ...f.values.map((v) => ({ label: titleCase(v), value: v }))] }],
    },
  });
  const tagAttributes = (tags: Record<string, string> = {}) =>
    Object.fromEntries(Object.entries(tags).map(([k, v]) => [`data-tag-${k}`, v]));
  const classes = $derived(["filter-grid", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<div class={classes} data-filter-grid {...rest}>
  {#if filters.length > 0}
    <div data-filter-grid-filters>
      <Render items={filters.map(control)} />
    </div>
  {/if}
  <Grid>
    {#each items as item}
      <figure data-filter-grid-item {...tagAttributes(item.tags)}>
        <Render items={[{ component: item.component, data: item.data, children: item.children }]} />
        <figcaption>{item.label}</figcaption>
      </figure>
    {/each}
  </Grid>
</div>
