import { supabase } from '../lib/supabase'
import { useAuthStore } from '../stores/auth'
import { safeHttpUrl } from '../lib/presentation'
export type Placement = 'page-top' | 'page-bottom' | 'directory-search'
export type Banner = {
  id: string
  page_path: string
  placement: Placement
  title: string
  image_path: string
  target_url: string
  is_active: boolean
  starts_at: string | null
  ends_at: string | null
  updated_at: string
}
export const bannerPages = [
  { path: '*', label: 'Toutes les pages (par défaut)' },
  { path: '/', label: 'SASCOA' },
  { path: '/annuaire/', label: 'Annuaire' },
  { path: '/salon/', label: 'Salon' },
  { path: '/evenements/', label: 'Autres événements' },
  { path: '/pitch/', label: 'Pitch' },
  { path: '/hackathon/', label: 'Hackathon' },
  { path: '/contact/', label: 'Contact' },
  { path: '/souscrire-annuaire/', label: 'Souscription annuaire' },
]
const fields =
  'id,page_path,placement,title,image_path,target_url,is_active,starts_at,ends_at,updated_at'
export async function publicBanner(page: string, placement: Placement): Promise<Banner | null> {
  const now = new Date().toISOString()
  const { data, error } = await supabase
    .from('advertising_banners')
    .select(fields)
    .in('page_path', [page, '*'])
    .eq('placement', placement)
    .eq('is_active', true)
    .or('starts_at.is.null,starts_at.lte.' + now)
    .or('ends_at.is.null,ends_at.gt.' + now)
  if (error) throw error
  return (
    ((data ?? []) as Banner[]).find((b) => b.page_path === page) ??
    ((data ?? []) as Banner[]).find((b) => b.page_path === '*') ??
    null
  )
}
export async function listBanners(): Promise<Banner[]> {
  await useAuthStore().requireAdmin()
  const { data, error } = await supabase
    .from('advertising_banners')
    .select(fields)
    .order('page_path')
    .order('placement')
  if (error) throw error
  return data ?? []
}
export function validateBanner(value: Omit<Banner, 'id' | 'updated_at'>): string {
  if (
    !bannerPages.some((p) => p.path === value.page_path) ||
    !['page-top', 'page-bottom', 'directory-search'].includes(value.placement)
  )
    return 'Choisissez une page et un emplacement valides.'
  if (value.placement === 'directory-search' && value.page_path !== '/annuaire/')
    return 'Cet emplacement est réservé à l’annuaire.'
  if (!value.title.trim() || value.title.length > 200)
    return 'Renseignez un titre de 200 caractères maximum.'
  if (!/^ads\/[0-9a-f-]{36}\.(png|jpg|webp)$/.test(value.image_path))
    return 'Téléversez une image de bannière.'
  if (value.target_url && (!safeHttpUrl(value.target_url) || value.target_url.length > 2000))
    return 'Le lien doit utiliser HTTP ou HTTPS.'
  for (const date of [value.starts_at, value.ends_at])
    if (date && !Number.isFinite(Date.parse(date))) return 'Date invalide.'
  if (value.starts_at && value.ends_at && Date.parse(value.ends_at) <= Date.parse(value.starts_at))
    return 'La fin doit suivre le début.'
  return ''
}
export async function saveBanner(value: Omit<Banner, 'id' | 'updated_at'>, original?: Banner) {
  const errorText = validateBanner(value)
  if (errorText) throw new Error(errorText)
  await useAuthStore().requireAdmin()
  const payload = { ...value, title: value.title.trim(), target_url: value.target_url.trim() }
  const query = original
    ? supabase
        .from('advertising_banners')
        .update(payload)
        .eq('id', original.id)
        .eq('updated_at', original.updated_at)
    : supabase.from('advertising_banners').insert(payload)
  const { data, error } = await query.select(fields).maybeSingle<Banner>()
  if (error?.code === '23505')
    throw new Error(
      'Une bannière existe déjà pour cette page et cet emplacement. Modifiez-la depuis la liste.',
    )
  if (error) throw error
  if (!data) throw new Error('Bannière modifiée ailleurs. Rechargez sa fiche.')
  return data
}
export async function deleteBanner(value: Banner) {
  await useAuthStore().requireAdmin()
  const { data, error } = await supabase
    .from('advertising_banners')
    .delete()
    .eq('id', value.id)
    .eq('updated_at', value.updated_at)
    .select('id')
  if (error) throw error
  if (!data?.length) throw new Error('Bannière modifiée ailleurs. Actualisez la liste.')
}
