<script lang="ts">
  // Badge: a short label that marks something. Not interactive; a pressable label is a Chip.
  let { label, variant = "tertiary", class: className = "", ...rest }: Record<string, any> = $props();
  // The default variant has no class; any other is its class.
  const classes = $derived(["badge", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<span class={classes} {...rest}>{label}</span>
