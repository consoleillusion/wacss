// Resolves the colors of every palette in both modes and writes two files for the
// book's Palettes chapter: design/palettes.json, each color as the opaque hex it
// is drawn with, and design/palettes-exact.json, each color as its oklch value
// before rounding. Both are computed from the configuration in tokens.json with
// a color library, so no browser is needed.
// Needs dist/tokens.json (bun run generate:tokens).
import { readFile, writeFile } from "node:fs/promises";
import Color from "colorjs.io";

const ROOT = new URL("..", import.meta.url).pathname;
const DATA = JSON.parse(await readFile(`${ROOT}dist/tokens.json`, "utf8"));
const PALETTES: { name: string; hue: number }[] = DATA.colors.palettes;
const DECOR: { name: string; turn: number; light: Tone; dark: Tone }[] = DATA.colors.decor;
const INTENT: { colors: { name: string; hue: number }[]; light: Tone; dark: Tone } = DATA.colors.intent;
const MODES = ["light", "dark"] as const;
type Tone = { lightness: number; chroma: number };
type Oklch = { l: number; c: number; h: number };

const num = (x: number, digits = 4) => String(Number(x.toFixed(digits)));

const css = ({ l, c, h }: Oklch) => `oklch(${num(l)} ${num(c)} ${num(h)})`;

const hex = (color: Oklch) => {
  // Purpose: the sRGB bytes a browser draws for an opaque oklch color. Chrome
  // clips out-of-gamut channels; it does not perceptually remap them.
  const rgb = new Color(css(color)).to("srgb").coords
    .map((x) => Math.max(0, Math.min(1, x)))
    .map((x) => Math.round(x * 255));
  return "#" + rgb.map((x) => x.toString(16).padStart(2, "0")).join("");
};

const calc = (expression: string, l: number) => {
  // Purpose: evaluate an arithmetic expression from vocabulary.dhall's derived-color
  // templates, with `l` standing for the background's oklch lightness.
  const arithmetic = expression.replace(/^calc\((.*)\)$/, "$1").replace(/\bl\b/g, String(l));
  if (!/^[\d\s+\-*/().eE]+$/.test(arithmetic)) throw new Error(`unsupported derived color: ${expression}`);
  return Function(`"use strict"; return (${arithmetic});`)() as number;
};

const derive = (template: string, background: Oklch): Oklch => {
  // Purpose: apply a derived-color template such as
  // `oklch(from {background} calc(1 - l) c h)` to one background color.
  const match = template.match(/^oklch\(from \{background\} (.+) c h\)$/);
  if (!match) throw new Error(`unsupported derived color: ${template}`);
  return { l: calc(match[1]!, background.l), c: background.c, h: background.h };
};

const main = async () => {
  const out: Record<string, Record<string, Record<string, string>>> = {};
  const exact: Record<string, Record<string, Record<string, string>>> = {};
  for (const palette of PALETTES) {
    out[palette.name] = {};
    exact[palette.name] = {};
    for (const mode of MODES) {
      const direct: Record<string, Oklch> = {};
      for (const decor of DECOR)
        direct[`color-${decor.name}`] = { l: decor[mode].lightness, c: decor[mode].chroma, h: palette.hue + decor.turn };
      for (const intent of INTENT.colors)
        direct[`color-${intent.name}`] = { l: INTENT[mode].lightness, c: INTENT[mode].chroma, h: intent.hue };

      const values: Record<string, Oklch> = {};
      for (const [key, color] of Object.entries(direct)) {
        values[key] = color;
        values[`text-${key.slice(6)}`] = derive(DATA.vocabulary.derived.color, color);
        values[`border-${key.slice(6)}`] = derive(DATA.vocabulary.derived["border-color"], color);
      }
      out[palette.name]![mode] = Object.fromEntries(Object.entries(values).map(([key, value]) => [key, hex(value)]));
      exact[palette.name]![mode] = Object.fromEntries(Object.entries(values).map(([key, value]) => [key, css(value)]));
    }
  }
  await writeFile(`${ROOT}design/palettes.json`, JSON.stringify(out, null, 2) + "\n");
  await writeFile(`${ROOT}design/palettes-exact.json`, JSON.stringify(exact, null, 2) + "\n");
  console.log("design/palettes.json and design/palettes-exact.json written");
};

await main();
