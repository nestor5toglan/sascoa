<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import {
  listBanners,
  saveBanner,
  deleteBanner,
  bannerPages,
  type Banner,
  type Placement,
} from '../../services/advertising'
import { useRemote } from '../../composables/useRemote'
import { useUnsavedChanges } from '../../composables/useUnsavedChanges'
import { adminError } from '../../lib/adminValidation'
import { fromUtcInput, utcInput } from '../../lib/eventValidation'
import EditorialUpload from '../../components/admin/EditorialUpload.vue'
const remote = useRemote<Banner[]>([])
const editing = ref<Banner | undefined>(),
  visible = ref(false),
  busy = ref(false),
  uploading = ref(false),
  error = ref(''),
  success = ref('')
const blank = () => ({
  page_path: '*',
  placement: 'page-top' as Placement,
  title: '',
  image_path: '',
  target_url: '',
  is_active: false,
  start: '',
  end: '',
})
const form = reactive(blank()),
  baseline = ref('')
const dirty = computed(() => visible.value && JSON.stringify(form) !== baseline.value)
const { confirmDiscard } = useUnsavedChanges(
  dirty,
  computed(() => busy.value || uploading.value),
)
const placements: Record<Placement, string> = {
  'page-top': 'Bannière en haut de page',
  'page-bottom': 'Bannière en bas de page',
  'directory-search': 'Sous la recherche de l’annuaire',
}
const load = () => remote.run(listBanners)
function open(row?: Banner) {
  if (!confirmDiscard()) return
  editing.value = row
  Object.assign(
    form,
    row
      ? {
          page_path: row.page_path,
          placement: row.placement,
          title: row.title,
          image_path: row.image_path,
          target_url: row.target_url,
          is_active: row.is_active,
          start: utcInput(row.starts_at),
          end: utcInput(row.ends_at),
        }
      : blank(),
  )
  baseline.value = JSON.stringify(form)
  visible.value = true
  error.value = ''
  success.value = ''
}
async function save() {
  if (busy.value || uploading.value) return
  busy.value = true
  error.value = ''
  success.value = ''
  try {
    const row = await saveBanner(
      {
        page_path: form.page_path,
        placement: form.placement,
        title: form.title,
        image_path: form.image_path,
        target_url: form.target_url,
        is_active: form.is_active,
        starts_at: form.start ? fromUtcInput(form.start) : null,
        ends_at: form.end ? fromUtcInput(form.end) : null,
      },
      editing.value,
    )
    editing.value = row
    baseline.value = JSON.stringify(form)
    success.value = 'Bannière enregistrée.'
    await load()
  } catch (e) {
    error.value = adminError(e)
  } finally {
    busy.value = false
  }
}
async function remove(row: Banner) {
  if (
    !confirmDiscard() ||
    !window.confirm('Supprimer cette bannière ? L’image téléversée sera conservée.')
  )
    return
  busy.value = true
  error.value = ''
  try {
    await deleteBanner(row)
    visible.value = false
    await load()
    success.value = 'Bannière supprimée.'
  } catch (e) {
    error.value = adminError(e)
  } finally {
    busy.value = false
  }
}
onMounted(load)
</script>
<template>
  <header class="admin-page-heading">
    <p class="eyebrow">Visibilité des annonceurs</p>
    <h2>Bannières publicitaires</h2>
    <p>
      Chaque emplacement possède sa propre image de fond. Une bannière définie pour une page
      remplace la bannière par défaut du même emplacement.
    </p>
    <button type="button" class="button" :disabled="busy || uploading" @click="open()">
      Ajouter une bannière +
    </button>
  </header>
  <p v-if="error" role="alert" class="admin-alert">{{ error }}</p>
  <p v-if="success" role="status" class="admin-success">{{ success }}</p>
  <p v-if="remote.loading.value">Chargement…</p>
  <p v-if="remote.error.value" role="alert">
    {{ remote.error.value }} <button type="button" @click="load">Réessayer</button>
  </p>
  <p v-if="!remote.loading.value && !remote.error.value && !remote.data.value.length">
    Aucune campagne. Les emplacements affichent leur image SASCOA par défaut.
  </p>
  <div v-if="remote.data.value.length" class="admin-table-wrap">
    <table class="admin-table">
      <caption class="sr-only">
        Bannières enregistrées
      </caption>
      <thead>
        <tr>
          <th>Page</th>
          <th>Emplacement</th>
          <th>Titre</th>
          <th>Activation</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in remote.data.value" :key="row.id">
          <td>{{ bannerPages.find((p) => p.path === row.page_path)?.label }}</td>
          <td>{{ placements[row.placement] }}</td>
          <td>{{ row.title }}</td>
          <td>{{ row.is_active ? 'Activée (selon les dates)' : 'Désactivée' }}</td>
          <td>
            <button
              class="text-link"
              type="button"
              :disabled="busy || uploading"
              @click="open(row)"
            >
              Modifier
            </button>
            <button
              class="text-link"
              type="button"
              :disabled="busy || uploading"
              @click="remove(row)"
            >
              Supprimer
            </button>
          </td>
        </tr>
      </tbody>
    </table>
  </div>
  <section v-if="visible" class="admin-panel admin-editor">
    <h3>{{ editing ? 'Modifier la bannière' : 'Nouvelle bannière' }}</h3>
    <p>
      Une seule bannière par page et emplacement. Les dates sont saisies en UTC ; à Lomé, l’heure
      locale correspond à UTC.
    </p>
    <form @submit.prevent="save">
      <fieldset class="admin-fields" :disabled="busy">
        <div class="field">
          <label for="ad-page">Page *</label
          ><select id="ad-page" v-model="form.page_path">
            <option v-for="item in bannerPages" :key="item.path" :value="item.path">
              {{ item.label }}
            </option>
          </select>
        </div>
        <div class="field">
          <label for="ad-placement">Emplacement *</label
          ><select id="ad-placement" v-model="form.placement">
            <option value="page-top">Bannière en haut de page</option>
            <option value="page-bottom">Bannière en bas de page</option>
            <option v-if="form.page_path === '/annuaire/'" value="directory-search">
              Sous la recherche de l’annuaire
            </option>
          </select>
        </div>
        <div class="field">
          <label for="ad-title">Titre ou nom de l’annonceur *</label
          ><input id="ad-title" v-model="form.title" maxlength="200" required />
        </div>
        <EditorialUpload
          :key="editing?.id || 'new'"
          :model-value="form.image_path"
          kind="image"
          folder="ads"
          label="Image de fond de la bannière"
          input-id="ad-image"
          :disabled="busy"
          :saved-at="editing?.updated_at"
          @update:model-value="form.image_path = $event"
          @busy="uploading = $event"
        />
        <p>
          Format conseillé : 1600 × 320 px, WebP ou JPEG, 2 Mo maximum. L’aperçu ci-dessus montre le
          fichier ; le site le recadre pour couvrir l’emplacement.
        </p>
        <div class="field">
          <label for="ad-url">Lien de destination (facultatif)</label
          ><input
            id="ad-url"
            v-model="form.target_url"
            type="url"
            maxlength="2000"
            placeholder="https://"
          />
        </div>
        <div class="admin-form-grid">
          <div class="field">
            <label for="ad-start">Début en UTC (facultatif)</label
            ><input id="ad-start" v-model="form.start" type="datetime-local" step="1" />
          </div>
          <div class="field">
            <label for="ad-end">Fin en UTC (facultative)</label
            ><input id="ad-end" v-model="form.end" type="datetime-local" step="1" />
          </div>
        </div>
        <label><input type="checkbox" v-model="form.is_active" /> Activer cette bannière</label>
        <div class="admin-form-actions">
          <button class="button" :disabled="uploading">
            {{ busy ? 'Enregistrement…' : 'Enregistrer' }}
          </button>
          <button
            type="button"
            class="button button-outline"
            :disabled="uploading"
            @click="confirmDiscard() && (visible = false)"
          >
            Fermer
          </button>
        </div>
      </fieldset>
    </form>
  </section>
</template>
