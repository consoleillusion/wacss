<script lang="ts">
  // Card: structure only. Its figure and footer are other components, given as data
  // ({ component, data }).
  import type { Snippet } from "svelte";
  import Child from "../../lib/Child.svelte";

  let {
    as: tag = "article",
    header,
    text,
    figure,
    footer,
    class: className = "",
    children,
    ...rest
  }: Record<string, any> & { children?: Snippet } = $props();

  const classes = $derived(["card", className].filter(Boolean).join(" "));
</script>

<svelte:element this={tag} class={classes} {...rest}>
  <figure class="frame">
    <Child child={figure} />
  </figure>
  <div class="stack box">
    {#if header}<h3>{header}</h3>{/if}
    {#if text}<p>{text}</p>{/if}
    {@render children?.()}
    {#if footer?.component}<footer class="push"><Child child={footer} /></footer>{/if}
  </div>
</svelte:element>
