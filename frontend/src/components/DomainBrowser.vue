<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, useId, watch } from 'vue'
import { sectorTree } from '../lib/sectorTree'
import type { Sector } from '../types/public'
const props = defineProps<{ nodes: Sector[]; modelValue: string; disabled?: boolean }>()
const emit = defineEmits<{ 'update:modelValue': [value: string]; select: [] }>()
const id = useId()
const root = ref<HTMLElement | null>(null),
  popup = ref<HTMLElement | null>(null),
  trigger = ref<HTMLButtonElement | null>(null)
const expanded = ref(false),
  trail = ref<string[]>([])
const position = ref({
  left: '0px',
  top: '0px',
  maxWidth: 'calc(100vw - 24px)',
  maxHeight: '400px',
})
const flat = computed(() => sectorTree(props.nodes))
const selectedLabel = computed(() => flat.value.find((n) => n.id === props.modelValue)?.label)
const columns = computed(() => {
  const result: Sector[][] = [flat.value.filter((n) => n.depth === 0)]
  for (const id of trail.value) {
    const children = flat.value.filter((n) => n.parent_id === id)
    if (!children.length) break
    result.push(children)
  }
  return result
})
function close(restore = false) {
  expanded.value = false
  trail.value = []
  if (restore) trigger.value?.focus()
}
async function show() {
  if (props.disabled) return
  const rect = trigger.value?.getBoundingClientRect()
  if (rect) {
    const below = window.innerHeight - rect.bottom - 20
    const height = Math.min(420, Math.max(180, below >= 220 ? below : rect.top - 20))
    position.value = {
      left:
        Math.max(
          12,
          Math.min(rect.left, window.innerWidth - Math.min(900, window.innerWidth - 24) - 12),
        ) + 'px',
      top: (below >= 220 ? rect.bottom + 6 : Math.max(12, rect.top - height - 6)) + 'px',
      maxWidth: Math.min(900, window.innerWidth - 24) + 'px',
      maxHeight: height + 'px',
    }
  }
  expanded.value = true
  await nextTick()
}
function open(node: Sector, level: number) {
  trail.value = [...trail.value.slice(0, level), node.id]
}
function choose(id: string) {
  emit('update:modelValue', id)
  emit('select')
  close(true)
}
function hover(node: Sector, level: number) {
  if (window.matchMedia('(hover: hover) and (pointer: fine)').matches) open(node, level)
}
function outside(event: Event) {
  const target = event.target as Node | null
  if (!root.value?.contains(target) && !popup.value?.contains(target)) close()
}
function scroll(event: Event) {
  if (!popup.value?.contains(event.target as Node)) close()
}
function keyboard(event: KeyboardEvent) {
  if (expanded.value && event.key === 'Escape') {
    event.preventDefault()
    close(true)
  }
}
onMounted(() => {
  document.addEventListener('pointerdown', outside, true)
  document.addEventListener('focusin', outside)
  document.addEventListener('keydown', keyboard)
  window.addEventListener('resize', closeOnResize)
  document.addEventListener('scroll', scroll, true)
})
function closeOnResize() {
  close()
}
onBeforeUnmount(() => {
  document.removeEventListener('pointerdown', outside, true)
  document.removeEventListener('focusin', outside)
  document.removeEventListener('keydown', keyboard)
  window.removeEventListener('resize', closeOnResize)
  document.removeEventListener('scroll', scroll, true)
})
watch(
  () => props.disabled,
  (value) => {
    if (value) close()
  },
)
watch(
  () => props.nodes,
  () => {
    trail.value = []
  },
)
</script>
<template>
  <div ref="root" class="domain-browser field">
    <label :for="id + '-trigger'">Domaines et Catégories</label>
    <button
      :id="id + '-trigger'"
      ref="trigger"
      type="button"
      class="domain-trigger"
      :disabled="disabled"
      :aria-expanded="expanded"
      :aria-controls="id + '-popup'"
      @click="expanded ? close() : show()"
      @keydown.down.prevent="show().then(() => popup?.querySelector('button')?.focus())"
    >
      <span>{{ selectedLabel || 'Tous les domaines et catégories' }}</span
      ><span aria-hidden="true">⌄</span>
    </button>
    <Teleport to="body">
      <nav
        v-if="expanded"
        :id="id + '-popup'"
        ref="popup"
        class="domain-popup"
        :style="position"
        aria-label="Explorer les domaines et catégories"
      >
        <div class="domain-popup-toolbar">
          <button type="button" @click="choose('')">Tous les domaines et catégories</button>
          <button type="button" aria-label="Fermer les domaines et catégories" @click="close(true)">
            ✕
          </button>
        </div>
        <div class="domain-columns">
          <section
            v-for="(column, level) in columns"
            :key="level"
            class="domain-column"
            :aria-label="level === 0 ? 'Domaines' : 'Catégories du niveau ' + level"
          >
            <h3>{{ level === 0 ? 'Domaines' : level === 1 ? 'Catégories' : 'Sous-catégories' }}</h3>
            <ul>
              <li v-for="node in column" :key="node.id" @mouseenter="hover(node, level)">
                <button
                  type="button"
                  class="domain-name"
                  :class="{ chosen: modelValue === node.id }"
                  :aria-current="modelValue === node.id ? 'true' : undefined"
                  @focus="open(node, level)"
                  @click="choose(node.id)"
                >
                  {{ node.name }}
                </button>
                <button
                  v-if="nodes.some((child) => child.parent_id === node.id)"
                  type="button"
                  class="domain-expand"
                  :aria-label="'Explorer ' + node.name"
                  :aria-expanded="trail[level] === node.id"
                  @click="open(node, level)"
                >
                  ›
                </button>
              </li>
            </ul>
          </section>
        </div>
      </nav>
    </Teleport>
  </div>
</template>
