// Resolves the colors of every palette in both modes and writes two files for the
// book's Palettes chapter: design/palettes.json, each color as the opaque hex it
// is drawn with, and design/palettes-exact.json, each color as its oklch value
// before rounding. Both are computed from the configuration in tokens.json with
// a color library, so no browser is needed. The build fails if any text falls
// below WCAG AAA on the fill it is derived from.
// Needs dist/tokens.json (bun run generate:tokens).
import { readFile, writeFile } from "node:fs/promises";
import Color from "colorjs.io";

const ROOT = new URL("..", import.meta.url).pathname;
const DATA = JSON.parse(await readFile(`${ROOT}dist/tokens.json`, "utf8"));
const PALETTES: { name: string; hue: number }[] = DATA.colors.palettes;
const DECOR: { name: string; turn: number; light: Tone; dark: Tone }[] = DATA.colors.decor;
const INTENT: { colors: { name: string; hue: number }[]; light: Tone; dark: Tone; mix: number } = DATA.colors.intent;
const MODES = ["light", "dark"] as const;
const AAA = 7;
type Tone = { lightness: number; chroma: number };
type Oklch = { l: number; c: number; h: number };

const num = (x: number, digits = 4) => String(Number(x.toFixed(digits)));

const colorOf = ({ l, c, h }: Oklch) => new Color("oklch", [l, c, h]);

const oklchOf = (color: Color): Oklch => {
  const [l, c, h] = color.to("oklch").coords;
  return { l, c, h: Number.isFinite(h) ? h : 0 };
};

const hexOf = (color: Color) => {
  /**
   * The sRGB bytes a browser draws for a color. Chrome clips out-of-gamut
   * channels; it does not perceptually remap them.
   */
  const rgb = color.to("srgb").coords
    .map((x) => Math.max(0, Math.min(1, x)))
    .map((x) => Math.round(x * 255));
  return "#" + rgb.map((x) => x.toString(16).padStart(2, "0")).join("");
};

const cssOf = (color: Color) => {
  const { l, c, h } = oklchOf(color);
  return `oklch(${num(l)} ${num(c)} ${num(h)})`;
};

const evaluate = (expression: string, l: number) => {
  /**
   * Evaluate an arithmetic expression from a derived-color template, with `l`
   * standing for the background's oklch lightness.
   */
  const arithmetic = expression.replace(/^calc\((.*)\)$/, "$1").replace(/\bl\b/g, String(l));
  if (!/^[\d\s+\-*/().eE]+$/.test(arithmetic)) throw new Error(`unsupported derived color: ${expression}`);
  return Function(`"use strict"; return (${arithmetic});`)() as number;
};

const clamp = (value: number, low: number, high: number) => Math.min(high, Math.max(low, value));

const splitArgs = (text: string) => {
  /** Split a CSS function's arguments on the commas outside nested parentheses. */
  const args: string[] = [];
  let depth = 0;
  let start = 0;
  for (let i = 0; i < text.length; i++) {
    if (text[i] === "(") depth++;
    else if (text[i] === ")") depth--;
    else if (text[i] === "," && depth === 0) {
      args.push(text.slice(start, i).trim());
      start = i + 1;
    }
  }
  args.push(text.slice(start).trim());
  return args;
};

const composite = (foreground: Color, background: Color, alpha: number) => {
  /** The opaque color a browser draws when a translucent text color sits on a fill. */
  const f = foreground.to("srgb").coords;
  const b = background.to("srgb").coords;
  return new Color("srgb", [0, 1, 2].map((i) => alpha * f[i]! + (1 - alpha) * b[i]!));
};

const derive = (template: string, background: Color): Color => {
  /**
   * Apply a derived-color template from vocabulary.dhall to one background. Text is
   * near-white or near-black at its own opacity, composited onto the fill; borders are opaque.
   */
  const text = template.match(/^oklch\(from \{background\} (.+) 0 0 \/\s*([\d.]+)\)$/);
  if (text) {
    const args = text[1]!;
    if (!args.startsWith("clamp(") || !args.endsWith(")")) throw new Error(`unsupported derived color: ${template}`);
    const [low, choice, high] = splitArgs(args.slice(6, -1));
    if (!low || !choice || !high) throw new Error(`unsupported derived color: ${template}`);
    const lightness = clamp(evaluate(choice, oklchOf(background).l), evaluate(low, 0), evaluate(high, 0));
    return composite(new Color("oklch", [lightness, 0, 0]), background, Number(text[2]));
  }
  const border = template.match(/^oklch\(from \{background\} (.+) c h\)$/);
  if (border) {
    const { c, h } = oklchOf(background);
    return colorOf({ l: evaluate(border[1]!, oklchOf(background).l), c, h });
  }
  throw new Error(`unsupported derived color: ${template}`);
};

const main = async () => {
  const out: Record<string, Record<string, Record<string, string>>> = {};
  const exact: Record<string, Record<string, Record<string, string>>> = {};
  for (const palette of PALETTES) {
    out[palette.name] = {};
    exact[palette.name] = {};
    for (const mode of MODES) {
      const direct: Record<string, Color> = {};
      for (const decor of DECOR)
        direct[`color-${decor.name}`] = colorOf({ l: decor[mode].lightness, c: decor[mode].chroma, h: palette.hue + decor.turn });
      for (const intent of INTENT.colors) {
        /**
         * Mirror semantic.scss's intent color: its fixed hue with a small share of the
         * prima's complement, mixed in oklch so lightness and chroma stay where they were set.
         */
        const tone = { l: INTENT[mode].lightness, c: INTENT[mode].chroma };
        const base = colorOf({ ...tone, h: intent.hue });
        const complement = colorOf({ ...tone, h: (palette.hue + 180) % 360 });
        direct[`color-${intent.name}`] = base.mix(complement, INTENT.mix / 100, { space: "oklch", premultiplied: true });
      }

      const values: Record<string, Color> = {};
      for (const [key, background] of Object.entries(direct)) {
        values[key] = background;
        values[`text-${key.slice(6)}`] = derive(DATA.vocabulary.derived.color, background);
        values[`border-${key.slice(6)}`] = derive(DATA.vocabulary.derived["border-color"], background);
        const ratio = background.contrast(values[`text-${key.slice(6)}`]!, "WCAG21");
        if (ratio < AAA)
          throw new Error(`${palette.name} ${mode} ${key}: text contrast ${num(ratio, 2)}:1 is below WCAG AAA (${AAA}:1)`);
      }
      out[palette.name]![mode] = Object.fromEntries(Object.entries(values).map(([key, value]) => [key, hexOf(value)]));
      exact[palette.name]![mode] = Object.fromEntries(Object.entries(values).map(([key, value]) => [key, cssOf(value)]));
    }
  }
  await writeFile(`${ROOT}design/palettes.json`, JSON.stringify(out, null, 2) + "\n");
  await writeFile(`${ROOT}design/palettes-exact.json`, JSON.stringify(exact, null, 2) + "\n");
  console.log("design/palettes.json and design/palettes-exact.json written; every fill passes WCAG AAA");
};

await main();
