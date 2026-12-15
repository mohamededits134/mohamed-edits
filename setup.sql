-- MOHAMED EDITS: Supabase setup
-- 1) Create an admin user in Supabase Dashboard > Authentication > Users.
-- 2) Copy that user's UUID and replace ADMIN_USER_UUID below.
-- 3) Run this SQL in Supabase > SQL Editor.
-- 4) Create a PUBLIC Storage bucket named portfolio-media (or use the SQL below if supported).

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text default '',
  category text default 'Video Editing',
  video_path text not null,
  cover_path text,
  created_at timestamptz not null default now()
);

alter table public.projects enable row level security;

drop policy if exists "Public can view projects" on public.projects;
create policy "Public can view projects"
on public.projects for select
to anon, authenticated
using (true);

drop policy if exists "Admin can add projects" on public.projects;
create policy "Admin can add projects"
on public.projects for insert
to authenticated
with check (auth.uid() = 'ADMIN_USER_UUID'::uuid);

drop policy if exists "Admin can delete projects" on public.projects;
create policy "Admin can delete projects"
on public.projects for delete
to authenticated
using (auth.uid() = 'ADMIN_USER_UUID'::uuid);

-- Storage bucket. If this insert fails because the bucket already exists,
-- create it manually in Storage with Public bucket enabled.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'portfolio-media',
  'portfolio-media',
  true,
  524288000,
  array['video/mp4','video/webm','video/quicktime','video/x-matroska','image/jpeg','image/png','image/webp']
)
on conflict (id) do update set public = true, file_size_limit = 524288000;

drop policy if exists "Public can view portfolio media" on storage.objects;
create policy "Public can view portfolio media"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'portfolio-media');

drop policy if exists "Admin can upload portfolio media" on storage.objects;
create policy "Admin can upload portfolio media"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'portfolio-media'
  and auth.uid() = 'ADMIN_USER_UUID'::uuid
);

drop policy if exists "Admin can delete portfolio media" on storage.objects;
create policy "Admin can delete portfolio media"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'portfolio-media'
  and auth.uid() = 'ADMIN_USER_UUID'::uuid
);
