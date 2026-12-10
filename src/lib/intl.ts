// The Intl the server renders with. QuickJS has no Intl, and LayerChart reads Intl.Locale when it
// loads. No component formats anything while it is drawn on the server, so this answers that one
// read and nothing else: any formatter throws, so a component that formats on the server fails
// with a clear message instead of drawing different text from the browser.
if (typeof Intl === "undefined") {
  const unavailable = (what: string) =>
    function () {
      throw new Error(`wacss: Intl.${what} is not available while a page is drawn on the server`);
    };
  (globalThis as any).Intl = {
    Locale: class Locale {
      baseName: string;
      constructor(tag: string) {
        this.baseName = String(tag);
      }
    },
    NumberFormat: unavailable("NumberFormat"),
    DateTimeFormat: unavailable("DateTimeFormat"),
    PluralRules: unavailable("PluralRules"),
    Collator: unavailable("Collator"),
    RelativeTimeFormat: unavailable("RelativeTimeFormat"),
    ListFormat: unavailable("ListFormat"),
  };
}
