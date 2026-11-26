begin;
create table public.advertising_banners (
 id uuid primary key default gen_random_uuid(),
 page_path text not null check(page_path in ('*','/','/annuaire/','/salon/','/evenements/','/pitch/','/hackathon/','/contact/','/souscrire-annuaire/')),
 placement text not null check(placement in ('page-top','page-bottom','directory-search')),
 title text not null check(length(trim(title)) between 1 and 200),
 image_path text not null check(image_path ~ '^ads/[0-9a-f-]{36}\.(png|jpg|webp)$'),
 target_url text not null default '' check(target_url='' or target_url ~ '^https?://[^[:space:]]+$'),
 is_active boolean not null default false,
 starts_at timestamptz,
 ends_at timestamptz,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(page_path,placement),
 check(ends_at is null or starts_at is null or ends_at>starts_at),
 check(placement<>'directory-search' or page_path='/annuaire/')
);
create trigger advertising_banners_touch before update on public.advertising_banners
for each row execute function public.set_updated_at();
alter table public.advertising_banners enable row level security;
revoke all on public.advertising_banners from public,anon,authenticated;
grant select on public.advertising_banners to anon,authenticated;
grant insert,update,delete on public.advertising_banners to authenticated;
create policy advertising_public_read on public.advertising_banners for select to anon,authenticated using(
 is_active and (starts_at is null or starts_at<=now()) and (ends_at is null or ends_at>now())
);
create policy advertising_admin_manage on public.advertising_banners for all to authenticated
using(exists(select 1 from public.admin_profiles where user_id=auth.uid() and is_active and role in('root','director')))
with check(exists(select 1 from public.admin_profiles where user_id=auth.uid() and is_active and role in('root','director')));
create policy advertising_public_image_read on storage.objects for select to anon,authenticated using(
 bucket_id='sascoa-media' and name ~ '^ads/[0-9a-f-]{36}\.(png|jpg|webp)$'
 and exists(select 1 from public.advertising_banners b where b.image_path=name and b.is_active
 and (b.starts_at is null or b.starts_at<=now()) and (b.ends_at is null or b.ends_at>now()))
);
commit;
