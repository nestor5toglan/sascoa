<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { getApplicationConfig } from '../services/applications'
const props = defineProps<{ eventId?: string }>()
const active = ref<{ program: 'pitch' | 'hackathon'; event_id: string }[]>([])
let version = 0
async function load() {
  const current = ++version
  const results = await Promise.allSettled([
    getApplicationConfig('pitch'),
    getApplicationConfig('hackathon'),
  ])
  if (current !== version) return
  active.value = results.flatMap((r) => (r.status === 'fulfilled' && r.value ? [r.value] : []))
}
onMounted(load)
watch(() => props.eventId, load)
</script>
<template>
  <section
    v-if="active.some((p) => !eventId || p.event_id === eventId)"
    class="salon-programs salon-section"
    aria-label="Pitch et Hackathon"
  >
    <p class="eyebrow">Des idées à l’action</p>
    <h2>Les programmes ouverts du salon</h2>
    <div class="salon-program-grid">
      <template v-for="item in active" :key="item.program">
        <RouterLink
          v-if="!eventId || item.event_id === eventId"
          :to="'/' + item.program + '/'"
          class="salon-program-card"
        >
          <h3>{{ item.program === 'pitch' ? 'Business Pitch' : 'Hackathon' }} ↗</h3>
          <p>Découvrir le programme et les modalités de candidature.</p>
        </RouterLink>
      </template>
    </div>
  </section>
</template>
