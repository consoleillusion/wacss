<script lang="ts">
  // Footer: structure only. Its mark is another component, given as data ({ component, data }).
  // Links are Links.
  import Link from "../Link/Link.svelte";
  import Child from "../../lib/Child.svelte";

  let {
    brand,
    description,
    columns = [],
    contact = [],
    copyright,
    legal = [],
    variant = "tertiary",
    class: className = "",
    ...rest
  }: Record<string, any> = $props();

  const classes = $derived(["footer", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<footer class={classes} {...rest}>
  <div class="center stack" style="--center-measure: var(--measure-band)">
    <div class="grid">
      <div class="stack">
        {#if brand?.component}<Child child={brand} />{/if}
        {#if description}<p>{description}</p>{/if}
      </div>
      {#each columns as column}
        <nav class="stack" aria-label={column.heading}>
          <h2>{column.heading}</h2>
          {#each column.links ?? [] as link}<Link href={link.href} label={link.label} />{/each}
        </nav>
      {/each}
      {#if contact.length > 0}
        <div class="stack">
          {#each contact as item}
            <div class="stack">
              <h2>{item.label}</h2>
              {#if item.href}<Link href={item.href} label={item.value} />{:else}<p>{item.value}</p>{/if}
            </div>
          {/each}
        </div>
      {/if}
    </div>
    {#if copyright || legal.length > 0}
      <div class="cluster">
        {#if copyright}<small>{copyright}</small>{/if}
        {#each legal as link}<Link href={link.href} label={link.label} />{/each}
      </div>
    {/if}
  </div>
</footer>
