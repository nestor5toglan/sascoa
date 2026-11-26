begin;

-- Un nom peut être commun à plusieurs branches (ex. Plomberie), pas à deux frères.
drop index public.activity_sectors_name_unique;
create unique index activity_sectors_sibling_name_unique
on public.activity_sectors (coalesce(parent_id, '00000000-0000-0000-0000-000000000000'::uuid), lower(trim(name)));

alter table public.events drop constraint events_event_type_check;
alter table public.events add constraint events_event_type_check check
(event_type in ('salon','forum','conference','other','professional_meeting','training_seminar'));
alter table public.events
  add column objectives text not null default '' check(length(objectives)<=30000),
  add column impacts text not null default '' check(length(impacts)<=30000),
  add column media_body text not null default '' check(length(media_body)<=50000),
  add column partner_name text not null default '' check(length(partner_name)<=200),
  add column announce_on_salon boolean not null default false;
alter table public.events add constraint partner_announcement_requires_name
  check(not announce_on_salon or (event_type <> 'salon' and length(trim(partner_name))>0));

-- Images éditoriales attachées à un salon publié, sans ouvrir le bucket.
create policy sascoa_public_event_extra_images on storage.objects
for select to anon, authenticated using (
 bucket_id='sascoa-media'
 and name ~ '^rich/[0-9a-f-]{36}\.(jpg|png|webp)$'
 and exists(select 1 from public.events e where e.status='published' and
 (position(('data-media-path="'||name||'"') in e.objectives)>0
 or position(('data-media-path="'||name||'"') in e.impacts)>0
 or position(('data-media-path="'||name||'"') in e.media_body)>0))
);
commit;
