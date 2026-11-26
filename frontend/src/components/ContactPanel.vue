<script setup lang="ts">
import DomainBrowser from './DomainBrowser.vue'
import { getSectors } from '../services/publicCatalog'
import { sectorTree } from '../lib/sectorTree'
import type { Sector } from '../types/public'
import ContactIcon from './ui/ContactIcon.vue'
import PageArtwork from './PageArtwork.vue'
import { onMounted, reactive, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { getContactSettings, sendContact } from '../services/contact'
import { useRemote } from '../composables/useRemote'
import { safeHttpUrl, phoneLink } from '../lib/presentation'
import type { ContactSettings } from '../types/contact'
import TurnstileChallenge from './TurnstileChallenge.vue'
const props = defineProps<{ directory?: boolean }>()
const directorySector = ref(''),
  website = ref('')
const directorySectors = useRemote<Sector[]>([])
const remote = useRemote<ContactSettings | null>(null),
  busy = ref(false),
  error = ref(''),
  receipt = ref(''),
  token = ref(''),
  challenge = ref<InstanceType<typeof TurnstileChallenge> | null>(null)
const form = reactive({
  full_name: '',
  email: '',
  phone: '',
  organization: '',
  subject: '',
  message: '',
  consent: false,
})
const route = useRoute()
watch(
  () => route.query.demande,
  (value) => {
    if (value === 'publicite' && !form.subject) form.subject = 'Annoncer sur SASCOA'
    if ((props.directory || value === 'annuaire') && !form.subject)
      form.subject = 'Souscription à l’annuaire'
  },
  { immediate: true },
)
let key = crypto.randomUUID(),
  lastPayload = ''
const load = () => remote.run(getContactSettings)
onMounted(() => {
  void load()
  if (props.directory) void directorySectors.run(getSectors)
})
async function submit() {
  if (!remote.data.value || busy.value) return
  if (!token.value) {
    error.value = 'Termine la vérification anti-robot.'
    return
  }
  if (props.directory && (!directorySector.value || !form.organization.trim())) {
    error.value = 'Renseignez votre structure et choisissez son domaine ou sa catégorie.'
    return
  }
  const directoryLabel = sectorTree(directorySectors.data.value).find(
    (n) => n.id === directorySector.value,
  )?.label
  if (props.directory && !directoryLabel) {
    error.value = 'Choisissez une catégorie disponible.'
    return
  }
  const message = props.directory
    ? `Demande de souscription à l’annuaire\nDomaines et Catégories : ${directoryLabel}\nSite web : ${website.value || 'Non renseigné'}\n\n${form.message}`
    : form.message
  if (message.length > 10000) {
    error.value = 'La description est trop longue.'
    return
  }
  const payload = JSON.stringify({
    ...form,
    message,
    notice_version: remote.data.value.notice_version,
  })
  if (lastPayload && payload !== lastPayload) key = crypto.randomUUID()
  lastPayload = payload
  busy.value = true
  error.value = ''
  try {
    receipt.value = await sendContact({
      ...form,
      subject: props.directory ? 'Souscription à l’annuaire' : form.subject,
      message,
      submission_key: key,
      notice_version: remote.data.value.notice_version,
      token: token.value,
    })
    directorySector.value = ''
    website.value = ''
    Object.assign(form, {
      full_name: '',
      email: '',
      phone: '',
      organization: '',
      subject: '',
      message: '',
      consent: false,
    })
  } catch (e) {
    error.value = e instanceof Error ? e.message : 'Envoi interrompu. Réessaie.'
    challenge.value?.reset()
  } finally {
    busy.value = false
  }
}
</script>
<template>
  <section class="contact-panel" :class="{ 'directory-subscription-panel': directory }" aria-label="Contacter SASCOA">
    <p v-if="remote.loading.value" role="status">Chargement des coordonnées…</p>
    <div v-else-if="remote.error.value" role="alert">
      <p>Impossible de charger les coordonnées.</p>
      <button class="button" @click="load">Réessayer</button>
    </div>
    <template v-else-if="remote.data.value"
      ><div class="contact-side">
        <aside class="contact-card">
          <p class="eyebrow">La rencontre commence ici</p>
          <h2>Parlons de votre projet.</h2>
          <dl>
            <dt>Email</dt>
            <dd>
              <a :href="`mailto:${remote.data.value.email}`"
                ><ContactIcon kind="email" /><span>{{ remote.data.value.email }}</span></a
              >
            </dd>
            <dt>Téléphone</dt>
            <dd
              v-for="phone in [
                remote.data.value.phone_primary,
                remote.data.value.phone_secondary,
              ].filter(Boolean)"
              :key="phone"
            >
              <a v-if="phoneLink(phone)" :href="phoneLink(phone)!"
                ><ContactIcon kind="phone" /><span>{{ phone }}</span></a
              ><span v-else>{{ phone }}</span>
            </dd>
            <dt>Localisation</dt>
            <dd class="contact-line">
              <ContactIcon kind="location" /><span>{{ remote.data.value.location }}</span>
            </dd>
          </dl>
          <a
            v-if="safeHttpUrl(remote.data.value.facebook_url)"
            :href="safeHttpUrl(remote.data.value.facebook_url)!"
            target="_blank"
            rel="noopener noreferrer"
            ><ContactIcon kind="facebook" /><span>SASCOA sur Facebook ↗</span></a
          >
        </aside>
        <PageArtwork variant="contact" compact />
      </div>
      <div class="contact-write">
        <h2>
          {{
            directory || route.query.demande === 'annuaire'
              ? 'Souscrire à l’annuaire'
              : 'Écrivez-nous'
          }}
        </h2>
        <p v-if="directory || route.query.demande === 'annuaire'">
          Présentez votre structure et vos services. L’organisation étudiera votre demande et vous
          communiquera les modalités. Cet envoi ne vaut ni paiement ni publication automatique.
        </p>
        <p v-if="receipt" role="status">
          {{
            directory
              ? 'Votre demande de souscription est enregistrée.'
              : 'Votre message est enregistré.'
          }}
          Référence : <strong>{{ receipt }}</strong
          >. L’organisation pourra vous répondre à l’adresse indiquée.
        </p>
        <p v-else-if="!remote.data.value.form_enabled">
          Vous pouvez joindre l’organisation par téléphone ou par email aux coordonnées ci-contre.
        </p>
        <form v-else class="prereg-form" @submit.prevent="submit">
          <p>Les champs marqués * sont obligatoires.</p>
          <fieldset :disabled="busy" class="contact-fields">
            <label
              >Nom et prénom *<input
                v-model="form.full_name"
                autocomplete="name"
                maxlength="200"
                required /></label
            ><label
              >Email *<input
                v-model="form.email"
                autocomplete="email"
                type="email"
                maxlength="254"
                required /></label
            ><label
              >Téléphone (facultatif)<input
                v-model="form.phone"
                autocomplete="tel"
                type="tel"
                maxlength="50" /></label
            ><label
              >{{ directory ? 'Nom de la structure *' : 'Organisation (facultatif)'
              }}<input
                v-model="form.organization"
                autocomplete="organization"
                :required="directory"
                maxlength="200" /></label
            ><template v-if="directory">
              <DomainBrowser
                v-model="directorySector"
                :nodes="directorySectors.data.value"
                :disabled="directorySectors.loading.value || Boolean(directorySectors.error.value)"
              />
              <p v-if="directorySectors.error.value" role="alert">
                Impossible de charger les domaines.
                <button type="button" @click="directorySectors.run(getSectors)">Réessayer</button>
              </p>
              <label
                >Site web (facultatif)<input
                  v-model="website"
                  type="url"
                  maxlength="500"
                  placeholder="https://"
              /></label> </template
            ><label v-else>Objet *<input v-model="form.subject" maxlength="250" required /></label
            ><label
              >{{ directory ? 'Présentation et services proposés *' : 'Message *'
              }}<textarea v-model="form.message" rows="6" maxlength="10000" required />
            </label>
            <p class="prereg-notice">{{ remote.data.value.notice }}</p>
            <label class="prereg-consent"
              ><input v-model="form.consent" required type="checkbox" /><span
                >J’ai pris connaissance de cette utilisation de mes coordonnées. *</span
              ></label
            ><TurnstileChallenge
              ref="challenge"
              action="contact-message"
              @token="(value) => (token = value)"
            />
            <p v-if="error" role="alert" class="admin-alert">{{ error }}</p>
            <button class="button" :disabled="!token">
              {{
                busy
                  ? 'Envoi en cours…'
                  : directory
                    ? 'Envoyer ma demande de souscription'
                    : 'Envoyer mon message'
              }}
            </button>
          </fieldset>
        </form>
      </div></template
    >
  </section>
</template>
