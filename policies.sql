
-- Turn on RLS
alter table public.profiles enable row level security;
alter table public.room_members enable row level security;
alter table public.messages enable row level security;
alter table public.timetable_entries enable row level security;
alter table public.homework enable row level security;
alter table public.rooms enable row level security;

-- PROFILES: user can manage own profile; admins can see all (add an 'authenticated' policy for read limited)
create policy "read own profile" on public.profiles
  for select using (auth.uid() = id);
create policy "insert own profile" on public.profiles
  for insert with check (auth.uid() = id);
create policy "update own profile" on public.profiles
  for update using (auth.uid() = id);

-- ROOMS: readable by all authenticated (room names only), inserts blocked (seeded/admin)
create policy "read rooms" on public.rooms
  for select using (auth.role() = 'authenticated');

-- ROOM MEMBERS: user can see & manage own membership
create policy "read own membership" on public.room_members
  for select using (auth.uid() = user_id);
create policy "join rooms for self" on public.room_members
  for insert with check (auth.uid() = user_id);
create policy "leave rooms for self" on public.room_members
  for delete using (auth.uid() = user_id);

-- MESSAGES: read if member of the room; insert for self in joined room
create policy "read messages if member" on public.messages
  for select using (exists (
    select 1 from public.room_members m
    where m.room_id = messages.room_id and m.user_id = auth.uid()
  ));
create policy "insert messages in joined room" on public.messages
  for insert with check (
    auth.uid() = user_id and exists (
      select 1 from public.room_members m
      where m.room_id = messages.room_id and m.user_id = auth.uid()
    )
  );

-- TIMETABLE: only owner
create policy "timetable read own" on public.timetable_entries
  for select using (auth.uid() = user_id);
create policy "timetable insert own" on public.timetable_entries
  for insert with check (auth.uid() = user_id);
create policy "timetable update own" on public.timetable_entries
  for update using (auth.uid() = user_id);
create policy "timetable delete own" on public.timetable_entries
  for delete using (auth.uid() = user_id);

-- HOMEWORK: only owner
create policy "homework read own" on public.homework
  for select using (auth.uid() = user_id);
create policy "homework insert own" on public.homework
  for insert with check (auth.uid() = user_id);
create policy "homework update own" on public.homework
  for update using (auth.uid() = user_id);
create policy "homework delete own" on public.homework
  for delete using (auth.uid() = user_id);
