<script lang="ts">
  // CodeBlock: code highlighted on the server, with a button that copies it. The copy button is a
  // tertiary Button; CodeBlock.client.ts makes it copy.
  import Button from "../Button/Button.svelte";
  import { highlight } from "../../lib/highlight";

  let { code, lang = "json", label, copy = true, class: className = "", ...rest }: Record<string, any> = $props();

  const inner = $derived(highlight(String(code), lang));
  const classes = $derived(["code-block", className].filter(Boolean).join(" "));
</script>

<div class={classes} data-code-block {...rest}>
  <div class="spread">
    <small>{label ?? lang}</small>
    {#if copy}<Button variant="tertiary" label="Copy" data-copy />{/if}
  </div>
  <pre>{@html inner}</pre>
</div>
