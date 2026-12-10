// ThemeSwitcher in the browser: connects every ThemeSwitcher on the page to the html element and
// to storage.
const root = document.documentElement;

const remember = (key: string, value: string | null) => {
  /** Store a choice, or forget it, where the browser allows storage. */
  try { value === null ? localStorage.removeItem(key) : localStorage.setItem(key, value); } catch {}
};

for (const box of document.querySelectorAll<HTMLElement>("[data-theme-switcher]")) {
  const themePalettes: Record<string, string> = JSON.parse(box.dataset.themeSwitcher!);
  const theme = box.querySelector<HTMLSelectElement>("[data-theme-switcher-theme]")!;
  const palette = box.querySelector<HTMLSelectElement>("[data-theme-switcher-palette]")!;
  theme.value = root.dataset.theme ?? theme.options[0]!.value;
  palette.value = root.dataset.palette ?? themePalettes[theme.value] ?? palette.options[0]!.value;
  theme.onchange = () => {
    // A new theme brings its own palette, so a palette chosen before is dropped.
    root.dataset.theme = theme.value;
    delete root.dataset.palette;
    remember("wacss:theme", theme.value);
    remember("wacss:palette", null);
    palette.value = themePalettes[theme.value] ?? palette.options[0]!.value;
  };
  palette.onchange = () => {
    root.dataset.palette = palette.value;
    remember("wacss:palette", palette.value);
  };
}
