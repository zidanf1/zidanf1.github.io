-- Skema Supabase untuk warehouse-maps.html
-- Jalankan di Supabase: SQL Editor > New query > Run

create table if not exists racks (
  uid        text primary key,
  idrak      text not null,
  lotcode    text not null default '',
  qty        text not null default '',
  updated_at timestamptz not null default now()
);

create table if not exists lots (
  lotcode    text primary key,
  model      text not null default '-',
  style      text not null default '-',
  updated_at timestamptz not null default now()
);

create table if not exists history (
  uid    text primary key,
  ts     timestamptz not null default now(),
  action text not null,
  detail text not null default ''
);

create index if not exists history_ts_idx on history (ts);

alter table racks   enable row level security;
alter table lots    enable row level security;
alter table history enable row level security;

-- Aplikasi tidak memakai login: pengguna cukup memasukkan kunci (anon key) di layar masuk,
-- lalu kunci diingat di localStorage. Server menolak kunci yang salah.
-- PERINGATAN: siapa pun yang tahu kunci bisa membaca dan menulis data, dan kunci terlihat
-- di permintaan jaringan perangkat yang sudah masuk. Bagikan hanya ke orang yang berhak.
create policy "anon all racks"   on racks   for all to anon using (true) with check (true);
create policy "anon all lots"    on lots    for all to anon using (true) with check (true);
create policy "anon all history" on history for all to anon using (true) with check (true);
