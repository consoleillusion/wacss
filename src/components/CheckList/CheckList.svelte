<script lang="ts">
  // CheckList: structure only. Its tick is another component, given as data ({ component, data }).
  import Child from "../../lib/Child.svelte";

  let {
    icon = { component: "Icon", data: { name: "check" } },
    items = [],
    variant = "tertiary",
    class: className = "",
    ...rest
  }: Record<string, any> = $props();

  const classes = $derived(["check-list", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<ul class={classes} {...rest}>
  {#each items as item}
    <li>
      {#if icon?.component}<span data-check-icon><Child child={icon} /></span>{/if}
      <span>{item}</span>
    </li>
  {/each}
</ul>
