-- Migrasi V47: kunci lot menjadi "(SPK) LOTCODE", mis. SPK 3000 + lotcode J09T525 -> (3000) J09T525.
-- Jalankan SEKALI di Supabase -> SQL Editor. Aman diulang (lot yang sudah berformat baru dilewati).
-- Yang diubah: items.lotcode dan rows.lotcode (yang merujuk lot itu).
-- Dilewati: lot tanpa SPK, dan lot dengan SPK bukan angka (SPK hanya angka; dilaporkan lewat NOTICE).
-- SETELAH selesai: tutup & buka ulang aplikasi di SEMUA perangkat (atau muat ulang halaman).
-- Disarankan: ekspor/backup tabel rows & items dulu (Table Editor -> Export CSV).

begin;

-- 0) hentikan sementara pencatat riwayat agar riwayat tidak dibanjiri baris migrasi
do $$ begin
  if exists (select 1 from pg_trigger where tgname = 'rows_log')  then alter table rows  disable trigger rows_log;  end if;
  if exists (select 1 from pg_trigger where tgname = 'items_log') then alter table items disable trigger items_log; end if;
end $$;

-- 1) daftar lot yang perlu diubah (kunci lama -> kunci baru)
create temp table _mig on commit drop as
  select lotcode as lama, '(' || trim(spk) || ') ' || lotcode as baru
  from items
  where trim(coalesce(spk,'')) ~ '^[0-9]+$'
    and left(lotcode, length(trim(spk)) + 3) <> '(' || trim(spk) || ') ';   -- belum berformat "(SPK) LOTCODE"

-- 2) cek bentrok: dua lot menjadi kunci yang sama, atau kunci baru sudah dipakai lot lain -> batalkan semua
do $$
declare n int; s int;
begin
  select count(*) - count(distinct baru) into n from _mig;
  if n > 0 then raise exception 'Migrasi dibatalkan: % lot akan menjadi kunci yang sama. Periksa dulu.', n; end if;
  select count(*) into n from _mig m where exists (select 1 from items i where i.lotcode = m.baru and i.lotcode not in (select lama from _mig));
  if n > 0 then raise exception 'Migrasi dibatalkan: % lot akan bentrok dengan kunci yang sudah ada. Periksa dulu.', n; end if;
  select count(*) into s from items where trim(coalesce(spk,'')) <> '' and trim(spk) !~ '^[0-9]+$';
  if s > 0 then raise notice '% lot ber-SPK bukan angka dilewati (kunci tidak diubah).', s; end if;
end $$;

-- 3) rows dulu (masih mencocokkan kunci lama), lalu items
update rows  r set lotcode = m.baru from _mig m where r.lotcode = m.lama;
update items i set lotcode = m.baru, spk = trim(i.spk) from _mig m where i.lotcode = m.lama;

-- 4) satu baris catatan di riwayat (jika tabel history sudah ada)
do $$
declare n int;
begin
  select count(*) into n from _mig;
  if n > 0 and to_regclass('public.history') is not null then
    insert into history (tabel, ref, teks) values ('items', null, 'Migrasi V47: ' || n || ' lot diubah ke format (SPK) LOTCODE');
  end if;
  raise notice 'Migrasi V47 selesai: % lot diubah.', n;
end $$;

-- 5) nyalakan lagi pencatat riwayat
do $$ begin
  if exists (select 1 from pg_trigger where tgname = 'rows_log')  then alter table rows  enable trigger rows_log;  end if;
  if exists (select 1 from pg_trigger where tgname = 'items_log') then alter table items enable trigger items_log; end if;
end $$;

commit;
