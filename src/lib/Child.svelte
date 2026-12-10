<script lang="ts">
  // Child: one component given as data inside another, { component, data }. Inside an island the
  // child arrives already drawn, as html, and is shown as it is; anywhere else it is drawn by Render.
  import Render, { type Item } from "./Render.svelte";

  let { child }: { child?: (Item & { html?: string }) | null } = $props();
</script>

{#if child?.html !== undefined}{@html child.html}{:else if child?.component}<Render items={[child]} />{/if}
