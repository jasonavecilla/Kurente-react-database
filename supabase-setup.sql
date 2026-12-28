-- I-paste sa Supabase > SQL Editor, saka Run.
-- PALITAN muna ang PALITAN@EMAIL.COM (nasa pinakababa) ng email ng admin user mo.
create table if not exists messages (
  id bigint generated always as identity primary key,
  name text check (length(name) <= 120),
  email text not null check (length(email) <= 200 and email ~ '^\S+@\S+\.\S+$'),
  message text check (length(message) <= 3000),
  source text check (length(source) <= 120),
  created_at timestamptz not null default now()
);
create table if not exists posts (
  id bigint generated always as identity primary key,
  title text not null, kind text not null, period text not null, body text not null,
  is_current boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists showcase (
  id bigint generated always as identity primary key,
  site text not null check (site in ('startup', 'portfolio')),
  kind text not null check (kind in ('image', 'bubble')),
  src text check (length(src) < 700000),
  label text not null default ''
);
create table if not exists content (
  key text primary key,
  value text not null check (length(value) <= 3000)
);
create table if not exists admins (user_id uuid primary key references auth.users on delete cascade);

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

-- Row Level Security: ito ang nagbabantay sa database mo.
alter table messages enable row level security;
alter table posts enable row level security;
alter table showcase enable row level security;
alter table content enable row level security;
alter table admins enable row level security;

revoke all on messages, posts, showcase, content, admins from anon, authenticated;
grant usage on schema public to anon, authenticated;
grant select on posts, showcase, content to anon, authenticated;
grant insert, update, delete on posts, showcase, content to authenticated;
grant insert on messages to anon, authenticated;
grant select on messages to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

drop policy if exists read_posts on posts;
create policy read_posts on posts for select using (true);
drop policy if exists admin_posts on posts;
create policy admin_posts on posts for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists read_showcase on showcase;
create policy read_showcase on showcase for select using (true);
drop policy if exists admin_showcase on showcase;
create policy admin_showcase on showcase for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists read_content on content;
create policy read_content on content for select using (true);
drop policy if exists admin_content on content;
create policy admin_content on content for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists send_message on messages;
create policy send_message on messages for insert to anon, authenticated with check (true);
drop policy if exists admin_read_messages on messages;
create policy admin_read_messages on messages for select to authenticated using (public.is_admin());

-- Panimulang laman (hindi nadodoble kahit ulitin ang Run)
insert into posts (title, kind, period, body, is_current)
select * from (values
('Interning at CodeAlpha', 'Internship', 'Present', 'I am a full-stack web developer intern at CodeAlpha.', true),
('Collaborating at Codebility', 'Work', 'Present', 'I am collaborating on web development at Codebility.', true),
('Building Kurente Labs', 'Startup', 'In development', 'A system for electrical contractors. It is not available yet.', true),
('Virtual Apprentice at Kada Kareer', 'Apprenticeship', 'Machine Learning', 'I joined Kada Kareer as a virtual apprentice in Machine Learning.', false),
('Shipping Recipes App with Chingu', 'Team project', 'Chingu Voyages', 'A recipe discovery app shipped with a Chingu Tier 3 team.', false),
('Ruby on Rails bootcamp', 'Training', '2025', 'Bootcamp at Koda Camp.', false),
('Full-stack web development', 'Training', '2024', 'Training at KodeGo.', false)
) as v(title, kind, period, body, is_current)
where not exists (select 1 from posts);

insert into showcase (site, kind, src, label)
select * from (values
('startup', 'image', '/img/app-home.png', 'Home'),
('startup', 'image', '/img/app-circuits.png', 'Circuits'),
('startup', 'image', '/img/app-report.png', 'Report'),
('startup', 'bubble', null::text, 'May sparks sa kitchen!'),
('startup', 'bubble', null::text, 'Na-report na ✓'),
('portfolio', 'image', '/img/plan-shot.png', 'Floor plan walkthrough'),
('portfolio', 'image', '/img/tools-shot.png', 'Electrical tools'),
('portfolio', 'image', '/img/app-home.png', 'Fault reporting app'),
('portfolio', 'image', '/img/app-circuits.png', 'Circuit map'),
('portfolio', 'bubble', null::text, 'Kaya i-wire ’yan!'),
('portfolio', 'bubble', null::text, 'Open to work ✓')
) as v(site, kind, src, label)
where not exists (select 1 from showcase);

-- ADMIN: palitan ang email
insert into admins (user_id)
select id from auth.users where email = 'PALITAN@EMAIL.COM'
on conflict do nothing;
