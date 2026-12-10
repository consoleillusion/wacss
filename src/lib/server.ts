// The server bundle's entry: the module the binary loads into QuickJS. It sets renderPage on the
// global object, which the binary calls once for each page.
import { renderPage } from "./render-server";

(globalThis as any).renderPage = renderPage;
