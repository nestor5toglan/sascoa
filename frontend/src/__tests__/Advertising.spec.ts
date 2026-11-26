import { describe, expect, it, vi } from 'vitest'
const mocks = vi.hoisted(() => ({ from: vi.fn() }))
vi.mock('../lib/supabase', () => ({ supabase: mocks }))
vi.mock('../stores/auth', () => ({ useAuthStore: () => ({ requireAdmin: async () => {} }) }))
import { publicBanner, validateBanner, saveBanner } from '../services/advertising'
const valid = {
  page_path: '/',
  placement: 'page-top' as const,
  title: 'Annonce test',
  image_path: 'ads/00000000-0000-4000-8000-000000000001.webp',
  target_url: 'https://example.com',
  is_active: true,
  starts_at: null,
  ends_at: null,
}
describe('Bannières', () => {
  it('priorise la page précise plutôt que le défaut commun', async () => {
    const chain: any = {
      select: vi.fn(() => chain),
      in: vi.fn(() => chain),
      eq: vi.fn(() => chain),
      or: vi.fn(() => chain),
      then: (resolve: any) =>
        resolve({
          data: [
            { ...valid, id: 'global', page_path: '*' },
            { ...valid, id: 'specific' },
          ],
          error: null,
        }),
    }
    mocks.from.mockReturnValue(chain)
    expect((await publicBanner('/', 'page-top'))?.id).toBe('specific')
    expect(chain.eq).toHaveBeenCalledWith('is_active', true)
  })
  it('interdit les images hors dossier publicitaire, liens dangereux et plages invalides', () => {
    expect(validateBanner(valid)).toBe('')
    expect(validateBanner({ ...valid, image_path: 'companies/logo.png' })).toContain('Téléversez')
    expect(validateBanner({ ...valid, target_url: 'javascript:alert(1)' })).toContain('HTTP')
    expect(validateBanner({ ...valid, placement: 'directory-search' })).toContain('réservé')
    expect(validateBanner({ ...valid, starts_at: '2027-01-02', ends_at: '2027-01-01' })).toContain(
      'fin',
    )
  })
  it('préserve le contrôle de version et refuse une modification concurrente', async () => {
    const chain: any = {
      update: vi.fn(() => chain),
      eq: vi.fn(() => chain),
      select: vi.fn(() => chain),
      maybeSingle: vi.fn(async () => ({ data: null, error: null })),
    }
    mocks.from.mockReturnValue(chain)
    await expect(saveBanner(valid, { ...valid, id: 'b', updated_at: 'v1' })).rejects.toThrow(
      'modifiée ailleurs',
    )
    expect(chain.eq).toHaveBeenCalledWith('updated_at', 'v1')
  })
})
