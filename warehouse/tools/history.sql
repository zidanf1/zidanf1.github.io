-- Riwayat perubahan data rak & lotcode (V41). Jalankan SEKALI di Supabase -> SQL Editor.
-- Riwayat dicatat otomatis oleh trigger di database, jadi semua perangkat & versi aplikasi tercatat,
-- dan klien (anon) hanya bisa MEMBACA, tidak bisa menulis/mengubah/menghapus riwayat.

create table if not exists history (
  id    bigint generated always as identity primary key,
  at    timestamptz not null default now(),
  tabel text not null,          -- 'rows' (rak) | 'items' (lot)
  ref   text,                   -- idrak (rows) / lotcode (items)
  teks  text not null           -- baris teks siap tampil
);
create index if not exists history_at_idx on history (at desc);

alter table history enable row level security;
drop policy if exists "baca riwayat" on history;
create policy "baca riwayat" on history for select to anon, authenticated using (true);
revoke insert, update, delete on history from anon, authenticated;
grant select on history to anon, authenticated;

-- ---- Rak: baris rows ----
create or replace function log_rows() returns trigger
language plpgsql security definer set search_path = public as $$
declare o text; n text; t text;
begin
  if tg_op = 'INSERT' then
    if new.deleted then return null; end if;
    n := coalesce(nullif(new.lotcode,''),'');
    t := new.idrak || case when n = '' then ' ditambahkan (kosong)' else ' ditambahkan: ' || n end;
  else
    o := coalesce(nullif(old.lotcode,''),'');
    n := coalesce(nullif(new.lotcode,''),'');
    if old.deleted and new.deleted then return null; end if;
    if new.deleted and not old.deleted then
      t := old.idrak || ' dihapus' || case when o = '' then ' (kosong)' else ' (isi: ' || o || ')' end;
    elsif old.deleted and not new.deleted then
      t := new.idrak || ' ditambahkan lagi' || case when n = '' then ' (kosong)' else ': ' || n end;
    elsif new.idrak is distinct from old.idrak and o is distinct from n then
      t := old.idrak || ' → ' || new.idrak || ' · ' || case when o = '' then 'kosong' else o end || ' → ' || case when n = '' then 'kosong' else n end;
    elsif new.idrak is distinct from old.idrak then
      t := old.idrak || ' dipindah ke ' || new.idrak || case when n = '' then ' (kosong)' else ' (' || n || ')' end;
    elsif o is distinct from n then
      t := new.idrak || ': ' || case when o = '' then 'kosong' else o end || ' → ' || case when n = '' then 'kosong' else n end;
    else
      return null;
    end if;
  end if;
  insert into history (tabel, ref, teks) values ('rows', new.idrak, t);
  return null;
end $$;

drop trigger if exists rows_log on rows;
create trigger rows_log after insert or update on rows for each row execute function log_rows();

-- ---- Lot: baris items ----
create or replace function log_items() returns trigger
language plpgsql security definer set search_path = public as $$
declare t text; d text;
begin
  d := concat_ws(' · ', nullif(new.model,''), nullif(new.style,''), nullif('SPK ' || coalesce(new.spk,''),'SPK '), 'Qty ' || new.qty);
  if tg_op = 'INSERT' then
    if new.deleted then return null; end if;
    t := 'Lot ' || new.lotcode || ' dibuat (' || d || ')';
  else
    if old.deleted and new.deleted then return null; end if;
    if new.deleted and not old.deleted then
      t := 'Lot ' || new.lotcode || ' dihapus';
    elsif old.deleted and not new.deleted then
      t := 'Lot ' || new.lotcode || ' dibuat lagi (' || d || ')';
    else
      t := concat_ws('; ',
        case when new.model is distinct from old.model then 'Model ' || coalesce(nullif(old.model,''),'-') || ' → ' || coalesce(nullif(new.model,''),'-') end,
        case when new.style is distinct from old.style then 'Style ' || coalesce(nullif(old.style,''),'-') || ' → ' || coalesce(nullif(new.style,''),'-') end,
        case when new.spk   is distinct from old.spk   then 'SPK '   || coalesce(nullif(old.spk,''),'-')   || ' → ' || coalesce(nullif(new.spk,''),'-')   end,
        case when new.qty   is distinct from old.qty   then 'Qty '   || old.qty || ' → ' || new.qty end);
      if t = '' then return null; end if;
      t := 'Lot ' || new.lotcode || ': ' || t;
    end if;
  end if;
  insert into history (tabel, ref, teks) values ('items', new.lotcode, t);
  return null;
end $$;

drop trigger if exists items_log on items;
create trigger items_log after insert or update on items for each row execute function log_items();

-- ---- Hapus otomatis riwayat > 30 hari (V48), tiap hari 20:10 UTC, bersama jadwal pg_cron yang sudah ada ----
-- Aplikasi juga hanya menampilkan 30 hari terakhir, jadi tampilannya tetap benar walau jadwal belum aktif.
-- Bila pg_cron belum aktif (Database -> Extensions -> pg_cron), bagian ini dilewati dengan NOTICE; jalankan ulang file ini sesudah mengaktifkannya.
drop function if exists clear_history(int);   -- sisa percobaan tombol manual (bila pernah dijalankan)
do $$
begin
  if to_regnamespace('cron') is null then
    raise notice 'pg_cron belum aktif: riwayat > 30 hari belum dihapus otomatis. Aktifkan pg_cron lalu jalankan ulang file ini.';
  else
    perform cron.schedule('hapus-riwayat-30hari', '10 20 * * *', 'delete from public.history where at < now() - interval ''30 days''');
  end if;
end $$;
