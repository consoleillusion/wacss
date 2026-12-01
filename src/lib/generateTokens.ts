import * as R from "ramda";

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

type Declarations = Record<string, string>;
type Channels = Record<string, Record<string, string>>; // condition → property → token name

/** The styling part of one target: the component itself, one of its pseudo-elements, or one of
  * its parts, the descendant elements it styles. */
type Target =
{ pseudo: string                                  // "" or e.g. "::after"
, on: string                                      // "" or a selector the element must match to draw the pseudo-element
, part: string                                    // "" or the part's name, e.g. "cell"
, selector: string                                // "" or the part's elements within the component, e.g. "th, td"
, themeableProperties: string[]
, structuralProperties: Record<string, Declarations>
};

/** A component schema as loaded from schema.dhall, plus its kebab-case name. */
export type Schema =
{ name: string
, title: string
, description: string
, element?: string[]
, variants: string[]                              // in vocabulary order, the default first
, states: string[]
, themeableProperties: string[]
, structuralProperties?: Record<string, Declarations>
, pseudoElements?: Record<string, { on?: string; themeableProperties?: string[]; structuralProperties?: Record<string, Declarations> }>
, values?: Record<string, string>                 // the component's own value of a property slot
, parts?: Record<string, { selector: string; themeableProperties?: string[]; structuralProperties?: Record<string, Declarations> }>
, arguments: Record<string, unknown>
};

/** A state, from vocabulary.dhall: its selector, whether it is a pointer state, and its meaning. */
export type State = { name: string; selector: string; pointer: boolean; meaning: string };
/** The shared vocabulary the generator works from (vocabulary.dhall). */
export type Vocabulary =
{ variants: { name: string; meaning: string }[]
, states: State[]
, interactive: string
, colorProperties: string[]
, derived: Record<string, string>
};

export type Token =
{ name: string
, level: 1 | 2 | 3 | 4
, value: string
, group: string                                   // file (L1/L2/L4 channel) or component name (L3)
, refs: string[]
};

// ---------------------------------------------------------------------------
// The vocabulary's rules
// ---------------------------------------------------------------------------

/** The default variant: the vocabulary's first. */
const defaultVariant = (vocabulary: Vocabulary) =>
  vocabulary.variants[0]!.name;

export const stateSelector = (vocabulary: Vocabulary, state: string) => {
  /**
   * A state's selector; a pointer state applies only to the interactive elements, so
   * nothing that cannot be used ever looks as if it could.
   */
  const s = vocabulary.states.find((x) => x.name === state)!;
  return s.pointer ? `:is(${vocabulary.interactive})${s.selector}` : s.selector;
};

/** Whether a property is one of the colors derived from the component's background. */
const isColor = (vocabulary: Vocabulary, property: string) =>
  vocabulary.colorProperties.includes(property);

// ---------------------------------------------------------------------------
// Names and channels
// ---------------------------------------------------------------------------

/** List the component, each of its pseudo-elements and each of its parts as styling targets. */
const targetsOf = (meta: Schema): Target[] =>
  [ { pseudo: "", on: "", part: "", selector: "", themeableProperties: meta.themeableProperties, structuralProperties: meta.structuralProperties ?? {} }
  , ...R.toPairs(meta.pseudoElements ?? {}).map(([pseudo, t]) =>
      ({ pseudo, on: t.on ?? "", part: "", selector: "", themeableProperties: t.themeableProperties ?? [], structuralProperties: t.structuralProperties ?? {} }))
  , ...R.toPairs(meta.parts ?? {}).map(([part, t]) =>
      ({ pseudo: "", on: "", part, selector: t.selector, themeableProperties: t.themeableProperties ?? [], structuralProperties: t.structuralProperties ?? {} }))
  ];

/**
 * The CSS property a token names. A pseudo-element's property is prefixed with the
 * pseudo-element's name without colons, so rotate on ::after becomes after-rotate. A part
 * named text adds no "text-" prefix: text is the CSS `color` property, not a property itself.
 */
const propertyOf = (target: Target, property: string) =>
  target.pseudo ? `${target.pseudo.replace(/^:+/, "")}-${property}`
  : target.part === "text" ? property
  : target.part ? `${target.part}-${property}`
  : property;

/** Read the L4 channel tokens as condition → property → token name. */
const channelMap = (decls: Declarations): Channels =>
  Object.keys(decls)
    .map((name) => [name, name.match(/^--([^-]+)-(.+)$/)] as const)
    .filter(([, m]) => m !== null)
    .map(([name, m]) => [m![1]!, m![2]!, name] as const)
    .reduce<Record<string, Record<string, string>>>((acc, [condition, property, name]) => {
      (acc[condition] ??= {})[property] = name;
      return acc;
    }, {});

// ---------------------------------------------------------------------------
// Values
// ---------------------------------------------------------------------------

/** Every custom property a value references through var(). */
export const refsOf = (value: string): string[] =>
  R.uniq([...value.matchAll(/var\(\s*(--[\w-]+)/g)].map((m) => m[1]!));

const baseValue = (vocabulary: Vocabulary, meta: Schema, targets: Target[], t: Target, p: string, l2: Declarations, channels: Channels): string => {
  /**
   * The L3 value of a themable property. A color comes from the component's own
   * background; everything else from the schema's value or the L2 property default.
   */
  const own = meta.values?.[propertyOf(t, p)];
  if (own) return own;
  // The default variant's channels are the base value of any property that owns one.
  const v = defaultVariant(vocabulary);
  if (channels[v]?.[p] && meta.variants.includes(v)) return `var(${channels[v][p]})`;
  if (!isColor(vocabulary, p)) return `var(--${p})`;
  if (p === "background-color") return l2["--background-color"] ?? "transparent";
  const template = vocabulary.derived[p];
  if (template) {
    const root = targets[0]!;
    const ownBackground = t.themeableProperties.includes("background-color") ? propertyOf(t, "background-color")
      : root.themeableProperties.includes("background-color") ? "background-color" : "";
    // A transparent component reads against the page, so its text is inverted from the page color.
    const background = !ownBackground || meta.values?.[ownBackground] === "transparent" ? "var(--color-base)"
      : `var(--${meta.name}-${ownBackground})`;
    return template.replace("{background}", background);
  }
  return own ?? l2[`--${p}`] ?? "currentColor";
};

// ---------------------------------------------------------------------------
// Checks: only conditions without which the generated CSS would be broken
// ---------------------------------------------------------------------------

const check = (meta: Schema, l2: Declarations, vocabulary: Vocabulary, channels: Channels) => {
  /** Fail when a generated token or rule would have nothing to refer to. */
  const fail = (msg: string) => {
    /** Stop the build with a message naming the component. */
    throw new Error(`${meta.title}: ${msg}`);
  };
  if (!meta.variants.includes(defaultVariant(vocabulary))) fail(`variants must include ${defaultVariant(vocabulary)}`);
  const defaultChannels = channels[defaultVariant(vocabulary)] ?? {};
  for (const t of targetsOf(meta))
    for (const p of t.themeableProperties) {
      if (defaultChannels[p] || meta.values?.[propertyOf(t, p)] || l2[`--${p}`]) continue;
      if (p === "background-color") continue;
      if (isColor(vocabulary, p) && vocabulary.derived[p]) continue;
      fail(`no channel, value or L2 default for ${p}`);
    }
  for (const s of meta.states)
    if (!vocabulary.states.some((x) => x.name === s)) fail(`unknown state ${s}`);
  for (const v of meta.variants)
    if (!channels[v]?.["background-color"]) fail(`no channel token --${v}-background-color`);
};

// ---------------------------------------------------------------------------
// Generation
// ---------------------------------------------------------------------------

/** Render one CSS rule, or nothing when it has no declarations. */
const rule = (selector: string, decls: Declarations) =>
  R.isEmpty(decls) ? "" : `${selector} {\n${R.toPairs(decls).map(([k, v]) => `  ${k}: ${v};`).join("\n")}\n}\n`;

export const generateComponent = (meta: Schema, l2: Declarations, channelDecls: Declarations, vocabulary: Vocabulary) => {
  /** Produce one component's L3 tokens, its channel usage, and the CSS that consumes them. */
  check(meta, l2, vocabulary, channelMap(channelDecls));
  const channels = channelMap(channelDecls);
  const c = meta.name;
  const base = meta.element ? `:where(${meta.element.join(", ")})` : `.${c}`;
  /** The selector of one variant; the default variant has no class. */
  const variantSelector = (v: string) =>
    v === defaultVariant(vocabulary) ? base : meta.element ? `${base}:where(.${v})` : `${base}.${v}`;
  const tokens: Token[] = [];
  const named = new Set<string>();
  const add = (name: string, value: string) => {
    /**
     * Record one L3 token per component and property. Every target that themes a
     * property shares its slot, so a part never gets a second, part-named token.
     */
    if (named.has(name)) return;
    named.add(name);
    tokens.push({ name, level: 3, value, group: c, refs: refsOf(value) });
  };
  const targets = targetsOf(meta);
  const used: Record<string, string[]> = {};
  let css = "";

  for (const t of targets) {
    const l3 = (p: string) => `--${c}-${propertyOf(t, p)}`;
    const on = t.on ? `:where(${t.on})` : "";
    const within = t.selector ? ` :where(${t.selector})` : "";
    const tail = `${on}${t.pseudo}${within}`;

    // One L3 token per themable property: the static value of the slot.
    for (const p of t.themeableProperties) add(l3(p), baseValue(vocabulary, meta, targets, t, p, l2, channels));
    css += rule(`${base}${tail}`,
      { ...(t.structuralProperties.static ?? {})
      , ...R.fromPairs(t.themeableProperties.map((p) => [p, `var(${l3(p)})`])) });

    // A non-default variant takes each of its channels into the matching L3 slot. The defaults
    // give a variant only background-color; a library user can choose others in channel.scss.
    for (const v of meta.variants.filter((v) => v !== defaultVariant(vocabulary))) {
      const owned = Object.keys(channels[v] ?? {}).filter((p) => t.themeableProperties.includes(p));
      if (owned.length === 0) continue;
      used[v] = R.uniq([...(used[v] ?? []), ...owned]);
      // A custom property's var() is substituted where it is declared, so a derived color
      // declared on :root reads the default background, not this variant's. Redeclaring it here
      // makes the text, underline and border follow the variant's own fill.
      const fill = owned.includes("background-color") ? `var(${l3("background-color")})` : "";
      // The parts whose colors are made from the same fill follow it too; custom properties
      // inherit, so declaring their tokens on the variant's element reaches them.
      const followers = fill === "" ? [] : targets.flatMap((u) => u.themeableProperties
        .filter((p) => vocabulary.derived[p] && !meta.values?.[propertyOf(u, p)])
        .map((p) => [`--${c}-${propertyOf(u, p)}`, baseValue(vocabulary, meta, targets, u, p, l2, channels)] as const))
        .filter(([, value]) => value.includes(fill));
      css += rule(`${variantSelector(v)}${tail}`,
        { ...R.fromPairs(owned.map((p) => [l3(p), `var(${channels[v]![p]})`]))
        , ...R.fromPairs(followers) });
    }

    // A state takes exactly one channel into the slot for that property. Different states own
    // different properties, so states that are true together never undo each other.
    for (const s of vocabulary.states.map((x) => x.name).filter((s) => s !== "static" && meta.states.includes(s))) {
      const changed = Object.keys(channels[s] ?? {}).filter((p) => t.themeableProperties.includes(p));
      if (changed.length === 0 && !(t.structuralProperties[s] && Object.keys(t.structuralProperties[s]).length)) continue;
      if (changed.length) used[s] = R.uniq([...(used[s] ?? []), ...changed]);
      css += rule(`${base}:where(${stateSelector(vocabulary, s)})${tail}`,
        { ...(t.structuralProperties[s] ?? {})
        , ...R.fromPairs(changed.map((p) => [l3(p), `var(${channels[s]![p]})`])) });
    }
  }

  return { tokens, css, layer: meta.element ? "wacss.elements" : "wacss.components", channels: used };
};

/** Describe hand-authored declarations (L1, L2, L4 channels) as tokens. */
export const tokensFromDeclarations = (decls: Declarations, level: 1 | 2 | 4, group: string): Token[] =>
  R.toPairs(decls).map(([name, value]) => ({ name, level, value, group, refs: refsOf(value) }));

/** Render tokens as one :root block. */
export const toRootBlock = (tokens: Token[]) =>
  `:root {\n${tokens.map((t) => `  ${t.name}: ${t.value};`).join("\n")}\n}\n`;
