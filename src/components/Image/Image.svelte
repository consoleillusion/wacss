<script lang="ts">
  // Image: structure only. The picture's address and alternative text are data; its shape comes
  // from the generated aspect-ratio and object-fit tokens.
  let {
    src,
    alt = "",
    width,
    height,
    loading = "lazy",
    decoding = "async",
    variant = "tertiary",
    class: className = "",
    ...rest
  }: Record<string, any> = $props();

  const classes = $derived(["image", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<img class={classes} {src} {alt} {width} {height} {loading} {decoding} {...rest} />
