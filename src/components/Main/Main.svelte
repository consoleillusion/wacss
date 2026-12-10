<script lang="ts">
  // Main: the page's main landmark. Its rules select main; it is laid out by the layout helpers
  // given as its class.
  import type { Snippet } from "svelte";
  let { class: className, children, ...rest }: Record<string, any> & { children?: Snippet } = $props();
</script>

<main class={className} {...rest}>{@render children?.()}</main>
