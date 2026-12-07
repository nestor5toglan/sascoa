import { mount, flushPromises } from '@vue/test-utils'
import { createRouter, createMemoryHistory } from 'vue-router'
import { defineComponent, onMounted } from 'vue'
import { afterEach, describe, expect, it, vi } from 'vitest'
const api = vi.hoisted(() => ({ send: vi.fn(), settings: vi.fn() }))
vi.mock('../services/contact', () => ({ sendContact: api.send, getContactSettings: api.settings }))
vi.mock('../services/publicCatalog', () => ({
  getSectors: async () => [
    { id: 'root', name: 'Agriculture', slug: 'agriculture', parent_id: null },
  ],
}))
import ContactPanel from '../components/ContactPanel.vue'
const challenge = defineComponent({
  emits: ['token'],
  setup(_, ctx) {
    onMounted(() => ctx.emit('token', 'test-token'))
    return () => null
  },
})
afterEach(() => vi.clearAllMocks())
describe('Souscription dédiée à l’annuaire', () => {
  it('envoie la classification et la structure via le formulaire protégé et refuse une classification absente', async () => {
    api.settings.mockResolvedValue({
      email: 'contact@example.invalid',
      form_enabled: true,
      notice: 'Information de confidentialité',
      notice_version: 'v1',
    })
    api.send.mockResolvedValue('DEMANDE-TEST')
    const router = createRouter({
      history: createMemoryHistory(),
      routes: [{ path: '/:pathMatch(.*)*', component: ContactPanel }],
    })
    await router.push('/souscrire-annuaire/')
    const w = mount(ContactPanel, {
      props: { directory: true },
      global: { plugins: [router], stubs: { TurnstileChallenge: challenge, PageArtwork: true } },
    })
    await flushPromises()
    const input = (prefix: string) =>
      w
        .findAll('label')
        .find((l) => l.text().startsWith(prefix))!
        .find('input,textarea')
    await input('Nom et prénom').setValue('Personne Test')
    await input('Email').setValue('test@example.invalid')
    await input('Nom de la structure').setValue('Structure Test')
    await input('Présentation et services proposés').setValue('Notre présentation')
    await input('Localisation').setValue('Lomé')
    await input('Lien Google Maps').setValue('https://maps.google.com/?q=Lome')
    await input('Facebook').setValue('https://www.facebook.com/sascoa')
    await input('Instagram').setValue('https://www.instagram.com/sascoa')
    await w.find('input[type="checkbox"]').setValue(true)
    await w.get('form').trigger('submit')
    expect(api.send).not.toHaveBeenCalled()
    expect(w.get('[role="alert"]').text()).toContain('choisissez')
    await w.get('.domain-trigger').trigger('click')
    ;(document.querySelector('.domain-name') as HTMLButtonElement).click()
    await flushPromises()
    await w.get('form').trigger('submit')
    await flushPromises()
    expect(api.send).toHaveBeenCalledOnce()
    expect(api.send.mock.calls[0]![0]).toMatchObject({
      organization: 'Structure Test',
      subject: 'Souscription à l’annuaire',
      token: 'test-token',
      consent: true,
      notice_version: 'v1',
    })
    expect(api.send.mock.calls[0]![0].message).toContain('Domaines et Catégories : Agriculture')
    expect(api.send.mock.calls[0]![0].message).toContain('Localisation : Lomé')
    expect(api.send.mock.calls[0]![0].message).toContain('Google Maps : https://maps.google.com/?q=Lome')
    expect(api.send.mock.calls[0]![0].message).toContain('Facebook : https://www.facebook.com/sascoa')
    expect(api.send.mock.calls[0]![0].message).toContain('Instagram : https://www.instagram.com/sascoa')
    expect(api.send.mock.calls[0]![0]).not.toHaveProperty('photos')
    expect(w.text()).toContain('DEMANDE-TEST')
    w.unmount()
  })
})
