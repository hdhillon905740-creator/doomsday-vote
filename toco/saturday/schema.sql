create table public.saturday_votes (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name       text not null check (char_length(name) between 1 and 24 and name ~ '[^[:space:]]'),
  choice     text not null check (choice in ('6pm','8pm'))
);

alter table public.saturday_votes enable row level security;

-- anon may read, and may add a vote (id and created_at are always set by the database). Nothing else.
revoke all on public.saturday_votes from anon, authenticated;
grant select on public.saturday_votes to anon;
grant insert (name, choice) on public.saturday_votes to anon;

create policy "anon can select" on public.saturday_votes for select to anon using (true);
create policy "anon can insert" on public.saturday_votes for insert to anon with check (true);

-- live updates for toco/saturday/results.html
alter publication supabase_realtime add table public.saturday_votes;
