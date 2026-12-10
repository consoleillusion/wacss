<script lang="ts">
  // Link: an anchor driven by data. Styled by the generated `a` element rules.
  import type { Snippet } from "svelte";
  let { href, label, current = false, class: className, children, ...rest }: Record<string, any> & { children?: Snippet } = $props();
</script>

<a {href} class={className} aria-current={current ? "page" : undefined} {...rest}>{label}{@render children?.()}</a>
