<script setup lang="ts">
import ContactPanel from '../components/ContactPanel.vue'
</script>
<template>
  <section class="container page-intro">
    <p class="eyebrow">Annuaire SASCOA</p>
    <h1>Souscrire à l’annuaire<span class="title-dot">.</span></h1>
    <p>
      Présentez votre structure et choisissez son domaine et sa catégorie. Votre demande sera
      étudiée par l’organisation avant toute publication.
    </p>
  </section>
  <section class="container section-bottom"><ContactPanel directory /></section>
</template>
