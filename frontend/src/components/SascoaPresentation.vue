<script setup lang="ts">
import { ref } from 'vue'
import DetailDialog from './ui/DetailDialog.vue'
import RichContent from './ui/RichContent.vue'
defineProps<{ body: string }>()
const open = ref(false)
</script>
<template>
  <section v-if="body" class="container sascoa-presentation">
    <button type="button" class="presentation-button" aria-haspopup="dialog" @click="open = true">
      <strong>Présentation du SASCOA</strong>
      <span>Découvrir le projet <span aria-hidden="true">↗</span></span>
    </button>
    <DetailDialog :open="open" title="Présentation du SASCOA" @close="open = false">
      <div class="presentation-dialog-content"><RichContent :value="body" /></div>
    </DetailDialog>
  </section>
</template>
