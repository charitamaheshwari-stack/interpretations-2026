-- Interpretations 2026: database for the microsite
-- Run this first in Supabase (SQL Editor → New query → paste → Run), then run seed.sql.

create table shows (
  slug       text primary key,          -- intersections | interim | interlude
  name       text not null,
  theme      text not null,
  programme  text not null,
  colour     text not null,             -- brand colour, e.g. #E52E82
  sort       int  not null default 0
);

create table clusters (                  -- the eight Interim clusters
  id   int primary key,
  name text not null
);

create table facilitators (
  id         bigint generated always as identity primary key,
  slug       text unique not null,
  name       text not null,
  practice   text,                       -- shown under the portrait ("what they major in")
  bio        text,                       -- kept for the archive, not shown in the pop-up
  photo_path text                        -- e.g. photos/anuja-ghosalkar.webp, or a Storage URL
);

create table projects (
  id         bigint generated always as identity primary key,
  show_slug  text not null references shows(slug),
  number     int  not null,              -- project / journey / studio number
  title      text not null,
  subtitle   text,                       -- Interim exhibit name, or Interlude short title
  summary    text,
  body       text,                       -- the full brief shown in "Read the project"
  keywords   text,
  outputs    text,
  programme  text,                       -- Intersections: FSP / BVOC / PGDP
  place      text,                       -- Intersections: where the journey went
  medium     text,                       -- Interlude: visual art / photography / stop motion
  process_images text[] default '{}',    -- Storage paths for process pictures, added later
  unique (show_slug, number)
);

create table project_facilitators (
  project_id     bigint references projects(id) on delete cascade,
  facilitator_id bigint references facilitators(id) on delete cascade,
  sort           int not null default 0,
  primary key (project_id, facilitator_id)
);

create table project_clusters (
  project_id bigint references projects(id) on delete cascade,
  cluster_id int references clusters(id),
  primary key (project_id, cluster_id)
);

-- Anyone visiting the site may read; only signed-in editors (Supabase dashboard or auth users) may change.
alter table shows                enable row level security;
alter table clusters             enable row level security;
alter table facilitators         enable row level security;
alter table projects             enable row level security;
alter table project_facilitators enable row level security;
alter table project_clusters     enable row level security;

create policy "public read" on shows                for select using (true);
create policy "public read" on clusters             for select using (true);
create policy "public read" on facilitators         for select using (true);
create policy "public read" on projects             for select using (true);
create policy "public read" on project_facilitators for select using (true);
create policy "public read" on project_clusters     for select using (true);

-- Public bucket for portraits and process pictures
insert into storage.buckets (id, name, public) values ('media', 'media', true)
on conflict (id) do nothing;
create policy "public read media" on storage.objects for select using (bucket_id = 'media');
