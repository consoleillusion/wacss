<script lang="ts">
  // ThemeSwitcher: a theme Select, a palette Select and a ModeToggle. Every choice is set on the
  // html element and remembered; the script in the head restores them before the page is drawn,
  // and ThemeSwitcher.client.ts connects the controls.
  import Select from "../Select/Select.svelte";
  import Render from "../../lib/Render.svelte";

  let {
    themes = [],
    palettes = [],
    themeLabel = "Theme",
    paletteLabel = "Palette",
    variant = "tertiary",
    class: className = "",
    ...rest
  }: Record<string, any> = $props();

  const names = $derived(themes.map((t: { name: string }) => t.name));
  const themePalettes = $derived(Object.fromEntries(themes.map((t: { name: string; palette: string }) => [t.name, t.palette])));
  const classes = $derived(["theme-switcher", variant === "tertiary" ? "" : variant, className].filter(Boolean).join(" "));
  // Restores the remembered choices before the page is drawn. JSON is valid JavaScript; "<" is
  // escaped so that no value can close the script.
  const restore = $derived(
    `<script>(()=>{const names=${JSON.stringify(names).replace(/</g, "\\u003c")},palettes=${JSON.stringify(palettes).replace(/</g, "\\u003c")};` +
      `try{const root=document.documentElement;` +
      `const mode=localStorage.getItem("wacss:mode"),theme=localStorage.getItem("wacss:theme");` +
      `const palette=localStorage.getItem("wacss:palette");` +
      `if(mode==="light"||mode==="dark")root.dataset.mode=mode;` +
      `if(theme&&names.includes(theme))root.dataset.theme=theme;` +
      `if(palette&&palettes.includes(palette))root.dataset.palette=palette;` +
      `}catch{}})()</` + `script>`,
  );
</script>

<svelte:head>{@html restore}</svelte:head>

<div class={classes} data-theme-switcher={JSON.stringify(themePalettes)} {...rest}>
  <Select label={themeLabel} options={names} data-theme-switcher-theme />
  <Select label={paletteLabel} options={palettes} data-theme-switcher-palette />
  <Render items={[{ component: "ModeToggle" }]} />
</div>
