<script lang="ts">
  // TokenGraph: the token hierarchy of one component, laid out by inheritance: every token sits
  // below the tokens it references, so each line runs downward from a token to the tokens built
  // on it. Selecting a token highlights the tokens it affects in the accent, the tokens it is
  // affected by in the pop, and the tokens related to it indirectly in the muted text color;
  // editing it sets the token on <html> so every component on the page changes live.
  import { SvelteFlow, Background, Controls, type Node, type Edge } from "@xyflow/svelte";
  import "@xyflow/svelte/dist/style.css";
  import { navigate } from "astro:transitions/client";
  import TokenNode from "./TokenNode.svelte";
  import { onMount } from "svelte";
  import Select from "../Select/Select.svelte";

  type Token = { name: string; level: number; value: string; group: string; refs: string[] };
  type Data = { tokens: Token[]; components: Record<string, { name: string; variants: string[]; channels: Record<string, string[]> }> };
  let { component: title, tokens: source, pathPrefix = "/component/", class: className = "", ...rest }:
    { component: string; tokens: string; pathPrefix?: string; class?: string; [key: string]: unknown } = $props();

  let data = $state.raw<Data>({ tokens: [], components: {} });
  onMount(async () => {
    /** Purpose: read the tokens the build wrote beside the stylesheet. */
    data = await (await fetch(source)).json();
  });
  const titles = $derived(Object.keys(data.components).sort());
  /** The URL of a component's page: the prefix and its name in kebab case. */
  const pathOf = (t: string) => `${pathPrefix}${t.replace(/([a-z0-9])([A-Z])/g, "$1-$2").toLowerCase()}`;
  const byName = $derived(new Map(data.tokens.map((t) => [t.name, t])));
  const dependents = $derived.by(() => {
    /** Purpose: for every token, the tokens that reference it. */
    const map = new Map<string, string[]>();
    for (const t of data.tokens) for (const r of t.refs) map.set(r, [...(map.get(r) ?? []), t.name]);
    return map;
  });

  let picked = $state<string | undefined>(undefined);
  let edits = $state<Record<string, string>>({});

  const walk = (start: string[], next: (n: string) => string[]) => {
    /** Every token reachable from the start tokens by following next(). */
    const seen = new Set<string>();
    const stack = [...start];
    while (stack.length) {
      const n = stack.pop()!;
      if (seen.has(n) || !byName.has(n)) continue;
      seen.add(n);
      stack.push(...next(n));
    }
    return seen;
  };

  const scope = $derived.by(() => {
    /** The component's own L3 tokens, the L4 channels it uses, and everything they reference. */
    const info = data.components[title];
    if (!info) return new Set<string>();
    const own = data.tokens.filter((t) => t.level === 3 && t.group === info.name).map((t) => t.name);
    const channels = [
      ...info.variants.map((v) => `--${v}-background-color`),
      ...Object.entries(info.channels).flatMap(([state, properties]) => properties.map((p) => `--${state}-${p}`)),
    ].filter((n) => byName.has(n));
    return walk([...own, ...channels], (n) => byName.get(n)!.refs);
  });

  // The picked token's relations: the tokens it affects (its dependents, recursively) and the
  // tokens it is affected by (its references, recursively). Neither set contains the token itself.
  const affects = $derived(picked ? walk(dependents.get(picked) ?? [], (n) => dependents.get(n) ?? []) : new Set<string>());
  const affectedBy = $derived(picked ? walk(byName.get(picked)!.refs, (n) => byName.get(n)!.refs) : new Set<string>());
  // Indirect relations: the other tokens its dependents depend on (ancestors of its descendants),
  // and the other tokens that depend on what it depends on (descendants of its ancestors).
  const indirect = $derived.by(() => {
    if (!picked) return new Set<string>();
    const up = walk([...affects].flatMap((n) => byName.get(n)!.refs), (n) => byName.get(n)!.refs);
    const down = walk([...affectedBy].flatMap((n) => dependents.get(n) ?? []), (n) => dependents.get(n) ?? []);
    return new Set([...up, ...down].filter((n) => n !== picked && !affects.has(n) && !affectedBy.has(n)));
  });
  /**
   * How a token relates to the picked one: "picked", "affects", "affected-by", "indirect",
   * "unrelated", or none when nothing is picked.
   */
  const relation = (name: string) =>
    !picked ? undefined
    : name === picked ? "picked"
    : affects.has(name) ? "affects"
    : affectedBy.has(name) ? "affected-by"
    : indirect.has(name) ? "indirect"
    : "unrelated";

  /** A token's current value, edited or generated. */
  const valueOf = (name: string) =>
    edits[name] ?? byName.get(name)!.value;

  let nodes = $state.raw<Node[]>([]);
  let edges = $state.raw<Edge[]>([]);
  const WIDTH = 340, HEIGHT = 46, GAP = 14, PER_ROW = 8, LAYER_GAP = 90;

  const layers = $derived.by(() => {
    /**
     * Group the tokens into layers, each token one layer below the deepest token it references,
     * and order each layer by the mean position of the tokens it references, to keep lines short.
     */
    const depth = new Map<string, number>();
    const depthOf = (n: string): number => {
      /** The token's layer: 0 for a token that references nothing in view. */
      if (!depth.has(n)) {
        const refs = byName.get(n)!.refs.filter((r) => scope.has(r));
        depth.set(n, refs.length ? 1 + Math.max(...refs.map(depthOf)) : 0);
      }
      return depth.get(n)!;
    };
    const result: string[][] = [];
    for (const n of [...scope].sort()) (result[depthOf(n)] ??= []).push(n);
    const index = new Map<string, number>();
    for (const layer of result) {
      const weight = (n: string) => {
        /** The mean position of the referenced tokens in earlier layers. */
        const ps = byName.get(n)!.refs.map((r) => index.get(r)).filter((p): p is number => p !== undefined);
        return ps.length ? ps.reduce((a, b) => a + b, 0) / ps.length : 0;
      };
      layer.sort((a, b) => weight(a) - weight(b) || a.localeCompare(b));
      layer.forEach((n, i) => index.set(n, i / Math.max(1, layer.length - 1)));
    }
    return result;
  });

  const positions = $derived.by(() => {
    /** Place each layer below the previous one, wrapping long layers into centred rows. */
    const at = new Map<string, { x: number; y: number }>();
    let y = 0;
    for (const layer of layers) {
      for (let row = 0; row * PER_ROW < layer.length; row++) {
        const items = layer.slice(row * PER_ROW, (row + 1) * PER_ROW);
        const offset = ((PER_ROW - items.length) * (WIDTH + GAP)) / 2;
        items.forEach((n, i) => at.set(n, { x: offset + i * (WIDTH + GAP), y }));
        y += HEIGHT + GAP;
      }
      y += LAYER_GAP;
    }
    return at;
  });

  $effect(() => {
    const placed: Node[] = [...scope].map((n) => {
      const t = byName.get(n)!;
      const { x, y } = positions.get(n)!;
      return {
        id: n,
        type: "token",
        position: { x, y },
        data: { name: n, level: t.level, value: valueOf(n), edited: n in edits, relation: relation(n) },
      };
    });
    nodes = placed;
    // One edge per reference, from the referenced token to the token that refers to it. While a token
    // is picked, edges on its downstream path take the accent and edges on its upstream path the pop.
    const edgeClass = (from: string, to: string) => {
      /** The highlight class of one edge, given the picked token's relations. */
      const [a, b] = [relation(from), relation(to)];
      if (!picked) return "";
      if ((a === "picked" || a === "affects") && b === "affects") return "affects";
      if (a === "affected-by" && (b === "picked" || b === "affected-by")) return "affected-by";
      if (a !== "unrelated" && b !== "unrelated") return "indirect";
      return "unrelated";
    };
    edges = [...scope].flatMap((n) => byName.get(n)!.refs.filter((r) => scope.has(r)).map((r) => ({
      id: `${r}->${n}`,
      source: r,
      target: n,
      class: edgeClass(r, n),
    })));
  });

  const edit = (name: string, value: string) => {
    /** Set a token on <html> so the change applies everywhere at once. */
    edits = { ...edits, [name]: value };
    document.documentElement.style.setProperty(name, value);
  };

  const reset = () => {
    /** Drop every edit and return to the generated values. */
    for (const name of Object.keys(edits)) document.documentElement.style.removeProperty(name);
    edits = {};
  };

  let copied = $state("");
  const copy = async (names: Iterable<string>, label: string) => {
    /** Copy tokens, with any edits, as a :root block. */
    const sorted = [...names].map((n) => byName.get(n)!).sort((a, b) => a.level - b.level || a.name.localeCompare(b.name));
    await navigator.clipboard.writeText(`:root {\n${sorted.map((t) => `  ${t.name}: ${valueOf(t.name)};`).join("\n")}\n}\n`);
    copied = label;
    setTimeout(() => (copied = ""), 1500);
  };
</script>

<div {...rest} class={["token-graph", className].filter(Boolean).join(" ")}>
  <div class="cluster">
    <Select label="Component" options={titles} value={title} onchange={(next) => { reset(); navigate(pathOf(next)); }} />
    <button type="button" onclick={() => copy(scope, "component")}>Copy {title} tokens</button>
    <button type="button" onclick={() => copy(byName.keys(), "all")}>Copy all tokens</button>
    <button type="button" onclick={reset} disabled={!Object.keys(edits).length}>Reset edits</button>
    <span aria-live="polite">{copied && `Copied ${copied} tokens`}</span>
  </div>

  <div data-token-graph-canvas>
    <!-- Drawn once the tokens are read, so the view is fitted to them rather than to nothing. -->
    {#if nodes.length}
    <SvelteFlow bind:nodes bind:edges nodeTypes={{ token: TokenNode }} fitView minZoom={0.05}
      nodesDraggable={false} onnodeclick={({ node }) => node.type === "token" && (picked = picked === node.id ? undefined : node.id)}
      onpaneclick={() => (picked = undefined)}>
      <Background />
      <Controls />
    </SvelteFlow>
    {/if}

    {#if picked}
      {@const t = byName.get(picked)!}
      <aside data-token-graph-editor>
        <code>{t.name}</code>
        <small>L{t.level} · {t.group}</small>
        <textarea rows="4" value={valueOf(t.name)} oninput={(e) => edit(t.name, e.currentTarget.value)}></textarea>
        <small>References: {t.refs.join(", ") || "none"}</small>
        <small>Generated value: {t.value}</small>
      </aside>
    {/if}
  </div>
</div>
