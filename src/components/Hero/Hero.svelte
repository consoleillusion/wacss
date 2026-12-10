<script lang="ts">
  // Hero: structure only. Its actions are other components, given as data ({ component, data }).
  // The photograph is data too, passed to the generated background rule as a custom property.
  import type { Snippet } from "svelte";
  import Child from "../../lib/Child.svelte";

  let {
    as: tag = "section",
    image,
    eyebrow,
    title,
    titleAccent,
    text,
    actions = [],
    centered = false,
    variant = "tertiary",
    class: className = "",
    style,
    children,
    ...rest
  }: Record<string, any> & { children?: Snippet } = $props();

  const classes = $derived(["hero", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
  const styles = $derived(
    [image ? `--hero-image: url('${image}');` : "", centered ? "justify-items: center; text-align: center;" : "", style]
      .filter(Boolean)
      .join(" ") || undefined,
  );
</script>

<svelte:element this={tag} class={classes} style={styles} data-hero-image={image ? "" : undefined} {...rest}>
  <div class="stack" data-hero-content>
    {#if eyebrow}<span data-hero-eyebrow>{eyebrow}</span>{/if}
    {#if title}
      <h1>
        {title}
        {#if titleAccent}<br /><span data-hero-accent>{titleAccent}</span>{/if}
      </h1>
    {/if}
    {#if text}<p>{text}</p>{/if}
    {#if actions.length > 0}
      <div class="cluster" style={centered ? "--cluster-justify: center" : undefined}>
        {#each actions as action}<Child child={action} />{/each}
      </div>
    {/if}
    {@render children?.()}
  </div>
</svelte:element>
