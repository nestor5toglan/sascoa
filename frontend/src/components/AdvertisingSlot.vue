<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { publicBanner, type Banner, type Placement } from '../services/advertising'
import { supabase } from '../lib/supabase'
import { safeHttpUrl } from '../lib/presentation'
const props = withDefaults(defineProps<{ placement?: Placement }>(), { placement: 'page-bottom' })
const route = useRoute()
const banner = ref<Banner | null>(null),
  imageUrl = ref('')
const fallback = import.meta.env.BASE_URL + 'brand/banners/advertising-default.svg'
const background = computed(() => ({
  backgroundImage:
    'linear-gradient(90deg,rgba(0,0,0,.58),rgba(0,0,0,.12)),url("' +
    (imageUrl.value || fallback) +
    '")',
}))
const link = computed(() => safeHttpUrl(banner.value?.target_url))
let version = 0
watch(
  () => [route.path, props.placement],
  async () => {
    const current = ++version
    banner.value = null
    imageUrl.value = ''
    try {
      const result = await publicBanner(route.path, props.placement)
      if (current !== version || !result) return
      const { data, error } = await supabase.storage
        .from('sascoa-media')
        .createSignedUrl(result.image_path, 3600)
      if (current !== version || error || !data?.signedUrl) return
      imageUrl.value = data.signedUrl
      banner.value = result
    } catch {
      /* L’emplacement reste disponible si aucune campagne n’est accessible. */
    }
  },
  { immediate: true },
)
</script>
<template>
  <aside class="ad-space" :style="background" aria-label="Espace publicitaire">
    <small>Publicité <span v-if="banner">· Sponsorisé</span></small>
    <a
      v-if="banner && link"
      class="ad-main-link"
      :href="link"
      target="_blank"
      rel="noopener noreferrer sponsored"
      >{{ banner.title }} ↗</a
    >
    <p v-else>{{ banner?.title || 'Votre marque au cœur du réseau SASCOA' }}</p>
    <RouterLink :to="{ path: '/contact/', query: { demande: 'publicite' } }" class="ad-contact-link"
      >Annoncer sur SASCOA ↗</RouterLink
    >
  </aside>
</template>
