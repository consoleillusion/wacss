// The console the server renders with. QuickJS has none, and libraries write warnings to it while
// a page is drawn. Each message is kept, and renderPage returns the page's messages with the page,
// so the binary reports them as warnings for that page.
export const messages: string[] = [];

if (typeof console === "undefined") {
  const keep = (...parts: unknown[]) => {
    messages.push(parts.map((p) => (typeof p === "string" ? p : JSON.stringify(p))).join(" "));
  };
  (globalThis as any).console = { log: keep, info: keep, warn: keep, error: keep, debug: keep };
}
