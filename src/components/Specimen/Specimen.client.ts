// Specimen in the browser: puts every instance in a Specimen into the state its Select chooses.
const ATTRIBUTES: Record<string, [string, string]> =
  { disabled: ["aria-disabled", "true"], buffering: ["aria-busy", "true"], open: ["aria-expanded", "true"], current: ["aria-current", "page"] };
type Record_ = { properties: string[]; attributes: [string, string | null][] };
const applied = new WeakMap<HTMLElement, Record_>();

const clear = (el: HTMLElement) => {
  /** Undo whatever a Specimen applied to an element. */
  const was = applied.get(el);
  if (!was) return;
  for (const p of was.properties) el.style.removeProperty(p);
  for (const [name, value] of was.attributes) value === null ? el.removeAttribute(name) : el.setAttribute(name, value);
  applied.delete(el);
};

const apply = (box: HTMLElement, state: string) => {
  /** Put every instance in a Specimen into one state. */
  const { channels, selector } = JSON.parse(box.dataset.specimen!) as { channels: Record<string, string[]>; selector: string };
  const targets = [...box.querySelectorAll<HTMLElement>("[data-specimen-instance]")].flatMap((figure) =>
    selector ? [...figure.querySelectorAll<HTMLElement>(selector)] : []);
  for (const el of targets) {
    clear(el);
    if (state === "static") continue;
    const record: Record_ = { properties: [], attributes: [] };
    const attribute = ATTRIBUTES[state];
    if (attribute) {
      record.attributes.push([attribute[0], el.getAttribute(attribute[0])]);
      el.setAttribute(attribute[0], attribute[1]);
    } else {
      for (const property of channels[state] ?? []) {
        el.style.setProperty(property, `var(--${state}-${property})`);
        record.properties.push(property);
      }
    }
    applied.set(el, record);
  }
};

// Connect each Specimen's Select to its instances.
for (const box of document.querySelectorAll<HTMLElement>("[data-specimen]")) {
  const select = box.querySelector<HTMLSelectElement>("[data-specimen-state]");
  if (select) select.onchange = () => apply(box, select.value);
}
