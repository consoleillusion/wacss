<script lang="ts">
  // Section: structure only. Actions are other components, given as data ({ component, data }).
  import type { Snippet } from "svelte";
  import Child from "../../lib/Child.svelte";

  let {
    as: tag = "section",
    eyebrow,
    title,
    text,
    actions = [],
    centered = false,
    variant = "tertiary",
    class: className = "",
    style,
    children,
    ...rest
  }: Record<string, any> & { children?: Snippet } = $props();

  const classes = $derived(["section", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
  const inner = $derived(["--center-measure: var(--measure-band)", "--stack-space: 16", centered ? "text-align: center" : ""].filter(Boolean).join("; "));
</script>

<svelte:element this={tag} class={classes} {style} {...rest}>
  <div class="center stack" style={inner}>
    {#if eyebrow || title || text || actions.length > 0}
      <div class="stack" style="--stack-space: 7">
        {#if eyebrow}<span data-section-eyebrow>{eyebrow}</span>{/if}
        {#if title}<h2>{title}</h2>{/if}
        {#if text}<p>{text}</p>{/if}
        {#if actions.length > 0}
          <div class="cluster" style={centered ? "--cluster-justify: center" : undefined}>
            {#each actions as action}<Child child={action} />{/each}
          </div>
        {/if}
      </div>
    {/if}
    {@render children?.()}
  </div>
</svelte:element>
