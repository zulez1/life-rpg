create table if not exists public.life_state (user_id uuid primary key references auth.users(id) on delete cascade, state jsonb not null);
alter table public.life_state enable row level security;
revoke all on public.life_state from anon;
grant select, insert, update on public.life_state to authenticated;
create policy "Own progress" on public.life_state for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
