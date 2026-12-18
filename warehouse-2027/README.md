# Warehouse Maps

Aplikasi web (PWA) untuk mencatat isi rak gudang: IDRak, lotcode, model, style, dan Qty.
Bisa dibuka tanpa internet dan, kalau diaktifkan, disinkronkan ke Supabase.

## Isi proyek

| File | Fungsi |
| --- | --- |
| `index.html` | Seluruh aplikasi (HTML, CSS, JavaScript) |
| `sw.js` | Service worker agar aplikasi bisa dibuka offline |
| `manifest.webmanifest` | Pengaturan pemasangan aplikasi (PWA) |
| `supabase-schema.sql` | Skema tabel Supabase (`racks`, `lots`, `history`) |
| `icons/` | Ikon aplikasi |

## Fitur

- Daftar rak A1-A10 dan B1-B10, masing-masing 8 subrak (A1-1 sampai B10-8). ID rak lain bisa ditambah sebagai rak baru.
- Tambah, ubah, kosongkan, dan hapus rak.
- Daftar lotcode (dengan awalan SPK opsional), lengkap dengan model dan style.
- Cari, urutkan, dan ringkasan per lotcode.
- Riwayat perubahan 30 hari.
- Bagikan lewat WhatsApp, ekspor JSON, atau screenshot tabel (PNG).
- Data tersimpan di `localStorage` perangkat. Sinkronisasi Supabase bersifat opsional.

## Mengaktifkan sinkronisasi Supabase (opsional)

1. Jalankan `supabase-schema.sql` di Supabase (SQL Editor > New query > Run).
2. Isi `SUPABASE_URL` di bagian atas script `index.html`.
3. Buka aplikasi dan masukkan kunci akses (anon key) di layar masuk. Kunci diingat di perangkat.

Catatan keamanan: siapa pun yang tahu kunci bisa membaca dan menulis data. Bagikan hanya ke orang yang berhak.

## Catatan saat mengubah aplikasi

Naikkan `VERSION` di `sw.js` setiap kali file aplikasi diubah agar cache di perangkat diperbarui.

---

## Riwayat perubahan

### 2026-12-19 - Service worker v3

**Diperbaiki**

- **Lotcode terhapus saat diketik di HP.** Mengetik `J10T333` di kolom Lotcode hanya menyisakan `333`, karena `J10T` hilang.
  - Penyebab: fungsi `up()` menimpa isi kolom (`el.value = el.value.toUpperCase()`) setiap kali ada ketikan. Keyboard HP masih menyusun teks yang sedang diketik, sehingga huruf yang baru diketik ikut hilang.
  - Perbaikan: fungsi `up()` dihapus, isi kolom tidak lagi ditimpa saat mengetik. Huruf besar tetap tampil lewat CSS dan diterapkan saat nilai dibaca, memakai fungsi baru `V()` (`trim()` lalu `toUpperCase()`).
  - Kolom yang terpengaruh: cari (`#q`), IDRak (`#fId`), Lotcode (`#fLot`), serta Lotcode, Model, dan Style di form lotcode baru (`#nLot`, `#nModel`, `#nStyle`).

**Diubah**

- Kolom IDRak, Lotcode, cari, dan kolom di form lotcode baru sekarang memakai `autocapitalize="characters" autocorrect="off" spellcheck="false"`. Keyboard HP langsung mengetik huruf besar dan tidak mengganti kata dengan saran otomatis.
- Kolom SPK di form lotcode baru hanya diubah isinya bila memang ada karakter non-angka. Saat simpan, SPK selalu dibersihkan menjadi angka saja.
- Model dan Style di form lotcode baru tetap disimpan dalam huruf besar, seperti sebelumnya.
- `sw.js`: `VERSION` dinaikkan dari `v2` ke `v3`.

**Catatan pengujian**

Perbaikan ini diperiksa lewat pembacaan kode dan pengecekan sintaks JavaScript. Belum diuji langsung di HP.

### 2026-12-18 - Versi awal (service worker v2)

Versi aplikasi yang diterima untuk diperiksa. Isinya sesuai bagian Fitur di atas.

---

## Temuan yang belum diperbaiki

Hasil pemeriksaan form input pada 2026-12-19. Belum ada perubahan kode untuk poin-poin berikut.

**Prioritas tinggi**

1. **IDRak bisa duplikat.** Form tambah baris tidak mengecek apakah ID sudah ada, dan tabel `racks` di Supabase tidak punya batasan unik pada `idrak`.
2. **Qty tidak divalidasi.** Nilai negatif atau desimal (`-5`, `2.5`) lolos. Isi yang tidak valid menjadi kosong tanpa pesan error, karena `min="0"` tidak berpengaruh tanpa submit form.
3. **Qty dibuang atau dibiarkan kosong tanpa peringatan.** Qty hilang bila lot dikosongkan, dan lot terisi dengan Qty kosong tetap diterima.
4. **ID rak baru tanpa validasi format.** `C1-1`, `A1-9`, atau `A1` diterima sebagai rak baru, hanya ditandai chip kecil.

**Prioritas rendah**

5. Race condition sinkronisasi: `pull()` yang sudah berjalan sebelum form dibuka bisa mengganti `rows` sehingga `f.idx` menunjuk rak yang salah. Sebaiknya simpan `uid` rak, bukan indeks.
6. Mengetuk area gelap di luar form rak tidak menutup form (form lotcode dan riwayat menutup). Perilakunya tidak konsisten.
7. Awalan SPK bisa berisi huruf bila terisi dari teks lot yang diketik, misalnya `(abc) XYZ`. *(Sebagian tertutup oleh perubahan v3: SPK dibersihkan menjadi angka saat simpan.)*
8. Lotcode sensitif terhadap spasi ganda (`[123]  ABC` dianggap berbeda dari `[123] ABC`).
9. Mode edit selalu menulis ulang rak ke antrean sinkronisasi walau tidak ada yang berubah, sehingga `updated_at` ikut berubah.
