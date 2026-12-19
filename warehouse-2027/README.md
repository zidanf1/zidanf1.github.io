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
- IDRak wajib diisi di form Tambah baris, formatnya bebas, dan boleh duplikat. Qty boleh kosong. (Keputusan desain, jangan dianggap bug.) Baris lama tanpa ID tampil sebagai `(tanpa ID)`.
- Form Lotcode baru: Lotcode, Model, dan Style wajib diisi (SPK opsional). Model dan Style punya saran berupa teks biru dipisah ` - `.
- Tambah, ubah, kosongkan, dan hapus rak.
- Daftar lotcode (dengan awalan SPK opsional), lengkap dengan model dan style.
- Tombol roda gigi di header membuka **Pengaturan**: bagikan data (WhatsApp, JSON, screenshot), riwayat 30 hari, pasang aplikasi, dan keluar.
- Kalimat di bawah judul berganti acak setiap aplikasi dibuka (daftar `TAGS` di `index.html`).
- Cari, urutkan, dan ringkasan per lotcode.
- Riwayat perubahan 30 hari.
- Bagikan lewat WhatsApp, ekspor JSON, atau screenshot tabel (PNG).
- Data tersimpan di `localStorage` perangkat. Sinkronisasi Supabase bersifat opsional.

## Mengaktifkan sinkronisasi Supabase (opsional)

1. Jalankan `supabase-schema.sql` di Supabase (SQL Editor > New query > Run).
2. Isi `SUPABASE_URL` di bagian atas script `index.html`.
3. Buka aplikasi dan masukkan kunci akses (anon key) di layar masuk. Kunci diingat di perangkat.

Catatan keamanan: siapa pun yang tahu kunci bisa membaca dan menulis data. Bagikan hanya ke orang yang berhak.

## Keamanan input

Aplikasi tidak menyusun SQL sendiri. Semua data dikirim ke Supabase (PostgREST) sebagai JSON, nilai di URL di-encode, dan database memakai query berparameter. Teks seperti `'; DROP TABLE racks;--` hanya tersimpan sebagai teks biasa. Lapisan tambahan:

- **Di aplikasi (`index.html`)**: semua isian dan data dari penyimpanan lokal atau server dibersihkan (karakter kontrol dan karakter pembalik arah teks dibuang, spasi dirapikan, panjang dibatasi: IDRak 40, lotcode/model/style 60, Qty 12, aksi riwayat 60, detail riwayat 500). Nama tabel dan kolom yang boleh dikirim ke server dibatasi oleh daftar putih (`TBL`). Semua teks ditampilkan lewat `esc()`.
- **Di database (`supabase-schema.sql`)**: constraint `check` pada ketiga tabel membatasi panjang dan karakter kontrol, sehingga permintaan langsung ke API pun tidak bisa menyimpan data di luar batas.
- Bila Anda menambah fungsi (RPC) sendiri, jangan menyusun SQL dengan menyambung teks input. Pakai `EXECUTE ... USING` atau `format('%L', ...)`.
- Kebijakan RLS saat ini mengizinkan semua operasi untuk siapa pun yang memegang anon key. Kunci itu harus dibagikan hanya ke orang yang berhak.

## Catatan saat mengubah aplikasi

Naikkan `VERSION` di `sw.js` setiap kali file aplikasi diubah agar cache di perangkat diperbarui.

---

## Riwayat perubahan

### 2026-12-19 - Service worker v5

Dikerjakan bersama versi artifact, lalu digabung ke sini.

**Diubah**

- **IDRak wajib diisi** di form Tambah baris (membalik keputusan v4). Kosong ditolak dengan pesan "IDRak wajib diisi." dan kursor pindah ke kolom IDRak. Format bebas, duplikat, dan Qty kosong tetap boleh. Baris lama yang sudah tersimpan tanpa ID tetap ada dan tampil `(tanpa ID)`.
- **Form Lotcode baru: Lotcode, Model, dan Style wajib diisi.** Sebelumnya Model dan Style yang kosong otomatis menjadi `-`. SPK tetap opsional. Placeholder Model dan Style bertuliskan "(wajib)".
- **Saran Model dan Style** di bawah kolomnya, berupa teks biru dipisah ` - `, contoh: `AJ1 MID - AJ1 LOW - AJ4 RETRO`. Diambil dari lotcode yang sudah ada, yang paling sering dipakai di depan, maksimal 12, dan ikut menyaring saat mengetik. Style yang pernah dipakai bersama Model terpilih didahulukan. Ketuk saran untuk mengisi, ketuk lagi untuk mengosongkan.
- **Rekomendasi lotcode** di form Tambah baris memakai bentuk yang sama (teks biru dipisah ` - `). Gaya `.rc` lama dihapus.
- **Ringkasan**: nama lot dan daftar rak kini rata tengah vertikal di setiap baris, dan ada jarak di bawah teks hitungan lot. Sebelumnya teks menempel di atas baris setinggi 44px.
- **Tombol Bagikan data di header menjadi Pengaturan** (ikon roda gigi). Menunya berjudul "Pengaturan" dan dikelompokkan: Bagikan data, Data, Aplikasi. Isi menu tidak berubah.
- **Kalimat di header acak.** Dipilih dari 10 kalimat setiap aplikasi dibuka (variabel `TAGS`).
- `sw.js`: `VERSION` dinaikkan dari `v4` ke `v5`.

**Catatan pengujian**

Diuji dengan jsdom (saran Model/Style, IDRak wajib, pengamanan sinkronisasi, unduh JSON) dan screenshot di browser headless (Ringkasan dan menu Pengaturan). Belum dijalankan terhadap Supabase sungguhan dan belum diuji di HP.

### 2026-12-19 - Service worker v4

**Diubah (sesuai permintaan)**

- **IDRak boleh kosong.** Form tambah baris tidak lagi menolak IDRak kosong. *(Dibalik di v5: IDRak kembali wajib.)* Baris tanpa ID tampil sebagai `(tanpa ID)` di tabel, ringkasan, form, riwayat, dan pesan WhatsApp.
- **Qty boleh kosong** (sudah demikian), **format IDRak bebas** (tidak ada pembatasan format), dan **IDRak boleh duplikat** (tidak ada pengecekan keunikan di aplikasi maupun di database; setiap baris dibedakan oleh `uid`). Tidak ada perubahan kode untuk poin duplikat. Teks kolom IDRak diubah menjadi "Pilih atau ketik IDRak (boleh kosong)".

**Keamanan (anti-injeksi)**

- Kode sebelumnya tidak menyusun SQL, jadi tidak ada celah injeksi SQL langsung. Perubahan ini memperkuat lapisan di sekitarnya.
- Ditambah fungsi `clean()`: membuang karakter kontrol dan karakter pembalik arah teks, merapikan spasi, dan memotong ke batas panjang. Dipakai pada setiap isian, pada data dari `localStorage`, dan pada data dari server (`normRows`, `normLots`, `normHist`).
- Ditambah daftar putih tabel dan kolom sinkronisasi (`TBL`). Antrean sinkronisasi di `localStorage` bisa diubah orang, dan sebelumnya nama tabel dan kolom di sana dipakai langsung untuk menyusun URL. Sekarang operasi yang tabel, kolom kunci, atau nilai kuncinya tidak dikenal dibuang, dan isi baris dibangun ulang hanya dari kolom yang diizinkan.
- Kunci akses divalidasi formatnya (huruf, angka, `.`, `_`, `-`) sebelum dikirim sebagai header.
- `esc()` sekarang juga melindungi tanda petik tunggal.
- Semua kolom teks diberi `maxlength`. Lotcode gabungan SPK + kode yang melebihi 60 karakter ditolak dengan pesan, tidak dipotong diam-diam.
- `supabase-schema.sql`: ditambah constraint `racks_input_chk`, `lots_input_chk`, `history_input_chk` (panjang, karakter kontrol, format `uid`). Dibuat `not valid` agar data lama tidak menghalangi, dan aman dijalankan berulang.

**Efek samping**

- Spasi ganda di lotcode kini dirapikan menjadi satu spasi (menutup temuan lama tentang `[123]  ABC`).

**Yang perlu Anda lakukan**

- Jalankan ulang `supabase-schema.sql` di Supabase SQL Editor untuk menambahkan constraint. Tanpa ini, perlindungan di sisi database belum aktif.

**Catatan pengujian**

16 pengujian otomatis dengan jsdom lulus: simpan IDRak/Qty kosong, IDRak bebas, string injeksi SQL/HTML, pembersihan data rusak, penolakan antrean sinkronisasi yang dimanipulasi, dan validasi kunci. Sintaks SQL diperiksa dengan parser PostgreSQL. Belum dijalankan terhadap Supabase sungguhan dan belum diuji di HP.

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

Hasil pemeriksaan form input pada 2026-12-19. Poin yang sudah ditutup atau diputuskan bukan bug tidak ditulis lagi.

1. **Qty tidak divalidasi nilainya.** Qty boleh kosong, tetapi nilai negatif atau desimal (`-5`, `2.5`) masih lolos. Isi yang tidak valid menjadi kosong tanpa pesan, karena `min="0"` tidak berpengaruh tanpa submit form.
2. **Race condition sinkronisasi.** `pull()` yang sudah berjalan sebelum form dibuka bisa mengganti `rows`, sehingga `f.idx` menunjuk rak yang salah. Sebaiknya simpan `uid` rak, bukan indeks.
3. **Scrim form rak tidak menutup form** (form lotcode dan riwayat menutup). Perilakunya tidak konsisten.
4. **Mode edit selalu menulis ulang rak ke antrean sinkronisasi** walau tidak ada yang berubah, sehingga `updated_at` ikut berubah.
5. **Daftar saran di form rak (kolom IDRak dan Lotcode) memakai `sh.onfocusin`**, yang bukan properti event standar di browser. Kemungkinan daftar baru terbuka setelah mengetik, belum saat kolom diketuk. Perbaikannya: pakai `addEventListener('focusin', ...)` seperti pada form Lotcode baru.
6. **Baris lama tanpa ID tidak bisa diberi ID**, karena form ubah tidak punya kolom IDRak.
