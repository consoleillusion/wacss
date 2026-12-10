<script lang="ts">
  // Specimen: a state Select, then the component in each variant under a label. The instances are
  // drawn by the shared renderer, so a component that runs in the browser stays live;
  // Specimen.client.ts applies the chosen state to them.
  import Select from "../Select/Select.svelte";
  import Render from "../../lib/Render.svelte";

  let {
    component,
    data = {},
    variants = ["tertiary"],
    states = ["static"],
    channels = {},
    selector = "",
    children = [],
    stateLabel = "State",
    variant = "tertiary",
    class: className = "",
    ...rest
  }: Record<string, any> = $props();

  const classes = $derived(["specimen", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
</script>

<div class={classes} data-specimen={JSON.stringify({ channels, selector })} {...rest}>
  <Select label={stateLabel} options={states} disabled={states.length < 2} data-specimen-state />
  {#each variants as v}
    <figure data-specimen-instance>
      <figcaption>{v}</figcaption>
      <Render items={[{ component, data: v === "tertiary" ? data : { ...data, variant: v }, children }]} />
    </figure>
  {/each}
</div>
