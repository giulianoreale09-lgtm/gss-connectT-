
-- Enable extensions Supabase often preinstalls
create extension if not exists "uuid-ossp";
create extension if not exists pgcrypto;

-- Profiles (1:1 with auth)
create table if not exists public.profiles (
  id uuid primary key default auth.uid(),
  email text unique,
  display_name text,
  device_token text, -- for APNs (optional)
  created_at timestamptz default now()
);

-- Rooms and memberships
create table if not exists public.rooms (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  is_public boolean default true,
  created_at timestamptz default now()
);

create table if not exists public.room_members (
  room_id uuid not null references public.rooms(id) on delete cascade,
  user_id uuid not null,
  joined_at timestamptz default now(),
  primary key (room_id, user_id)
);

-- Messages
create table if not exists public.messages (
  id bigserial primary key,
  room_id uuid not null references public.rooms(id) on delete cascade,
  user_id uuid not null,
  content text not null check (length(trim(content)) > 0),
  created_at timestamptz default now()
);

-- Timetable entries (per user)
create table if not exists public.timetable_entries (
  id bigserial primary key,
  user_id uuid not null,
  weekday int not null check (weekday between 1 and 7), -- 1=Mon .. 7=Sun
  starts_at time not null,
  ends_at time not null,
  subject text not null,
  teacher text,
  room text,
  created_at timestamptz default now()
);

-- Homework
create table if not exists public.homework (
  id bigserial primary key,
  user_id uuid not null,
  title text not null,
  due_date date not null,
  notes text,
  done boolean default false,
  created_at timestamptz default now()
);

-- Seed a default public room
insert into public.rooms (name, is_public)
values ('General', true)
on conflict (name) do nothing;
