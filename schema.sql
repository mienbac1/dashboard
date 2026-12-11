-- Training MB1 Dashboard: chạy 1 lần trong Supabase > SQL Editor
create table if not exists public.items (
  col text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (col, id)
);
alter table public.items enable row level security;

create or replace function public.mb1_username() returns text
language sql stable set search_path = public as $$
  select split_part(lower(coalesce(auth.jwt()->>'email','')),'@',1)
$$;

create or replace function public.mb1_is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and exists (
    select 1 from public.items
    where col = 'trainers' and lower(data->>'user') = public.mb1_username())
$$;

create or replace function public.mb1_is_leader() returns boolean
language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and exists (
    select 1 from public.items
    where col = 'trainers' and lower(data->>'user') = public.mb1_username()
      and data->>'role' = 'Leader')
$$;

create or replace function public.mb1_is_empty() returns boolean
language sql stable security definer set search_path = public as $$
  select not exists (select 1 from public.items where col = 'trainers')
$$;

create or replace function public.mb1_state() returns text
language sql stable security definer set search_path = public as $$
  select case when public.mb1_is_empty() then 'empty'
              when public.mb1_is_member() then 'member'
              else 'none' end
$$;

revoke execute on function public.mb1_state(), public.mb1_is_member(), public.mb1_is_leader(),
  public.mb1_is_empty(), public.mb1_username() from public, anon;
grant execute on function public.mb1_state(), public.mb1_is_member(), public.mb1_is_leader(),
  public.mb1_is_empty(), public.mb1_username() to authenticated;

drop policy if exists mb1_read on public.items;
drop policy if exists mb1_insert on public.items;
drop policy if exists mb1_update on public.items;
drop policy if exists mb1_delete on public.items;

-- Chỉ người có tên trong danh sách Trainer mới đọc được dữ liệu
create policy mb1_read on public.items for select to authenticated
  using (public.mb1_is_member());

-- User, khu vực, shop: chỉ Leader được sửa. PG, hạng mục, kênh: mọi Trainer.
create policy mb1_insert on public.items for insert to authenticated
  with check (
    (public.mb1_is_member() and (col not in ('trainers','areas','shops') or public.mb1_is_leader()))
    or (col = 'trainers' and public.mb1_is_empty() and data->>'role' = 'Leader'
        and lower(data->>'user') = public.mb1_username()));

create policy mb1_update on public.items for update to authenticated
  using (public.mb1_is_member() and (col not in ('trainers','areas','shops') or public.mb1_is_leader()))
  with check (public.mb1_is_member() and (col not in ('trainers','areas','shops') or public.mb1_is_leader()));

create policy mb1_delete on public.items for delete to authenticated
  using (public.mb1_is_member() and (col not in ('trainers','areas','shops') or public.mb1_is_leader()));
