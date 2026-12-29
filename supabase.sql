-- BetaCups accounts: paste this once into the Supabase SQL Editor and press Run. Safe to run again.

-- One row per boulder in someone's logbook.
create table if not exists public.logbook (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  uid text not null check (uid ~ '^[0-9a-f]{32}$'),
  entry jsonb not null check (jsonb_typeof(entry) = 'object' and length(entry::text) <= 200000),
  primary key (user_id, uid)
);

-- Everyone can only reach their own rows.
alter table public.logbook enable row level security;
drop policy if exists "own logbook" on public.logbook;
create policy "own logbook" on public.logbook for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
revoke all on public.logbook from anon, authenticated;
grant select, insert, update, delete on public.logbook to authenticated;

-- "Delete account" in the app: removes the signed-in user, and their logbook with it.
create or replace function public.delete_account() returns void
  language sql security definer set search_path = ''
  as $$ delete from auth.users where id = auth.uid() $$;
revoke all on function public.delete_account() from public, anon;
grant execute on function public.delete_account() to authenticated;
