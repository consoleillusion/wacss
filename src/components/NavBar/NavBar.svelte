<script lang="ts">
  // NavBar: the bar across the top of a site, driven by data: a brand or a title, links to its
  // sections, and components at the far end given as data ({ component, data }). Arranged by the
  // .center and .spread layout helpers; its links are Links.
  import Link from "../Link/Link.svelte";
  import Child from "../../lib/Child.svelte";

  type Item = { component?: string; data?: Record<string, unknown> };
  let { title, href = "/", links = [], current, brand, mobile, end = [], class: className, ...rest }: {
    title?: string;
    href?: string;
    links?: { href: string; label: string }[];
    current?: string;
    brand?: Item;
    mobile?: Item;
    end?: Item[];
    [key: string]: any;
  } = $props();

  /** Whether a link leads to the page shown, or to the section it belongs to. */
  const isCurrent = (target: string) => !!current && (current === target || current.startsWith(`${target}/`));
</script>

<header class={["nav-bar", className].filter(Boolean).join(" ")} {...rest}>
  <nav class="center spread">
    <div class="cluster">
      {#if brand?.component}<Child child={brand} />{:else if title}<strong><Link {href} label={title} /></strong>{/if}
      <div class="cluster wide-only">
        {#each links as l}<Link href={l.href} label={l.label} current={isCurrent(l.href)} />{/each}
      </div>
    </div>
    <div class="cluster">
      {#each end as child}<Child {child} />{/each}
      {#if mobile?.component}<div class="narrow-only"><Child child={mobile} /></div>{/if}
    </div>
  </nav>
</header>
