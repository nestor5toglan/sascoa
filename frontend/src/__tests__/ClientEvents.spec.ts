import { mount, flushPromises } from '@vue/test-utils'
import { createRouter, createMemoryHistory } from 'vue-router'
import { afterEach, beforeEach, expect, it, vi } from 'vitest'
const api = vi.hoisted(() => ({ config: vi.fn(), announcements: vi.fn() }))
vi.mock('../services/applications', () => ({ getApplicationConfig: api.config }))
vi.mock('../services/publicCatalog', () => ({ getPartnerAnnouncements: api.announcements }))
import SalonPrograms from '../components/SalonPrograms.vue'
import Announcement from '../components/PartnerEventAnnouncement.vue'
beforeEach(() => vi.clearAllMocks())
afterEach(() => vi.useRealTimers())
async function router() {
  const r = createRouter({
    history: createMemoryHistory(),
    routes: [{ path: '/:pathMatch(.*)*', component: { template: '<div />' } }],
  })
  await r.push('/salon/')
  return r
}
it('affiche seulement les programmes actifs liés au salon courant', async () => {
  api.config.mockImplementation(async (program: string) => ({
    program,
    event_id: program === 'pitch' ? 'courant' : 'autre',
  }))
  const w = mount(SalonPrograms, {
    props: { eventId: 'courant' },
    global: { plugins: [await router()] },
  })
  await flushPromises()
  expect(w.find('a[href="/pitch/"]').exists()).toBe(true)
  expect(w.find('a[href="/hackathon/"]').exists()).toBe(false)
  api.config.mockResolvedValue(null)
  await w.setProps({ eventId: 'ferme' })
  await flushPromises()
  expect(w.find('section').exists()).toBe(false)
  w.unmount()
})
it('attend la fermeture d’une autre modale avant d’annoncer les partenaires', async () => {
  vi.useFakeTimers()
  sessionStorage.clear()
  api.announcements.mockResolvedValue([
    {
      id: 'test',
      title: 'Formation partenaire',
      partner_name: 'Partenaire test',
      starts_at: '2027-01-01T10:00:00Z',
      timezone: 'Africa/Lome',
    },
  ])
  const obstacle = document.createElement('dialog')
  obstacle.setAttribute('open', '')
  document.body.append(obstacle)
  const w = mount(Announcement, {
    global: {
      plugins: [await router()],
      stubs: {
        DetailDialog: {
          props: ['open', 'title'],
          template: '<section v-if="open" data-modal><slot /></section>',
        },
      },
    },
  })
  await flushPromises()
  await vi.advanceTimersByTimeAsync(9000)
  expect(w.find('[data-modal]').exists()).toBe(false)
  obstacle.remove()
  await vi.advanceTimersByTimeAsync(3000)
  expect(w.find('[data-modal]').exists()).toBe(true)
  expect(w.text()).toContain('Formation partenaire')
  w.unmount()
})
