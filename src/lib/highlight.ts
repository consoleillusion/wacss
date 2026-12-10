// Highlighting for CodeBlock, on the server only. Shiki's JavaScript regex engine needs no
// WebAssembly, and its synchronous highlighter suits a page drawn in one pass. Its css-variables
// theme colors each token with one of its variables (--syntax-*), which CodeBlock's own rule sets
// from the palette. These are the languages a CodeBlock can show.
//
// QuickJS allows at most 255 capture groups in a regular expression. The TypeScript and
// JavaScript grammars each have a pattern with more, which finds a function assigned to a name;
// in forgiving mode a pattern that cannot be compiled never matches, so such a name is colored
// as any other name, and everything else is highlighted as Shiki highlights it anywhere.
import { createHighlighterCoreSync, createCssVariablesTheme } from "shiki/core";
import { createJavaScriptRegexEngine } from "shiki/engine/javascript";
import css from "@shikijs/langs/css";
import html from "@shikijs/langs/html";
import javascript from "@shikijs/langs/javascript";
import json from "@shikijs/langs/json";
import shellscript from "@shikijs/langs/shellscript";
import typescript from "@shikijs/langs/typescript";

const theme = createCssVariablesTheme({ name: "wacss", variablePrefix: "--syntax-", fontStyle: true });
const highlighter = createHighlighterCoreSync({
  themes: [theme],
  langs: [css, html, javascript, json, shellscript, typescript],
  engine: createJavaScriptRegexEngine({ target: "ES2018", forgiving: true }),
});

export function highlight(code: string, lang: string): string {
  /** The code as highlighted html, without Shiki's own <pre>, which carries inline colors. */
  return highlighter
    .codeToHtml(code, { lang, theme: "wacss" })
    .replace(/^<pre[^>]*>/, "")
    .replace(/<\/pre>\s*$/, "");
}
