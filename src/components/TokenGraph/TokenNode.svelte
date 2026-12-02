<script lang="ts">
  // One token in a TokenGraph: its level, name and current value.
  import { Handle, Position } from "@xyflow/svelte";

  let { data }: { data: { name: string; level: number; value: string; edited: boolean; relation?: string } } = $props();
</script>

<div data-token-node data-relation={data.relation} data-edited={data.edited ? "" : undefined}>
  <Handle type="target" position={Position.Top} />
  <code><small>L{data.level}</small> {data.name}</code>
  <span>{data.value}</span>
  <Handle type="source" position={Position.Bottom} />
</div>
