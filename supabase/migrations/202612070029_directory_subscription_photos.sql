-- SASCOA 29: private subscription photos; no changes to existing rows or RPC.
begin;
create table public.contact_message_photos (
  message_id uuid not null references public.contact_messages(id) on delete cascade,
  position smallint not null check (position between 1 and 2),
  mime_type text not null check (mime_type in ('image/jpeg','image/png','image/webp')),
  data text not null check (length(data) between 4 and 1398104),
  primary key (message_id, position)
);
alter table public.contact_message_photos enable row level security;
revoke all on table public.contact_message_photos from public, anon, authenticated;
grant select on table public.contact_message_photos to authenticated;
create policy contact_message_photos_admin_read on public.contact_message_photos
  for select to authenticated using (
    exists (select 1 from public.admin_profiles p
      where p.user_id = (select auth.uid()) and p.is_active and p.role in ('root','director'))
  );

-- The original RPC still handles consent, idempotency, locking and rate limits.
-- Both the message and its photos are saved in the same database transaction.
create function public.submit_contact_message_with_photos(
  p_key uuid,p_hash text,p_version uuid,p_name text,p_email text,p_phone text,
  p_organization text,p_subject text,p_message text,p_photos jsonb
) returns jsonb language plpgsql security definer set search_path='' as $$
declare result jsonb; mid uuid; item jsonb; idx smallint:=0; raw bytea;
begin
  if p_subject is distinct from 'Souscription à l’annuaire' or p_photos is null
     or jsonb_typeof(p_photos) is distinct from 'array' then
    raise exception 'Photos invalides.' using errcode='22023';
  end if;
  if jsonb_array_length(p_photos) not between 1 and 2 then
    raise exception 'Nombre de photos invalide.' using errcode='22023';
  end if;
  for item in select value from jsonb_array_elements(p_photos) loop
    if jsonb_typeof(item->'data') is distinct from 'string'
       or coalesce(length(item->>'data'),0) not between 4 and 1398104
       or coalesce(item->>'mime_type','') not in ('image/jpeg','image/png','image/webp') then
      raise exception 'Photo invalide.' using errcode='22023';
    end if;
    raw:=decode(item->>'data','base64');
    if octet_length(raw) not between 1 and 1048576 then
      raise exception 'Photo trop volumineuse.' using errcode='22023';
    end if;
  end loop;
  result:=public.submit_contact_message(p_key,p_hash,p_version,p_name,p_email,p_phone,p_organization,p_subject,p_message);
  select id into strict mid from public.contact_messages where submission_key=p_key;
  for item in select value from jsonb_array_elements(p_photos) loop
    idx:=idx+1;
    insert into public.contact_message_photos(message_id,position,mime_type,data)
      values(mid,idx,item->>'mime_type',item->>'data')
      on conflict (message_id,position) do nothing;
  end loop;
  return result;
end $$;
revoke all on function public.submit_contact_message_with_photos(uuid,text,uuid,text,text,text,text,text,text,jsonb) from public,anon,authenticated;
grant execute on function public.submit_contact_message_with_photos(uuid,text,uuid,text,text,text,text,text,text,jsonb) to service_role;
commit;
