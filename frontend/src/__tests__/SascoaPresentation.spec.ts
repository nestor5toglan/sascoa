import { flushPromises, mount } from '@vue/test-utils'
import { expect, it, vi } from 'vitest'
vi.mock('../lib/supabase', () => ({ supabase: {} }))
import Presentation from '../components/SascoaPresentation.vue'
it('ouvre et ferme la présentation sans afficher le texte sur la page d’accueil', async () => {
  HTMLDialogElement.prototype.showModal = function () {
    this.open = true
  }
  HTMLDialogElement.prototype.close = function () {
    this.open = false
  }
  const w = mount(Presentation, {
    attachTo: document.body,
    props: { body: '<p>Présentation détaillée du projet.</p>' },
  })
  const dialog = w.get('dialog')
  expect((dialog.element as HTMLDialogElement).open).toBe(false)
  await w.get('.presentation-button').trigger('click')
  await flushPromises()
  expect((dialog.element as HTMLDialogElement).open).toBe(true)
  expect(dialog.text()).toContain('Présentation détaillée du projet.')
  await w.get('[aria-label="Fermer les détails"]').trigger('click')
  await flushPromises()
  expect((dialog.element as HTMLDialogElement).open).toBe(false)
  w.unmount()
})
