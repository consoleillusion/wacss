<script lang="ts">
  // Rating: structure only. The score and its label are data.
  let { value = 5, label, variant = "tertiary", class: className = "", ...rest }: Record<string, any> = $props();

  const classes = $derived(["rating", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
  const score = $derived(Math.max(0, Math.min(5, Number(value) || 0)));
  const stars = $derived(Math.round(score));
</script>

<p class={classes} {...rest}>
  <span data-rating-stars role="img" aria-label={`${score} out of 5 stars`}>
    <span aria-hidden="true">{"★".repeat(stars)}{"☆".repeat(5 - stars)}</span>
  </span>{#if label}{" "}<span data-rating-label>{label}</span>{/if}
</p>
