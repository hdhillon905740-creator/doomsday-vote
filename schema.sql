create table public.votes (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name       text not null check (char_length(name) <= 24 and char_length(btrim(name)) >= 1),
  fri        text[] not null default '{}' check (fri <@ array['1-5','5-8','8+'] and cardinality(fri) <= 3),
  sat        text[] not null default '{}' check (sat <@ array['1-5','5-8','8+'] and cardinality(sat) <= 3),
  sun        text[] not null default '{}' check (sun <@ array['1-5','5-8','8+'] and cardinality(sun) <= 3)
);

alter table public.votes enable row level security;

-- anon may read, and may add a vote (id and created_at are always set by the database). Nothing else.
revoke all on public.votes from anon, authenticated;
grant select on public.votes to anon;
grant insert (name, fri, sat, sun) on public.votes to anon;

create policy "anon can select" on public.votes for select to anon using (true);
create policy "anon can insert" on public.votes for insert to anon with check (true);

-- live updates for results.html
alter publication supabase_realtime add table public.votes;
