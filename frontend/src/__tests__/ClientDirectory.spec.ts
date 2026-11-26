import { afterEach, describe, expect, it, vi } from 'vitest'
import { mount } from '@vue/test-utils'
import DomainBrowser from '../components/DomainBrowser.vue'
import official from '../data/officialDirectory.json'
const nodes = [
  { id: 'root', name: 'Administration', slug: 'root', parent_id: null },
  { id: 'child', name: 'Services publics', slug: 'child', parent_id: 'root' },
  { id: 'grand', name: 'Justice', slug: 'grand', parent_id: 'child' },
  { id: 'great', name: 'Juridictions', slug: 'great', parent_id: 'grand' },
  { id: 'other', name: 'Agriculture', slug: 'other', parent_id: null },
]
afterEach(() => {
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
})
describe('Navigation des domaines', () => {
  it('ouvre les branches au survol, jusqu’au quatrième niveau, sans appliquer le filtre', async () => {
    vi.stubGlobal('matchMedia', () => ({ matches: true }))
    const w = mount(DomainBrowser, {
      attachTo: document.body,
      props: { nodes, modelValue: '' },
      global: { stubs: { Teleport: true } },
    })
    await w.get('.domain-trigger').trigger('click')
    await w.findAll('li')[0]!.trigger('mouseenter')
    expect(w.text()).toContain('Services publics')
    await w
      .findAll('li')
      .find((n) => n.text().includes('Services publics'))!
      .trigger('mouseenter')
    await w
      .findAll('li')
      .find((n) => n.text().includes('Justice'))!
      .trigger('mouseenter')
    expect(w.text()).toContain('Juridictions')
    expect(w.emitted('select')).toBeUndefined()
    await w
      .findAll('button')
      .find((n) => n.text() === 'Juridictions')!
      .trigger('click')
    expect(w.emitted('update:modelValue')?.[0]).toEqual(['great'])
    expect(w.get('.domain-trigger').attributes('aria-expanded')).toBe('false')
    w.unmount()
  })
  it('permet l’exploration tactile et clavier sans imposer une sélection', async () => {
    vi.stubGlobal('matchMedia', () => ({ matches: false }))
    const w = mount(DomainBrowser, {
      attachTo: document.body,
      props: { nodes, modelValue: 'grand' },
      global: { stubs: { Teleport: true } },
    })
    await w.get('.domain-trigger').trigger('click')
    await w.findAll('li')[0]!.trigger('mouseenter')
    expect(w.findAll('.domain-column')).toHaveLength(1)
    await w.get('[aria-label="Explorer Administration"]').trigger('click')
    expect(w.findAll('.domain-column')).toHaveLength(2)
    await w
      .findAll('.domain-name')
      .find((n) => n.text().includes('Services publics'))!
      .trigger('focus')
    expect(w.findAll('.domain-column')).toHaveLength(3)
    expect(w.get('.domain-trigger').text()).toContain('Administration › Services publics › Justice')
    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true }))
    await w.vm.$nextTick()
    expect(w.find('nav').exists()).toBe(false)
    expect(w.emitted('select')).toBeUndefined()
    w.unmount()
  })
  it('ferme au clic extérieur et conserve la sélection', async () => {
    const w = mount(DomainBrowser, {
      attachTo: document.body,
      props: { nodes, modelValue: 'grand' },
      global: { stubs: { Teleport: true } },
    })
    await w.get('.domain-trigger').trigger('click')
    expect(w.find('nav').exists()).toBe(true)
    document.body.dispatchEvent(new Event('pointerdown', { bubbles: true }))
    await w.vm.$nextTick()
    expect(w.find('nav').exists()).toBe(false)
    expect(w.get('.domain-trigger').text()).toContain('Justice')
    expect(w.emitted('select')).toBeUndefined()
    w.unmount()
  })
  it('conserve la nomenclature de 32 domaines et les sous-niveaux explicites', () => {
    expect(official).toHaveLength(32)
    expect(official[0]?.categories[0]).toEqual({
      name: 'Services publics',
      children: ['sécurité sociale', 'documentation', 'justice', 'ordre et sécurité'],
    })
    expect(
      official
        .find((d) => d.name === 'BATIMENTS ET TRAVAUX PUBLICS')
        ?.categories.find((c) => c.name === 'Entreprises de construction')?.children,
    ).toEqual(['mortier', 'métallique', 'bois'])
    for (const domain of official)
      expect(new Set(domain.categories.map((c) => c.name.toLowerCase())).size).toBe(
        domain.categories.length,
      )
  })
})
