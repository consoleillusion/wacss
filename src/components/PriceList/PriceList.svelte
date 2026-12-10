<script lang="ts">
  // PriceList: structure only. Each row is a pair of strings given as data.
  let { items = [], variant = "tertiary", class: className = "", ...rest }: Record<string, any> = $props();

  const classes = $derived(["price-list", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<div class={classes} {...rest}>
  <div class="stack">
    {#each items as item}
      <div data-price-row>
        <span data-price-label>{item.label}</span>
        <strong data-price-value>{item.value}</strong>
      </div>
    {/each}
  </div>
</div>
