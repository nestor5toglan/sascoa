<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { publicExhibitors } from '../services/exhibitors'
import { useRemote } from '../composables/useRemote'
import type { PublicExhibitor } from '../types/exhibitors'
import { partnershipLevels } from '../types/exhibitors'
import { getSectors } from '../services/publicCatalog'
import { descendantIds, sectorTree } from '../lib/sectorTree'
import DomainBrowser from './DomainBrowser.vue'
import type { Sector } from '../types/public'
import MediaImage from './ui/MediaImage.vue'
import { safeHttpUrl } from '../lib/presentation'
const props = defineProps<{ eventId: string }>(),
  remote = useRemote<PublicExhibitor[]>([])
const sectors = useRemote<Sector[]>([])
const query = ref('')
const sector = ref('')
const paths = computed(() => new Map(sectorTree(sectors.data.value).map(node => [node.id, node.label])))
const filtered = computed(() => {
  const q = query.value.trim().toLocaleLowerCase('fr')
  const ids = sector.value ? descendantIds(sectors.data.value, sector.value) : null
  return remote.data.value.filter(item =>
    (!q || item.public_name.toLocaleLowerCase('fr').includes(q) || item.stand_number.toLocaleLowerCase('fr').includes(q)) &&
    (!ids || Boolean(item.sector_id && ids.has(item.sector_id))))
})
const groups = computed(() => partnershipLevels.map(level => ({
  level,
  items: filtered.value.filter(item => level === 'Classique' || item.partnership_level === level)
    .slice().sort((a, b) => (paths.value.get(a.sector_id || '') || 'Non classé').localeCompare(paths.value.get(b.sector_id || '') || 'Non classé', 'fr') || a.public_name.localeCompare(b.public_name, 'fr'))
})))
const load = () => remote.run(() => publicExhibitors(props.eventId))
watch(
  () => props.eventId,
  () => {
    remote.data.value = []
    query.value = ''
    sector.value = ''
    void sectors.run(getSectors)
    void load()
  },
  { immediate: true },
)
</script>
<template>
  <section class="salon-exhibitors" aria-label="Exposants admis">
    <h3>Les exposants du salon</h3>
    <p v-if="remote.loading.value" role="status">Chargement des exposants…</p>
    <div v-else-if="remote.error.value" role="alert">
      <p>Impossible de charger les exposants.</p>
      <button class="button button-outline" @click="load">Réessayer les exposants</button>
    </div>
    <p v-else-if="!remote.data.value.length">
      Les exposants seront annoncés après leur admission par l’organisation.
    </p>
    <template v-else>
      <div class="filter-bar" role="search" aria-label="Rechercher les exposants">
        <div class="field search-field">
          <label for="exhibitor-search">Nom ou numéro de stand</label>
          <input id="exhibitor-search" v-model="query" type="search" maxlength="100" placeholder="Ex. A-01" />
        </div>
        <DomainBrowser v-model="sector" :nodes="sectors.data.value" :disabled="sectors.loading.value || Boolean(sectors.error.value)" />
        <button type="button" class="button button-outline" @click="query = ''; sector = ''">Effacer les filtres</button>
      </div>
      <p v-if="sectors.error.value" role="alert">Domaines indisponibles. <button type="button" class="text-link" @click="sectors.run(getSectors)">Réessayer</button></p>
      <p v-if="!filtered.length" role="status">Aucun exposant pour cette recherche.</p>
      <section v-for="group in groups.filter(g => g.items.length)" :key="group.level" class="salon-exhibitors">
        <h3>{{ group.level === 'Classique' ? 'Classique · Hall d’exposition' : group.level }}</h3>
        <div class="expo-public-grid">
          <article v-for="item in group.items" :key="item.id" class="expo-public-card">
            <MediaImage v-if="item.logo_path" :path="item.logo_path" :alt="item.public_name" contain />
            <MediaImage v-if="item.visual_path" :path="item.visual_path" :alt="`Visuel de ${item.public_name}`" contain />
            <p v-if="item.is_demo" class="demo-badge">Exposant fictif · démonstration</p>
            <h4>{{ item.public_name }}</h4>
            <p class="tag">Stand {{ item.stand_number }} · {{ item.category_name }}</p>
            <p v-if="group.level === 'Classique' && item.partnership_level && item.partnership_level !== 'Classique'" class="micro-label">{{ item.partnership_level }}</p>
            <p v-if="item.sector_id && paths.get(item.sector_id)">{{ paths.get(item.sector_id) }}</p>
            <p class="expo-description">{{ item.public_description }}</p>
            <a
              v-if="safeHttpUrl(item.public_website)"
              :href="safeHttpUrl(item.public_website)!"
              target="_blank"
              rel="noopener noreferrer"
              >Visiter le site ↗</a
            >
          </article>
        </div>
      </section>
    </template>
  </section>
</template>
