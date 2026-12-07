begin;
-- Métadonnées de présentation : aucun changement des tarifs, paiements ou stands.
alter table public.salon_exhibitor_files
  add column partnership_level text not null default 'Classique'
    check(partnership_level in ('Premium','Platinum','Gold','Classique')),
  add column sector_id uuid references public.activity_sectors(id) on delete restrict,
  add column visual_path text check(visual_path is null or visual_path ~ '^exhibitors/[0-9a-f-]{36}\.(jpg|png|webp)$');

-- Réutiliser la sauvegarde existante (contrôle admin, concurrence, paiement, capacité et audit).
-- Le tout s'exécute dans une seule transaction ; l'ancien RPC reste compatible.
create function public.expo_save_file_v2(p_id uuid,p_version timestamptz,p_category uuid,p_stand text,p_name text,p_description text,p_website text,p_logo text,p_consent boolean,p_consent_note text,p_status text,p_public boolean,p_level text,p_sector uuid,p_visual text)
returns jsonb language plpgsql security definer set search_path='' as $$
declare result public.salon_exhibitor_files;
begin
  perform public.expo_require_admin();
  perform public.expo_save_file(p_id,p_version,p_category,p_stand,p_name,p_description,p_website,p_logo,p_consent,p_consent_note,p_status,p_public);
  update public.salon_exhibitor_files set partnership_level=p_level,sector_id=p_sector,visual_path=nullif(p_visual,'')
    where id=p_id returning * into result;
  return to_jsonb(result);
end$$;
revoke all on function public.expo_save_file_v2(uuid,timestamptz,uuid,text,text,text,text,text,boolean,text,text,boolean,text,uuid,text) from public,anon,authenticated;
grant execute on function public.expo_save_file_v2(uuid,timestamptz,uuid,text,text,text,text,text,boolean,text,text,boolean,text,uuid,text) to authenticated;

-- Seules les fiches déjà admissibles via le RPC public existant sont exposées.
create function public.get_salon_exhibitors_v2(p_event uuid)
returns table(id uuid,public_name text,public_description text,public_website text,logo_path text,stand_number text,category_name text,is_demo boolean,partnership_level text,sector_id uuid,visual_path text)
language sql stable security definer set search_path='' as $$
  select p.id,p.public_name,p.public_description,p.public_website,p.logo_path,p.stand_number,p.category_name,p.is_demo,f.partnership_level,f.sector_id,f.visual_path
  from public.get_salon_exhibitors(p_event) p join public.salon_exhibitor_files f on f.id=p.id
  order by p.public_name,p.id
$$;
revoke all on function public.get_salon_exhibitors_v2(uuid) from public,anon,authenticated;
grant execute on function public.get_salon_exhibitors_v2(uuid) to anon,authenticated;

-- Même restriction de publication pour le visuel et le logo, sans élargir aux dossiers privés.
create or replace function public.is_public_exhibitor_logo(p_path text) returns boolean language sql stable security definer set search_path='' as $$
 select p_path ~ '^exhibitors/[0-9a-f-]{36}\.(jpg|png|webp)$' and exists(
 select 1 from public.salon_exhibitor_files f join public.events e on e.id=f.event_id
 where (f.logo_path=p_path or f.visual_path=p_path) and e.status='published' and e.event_type='salon' and f.status='admitted' and f.is_public and f.publication_consent
 and exists(select 1 from public.salon_exhibitor_payments p where p.file_id=f.id and p.voided_at is null and p.amount=f.quoted_amount and p.currency=f.currency))
$$;
commit;
