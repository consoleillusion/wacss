// The browser's half of wacss:render. In the browser every child given as data arrives drawn, as
// html, so nothing here is ever called; it exists so that Render can be compiled for the browser.
export function island(): string {
  throw new Error("wacss: islands are drawn on the server");
}
export function enhanced(): true {
  return true;
}
