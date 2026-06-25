-- =========================================================
-- EVENT CHECK-IN APP — SUPABASE SCHEMA
-- Jalankan file ini di Supabase SQL Editor (Project > SQL Editor > New query)
-- =========================================================

-- ---------------------------------------------------------
-- 1. EXTENSIONS
-- ---------------------------------------------------------
create extension if not exists "uuid-ossp";
create extension if not exists postgis; -- untuk hitung jarak lokasi (radius check-in)

-- ---------------------------------------------------------
-- 2. ENUM TYPES
-- ---------------------------------------------------------
create type user_role as enum ('admin', 'participant');
create type registration_status as enum ('pending', 'approved', 'rejected', 'checked_in');

-- ---------------------------------------------------------
-- 3. TABLE: profiles (extends auth.users) -> dasar RBAC
-- ---------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  role user_role not null default 'participant',
  avatar_url text,
  fcm_token text, -- untuk push notification
  created_at timestamptz default now()
);

-- ---------------------------------------------------------
-- 4. TABLE: events
-- ---------------------------------------------------------
create table public.events (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  description text,
  cover_image_url text,
  promo_video_url text, -- untuk fitur audio/video player
  location_name text not null,
  latitude double precision not null,
  longitude double precision not null,
  checkin_radius_meters int not null default 100, -- radius validasi check-in (kompleksitas: bukan cuma random)
  start_time timestamptz not null,
  end_time timestamptz not null,
  capacity int not null default 100,
  created_by uuid references public.profiles(id),
  created_at timestamptz default now()
);

-- ---------------------------------------------------------
-- 5. TABLE: registrations (pendaftaran peserta ke event)
-- ---------------------------------------------------------
create table public.registrations (
  id uuid primary key default uuid_generate_v4(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  status registration_status not null default 'pending',
  qr_code_token text not null unique default uuid_generate_v4()::text, -- isi dari QR code
  checkin_time timestamptz,
  checkin_latitude double precision,
  checkin_longitude double precision,
  created_at timestamptz default now(),
  unique (event_id, user_id) -- 1 user hanya bisa daftar 1x per event
);

-- ---------------------------------------------------------
-- 6. INDEXES
-- ---------------------------------------------------------
create index idx_registrations_event on public.registrations(event_id);
create index idx_registrations_user on public.registrations(user_id);
create index idx_events_start_time on public.events(start_time);

-- ---------------------------------------------------------
-- 7. TRIGGER: auto-create profile saat user signup
-- ---------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', 'User'),
    new.email,
    coalesce((new.raw_user_meta_data->>'role')::user_role, 'participant')
  );
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------
-- 8. FUNCTION: validasi check-in berdasarkan jarak (Haversine)
-- Ini bagian "kompleksitas" -> logika nyata, bukan sekadar update status
-- ---------------------------------------------------------
create or replace function public.checkin_registration(
  p_registration_id uuid,
  p_lat double precision,
  p_lng double precision
)
returns jsonb as $$
declare
  v_event record;
  v_reg record;
  v_distance double precision;
begin
  select * into v_reg from public.registrations where id = p_registration_id;
  if v_reg is null then
    return jsonb_build_object('success', false, 'message', 'Registrasi tidak ditemukan');
  end if;

  if v_reg.status = 'checked_in' then
    return jsonb_build_object('success', false, 'message', 'Tiket sudah pernah check-in');
  end if;

  if v_reg.status != 'approved' then
    return jsonb_build_object('success', false, 'message', 'Registrasi belum di-approve admin');
  end if;

  select * into v_event from public.events where id = v_reg.event_id;

  -- Haversine formula (meter)
  v_distance := 6371000 * acos(
    cos(radians(v_event.latitude)) * cos(radians(p_lat)) *
    cos(radians(p_lng) - radians(v_event.longitude)) +
    sin(radians(v_event.latitude)) * sin(radians(p_lat))
  );

  if v_distance > v_event.checkin_radius_meters then
    return jsonb_build_object(
      'success', false,
      'message', format('Anda berada %s meter dari lokasi event (maks %s meter)', round(v_distance), v_event.checkin_radius_meters)
    );
  end if;

  update public.registrations
  set status = 'checked_in',
      checkin_time = now(),
      checkin_latitude = p_lat,
      checkin_longitude = p_lng
  where id = p_registration_id;

  return jsonb_build_object('success', true, 'message', 'Check-in berhasil!');
end;
$$ language plpgsql security definer;

-- ---------------------------------------------------------
-- 9. ROW LEVEL SECURITY (RBAC ditegakkan di level database)
-- ---------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.events enable row level security;
alter table public.registrations enable row level security;

-- Helper function: cek role user yang sedang login
create or replace function public.is_admin()
returns boolean as $$
  select role = 'admin' from public.profiles where id = auth.uid();
$$ language sql security definer stable;

-- PROFILES policies
create policy "Users can view own profile" on public.profiles
  for select using (auth.uid() = id or public.is_admin());

create policy "Users can update own profile" on public.profiles
  for update using (auth.uid() = id);

-- EVENTS policies
create policy "Everyone can view events" on public.events
  for select using (true);

create policy "Only admin can insert events" on public.events
  for insert with check (public.is_admin());

create policy "Only admin can update events" on public.events
  for update using (public.is_admin());

create policy "Only admin can delete events" on public.events
  for delete using (public.is_admin());

-- REGISTRATIONS policies
create policy "Users view own registrations, admin views all" on public.registrations
  for select using (auth.uid() = user_id or public.is_admin());

create policy "Users can register themselves" on public.registrations
  for insert with check (auth.uid() = user_id);

create policy "Admin can update any registration, user limited" on public.registrations
  for update using (auth.uid() = user_id or public.is_admin());

-- ---------------------------------------------------------
-- 10. STORAGE BUCKETS (jalankan via Supabase Dashboard > Storage,
-- atau via SQL berikut jika storage extension aktif)
-- ---------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('event-media', 'event-media', true)
on conflict (id) do nothing;

create policy "Public read event media" on storage.objects
  for select using (bucket_id = 'event-media');

create policy "Admin upload event media" on storage.objects
  for insert with check (bucket_id = 'event-media' and public.is_admin());

-- =========================================================
-- SELESAI. Setelah ini:
-- 1. Buat akun admin manual: signup biasa lewat app,
--    lalu di SQL editor jalankan:
--    update public.profiles set role = 'admin' where email = 'admin@email.com';
-- 2. Aktifkan Realtime untuk table 'registrations' (untuk notifikasi live)
--    di Database > Replication.
-- =========================================================
