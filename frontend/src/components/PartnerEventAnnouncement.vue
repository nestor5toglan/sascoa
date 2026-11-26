<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { getPartnerAnnouncements } from '../services/publicCatalog'
import { dateLabel } from '../lib/presentation'
import type { SalonEvent } from '../types/public'
import DetailDialog from './ui/DetailDialog.vue'
const events = ref<SalonEvent[]>([]),
  open = ref(false)
let disposed = false
let timer: ReturnType<typeof setTimeout> | undefined
function showWhenAvailable() {
  if (document.querySelector('dialog[open]')) {
    timer = setTimeout(showWhenAvailable, 3000)
    return
  }
  const key = 'sascoa:partner-announcements:' + events.value.map((e) => e.id).join(',')
  try {
    if (sessionStorage.getItem(key)) return
    sessionStorage.setItem(key, '1')
  } catch {
    /* storage facultatif */
  }
  open.value = true
}
onBeforeUnmount(() => {
  disposed = true
  clearTimeout(timer)
})
onMounted(async () => {
  try {
    events.value = await getPartnerAnnouncements()
  } catch {
    return
  }
  if (!disposed && events.value.length) timer = setTimeout(showWhenAvailable, 9000)
})
</script>
<template>
  <section v-if="events.length" class="salon-section">
    <h2>Les rendez-vous de nos partenaires</h2>
    <button type="button" class="button button-outline" @click="open = true">
      Voir les annonces des partenaires ↗
    </button>
    <DetailDialog :open="open" title="Événements des partenaires" @close="open = false">
      <article v-for="event in events" :key="event.id">
        <p class="eyebrow">{{ event.partner_name }}</p>
        <h3>{{ event.title }}</h3>
        <p>{{ dateLabel(event.starts_at, event.timezone) }} · {{ event.location }}</p>
        <RouterLink :to="{ path: '/evenements/', query: { evenement: event.id } }" class="text-link"
          >Découvrir cet événement ↗</RouterLink
        >
      </article>
    </DetailDialog>
  </section>
</template>
