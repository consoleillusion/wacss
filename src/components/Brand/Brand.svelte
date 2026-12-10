<script lang="ts">
  // Brand: structure only. Its anchor holds the logo, the wordmark and the tagline, so the whole
  // mark is one link. The generated part rules keep the anchor free of Link's underline.
  let { href = "/", logo, logoAlt = "", name, subtitle, class: className = "", ...rest }: Record<string, any> = $props();

  const classes = $derived(["brand", className].filter(Boolean).join(" "));
</script>

<div class={classes} {...rest}>
  <a {href}>
    {#if logo}<img src={logo} alt={logoAlt} />{/if}
    <span class="cluster">
      <strong>{name}</strong>
      {#if subtitle}<small>{subtitle}</small>{/if}
    </span>
  </a>
</div>
