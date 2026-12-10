<script lang="ts">
  // Testimonial: structure only. The quote, rating and attribution are all data.
  import type { Snippet } from "svelte";
  let {
    quote,
    rating = 5,
    name,
    location,
    variant = "tertiary",
    class: className = "",
    children,
    ...rest
  }: Record<string, any> & { children?: Snippet } = $props();

  const classes = $derived(["testimonial", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
  const stars = $derived(Math.max(0, Math.min(5, Number(rating) || 0)));
</script>

<figure class={classes} {...rest}>
  <div class="stack">
    <p data-testimonial-rating role="img" aria-label={`${stars} out of 5 stars`}>
      <span aria-hidden="true">{"★".repeat(stars)}{"☆".repeat(5 - stars)}</span>
    </p>
    {#if quote}<blockquote>{quote}</blockquote>{/if}
    <div class="cluster">
      {#if name}<cite>{name}</cite>{/if}
      {#if location}<small>{location}</small>{/if}
    </div>
    {@render children?.()}
  </div>
</figure>
