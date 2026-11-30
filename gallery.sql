-- LIFE Gallery: run once in Supabase SQL Editor
create table if not exists public.life_photos (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 path text not null unique,
 caption text not null default '',
 taken_on date not null default current_date,
 quest text not null default '',
 created_at timestamptz not null default now()
);
alter table public.life_photos enable row level security;
revoke all on public.life_photos from anon;
grant select,insert,delete on public.life_photos to authenticated;
drop policy if exists "Own photos read" on public.life_photos;
create policy "Own photos read" on public.life_photos for select to authenticated using (auth.uid()=user_id);
drop policy if exists "Own photos add" on public.life_photos;
create policy "Own photos add" on public.life_photos for insert to authenticated with check (auth.uid()=user_id and split_part(path,'/',1)=auth.uid()::text);
drop policy if exists "Own photos delete" on public.life_photos;
create policy "Own photos delete" on public.life_photos for delete to authenticated using (auth.uid()=user_id);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('life-gallery','life-gallery',false,5242880,array['image/jpeg'])
on conflict(id) do update set public=false,file_size_limit=5242880,allowed_mime_types=array['image/jpeg'];
drop policy if exists "Life gallery read" on storage.objects;
create policy "Life gallery read" on storage.objects for select to authenticated using(bucket_id='life-gallery' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "Life gallery add" on storage.objects;
create policy "Life gallery add" on storage.objects for insert to authenticated with check(bucket_id='life-gallery' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "Life gallery delete" on storage.objects;
create policy "Life gallery delete" on storage.objects for delete to authenticated using(bucket_id='life-gallery' and (storage.foldername(name))[1]=auth.uid()::text);