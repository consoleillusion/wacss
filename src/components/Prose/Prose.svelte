<script lang="ts">
  // Prose: a heading, paragraphs and a line of links, arranged by the stack layout helper.
  import Link from "../Link/Link.svelte";

  let {
    heading,
    level = "2",
    paragraphs = [],
    links = [],
    linksLabel = "See also",
    variant = "tertiary",
    class: className = "",
    ...rest
  }: Record<string, any> = $props();

  const classes = $derived(["prose", "stack", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<div class={classes} {...rest}>
  {#if heading}<svelte:element this={level === "1" ? "h1" : "h2"}>{heading}</svelte:element>{/if}
  {#each paragraphs as text}<p>{text}</p>{/each}
  {#if links.length > 0}
    <p>
      {linksLabel}{" "}{#each links as link, i}{#if i > 0}{i === links.length - 1 ? " and " : ", "}{/if}<Link href={link.href} label={link.label} />{/each}.
    </p>
  {/if}
</div>
