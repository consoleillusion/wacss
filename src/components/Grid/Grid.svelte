<script lang="ts">
  // Grid: equal cells, as many to a row as fit. Its items are drawn by the shared renderer; its
  // children, if any, follow them.
  import type { Snippet } from "svelte";
  import Render from "../../lib/Render.svelte";

  let {
    items = [],
    minItemWidth,
    variant = "tertiary",
    class: className = "",
    style,
    children,
    ...rest
  }: Record<string, any> & { children?: Snippet } = $props();

  const classes = $derived(["grid", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
  const styles = $derived([minItemWidth ? `--grid-min: ${minItemWidth}` : "", style ?? ""].filter(Boolean).join("; "));
</script>

<div class={classes} style={styles || undefined} {...rest}>
  <Render {items} />
  {@render children?.()}
</div>
