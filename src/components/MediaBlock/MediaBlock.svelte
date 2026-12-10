<script lang="ts">
  // MediaBlock: structure only. Its figure, list and actions are other components, given as data
  // ({ component, data }).
  import type { Snippet } from "svelte";
  import Child from "../../lib/Child.svelte";

  let {
    figure,
    placement = "top",
    eyebrow,
    title,
    text,
    list,
    actions = [],
    variant = "tertiary",
    class: className = "",
    children,
    ...rest
  }: Record<string, any> & { children?: Snippet } = $props();

  const beside = $derived(placement === "start" || placement === "end");
  const framed = $derived(figure?.component === "Icon");
  const classes = $derived(["media-block", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

{#snippet shown()}
  <div data-media-figure>{#if framed}<div data-media-frame><Child child={figure} /></div>{:else}<Child child={figure} />{/if}</div>
{/snippet}

<div class={classes} {...rest}>
  <div class={beside ? "switcher" : "stack"}>
    {#if figure?.component && placement !== "end"}{@render shown()}{/if}
    <div class="stack">
      {#if eyebrow}<span data-media-eyebrow>{eyebrow}</span>{/if}
      {#if title}<h3>{title}</h3>{/if}
      {#if text}<p>{text}</p>{/if}
      {#if list?.component}<Child child={list} />{/if}
      {@render children?.()}
      {#if actions.length > 0}
        <div class="cluster">
          {#each actions as action}<Child child={action} />{/each}
        </div>
      {/if}
    </div>
    {#if figure?.component && placement === "end"}{@render shown()}{/if}
  </div>
</div>
