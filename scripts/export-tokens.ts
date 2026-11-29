// Exports every design token in the Design Tokens Community Group format, 2025.10
// (https://www.designtokens.org/tr/2025.10/), into dist/dtcg/:
//
//   wacss.tokens.json            every token, as it resolves in the default palette and mode
//   <palette>-<mode>.tokens.json the tokens whose value differs in that palette and mode
//   wacss.resolver.json          a resolver with one modifier, "palette-mode", choosing among them
//
// A token whose CSS value is a single reference, var(--x), is exported as an alias, {group.x}.
// Any other value is exported resolved, with its CSS expression kept under
// $extensions["org.wacss"].css, since the format has no calculations. Values the format has
// no type for (percentages, transforms, filters, keywords) are listed, with their CSS, under the
// root $extensions["org.wacss"].unsupported.
//
// Resolution is done in TypeScript with colorjs.io. No browser is needed.
// Run after `bun run generate:tokens`.
import Color from "colorjs.io";
import { mkdir, readFile, writeFile } from "node:fs/promises";

const ROOT = new URL("../", import.meta.url).pathname;
const DIST = `${ROOT}dist/`;
const OUT = `${DIST}dtcg/`;
// The palettes, from palettes.dhall by way of tokens.json; the first is the default.
const PALETTES: string[] = JSON.parse(await readFile(`${DIST}tokens.json`, "utf8")).colors.palettes.map((p: { name: string }) => p.name);
const MODES = ["dark", "light"];
const DEFAULT = `${PALETTES[0]}-dark`;
// Chromium resolves 1ch against its default font; keep that one browser-specific metric here
// so the exported dimensions match what the stylesheet renders.
const CH_PX = 9.15203;

type Token = { name: string; level: number; group: string; value: string; refs: string[] };
type Resolved = { type: string; value: unknown } | undefined;
type Numeric = { value: number; unit: string };
type Value =
  | { kind: "number"; value: number }
  | { kind: "dimension"; value: number }
  | { kind: "duration"; value: number }
  | { kind: "percentage"; value: number }
  | { kind: "color"; value: Color | null }
  | { kind: "font-family"; value: string[] }
  | { kind: "bezier"; value: number[] }
  | { kind: "shadow"; value: unknown }
  | { kind: "unsupported" };
type Context = { raw: Record<string, string>; cache: Map<string, Value>; resolving: Set<string> };
type Resolve = (name: string) => Value;

const round = (x: number, digits = 4) => Math.round(x * 10 ** digits) / 10 ** digits;

const isFontFamilyToken = (name: string) => /^--font-(sans|serif|mono)$|^--font-family/.test(name);

// A computed time is serialised in seconds before being read back, which rounds e.g. 843.75ms
// to 843.8ms. Keep that precision when exporting durations.
const durationMs = (ms: number) => Math.round(round(ms / 1000, 4) * 1000 * 1000) / 1000;

const splitTopLevel = (text: string, by: "space" | "comma"): string[] => {
  // Purpose: split a CSS function's arguments without splitting nested expressions.
  const parts: string[] = [];
  let depth = 0;
  let quote = "";
  let start = 0;
  for (let i = 0; i < text.length; i++) {
    const ch = text[i]!;
    if (quote) {
      if (ch === quote) quote = "";
      continue;
    }
    if (ch === '"' || ch === "'") { quote = ch; continue; }
    if (ch === "(") { depth++; continue; }
    if (ch === ")") { depth--; continue; }
    if (depth !== 0) continue;
    if (by === "comma" && ch === "," || by === "space" && /\s/.test(ch)) {
      if (i > start) parts.push(text.slice(start, i).trim());
      if (by === "space") while (/\s/.test(text[i + 1] ?? "")) i++;
      start = i + 1;
    }
  }
  if (start < text.length) parts.push(text.slice(start).trim());
  return parts;
};

const innerOf = (expression: string) => expression.slice(expression.indexOf("(") + 1, -1);

const normalizeUnit = (value: number, unit: string): Numeric => {
  if (unit === "em" || unit === "rem") return { value: round(value * 16), unit: "px" };
  if (unit === "ch") return { value: round(value * CH_PX), unit: "px" };
  if (unit === "s") return { value: Math.round(round(value, 4) * 1000 * 1000) / 1000, unit: "ms" };
  return { value, unit };
};

const tokenize = (text: string): ({ kind: "num"; value: number; unit: string } | { kind: "op"; value: string })[] => {
  const out: ({ kind: "num"; value: number; unit: string } | { kind: "op"; value: string })[] = [];
  for (let i = 0; i < text.length;) {
    if (/\s/.test(text[i]!)) { i++; continue; }
    const number = text.slice(i).match(/^(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?/i);
    if (number) {
      i += number[0].length;
      const unit = text.slice(i).match(/^(px|rem|em|ch|ms|s|%)/)?.[0] ?? "";
      i += unit.length;
      out.push({ kind: "num", ...normalizeUnit(Number(number[0]), unit) });
      continue;
    }
    const op = text[i]!;
    if ("+-*/()".includes(op)) { out.push({ kind: "op", value: op }); i++; continue; }
    throw new Error(`unsupported arithmetic: ${text}`);
  }
  return out;
};

const combine = (a: Numeric, b: Numeric, op: string): Numeric => {
  if (op === "+" || op === "-") {
    if (a.unit && b.unit && a.unit !== b.unit) throw new Error("cannot add different units");
    const value = op === "+" ? a.value + b.value : a.value - b.value;
    return { value, unit: a.unit || b.unit };
  }
  if (op === "*") {
    if (a.unit && b.unit) throw new Error("cannot multiply two units");
    return { value: a.value * b.value, unit: a.unit || b.unit };
  }
  if (b.unit) throw new Error("cannot divide by a unit");
  return { value: a.value / b.value, unit: a.unit };
};

const arithmetic = (expression: string): Numeric => {
  // Purpose: evaluate the + - * / arithmetic CSS calc() allows, preserving one unit.
  const tokens = tokenize(expression);
  let pos = 0;
  const peek = () => tokens[pos];
  const primary = (): Numeric => {
    const token = peek();
    if (!token) throw new Error("incomplete arithmetic");
    if (token.kind === "num") { pos++; return { value: token.value, unit: token.unit }; }
    if (token.value !== "(") throw new Error("unsupported arithmetic");
    pos++;
    const value = expressionValue();
    if (peek()?.value !== ")") throw new Error("unbalanced arithmetic");
    pos++;
    return value;
  };
  const unary = (): Numeric => {
    const token = peek();
    if (token?.kind === "op" && (token.value === "-" || token.value === "+")) {
      pos++;
      const value = unary();
      return { value: token.value === "-" ? -value.value : value.value, unit: value.unit };
    }
    return primary();
  };
  const term = (): Numeric => {
    let left = unary();
    while (peek()?.kind === "op" && (peek()!.value === "*" || peek()!.value === "/")) {
      const op = tokens[pos++]!.value;
      left = combine(left, unary(), op);
    }
    return left;
  };
  const expressionValue = (): Numeric => {
    let left = term();
    while (peek()?.kind === "op" && (peek()!.value === "+" || peek()!.value === "-")) {
      const op = tokens[pos++]!.value;
      left = combine(left, term(), op);
    }
    return left;
  };
  const result = expressionValue();
  if (pos !== tokens.length) throw new Error("unsupported arithmetic");
  return result;
};

const numericText = (value: Value): string => {
  switch (value.kind) {
    case "number": return String(value.value);
    case "dimension": return `${value.value}px`;
    case "duration": return `${value.value}ms`;
    case "percentage": return `${value.value}%`;
    default: throw new Error("a color cannot be used in arithmetic");
  }
};

const numericValue = (value: Numeric): Value =>
  value.unit === "" ? { kind: "number", value: round(value.value) }
  : value.unit === "px" ? { kind: "dimension", value: round(value.value) }
  : value.unit === "ms" ? { kind: "duration", value: round(value.value) }
  : { kind: "percentage", value: round(value.value) };

const replaceFunction = (text: string, name: string, fn: (inner: string) => string): string => {
  // Purpose: replace balanced `name(...)` calls, whose arguments may contain nested parentheses.
  const marker = `${name}(`;
  let out = "";
  for (let i = 0; i < text.length;) {
    if (!text.startsWith(marker, i)) { out += text[i++]; continue; }
    let depth = 1;
    let j = i + marker.length;
    while (j < text.length && depth > 0) {
      if (text[j] === "(") depth++;
      else if (text[j] === ")") depth--;
      if (depth > 0) j++;
    }
    if (depth !== 0) { out += text[i++]; continue; }
    out += fn(text.slice(i + marker.length, j));
    i = j + 1;
  }
  return out;
};

const evaluateNumeric = (expression: string, resolve: Resolve, vars: Record<string, number> = {}): Numeric => {
  let text = replaceFunction(expression, "clamp", (inner) => {
    // Purpose: resolve clamp(low, value, high) to one number before the rest is evaluated.
    const parts = splitTopLevel(inner, "comma").map((part) => evaluateNumeric(part, resolve, vars));
    if (parts.length !== 3 || new Set(parts.map((p) => p.unit)).size > 1) throw new Error("unsupported clamp");
    const [low, value, high] = parts as [Numeric, Numeric, Numeric];
    return numericText(numericValue({ value: Math.min(high.value, Math.max(low.value, value.value)), unit: value.unit }));
  });
  text = replaceFunction(text, "calc", (inner) => numericText(numericValue(evaluateNumeric(inner, resolve, vars))));
  text = text.replace(/var\(\s*(--[\w-]+)\s*\)/g, (_, name: string) => numericText(resolve(name)));
  for (const [name, value] of Object.entries(vars)) text = text.replace(new RegExp(`\\b${name}\\b`, "g"), String(value));
  return arithmetic(text);
};

const substituteNumbers = (expression: string, resolve: Resolve): string => {
  // Purpose: make a color expression computable by evaluating its calc() and numeric var() parts.
  // Color references are left for parseColor to follow, since a color cannot be used in arithmetic.
  let text = replaceFunction(expression, "calc", (inner) => numericText(numericValue(evaluateNumeric(inner, resolve))));
  text = text.replace(/var\(\s*(--[\w-]+)\s*\)/g, (whole, name: string) => {
    const value = resolve(name);
    return value.kind === "color" ? whole : numericText(value);
  });
  return text;
};

const oklchOf = (color: Color) => {
  const [l, c, h] = color.to("oklch").coords;
  return { l: round(l), c: round(c), h: round(Number.isFinite(h) ? h : 0), alpha: round(color.alpha ?? 1) };
};

const toColorValue = (color: Color | null): Value => ({ kind: "color", value: color });

const parseColor = (expression: string, resolve: Resolve): Color | null => {
  const reference = expression.trim().match(/^var\(\s*(--[\w-]+)\s*\)$/)?.[1];
  if (reference) {
    const value = resolve(reference);
    if (value.kind !== "color") throw new Error(`not a color: ${expression}`);
    return value.value;
  }
  const text = substituteNumbers(expression, resolve);
  if (text === "currentColor") return null;
  if (text.startsWith("color-mix(") || text.startsWith("oklch(from ")) {
    const value = text.startsWith("color-mix(") ? colorMix(text, resolve) : relativeColor(text, resolve);
    if (value.kind !== "color") throw new Error(`unsupported color: ${expression}`);
    return value.value;
  }
  try { return new Color(text); } catch { throw new Error(`unsupported color: ${expression}`); }
};

const colorMix = (expression: string, resolve: Resolve): Value => {
  const [spacePart, ...sidesPart] = splitTopLevel(innerOf(expression), "comma");
  if (!spacePart || sidesPart.length !== 2) return { kind: "unsupported" };
  const space = spacePart.replace(/^in\s+/, "").trim();
  const side = (part: string) => {
    const parts = splitTopLevel(part, "space");
    const last = parts.at(-1)!;
    const hasPercent = parts.length > 1 && /^(?:\d|var\()/.test(last);
    const amount = hasPercent ? evaluateNumeric(parts.pop()!, resolve).value : undefined;
    return { color: parseColor(parts.join(" "), resolve), amount };
  };
  const a = side(sidesPart[0]!);
  const b = side(sidesPart[1]!);
  // currentColor is not resolved outside an element. The browser serialises the
  // expression with the concrete side inlined; the same concrete side is used here.
  if (a.color === null || b.color === null) {
    const concrete = [a, b].map((s) => s.color).find((c) => c && (c.alpha ?? 1) > 0);
    return toColorValue(concrete ?? null);
  }
  const weightA = a.amount !== undefined ? a.amount / 100 : b.amount !== undefined ? 1 - b.amount / 100 : 0.5;
  return toColorValue(a.color.mix(b.color, 1 - weightA, { space, premultiplied: true }));
};

const relativeColor = (expression: string, resolve: Resolve): Value => {
  const parts = splitTopLevel(innerOf(expression), "space");
  const slash = parts.indexOf("/");
  const components = slash < 0 ? parts : parts.slice(0, slash);
  const after = slash < 0 ? [] : parts.slice(slash + 1);
  if (parts[0] !== "from" || components.length < 4) return { kind: "unsupported" };
  const baseText = components.slice(1, -3).join(" ");
  const [lExpr, cExpr, hExpr] = components.slice(-3) as [string, string, string];
  const base = parseColor(baseText, resolve);
  if (!base) return toColorValue(null);
  const { l, c, h, alpha } = oklchOf(base);
  const vars = { l, c, h };
  const value = (expr: string) => evaluateNumeric(expr, resolve, vars).value;
  const next = { l: value(lExpr), c: value(cExpr), h: value(hExpr), alpha: after[0] === "alpha" ? alpha : after[0] ? value(after[0]) : alpha };
  return toColorValue(new Color(`oklch(${next.l} ${next.c} ${next.h} / ${next.alpha})`));
};

const evaluate = (expression: string, resolve: Resolve, name?: string): Value => {
  const text = expression.trim();
  if (/^var\(\s*--[\w-]+\s*\)$/.test(text)) return resolve(text.slice(4, -1).trim());
  if (text.startsWith("calc(")) return numericValue(evaluateNumeric(innerOf(text), resolve));
  if (text.startsWith("max(")) {
    const values = splitTopLevel(innerOf(text), "comma").map((part) => evaluate(part, resolve));
    const dimensions = values.filter((v): v is Extract<Value, { kind: "dimension" }> => v.kind === "dimension");
    if (dimensions.length !== values.length) return { kind: "unsupported" };
    return dimensions.reduce((a, b) => b.value > a.value ? b : a);
  }
  if (text.startsWith("oklch(from ")) return relativeColor(text, resolve);
  if (text.startsWith("color-mix(")) return colorMix(text, resolve);
  if (/^(oklch|oklab|rgb|rgba|hsl|hsla|lab|lch|color)\(/.test(text)) return toColorValue(parseColor(text, resolve));
  if (text === "transparent") return toColorValue(new Color("transparent"));
  if (text === "currentColor") return toColorValue(null);
  if (text.startsWith("cubic-bezier("))
    return { kind: "bezier", value: splitTopLevel(innerOf(text), "comma").map((x) => round(Number(x))) };

  const parts = splitTopLevel(text, "space");
  if (parts.length >= 4 && parts.at(-1)?.startsWith("oklch(")) {
    // Purpose: a box-shadow's lengths and color, as the browser computes them.
    const lengths = parts.slice(0, -1).map((part) => {
      const value = evaluate(part, resolve);
      return value.kind === "dimension" || value.kind === "number" ? round(value.value) : undefined;
    });
    const color = evaluate(parts.at(-1)!, resolve);
    if (lengths.every((x) => x !== undefined) && color.kind === "color" && color.value) {
      const [offsetX, offsetY, blur, spread] = lengths as number[];
      const px = (value: number) => ({ value, unit: "px" });
      return { kind: "shadow", value: { color: { colorSpace: "oklch", components: [oklchOf(color.value).l, oklchOf(color.value).c, oklchOf(color.value).h], alpha: oklchOf(color.value).alpha }, offsetX: px(offsetX), offsetY: px(offsetY), blur: px(blur), spread: px(spread ?? 0), inset: parts.includes("inset") } };
    }
  }
  if (name && isFontFamilyToken(name) && text.includes(","))
    return { kind: "font-family", value: splitTopLevel(text, "comma").map((part) => part.replace(/^["']|["']$/g, "")) };

  const numeric = /^(-?\d*\.?\d+)(px|rem|em|ch|ms|s|%)?$/.exec(text);
  if (numeric) return numericValue(normalizeUnit(Number(numeric[1]), numeric[2] ?? ""));
  return { kind: "unsupported" };
};

const resolveValue = (name: string, context: Context): Value => {
  const cached = context.cache.get(name);
  if (cached) return cached;
  if (context.resolving.has(name)) throw new Error(`cyclic token reference: ${name}`);
  if (!(name in context.raw)) throw new Error(`unknown token: ${name}`);
  context.resolving.add(name);
  const value = evaluate(context.raw[name]!, (next) => resolveValue(next, context), name);
  context.resolving.delete(name);
  context.cache.set(name, value);
  return value;
};

const asResolved = (name: string, value: Value): Resolved => {
  switch (value.kind) {
    case "color": {
      if (!value.value) return undefined;
      const { l, c, h, alpha } = oklchOf(value.value);
      return { type: "color", value: { colorSpace: "oklch", components: [l, c, h], alpha } };
    }
    case "dimension": return { type: "dimension", value: { value: round(value.value), unit: "px" } };
    case "duration": return { type: "duration", value: { value: durationMs(value.value), unit: "ms" } };
    // A CSS length accepts a unitless zero, so the browser's typed probe reads 0 as 0px.
    case "number": return value.value === 0 && !name.includes("font-weight") ? { type: "dimension", value: { value: 0, unit: "px" } }
      : { type: name.includes("font-weight") ? "fontWeight" : "number", value: round(value.value) };
    case "font-family": return isFontFamilyToken(name) ? { type: "fontFamily", value: value.value } : undefined;
    case "bezier": return { type: "cubicBezier", value: value.value };
    case "shadow": return { type: "shadow", value: value.value };
    default: return undefined;
  }
};

const blockOf = (css: string, selector: string): Record<string, string> => {
  // Purpose: the custom properties declared in the first rule with this exact selector
  const start = css.indexOf(`${selector} {`);
  if (start < 0) return {};
  const body = css.slice(css.indexOf("{", start) + 1, css.indexOf("}", start));
  return Object.fromEntries([...body.matchAll(/(--[\w-]+)\s*:\s*([^;]+);/g)].map((m) => [m[1]!, m[2]!.trim()]));
};

const rawFor = (tokens: Token[], css: string, palette: string, mode: string) => {
  // Purpose: each token's CSS value in one palette and mode: the defaults, then the palette's
  // block, then the light mode's block when the mode is light
  const raw = Object.fromEntries(tokens.map((t) => [t.name, t.value]));
  Object.assign(raw, blockOf(css, `:root[data-palette=${palette}]`));
  if (mode === "light") Object.assign(raw, blockOf(css, ":root[data-mode=light]"));
  return raw;
};

const main = async () => {
  // Purpose: resolve every token in every palette and mode, and write the DTCG files and resolver
  const data = JSON.parse(await readFile(`${DIST}tokens.json`, "utf8")) as { tokens: Token[] };
  const css = await readFile(`${DIST}wacss.css`, "utf8");
  const tokens = data.tokens;
  const byName = new Map(tokens.map((t) => [t.name, t]));
  const path = (name: string) =>
    // Purpose: a token's place in the DTCG tree: its group, then its name without the leading dashes
    `${byName.get(name)!.group}.${name.slice(2)}`;

  const contexts: Record<string, { raw: Record<string, string>; resolved: Record<string, Resolved> }> = {};
  for (const palette of PALETTES)
    for (const mode of MODES) {
      const raw = rawFor(tokens, css, palette, mode);
      const context: Context = { raw, cache: new Map(), resolving: new Set() };
      const resolved = Object.fromEntries(tokens.map((t) => [t.name, asResolved(t.name, resolveValue(t.name, context))]));
      contexts[`${palette}-${mode}`] = { raw, resolved };
    }

  const alias = (raw: string) =>
    // Purpose: the token a value is purely a reference to, or undefined
    raw.match(/^var\(\s*(--[\w-]+)\s*\)$/)?.[1];

  const entry = (name: string, ctx: string) => {
    // Purpose: one token in DTCG form for one palette and mode, or undefined if it has no DTCG type
    const { raw, resolved } = contexts[ctx]!;
    const r = resolved[name];
    if (!r) return undefined;
    const target = alias(raw[name]!);
    const t = byName.get(name)!;
    if (target && byName.has(target) && contexts[ctx]!.resolved[target])
      return { $type: r.type, $value: `{${path(target)}}`, $description: `L${t.level}` };
    return { $type: r.type, $value: r.value, $description: `L${t.level}`, $extensions: { "org.wacss": { css: raw[name] } } };
  };

  const tree = (names: string[], ctx: string) => {
    // Purpose: the DTCG document for these tokens in one palette and mode, grouped by token group
    const doc: Record<string, Record<string, unknown>> = {};
    for (const name of names) {
      const e = entry(name, ctx);
      if (!e) continue;
      const group = byName.get(name)!.group;
      (doc[group] ??= {})[name.slice(2)] = e;
    }
    return doc;
  };

  const names = tokens.map((t) => t.name);
  const unsupported = Object.fromEntries(names.filter((n) => !contexts[DEFAULT]!.resolved[n]).map((n) => [n, contexts[DEFAULT]!.raw[n]]));
  await mkdir(OUT, { recursive: true });
  await writeFile(`${OUT}wacss.tokens.json`, JSON.stringify({
    $description: "wacss design tokens, resolved in the default palette (kinari) and mode (dark).",
    ...tree(names, DEFAULT),
    $extensions: { "org.wacss": { unsupported } },
  }, null, 2) + "\n");

  const same = (a: unknown, b: unknown) => JSON.stringify(a) === JSON.stringify(b);
  for (const ctx of Object.keys(contexts)) {
    const changed = names.filter((n) => !same(entry(n, ctx), entry(n, DEFAULT)));
    await writeFile(`${OUT}${ctx}.tokens.json`, JSON.stringify(tree(changed, ctx), null, 2) + "\n");
  }

  await writeFile(`${OUT}wacss.resolver.json`, JSON.stringify({
    $schema: "https://www.designtokens.org/schemas/2025.10/resolver.json",
    name: "wacss",
    version: "2025.10",
    description: "wacss design tokens in every palette and mode.",
    sets: { tokens: { sources: [{ $ref: "wacss.tokens.json" }] } },
    modifiers: {
      "palette-mode": {
        description: "The palette and the mode, as <palette>-<mode>.",
        contexts: Object.fromEntries(Object.keys(contexts).map((ctx) => [ctx, [{ $ref: `${ctx}.tokens.json` }]])),
        default: DEFAULT,
      },
    },
    resolutionOrder: [{ $ref: "#/sets/tokens" }, { $ref: "#/modifiers/palette-mode" }],
  }, null, 2) + "\n");

  const exported = names.length - Object.keys(unsupported).length;
  console.log(`dist/dtcg written: ${exported} tokens exported, ${Object.keys(unsupported).length} without a DTCG type`);
};

await main();
