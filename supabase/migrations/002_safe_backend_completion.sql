-- NOVARA 002: safe, repeatable completion migration.
-- This migration is designed for a database where 001 may have stopped part-way through.
-- It does not drop tables or delete existing user/content data.

create extension if not exists pgcrypto;

do $$ begin
  create type public.content_status as enum ('draft','in_review','published','archived');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.user_role as enum ('learner','editor','admin');
exception when duplicate_object then null;
end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  preferred_language text not null default 'en',
  role public.user_role not null default 'learner',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.profiles add column if not exists display_name text;
alter table public.profiles add column if not exists preferred_language text not null default 'en';
alter table public.profiles add column if not exists role public.user_role not null default 'learner';
alter table public.profiles add column if not exists created_at timestamptz not null default now();
alter table public.profiles add column if not exists updated_at timestamptz not null default now();

create table if not exists public.categories (
 id uuid primary key default gen_random_uuid(), name text not null, slug text not null unique,
 description text not null default '', sort_order integer not null default 0,
 is_active boolean not null default true, created_at timestamptz not null default now()
);
create table if not exists public.subjects (
 id uuid primary key default gen_random_uuid(), category_id uuid not null references public.categories(id) on delete restrict,
 name text not null, slug text not null unique, description text not null default '', created_at timestamptz not null default now()
);
create table if not exists public.topics (
 id uuid primary key default gen_random_uuid(), subject_id uuid not null references public.subjects(id) on delete cascade,
 parent_topic_id uuid references public.topics(id) on delete set null, name text not null, slug text not null unique,
 description text not null default '', sort_order integer not null default 0, created_at timestamptz not null default now()
);
create table if not exists public.articles (
 id uuid primary key default gen_random_uuid(), topic_id uuid references public.topics(id) on delete set null,
 author_id uuid references public.profiles(id) on delete set null, title text not null, slug text not null unique,
 excerpt text not null default '', reading_level text not null default 'beginner',
 language_code text not null default 'en', status public.content_status not null default 'draft',
 estimated_read_minutes integer not null default 5, hero_image_path text, published_at timestamptz,
 reviewed_at timestamptz, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.article_sections (
 id uuid primary key default gen_random_uuid(), article_id uuid not null references public.articles(id) on delete cascade,
 heading text, body_markdown text not null default '', sort_order integer not null default 0, created_at timestamptz not null default now()
);
create table if not exists public.article_sources (
 id uuid primary key default gen_random_uuid(), article_id uuid not null references public.articles(id) on delete cascade,
 title text not null, source_url text, publisher text, accessed_at date, sort_order integer not null default 0
);
create table if not exists public.bookmarks (
 user_id uuid not null references public.profiles(id) on delete cascade,
 article_id uuid not null references public.articles(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(user_id,article_id)
);
create table if not exists public.reading_progress (
 user_id uuid not null references public.profiles(id) on delete cascade,
 article_id uuid not null references public.articles(id) on delete cascade,
 progress_percent numeric(5,2) not null default 0 check(progress_percent between 0 and 100),
 active_seconds integer not null default 0 check(active_seconds>=0),
 last_position integer not null default 0 check(last_position>=0),
 completed_at timestamptz, updated_at timestamptz not null default now(),
 primary key(user_id,article_id)
);
create table if not exists public.user_notes (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade,
 article_id uuid not null references public.articles(id) on delete cascade, note_text text not null,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.user_interests (
 user_id uuid not null references public.profiles(id) on delete cascade,
 category_id uuid not null references public.categories(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(user_id,category_id)
);

create index if not exists articles_status_published_idx on public.articles(status,published_at desc);
create index if not exists articles_topic_idx on public.articles(topic_id);
create index if not exists topics_subject_idx on public.topics(subject_id,sort_order);
create index if not exists article_sections_order_idx on public.article_sections(article_id,sort_order);

create or replace function public.current_user_role()
returns public.user_role language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() $$;

create or replace function public.is_content_editor()
returns boolean language sql stable security definer set search_path=public
as $$ select coalesce(public.current_user_role() in ('editor','admin'),false) $$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.profiles(id,display_name)
  values(new.id,coalesce(new.raw_user_meta_data->>'display_name',''))
  on conflict(id) do nothing;
  return new;
end;
$$;

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.subjects enable row level security;
alter table public.topics enable row level security;
alter table public.articles enable row level security;
alter table public.article_sections enable row level security;
alter table public.article_sources enable row level security;
alter table public.bookmarks enable row level security;
alter table public.reading_progress enable row level security;
alter table public.user_notes enable row level security;
alter table public.user_interests enable row level security;

-- Drop only this migration's policy names, then recreate them deterministically.
drop policy if exists "NOVARA profile read own" on public.profiles;
drop policy if exists "NOVARA profile update own" on public.profiles;
drop policy if exists "NOVARA public categories" on public.categories;
drop policy if exists "NOVARA editors categories" on public.categories;
drop policy if exists "NOVARA public subjects" on public.subjects;
drop policy if exists "NOVARA editors subjects" on public.subjects;
drop policy if exists "NOVARA public topics" on public.topics;
drop policy if exists "NOVARA editors topics" on public.topics;
drop policy if exists "NOVARA public published articles" on public.articles;
drop policy if exists "NOVARA editors articles" on public.articles;
drop policy if exists "NOVARA public article sections" on public.article_sections;
drop policy if exists "NOVARA editors article sections" on public.article_sections;
drop policy if exists "NOVARA public article sources" on public.article_sources;
drop policy if exists "NOVARA editors article sources" on public.article_sources;
drop policy if exists "NOVARA own bookmarks" on public.bookmarks;
drop policy if exists "NOVARA own reading progress" on public.reading_progress;
drop policy if exists "NOVARA own notes" on public.user_notes;
drop policy if exists "NOVARA own interests" on public.user_interests;

create policy "NOVARA profile read own" on public.profiles for select to authenticated using(id=auth.uid());
create policy "NOVARA profile update own" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
revoke update on public.profiles from authenticated;
grant update(display_name,preferred_language,updated_at) on public.profiles to authenticated;

create policy "NOVARA public categories" on public.categories for select to anon,authenticated using(is_active=true);
create policy "NOVARA editors categories" on public.categories for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "NOVARA public subjects" on public.subjects for select to anon,authenticated using(exists(select 1 from public.categories c where c.id=category_id and c.is_active=true));
create policy "NOVARA editors subjects" on public.subjects for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "NOVARA public topics" on public.topics for select to anon,authenticated using(exists(select 1 from public.subjects s join public.categories c on c.id=s.category_id where s.id=subject_id and c.is_active=true));
create policy "NOVARA editors topics" on public.topics for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "NOVARA public published articles" on public.articles for select to anon,authenticated using(status='published');
create policy "NOVARA editors articles" on public.articles for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "NOVARA public article sections" on public.article_sections for select to anon,authenticated using(exists(select 1 from public.articles a where a.id=article_id and a.status='published'));
create policy "NOVARA editors article sections" on public.article_sections for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "NOVARA public article sources" on public.article_sources for select to anon,authenticated using(exists(select 1 from public.articles a where a.id=article_id and a.status='published'));
create policy "NOVARA editors article sources" on public.article_sources for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "NOVARA own bookmarks" on public.bookmarks for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "NOVARA own reading progress" on public.reading_progress for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "NOVARA own notes" on public.user_notes for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "NOVARA own interests" on public.user_interests for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());

grant select on public.categories,public.subjects,public.topics,public.articles,public.article_sections,public.article_sources to anon,authenticated;
grant select,insert,delete on public.bookmarks to authenticated;
grant select,insert,update on public.reading_progress to authenticated;
grant select,insert,update,delete on public.user_notes to authenticated;
grant select,insert,delete on public.user_interests to authenticated;
grant select on public.profiles to authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

insert into public.categories(name,slug,description,sort_order) values
('Science & Nature','science-nature','Understand the natural world, from tiny particles to distant galaxies.',1),
('Technology & Computing','technology','Explore the systems and ideas shaping our digital world.',2),
('Mathematics & Logic','mathematics','Build clear thinking through numbers, patterns and proof.',3),
('History & Civilization','history','Discover the people, events and ideas that shaped societies.',4),
('Geography & World Studies','geography','Explore places, environments, people and cultures.',5),
('Business & Finance','business','Understand markets, organizations, money and entrepreneurship.',6),
('Creativity & Arts','creativity','Explore design, visual culture, storytelling and creative practice.',7),
('Personal Development','personal-development','Develop communication, judgment, focus and lifelong learning habits.',8),
('Languages & Literature','languages','Explore languages, literature, grammar and expression.',9),
('Health & Wellbeing','health-wellness','Build an informed understanding of health and everyday wellbeing.',10),
('Environment & Sustainability','environment','Learn about ecosystems, climate, energy and our shared future.',11),
('Engineering & Applied Knowledge','engineering','Discover how scientific ideas become practical systems and technologies.',12)
on conflict(slug) do nothing;
