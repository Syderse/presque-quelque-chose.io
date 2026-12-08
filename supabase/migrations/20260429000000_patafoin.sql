-- Forum Patafoin : structure de la base Supabase (relevée le 2026-12-08).
-- Recrée les deux tables, leurs garde-fous et les règles d'accès publiques
-- (lecture et écriture anonymes, ni modification ni suppression).

create table if not exists public.topics (
  id uuid primary key default extensions.gen_random_uuid(),
  title text not null
    constraint topics_title_check
    check (char_length(trim(both from title)) between 1 and 180),
  created_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default extensions.gen_random_uuid(),
  topic_id uuid not null
    constraint posts_topic_id_fkey references public.topics(id) on delete cascade,
  parent_id uuid
    constraint posts_parent_id_fkey references public.posts(id) on delete cascade,
  author_name text not null default 'anonyme'
    constraint posts_author_name_check
    check (char_length(trim(both from author_name)) between 1 and 80),
  content text not null
    constraint posts_content_check
    check (char_length(trim(both from content)) between 1 and 5000),
  created_at timestamptz not null default now(),
  constraint posts_parent_not_self check (parent_id is null or parent_id <> id)
);

alter table public.topics enable row level security;
alter table public.posts enable row level security;

create policy patafoin_read_topics on public.topics
  for select to anon, authenticated using (true);

create policy patafoin_insert_topics on public.topics
  for insert to anon, authenticated
  with check (char_length(trim(both from title)) between 1 and 180);

create policy patafoin_read_posts on public.posts
  for select to anon, authenticated using (true);

create policy patafoin_insert_posts on public.posts
  for insert to anon, authenticated
  with check (
    topic_id is not null
    and char_length(trim(both from author_name)) between 1 and 80
    and char_length(trim(both from content)) between 1 and 5000
  );
