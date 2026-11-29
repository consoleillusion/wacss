<script lang="ts">
  // SegmentedControl: groups of Chips, one choice in each. Choosing calls onchange and
  // dispatches a bubbling segmentedchange event, so a page can drive a filter or a view.
  type Option = { label: string; value: string };
  type Group = { name: string; label: string; value?: string; options: Option[] };

  let {
    label = "Segmented control",
    groups = $bindable([]),
    onchange,
    class: className = "",
    ...restProps
  }: {
    label?: string;
    groups?: Group[];
    onchange?: (change: { name: string; value: string }) => void;
    class?: string;
    [key: string]: unknown;
  } = $props();

  let root: HTMLElement;
  const classes = $derived(["segmented-control", className].filter(Boolean).join(" "));
  const current = (group: Group) => group.value ?? group.options[0]?.value ?? "";

  function select(group: Group, option: Option, report = true) {
    // Purpose: keep one choice in the group, then report it as a prop and an event
    groups = groups.map((g) => (g.name === group.name ? { ...g, value: option.value } : g));
    if (!report) return;
    const detail = { name: group.name, value: option.value };
    onchange?.(detail);
    root?.dispatchEvent(new CustomEvent("segmentedchange", { detail, bubbles: true }));
  }

  function keydown(event: KeyboardEvent, group: Group) {
    // Purpose: move and choose within a group with the arrow keys, Home and End
    const buttons = [...(event.currentTarget as HTMLElement).querySelectorAll<HTMLButtonElement>("button")];
    const at = buttons.indexOf(event.target as HTMLButtonElement);
    const to =
      event.key === "ArrowRight" ? (at + 1) % buttons.length
      : event.key === "ArrowLeft" ? (at - 1 + buttons.length) % buttons.length
      : event.key === "Home" ? 0
      : event.key === "End" ? buttons.length - 1
      : -1;
    if (at < 0 || to < 0) return;
    event.preventDefault();
    buttons[to]!.focus();
    select(group, { label: buttons[to]!.textContent ?? "", value: buttons[to]!.value });
  }
</script>

<div {...restProps} bind:this={root} class={classes} role="group" aria-label={label}>
  {#each groups as group (group.name)}
    <div class="segmented-control-group" role="group" aria-label={group.label} onkeydown={(event) => keydown(event, group)}>
      {#each group.options as option (option.value)}
        <button
          type="button"
          class="chip"
          value={option.value}
          aria-pressed={current(group) === option.value}
          onclick={() => select(group, option)}
        >{option.label}</button>
      {/each}
    </div>
  {/each}
</div>
