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
  detail text not null default '',
  pengguna text not null default ''
);

-- Untuk tabel history yang sudah dibuat sebelumnya: tambah kolom nama pengguna (aman dijalankan berulang).
alter table history add column if not exists pengguna text not null default '';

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

-- ============================================================================
-- PENGAMANAN DATA (anti-injeksi dan data sampah)
-- ============================================================================
-- Aplikasi tidak menyusun SQL. Semua permintaan lewat Supabase REST (PostgREST):
-- nilai dikirim sebagai JSON dan dijalankan sebagai query berparameter, jadi teks
-- seperti  '; DROP TABLE racks;--  hanya tersimpan sebagai teks biasa.
-- Batasan di bawah menjaga agar permintaan langsung ke API (di luar aplikasi) pun
-- tidak bisa menyimpan data yang terlalu panjang atau berisi karakter kontrol.
-- Batas panjang sama dengan LIM di index.html. IDRak dan Qty boleh kosong, format bebas.
--
-- "not valid" = baris lama tidak diperiksa ulang, tetapi semua tulis baru wajib lolos.
-- Setelah data lama dibersihkan, aktifkan penuh dengan:
--   alter table racks validate constraint racks_input_chk;   (dan seterusnya)
--
-- PENTING bila Anda menambah fungsi (RPC) sendiri: jangan menyusun SQL dengan
-- menyambung teks input (EXECUTE 'select ... ' || input). Pakai EXECUTE ... USING
-- atau format('%L', input) / quote_literal().

do $$ begin
  alter table racks add constraint racks_input_chk check (
    uid ~ '^[A-Za-z0-9_-]{1,64}$'
    and char_length(idrak) <= 40 and char_length(lotcode) <= 60 and char_length(qty) <= 12
    and (idrak || lotcode || qty) !~ '[[:cntrl:]]'
  ) not valid;
exception when duplicate_object then null; end $$;

do $$ begin
  alter table lots add constraint lots_input_chk check (
    char_length(lotcode) between 1 and 60
    and char_length(model) <= 60 and char_length(style) <= 60
    and (lotcode || model || style) !~ '[[:cntrl:]]'
  ) not valid;
exception when duplicate_object then null; end $$;

do $$ begin
  alter table history add constraint history_input_chk check (
    uid ~ '^[A-Za-z0-9_-]{1,64}$'
    and char_length(action) <= 60 and char_length(detail) <= 500
    and (action || detail) !~ '[[:cntrl:]]'
  ) not valid;
exception when duplicate_object then null; end $$;

do $$ begin
  alter table history add constraint history_user_chk check (
    char_length(pengguna) <= 40 and pengguna !~ '[[:cntrl:]]'
  ) not valid;
exception when duplicate_object then null; end $$;
