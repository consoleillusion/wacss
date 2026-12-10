// FilterGrid in the browser: filters each FilterGrid's figures by the choices of its own controls.
type Change = { name: string; value: string };

for (const grid of document.querySelectorAll<HTMLElement>("[data-filter-grid]")) {
  const chosen: Record<string, string | null> = {};
  grid.addEventListener("segmentedchange", (event) => {
    // Only this grid's own controls filter it, and only its own items: a FilterGrid shown
    // inside another keeps its events and items to itself.
    if ((event.target as HTMLElement).closest("[data-filter-grid]") !== grid) return;
    const { name, value } = (event as CustomEvent<Change>).detail;
    chosen[name] = value === "all" ? null : value;
    for (const figure of grid.querySelectorAll<HTMLElement>(":scope > .grid > [data-filter-grid-item]"))
      figure.hidden = Object.entries(chosen).some(([k, v]) => v !== null && figure.getAttribute(`data-tag-${k}`) !== v);
  });
}
