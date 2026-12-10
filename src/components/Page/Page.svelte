<script lang="ts">
  // Page: the webpage, rendered as the document's body. Its rules select body, so any body on a
  // wacss page is styled as Page.
  import type { Snippet } from "svelte";
  let { children, ...attributes }: Record<string, any> & { children?: Snippet } = $props();
</script>

<body {...attributes}>{@render children?.()}</body>
