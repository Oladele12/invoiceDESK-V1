-- Invoice Desk: run this once in Supabase > SQL Editor > New query > Run.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  business_name text,
  created_at timestamptz not null default now(),
  last_seen timestamptz not null default now()
);

create table if not exists public.documents (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  mode text,
  number text,
  client_name text,
  total numeric,
  issue date,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index if not exists documents_user_idx on public.documents(user_id, updated_at desc);

create table if not exists public.admins (user_id uuid primary key references auth.users(id) on delete cascade);

alter table public.profiles  enable row level security;
alter table public.documents enable row level security;
alter table public.admins    enable row level security;

-- Each person can read and change only their own rows.
drop policy if exists "own profile read"   on public.profiles;
drop policy if exists "own profile update" on public.profiles;
create policy "own profile read"   on public.profiles for select using (id = auth.uid());
create policy "own profile update" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "own documents" on public.documents;
create policy "own documents" on public.documents for all using (user_id = auth.uid()) with check (user_id = auth.uid());
-- (admins table has no policies, so nobody can read it from the app; the function below checks it.)

-- Create a profile row whenever someone signs up.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, business_name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'business_name', ''))
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- For the admin page: lists every user with how many documents they have saved.
-- It returns counts only, never the contents of anyone's documents.
create or replace function public.admin_user_list()
returns table (id uuid, email text, business_name text, created_at timestamptz, last_seen timestamptz,
               invoices bigint, receipts bigint, last_saved timestamptz)
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Not an admin';
  end if;
  return query
    select p.id, p.email, p.business_name, p.created_at, p.last_seen,
           count(d.id) filter (where d.mode = 'invoice'),
           count(d.id) filter (where d.mode = 'receipt'),
           max(d.updated_at)
    from public.profiles p left join public.documents d on d.user_id = p.id
    group by p.id order by p.created_at desc;
end $$;
revoke all on function public.admin_user_list() from public, anon;
grant execute on function public.admin_user_list() to authenticated;

-- AFTER you create your own account in the app, make yourself the admin by running this
-- with YOUR sign-in email:
--   insert into public.admins (user_id) select id from auth.users where email = 'you@example.com';
