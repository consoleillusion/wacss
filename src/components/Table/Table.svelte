<script lang="ts">
  // Table: rows of data under named columns, driven by data. Styled by the generated `table`
  // element rules, which style its cells (th, td) as its part, cell. A value given as
  // { component, data } is that component.
  import Child from "../../lib/Child.svelte";

  let { columns = [], rows = [], caption, class: className, ...rest }: {
    columns?: { key: string; label?: string }[];
    rows?: Record<string, any>[];
    caption?: string;
    [key: string]: any;
  } = $props();

  /** Whether a cell's value is another component, given as data. */
  const isChild = (value: any) => typeof value === "object" && value !== null && typeof value.component === "string";
</script>

<table class={className} {...rest}>
  {#if caption}<caption>{caption}</caption>{/if}
  <thead>
    <tr>{#each columns as c}<th scope="col">{c.label ?? c.key}</th>{/each}</tr>
  </thead>
  <tbody>
    {#each rows as row}
      <tr>{#each columns as c}{@const value = row[c.key]}<td>{#if isChild(value)}<Child child={value} />{:else}{value ?? ""}{/if}</td>{/each}</tr>
    {/each}
  </tbody>
</table>
