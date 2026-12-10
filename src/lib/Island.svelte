<script lang="ts">
  // Island: the root of a component that runs in the browser. The server draws it, and the page's
  // loader hydrates the same thing with the same props, so the two agree. Children arrive drawn,
  // as html.
  import type { Component as SvelteComponent } from "svelte";

  let { component: Component, props = {}, html }:
    { component: SvelteComponent<any>; props?: Record<string, unknown>; html?: string } = $props();
</script>

{#if html !== undefined}<Component {...props}>{@html html}</Component>{:else}<Component {...props} />{/if}
