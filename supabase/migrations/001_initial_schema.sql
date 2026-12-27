-- NOVARA initial schema. Run ONLY in a new NOVARA Supabase project.
create extension if not exists pgcrypto;
create type public.content_status as enum ('draft','in_review','published','archived');
create type public.user_role as enum ('learner','editor','admin');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, preferred_language text not null default 'en' check(preferred_language in ('en','hi','mr')),
 role public.user_role not null default 'learner', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.categories (
 id uuid primary key default gen_random_uuid(), name text not null, slug text not null unique,
 description text not null default '', sort_order integer not null default 0, is_active boolean not null default true, created_at timestamptz not null default now()
);
create table public.subjects (
 id uuid primary key default gen_random_uuid(), category_id uuid not null references public.categories(id) on delete restrict,
 name text not null, slug text not null unique, description text not null default '', created_at timestamptz not null default now()
);
create table public.topics (
 id uuid primary key default gen_random_uuid(), subject_id uuid not null references public.subjects(id) on delete cascade,
 parent_topic_id uuid references public.topics(id) on delete set null, name text not null, slug text not null unique,
 description text not null default '', sort_order integer not null default 0, created_at timestamptz not null default now()
);
create table public.articles (
 id uuid primary key default gen_random_uuid(), topic_id uuid references public.topics(id) on delete set null,
 author_id uuid references public.profiles(id) on delete set null, title text not null, slug text not null unique,
 excerpt text not null default '', reading_level text not null default 'beginner' check(reading_level in ('beginner','intermediate','advanced')),
 language_code text not null default 'en' check(language_code in ('en','hi','mr')),
 status public.content_status not null default 'draft', estimated_read_minutes integer not null default 5 check(estimated_read_minutes>0),
 hero_image_path text, published_at timestamptz, reviewed_at timestamptz, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.article_sections (
 id uuid primary key default gen_random_uuid(), article_id uuid not null references public.articles(id) on delete cascade,
 heading text, body_markdown text not null default '', sort_order integer not null default 0, created_at timestamptz not null default now()
);
create table public.article_sources (
 id uuid primary key default gen_random_uuid(), article_id uuid not null references public.articles(id) on delete cascade,
 title text not null, source_url text, publisher text, accessed_at date, sort_order integer not null default 0
);
create table public.bookmarks (
 user_id uuid not null references public.profiles(id) on delete cascade, article_id uuid not null references public.articles(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(user_id,article_id)
);
create table public.reading_progress (
 user_id uuid not null references public.profiles(id) on delete cascade, article_id uuid not null references public.articles(id) on delete cascade,
 progress_percent numeric(5,2) not null default 0 check(progress_percent between 0 and 100),
 active_seconds integer not null default 0 check(active_seconds>=0), last_position integer not null default 0 check(last_position>=0),
 completed_at timestamptz, updated_at timestamptz not null default now(), primary key(user_id,article_id)
);
create table public.user_notes (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id) on delete cascade,
 article_id uuid not null references public.articles(id) on delete cascade, note_text text not null,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.user_interests (
 user_id uuid not null references public.profiles(id) on delete cascade, category_id uuid not null references public.categories(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(user_id,category_id)
);
create index articles_status_published_idx on public.articles(status,published_at desc);
create index articles_topic_idx on public.articles(topic_id);
create index topics_subject_idx on public.topics(subject_id,sort_order);
create index article_sections_order_idx on public.article_sections(article_id,sort_order);
create or replace function public.current_user_role() returns public.user_role language sql stable security definer set search_path=public as $$ select role from public.profiles where id=auth.uid() $$;
create or replace function public.is_content_editor() returns boolean language sql stable security definer set search_path=public as $$ select coalesce(public.current_user_role() in ('editor','admin'),false) $$;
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
create policy "Profile owner reads own profile" on public.profiles for select to authenticated using(id=auth.uid());
create policy "Profile owner updates own profile" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
revoke update on public.profiles from authenticated;
grant update(display_name,preferred_language,updated_at) on public.profiles to authenticated;
create policy "Public reads active categories" on public.categories for select to anon,authenticated using(is_active=true);
create policy "Editors manage categories" on public.categories for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "Public reads subjects" on public.subjects for select to anon,authenticated using(exists(select 1 from public.categories c where c.id=category_id and c.is_active=true));
create policy "Editors manage subjects" on public.subjects for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "Public reads topics" on public.topics for select to anon,authenticated using(exists(select 1 from public.subjects s join public.categories c on c.id=s.category_id where s.id=subject_id and c.is_active=true));
create policy "Editors manage topics" on public.topics for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "Public reads published articles" on public.articles for select to anon,authenticated using(status='published');
create policy "Editors manage articles" on public.articles for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "Public reads published article sections" on public.article_sections for select to anon,authenticated using(exists(select 1 from public.articles a where a.id=article_id and a.status='published'));
create policy "Editors manage article sections" on public.article_sections for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "Public reads published article sources" on public.article_sources for select to anon,authenticated using(exists(select 1 from public.articles a where a.id=article_id and a.status='published'));
create policy "Editors manage article sources" on public.article_sources for all to authenticated using(public.is_content_editor()) with check(public.is_content_editor());
create policy "Users manage own bookmarks" on public.bookmarks for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Users manage own progress" on public.reading_progress for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Users manage own notes" on public.user_notes for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Users manage own interests" on public.user_interests for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name','')) on conflict(id) do nothing; return new; end; $$;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
insert into public.categories(name,slug,description,sort_order) values
('Science and Nature','science-nature','Understand the natural world, from tiny particles to distant galaxies.',1),
('Technology and Computing','technology','Explore the systems and ideas shaping our digital world.',2),
('Mathematics and Logical Thinking','mathematics','Build clear thinking through numbers, patterns and proof.',3),
('History and Civilization','history','Discover the people, events and ideas that shaped societies.',4),
('Geography and World Studies','geography','Explore places, environments, people and cultures.',5),
('Business, Economics and Finance','business','Understand markets, organizations, money and entrepreneurship.',6),
('Creativity and Arts','creativity','Explore design, visual culture, storytelling and creative practice.',7),
('Personal Development','personal-development','Develop communication, judgment, focus and lifelong learning habits.',8),
('Languages and Literature','languages','Explore languages, literature, grammar and expression.',9),
('Health, Lifestyle and Wellness','health-wellness','Build an informed understanding of health and everyday wellbeing.',10),
('Environment and Sustainability','environment','Learn about ecosystems, climate, energy and our shared future.',11),
('Engineering and Applied Knowledge','engineering','Discover how scientific ideas become practical systems and technologies.',12)
on conflict(slug) do nothing;
