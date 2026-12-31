-- Jahbez Academy initial database schema
-- Run this script in Supabase SQL Editor after reviewing it.
-- Do not put private keys or student phone numbers in this file.

create extension if not exists pgcrypto;

create table if not exists public.student_accounts (
  id uuid primary key default gen_random_uuid(),
  code_hash text not null unique,
  grade text not null check (grade in (
    'الصف الرابع الابتدائي',
    'الصف الخامس الابتدائي',
    'الصف السادس الابتدائي',
    'الصف الأول الإعدادي',
    'الصف الثاني الإعدادي',
    'الصف الثالث الإعدادي'
  )),
  student_name text,
  student_phone text,
  guardian_phone text,
  registered_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.founder_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.learning_materials (
  id uuid primary key default gen_random_uuid(),
  grade text not null check (grade in (
    'الصف الرابع الابتدائي',
    'الصف الخامس الابتدائي',
    'الصف السادس الابتدائي',
    'الصف الأول الإعدادي',
    'الصف الثاني الإعدادي',
    'الصف الثالث الإعدادي'
  )),
  title text not null,
  description text not null default '',
  material_type text not null check (material_type in ('pdf','document','image','audio','video','link')),
  resource_url text not null,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.quiz_results (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.student_accounts(id) on delete cascade,
  quiz_title text not null,
  score integer not null,
  total integer not null,
  percentage numeric(5,2) not null,
  submitted_at timestamptz not null default now(),
  check (score >= 0 and total > 0 and score <= total),
  check (percentage >= 0 and percentage <= 100)
);

create or replace function public.is_founder()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.founder_users fu
    where fu.user_id = (select auth.uid())
  );
$$;

alter table public.student_accounts enable row level security;
alter table public.founder_users enable row level security;
alter table public.learning_materials enable row level security;
alter table public.quiz_results enable row level security;

drop policy if exists "Founder manages student accounts" on public.student_accounts;
create policy "Founder manages student accounts"
on public.student_accounts for all
to authenticated
using ((select public.is_founder()))
with check ((select public.is_founder()));

drop policy if exists "Founder reads founder list" on public.founder_users;
create policy "Founder reads founder list"
on public.founder_users for select
to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "Published materials are readable" on public.learning_materials;
create policy "Published materials are readable"
on public.learning_materials for select
to anon, authenticated
using (is_published = true);

drop policy if exists "Founder manages materials" on public.learning_materials;
create policy "Founder manages materials"
on public.learning_materials for all
to authenticated
using ((select public.is_founder()))
with check ((select public.is_founder()));

drop policy if exists "Founder reads quiz results" on public.quiz_results;
create policy "Founder reads quiz results"
on public.quiz_results for select
to authenticated
using ((select public.is_founder()));

drop policy if exists "Founder manages quiz results" on public.quiz_results;
create policy "Founder manages quiz results"
on public.quiz_results for all
to authenticated
using ((select public.is_founder()))
with check ((select public.is_founder()));

-- Next step after creating the founder's Supabase Auth account:
-- insert into public.founder_users (user_id) values ('AUTH_USER_UUID');
-- Add student code hashes from the existing issued codes, e.g.:
-- encode(digest(upper('STUDENT_CODE'), 'sha256'), 'hex')
-- Do not expose student_accounts directly to anonymous users.
