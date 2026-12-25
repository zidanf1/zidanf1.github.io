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
- IDRak wajib diisi di form Tambah baris, formatnya bebas, dan boleh duplikat. Qty boleh kosong, tetapi bila diisi harus angka bulat dan rak harus berlotcode. (Keputusan desain, jangan dianggap bug.) Baris lama tanpa ID tampil sebagai `(tanpa ID)`.
- Form Lotcode baru: Lotcode, Model, dan Style wajib diisi (SPK opsional). Model dan Style punya saran berupa teks biru dipisah ` · ` (maksimal 3).
- Tambah, ubah, kosongkan, dan hapus rak.
- Daftar lotcode (dengan awalan SPK opsional), lengkap dengan model dan style.
- **Ketuk lot di Ringkasan** untuk mengirimnya ke kolom pencarian: tabel tersaring ke lot itu dan halaman bergulir ke kolom pencarian. Ketuk lagi untuk mengosongkan pencarian. Baris di tabel tidak disorot.
- **Tema warna** di Pengaturan: Marun (bawaan), Biru, Hijau, Ungu, dan Gelap. Pilihan diingat di perangkat dan berlaku juga pada screenshot data.
- **Bar atas dan header tabel menempel** saat halaman digulir. Header besar tetap seperti semula di posisi atas. Begitu tergulung keluar, muncul bar ringkas (logo, judul, tombol Pengaturan), dan header tabel (IDRak, Model, Lotcode, Qty) menempel tepat di bawahnya.
- **Rak kosong disembunyikan** dari tabel secara bawaan. Di bawah kolom cari tertulis jumlah yang disembunyikan, dengan tombol **Tampilkan** / **Sembunyikan kosong** (pilihan diingat). Pencarian tetap menemukan rak kosong. Ringkasan, Ekspor JSON, dan data tersimpan tidak terpengaruh. Pesan WhatsApp dan screenshot mengikuti baris yang tampil.
- Pesan WhatsApp punya **dua tombol dalam satu baris** di Pengaturan: **Model** atau **Style** (A-Z). Di bawah tiap kelompok berisi baris IDRAK, LOTCODE, QTY yang diurutkan per lotcode. Isinya mengikuti baris yang sedang tampil.
- **Pengaturan > Sinkronisasi**: URL Supabase, Key, dan User (nama bebas, dicatat di Riwayat) diisi langsung dari aplikasi, tanpa mengedit file. Ada Tes koneksi, Simpan, dan Putuskan.
- Tombol roda gigi di header membuka **Pengaturan**: bagikan data (WhatsApp, JSON, screenshot), riwayat 30 hari, pasang aplikasi, dan keluar.
- Kalimat di bawah judul berganti acak setiap aplikasi dibuka (daftar `TAGS` di `index.html`).
- Cari, urutkan, dan ringkasan per lotcode.
- Riwayat perubahan 30 hari.
- Bagikan lewat WhatsApp, screenshot tabel (PNG), atau unduh PDF.
- Data tersimpan di `localStorage` perangkat. Sinkronisasi Supabase bersifat opsional.

## Mengaktifkan sinkronisasi Supabase (opsional)

1. Jalankan `supabase-schema.sql` di Supabase (SQL Editor > New query > Run). Aman dijalankan berulang, dan **wajib dijalankan ulang** bila Anda memperbarui dari versi lama, karena tabel `history` mendapat kolom `pengguna`.
2. Buka aplikasi, ketuk roda gigi di header, lalu **Sinkronisasi > Supabase**.
3. Isi **URL Supabase** (contoh `https://abcd1234.supabase.co`), **Key** (key `anon` atau `publishable` dari Project Settings > API), dan **User** (nama bebas). Ketuk **Tes koneksi**, lalu **Simpan**.

Isian disimpan di perangkat (`localStorage`, kunci `warehouse-maps-v2-cfg`). Tiap perangkat mengisi sendiri, karena pengaturan ini tidak ikut tersinkron. Mengosongkan URL dan Key lalu Simpan hanya menyimpan nama User. **Putuskan** menghapus URL dan Key (User tetap), dan data di perangkat tidak terhapus.

Catatan keamanan: siapa pun yang tahu URL dan key bisa membaca dan menulis data. Bagikan hanya ke orang yang berhak. Aplikasi menolak key `service_role` dan `sb_secret_...`.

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

### 2026-12-20 - Service worker v29

**Diubah: rak di ringkasan dibatasi satu baris**

- Chip rak di tiap lotcode kini satu baris. Yang tidak muat disembunyikan dan diganti chip **`+N`** (misalnya `+3`), dihitung dari lebar layar sungguhan oleh `fitChips()`. Dihitung ulang setiap `render()` dan saat layar berubah ukuran (`resize`). Mengetuk lotcode tetap menyaring tabel, yang menampilkan semua raknya.
- Chip `+N` punya `aria-label` ("dan N rak lainnya") untuk pembaca layar.
- `sw.js` dan `APP_VERSION`: `v28` menjadi `v29`.

### 2026-12-20 - Service worker v28

**Diubah: ringkasan data (daftar lotcode) dengan desain baru, model dan style ikut tampil**

- Tiap lotcode kini dua sampai tiga baris: lotcode utuh di kiri atas dan **jumlah rak** di kanan atas (`3 rak`), lalu `Model · Style` di bawahnya (bagian yang bernilai `-` tidak ditulis), lalu rak sebagai **chip** kecil yang turun baris dengan rapi. Lotcode panjang tidak lagi terpotong jadi dua baris dengan daftar rak rata kanan.
- Lotcode yang belum ada di rak dipisah di bawah judul **Belum di rak · N**, dengan model dan style, dan tombol **Hapus** besar diganti ikon tempat sampah kecil (tetap meminta konfirmasi lewat `askDelLot`).
- Mengetuk lotcode tetap menyaring tabel seperti sebelumnya (`data-hl`), dan baris yang sedang disaring tetap diberi warna sorot.
- CSS baru: `.lc`, `.lc .lt`, `.cnt`, `.lm`, `.chips`, `.k`, `.delx`. Kelas lama `.li` dan `.del` masih ada dan dipakai tempat lain.
- Diuji dengan render di Chromium lebar 390 px memakai data contoh. Belum diuji di HP sungguhan.
- `sw.js` dan `APP_VERSION`: `v27` menjadi `v28`.

### 2026-12-20 - Service worker v27

**Diubah: Saran lotcode menampilkan lotcode yang paling baru dipakai**

- Di form Tambah baris, **Saran** kini diurutkan menurut waktu simpan rak terakhir yang memakai lotcode itu (`ts` rak, diisi setiap rak disimpan dan ikut tersinkron). Lotcode yang baru dipakai ada di depan, lalu yang lebih lama. Lotcode yang belum pernah dipakai di rak mana pun ada di belakang. Sebelumnya hanya dibedakan antara "pernah dipakai" dan "belum".
- Rak yang sekadar diubah Qty-nya juga dihitung sebagai pemakaian baru. Batas tetap 3 dan tetap menyaring saat mengetik.
- `sw.js` dan `APP_VERSION`: `v26` menjadi `v27`.

### 2026-12-20 - database.html masuk ke Supabase (tanpa perubahan service worker)

**Diubah: `database.html` memakai layar masuk dan data asli. Data contoh dihapus. Ditambah: Ekspor Excel**

- Saat dibuka, `database.html` menampilkan **layar masuk**: URL Supabase, key (anon/publishable), dan nama pengguna. Aturan URL dan key sama dengan aplikasi (`normUrl`, `keyIssue`): hanya `https://xxxx.supabase.co`, key rahasia ditolak. Pilihan **Ingat di perangkat ini** menyimpan isian di `localStorage` (`wm-database-cfg`); bila kosong, isian diambil dari konfigurasi aplikasi di browser yang sama (`warehouse-maps-v2-cfg`). Tombol **Keluar** kembali ke layar masuk. Key yang ditolak server mengembalikan ke layar masuk.
- Semua data **data contoh dan tombol Reset dihapus**. Data dibaca dan ditulis langsung ke tabel `racks`, `lots`, dan `history` lewat Supabase REST, dengan aturan yang sama dengan `supabase-schema.sql` (batas panjang, karakter kontrol dibersihkan).
- Tab **Rak** dan **Lotcode**: tambah, ubah, hapus, hapus massal, cari, urutkan. Menghapus lotcode mengosongkan rak yang memakainya di server. Tab **Riwayat** (30 hari, hanya baca). Setiap tambah, ubah, atau hapus dicatat ke tabel `history` dengan nama pengguna yang dimasukkan saat masuk, jadi tampil di Riwayat aplikasi.
- **Ekspor Excel**: tombol di header membuat file `.xlsx` dengan tiga lembar (Rak, Lotcode, Riwayat), header tebal, baris pertama dibekukan, dan filter. Qty berupa angka bila hanya angka. Dibuat langsung di browser tanpa pustaka.
- Diuji dengan server Supabase tiruan di jsdom (login valid dan tidak valid, tambah, ubah, hapus, hapus lotcode, riwayat, key ditolak saat bekerja) dan file Excel dibuka dengan openpyxl. Belum diuji ke Supabase sungguhan.
- Versi artefak di Claude tidak boleh menghubungi server lain dan unduhan dari skrip tidak berjalan di sana, jadi login dan ekspor hanya bisa dicoba dari file `database.html` di zip.
- `sw.js` dan `index.html` tidak berubah (`v26`).

### 2026-12-20 - Service worker v26

**Ditambah: Unduh PDF (di bawah Screenshot data di Pengaturan)**

- Tombol **Unduh PDF** membuat file PDF A4 beberapa halaman dari baris yang sedang tampil: judul dan tanggal, tabel IDRak, Model, Lotcode, Qty, garis pemisah per kelompok rak, header tabel diulang di tiap halaman, dan nomor halaman. Rak kosong ditulis `kosong` berwarna abu.
- Dibuat langsung di aplikasi oleh fungsi `pdfDownload()` tanpa pustaka luar (font bawaan Helvetica), jadi tetap jalan offline. Teks berupa vektor sehingga tajam di zoom berapa pun, dan WhatsApp tidak mengompresnya bila dikirim sebagai dokumen. Nama file `warehouse-maps-TAHUN-BULAN-TANGGAL.pdf`.
- Batas: hanya huruf Latin (WinAnsi); karakter di luar itu tampil `?`. IDRak, Model, dan Lotcode yang terlalu panjang dipotong dengan `…`.
- Diuji dengan data contoh 95 baris (3 halaman) memakai qpdf, pdftotext, dan render gambar. Belum diuji di HP.
- `sw.js` dan `APP_VERSION`: `v25` menjadi `v26`.

### 2026-12-20 - Service worker v25

**Diubah: saran lotcode, model, dan style maksimal 3**

- Saran **Model** dan **Style** di form lotcode baru kini maksimal **3** (sebelumnya 12). Urutannya tetap: yang cocok dengan Model terpilih, lalu yang paling sering dipakai.
- Saran **lotcode** di form Tambah baris sudah maksimal 3 sejak v19, tidak berubah.
- Baris fitur di bagian atas README diperbarui (pemisah ` · `, maksimal 3).
- `sw.js` dan `APP_VERSION`: `v24` menjadi `v25`.

### 2026-12-20 - Service worker v24

**Dihapus: Ekspor dan Impor JSON. Ditambah: `database.html`**

- Fungsi `exportJSON`, `importJSON`, `applyImport`, baris tombol JSON di Pengaturan, dan penanganannya dihapus dari `index.html`. Catatan v23 di bawah (Impor JSON) sudah tidak berlaku.
- File baru **`database.html`**: alat kelola data (CRUD) berdiri sendiri, satu file. Dua tab, **Rak** (IDRak, lotcode, qty) dan **Lotcode** (model, style): tambah, ubah, hapus, hapus massal (centang), cari, urutkan lewat judul kolom, dan reset data. Validasi: IDRak wajib dan unik, lotcode rak harus sudah ada, Qty dikosongkan bila rak tanpa lotcode, lotcode unik dan tidak bisa diganti saat ubah. Menghapus lotcode mengosongkan rak yang memakainya (ada peringatan jumlahnya).
- **Masih memakai data contoh** dan menyimpan di `localStorage` browser dengan kunci `wm-database-contoh`. Belum terhubung ke aplikasi maupun Supabase. `database.html` tidak masuk daftar cache `sw.js`.
- `sw.js` dan `APP_VERSION`: `v23` menjadi `v24`.

### 2026-12-20 - Service worker v23

**Ditambah: Impor JSON, dan Ekspor/Impor jadi satu baris dua tombol**

- Di Pengaturan, baris **JSON** kini punya dua tombol: **Ekspor** dan **Impor**, bentuknya sama dengan baris WhatsApp.
- **Impor** membaca file hasil Ekspor (maks 5 MB) dan **menggabungkan**, tidak menghapus data yang ada. Rak dicocokkan lewat `uid`, bila tidak ada lewat IDRak: rak yang cocok diperbarui lotcode dan Qty-nya, rak yang belum ada ditambahkan. Lotcode baru ditambahkan, model/style lotcode lama diperbarui bila berbeda. Riwayat di file tidak ikut diimpor.
- Semua nilai dibersihkan dengan `clean()` dan dibatasi `LIM`. Hasil impor masuk antrean sinkronisasi Supabase seperti perubahan biasa, dan dicatat di Riwayat sebagai `Impor JSON` dengan ringkasan jumlahnya.
- **Ekspor** kini menyertakan `uid` tiap rak supaya impor bisa mencocokkan rak dengan tepat. File ekspor lama (tanpa `uid`) tetap bisa diimpor.
- `sw.js`: `VERSION` dinaikkan dari `v22` ke `v23`, `APP_VERSION` juga `v23`.

### 2026-12-20 - Service worker v22

**Ditambah: nomor versi di aplikasi**

- Di bagian bawah Pengaturan (di atas tombol Batal) kini tertulis `Warehouse Maps · v22`.
- Nomor ini dari konstanta `APP_VERSION` di `index.html`. **Setiap kali menaikkan `VERSION` di `sw.js`, naikkan juga `APP_VERSION` ke nomor yang sama.**
- `sw.js`: `VERSION` dinaikkan dari `v21` ke `v22`.

### 2026-12-20 - Service worker v21

**Diubah: pemisah saran jadi titik tengah**

- Pemisah antar lotcode di **Saran** (form Tambah baris) dan di daftar saran lainnya kini ` · ` (titik tengah), sebelumnya ` - `. Kelas `.sgs` tetap dipakai.
- `sw.js`: `VERSION` dinaikkan dari `v20` ke `v21`.

### 2026-12-20 - Service worker v20

**Diubah: label rekomendasi lotcode jadi "Saran"**

- Di form Tambah baris, label di atas daftar lotcode kini **Saran** (sebelumnya "Rekomendasi lotcode"), sehingga lebih hemat tempat di satu baris.
- `sw.js`: `VERSION` dinaikkan dari `v19` ke `v20`.

### 2026-12-20 - Service worker v19

**Diubah: rekomendasi lotcode di form Tambah baris jadi satu baris, 3 lotcode**

- Rekomendasi lotcode kini maksimal **3** (sebelumnya 4) dan tampil dalam **satu baris** bersama labelnya (`flex-wrap:nowrap`). Bila terlalu panjang untuk lebar layar, lotcode dipotong dengan `…` dan tidak turun ke baris berikutnya.
- `sw.js`: `VERSION` dinaikkan dari `v18` ke `v19`.

### 2026-12-20 - Service worker v18

**Diubah: lotcode kosong tidak ditulis `-` di pesan WhatsApp**

- Rak tanpa lotcode ditulis hanya IDRak-nya, contoh `B1-1`. Lotcode dan Qty yang kosong sama-sama dibiarkan kosong, tanpa `-` dan tanpa pemisah di ujung.
- `sw.js`: `VERSION` dinaikkan dari `v17` ke `v18`.

### 2026-12-20 - Service worker v17

**Diubah: pemisah titik tengah di pesan WhatsApp**

- Kolom IDRAK, LOTCODE, QTY dipisah ` · ` (titik tengah), contoh `A1-10 · [500] J10T333 · 3`. Bila Qty kosong, pemisah di ujung tidak ditulis: `A1-2 · [500] J10T333`.
- `sw.js`: `VERSION` dinaikkan dari `v16` ke `v17`.

### 2026-12-20 - Service worker v16

**Diubah: pesan WhatsApp jadi teks biasa**

- Tidak lagi memakai blok kode atau kolom rata. Tiap rak satu baris teks biasa: `IDRAK LOTCODE QTY`, dipisah satu spasi. Hanya nama model atau style yang dicetak tebal.
- Qty kosong tidak ditulis (tidak ada `-`). Lotcode kosong tetap ditulis `-`.
- Tidak ada lagi pemotongan IDRak atau lotcode dengan `…`. Batas 8000 karakter (`WA_MAX`) tetap berlaku.
- `sw.js`: `VERSION` dinaikkan dari `v15` ke `v16`.

### 2026-12-20 - Service worker v15

**Diubah: menu WhatsApp jadi satu baris dengan dua tombol**

- Di Pengaturan, WhatsApp kini satu baris: label **WhatsApp** dengan tombol **Model** dan **Style** di sebelahnya. Sebelumnya dua tombol terpisah yang masing-masing dua baris.
- CSS baru `.shwa`. Isi pesan tidak berubah.
- `sw.js`: `VERSION` dinaikkan dari `v14` ke `v15`.

### 2026-12-20 - Service worker v14

**Diubah: dua pilihan kelompok pesan WhatsApp (model atau style)**

- Pengaturan kini punya dua tombol: **WhatsApp · per model** dan **WhatsApp · per style**. Susunan pesan sama, hanya kunci pengelompokannya yang berbeda. Rak tanpa lot atau tanpa nilai itu masuk `TANPA MODEL` atau `TANPA STYLE` di paling bawah.
- Fungsi `waKey`, `waSort`, `waMessage`, dan `shareWA` menerima parameter `by` (`'model'` atau `'style'`).
- `sw.js`: `VERSION` dinaikkan dari `v13` ke `v14`.

### 2026-12-20 - Service worker v13

**Diubah: format pesan WhatsApp dikelompokkan per model**

- Pesan di bawah judul `*WAREHOUSE MAPS*` dan tanggal serta jam kini dikelompokkan per model (huruf tebal, urut A-Z). Di bawah tiap model ada blok kode berisi IDRAK, LOTCODE, QTY, diurutkan per lotcode lalu IDRak (urutan angka alami, jadi `A1-2` sebelum `A1-10`):
  ```
  *AJ1 LOW*
  A2-1   J10T444    7

  *AJ1 MID*
  A1-1   [500] J10T333   12
  A1-2   [500] J10T333    4
  A1-10  [500] J10T333    3
  ```
- Rak tanpa lot atau tanpa model masuk kelompok `TANPA MODEL` di paling bawah. Qty kosong ditulis `-`.
- Style tidak lagi ikut di pesan. Tidak ada baris total.
- Batas 8000 karakter (`WA_MAX`) tetap berlaku. Bila lebih, baris dari urutan paling akhir dipotong dan pesan diakhiri `…dan N baris lain tidak muat`. Tahap membuang model dan style dihapus karena sudah tidak ada.
- `sw.js`: `VERSION` dinaikkan dari `v12` ke `v13`.

### 2026-12-20 - Service worker v12

**Diubah: pengaturan Supabase pindah ke Pengaturan, layar masuk dihapus**

- **Layar masuk dihapus.** Tidak ada lagi halaman "Kunci akses" yang menutup aplikasi. Konstanta `SUPABASE_URL` di kode juga dihapus, jadi mengaktifkan sinkronisasi tidak perlu mengedit file.
- **Pengaturan > Sinkronisasi** berisi tiga isian:
  - **URL Supabase**: harus `https://xxxx.supabase.co` (atau `.supabase.in`). `http://`, jalur tambahan, dan alamat non-Supabase ditolak, karena key dikirim ke alamat ini. Akhiran `/` dan `/rest/v1` dibuang otomatis.
  - **Key**: key `anon` atau `publishable`. Key `sb_secret_...` dan JWT berperan `service_role` ditolak karena berhak penuh atas database. Ada tombol Lihat/Sembunyi.
  - **User (bebas)**: nama apa saja (maks. 40 karakter). Dicatat pada setiap entri Riwayat dan tampil sebagai "· oleh Nama". Bisa disimpan walau tidak menyambung ke Supabase.
- **Tes koneksi** memeriksa tabel `racks`, `lots`, dan `history` (termasuk kolom `pengguna`) dan memberi pesan jelas: berhasil, jaringan putus, key ditolak, tabel belum dibuat, atau kolom belum ada.
- **Simpan** menguji koneksi dulu dan hanya menyimpan bila lolos. Saat tersambung pertama kali, semua data lokal dikirim ke server. Bila alamat diganti ke proyek lain, muncul peringatan dan perlu ketukan kedua. Data lokal lalu digabung ke proyek baru.
- **Putuskan** butuh dua ketukan. URL dan Key dihapus, User tetap, dan data lokal utuh.
- **Key ditolak saat berjalan:** status berubah menjadi "Key ditolak · ketuk untuk memperbaiki" dan sinkronisasi berhenti (tidak mengulang permintaan terus-menerus). Mengetuk status membuka lembar Sinkronisasi. Mengetuk status "Lokal saja" juga membukanya.
- Tombol **Keluar** di Pengaturan dihapus (diganti Putuskan).
- **Riwayat:** entri baru memuat nama User. Kolom baru `history.pengguna` (maks. 40 karakter) ditambahkan di `supabase-schema.sql` beserta constraint `history_user_chk`. Kolom hanya dikirim bila User terisi.
- **Yang perlu Anda lakukan:** jalankan ulang `supabase-schema.sql` di Supabase. Tanpa kolom `pengguna`, Tes koneksi dan Simpan akan menolak dengan pesan yang menyebut hal itu.
- `sw.js`: `VERSION` dinaikkan dari `v11` ke `v12`.

**Catatan:** versi artifact punya penanda `ARTIFACT = true`. Di sana lembar Sinkronisasi tampil, tetapi tes dan sinkronisasi tidak berfungsi karena halaman hosted tidak boleh menghubungi server lain. Pada paket zip penanda ini `false`.

### 2026-12-19 - Service worker v11

**Diubah: ketuk lot di Ringkasan**

- Mengetuk sebuah lot di Ringkasan kini **mengisi kolom pencarian** dengan lotcode itu, sehingga tabel tersaring ke lot tersebut. Sebelumnya lot itu hanya menyorot tombol IDRak yang memakainya.
- Halaman bergulir mulus ke kolom pencarian, tepat di bawah bar atas (`scroll-margin-top` mengikuti `--stick`). Kolom pencarian tidak diberi fokus, jadi keyboard HP tidak langsung terbuka.
- Mengetuk lot yang sama lagi mengosongkan pencarian. Mengetuk lot lain mengganti isinya. Lot berstatus "Belum di rak" juga bisa diketuk. Menghapus lot yang sedang dicari ikut membersihkan pencarian.
- **Penyorotan dihapus.** Tombol IDRak di tabel tidak lagi diberi warna, dan status `ui.hl` beserta gaya `.rb.hl` dibuang. Baris lot di Ringkasan tetap bertanda aktif selama lotnya sedang menjadi isi pencarian, sebagai penanda filter.
- Karena memakai pencarian biasa, rak kosong yang disembunyikan tidak terpengaruh (pencarian memang mengabaikan sembunyikan), dan teks yang cocok sebagian (misalnya `J10T3` juga cocok dengan `J10T33`) ikut tampil.
- `sw.js`: `VERSION` dinaikkan dari `v10` ke `v11`.

### 2026-12-19 - Service worker v10

**Ditambah: pilihan tema di Pengaturan**

- Menu **Pengaturan** punya bagian **Tema** dengan lima pilihan: **Marun** (bawaan, tampilan semula), **Biru**, **Hijau**, **Ungu**, dan **Gelap**. Tema berganti seketika saat dipilih dan menu tetap terbuka supaya hasilnya terlihat.
- Pilihan disimpan di perangkat (`localStorage`, kunci `warehouse-maps-v2-ui`, bersama pilihan sembunyikan rak kosong) dan diterapkan sebelum halaman digambar, sehingga tidak ada kedip warna bawaan saat dibuka. Warna bilah status browser (`theme-color`) ikut berganti.
- **Cara kerja:** warna yang tadinya tertanam di CSS diganti variabel (`--bg`, `--card`, `--ink`, `--mu`, `--line`, `--btn`, `--tint`, `--ac`, dan lainnya). Tema lain hanya menimpa variabel lewat atribut `data-theme` di `<html>`. Menambah tema baru cukup menambah satu blok `html[data-theme=...]` di CSS dan satu entri di `THEMES`.
- **Tema Gelap** memakai latar gelap, teks terang, tautan biru muda, dan teks aksen merah muda agar tetap terbaca. Kontrol bawaan browser (gulir, kolom isian) ikut gelap lewat `color-scheme: dark`.
- **Screenshot data** kini memakai warna tema yang aktif (sebelumnya selalu marun dan putih).
- `sw.js`: `VERSION` dinaikkan dari `v9` ke `v10`.

### 2026-12-19 - Service worker v9

**Ditambah: bar atas dan header tabel menempel saat digulir**

- **Bar atas ringkas** (logo kecil, judul "Warehouse", tombol Pengaturan) muncul menempel di paling atas begitu header besar tergulung keluar layar, dan hilang lagi saat kembali ke atas. Muncul dengan geseran halus dan memakai area aman layar HP (`env(safe-area-inset-top)`).
- **Header tabel** (IDRak, Model, Lotcode, Qty) menempel tepat di bawah bar atas (`position: sticky`, jarak diatur variabel CSS `--stick`).
- **Kenapa bar ringkas, bukan header besar yang menempel:** kartu Ringkasan sengaja menumpang di atas bagian bawah header (margin negatif). Kalau seluruh header dibuat sticky, kartu itu bertabrakan dengannya, dan header setinggi sekitar 105px akan memakan layar HP. Header asli tidak diubah sama sekali.
- **Perubahan pendukung:** pembungkus tabel `.tw` tidak lagi memakai `overflow-x: auto`, karena pembungkus ber-overflow membuat `sticky` gagal. Sebagai gantinya teks panjang di sel tabel membungkus ke baris berikutnya (`overflow-wrap: anywhere`). Menu urut tetap tampil di atas header tabel (z-index diatur).
- `sw.js`: `VERSION` dinaikkan dari `v8` ke `v9`.

### 2026-12-19 - Service worker v8

**Ditambah: sembunyikan rak berstatus kosong**

- Rak tanpa lotcode (status "kosong") kini disembunyikan dari tabel secara bawaan.
- Di bawah kolom cari tertulis `N baris · M kosong disembunyikan`, dengan tombol biru **Tampilkan**. Setelah ditampilkan, tombolnya menjadi **Sembunyikan kosong**. Pilihan ini disimpan di perangkat (`localStorage`, kunci `warehouse-maps-v2-ui`) dan tetap berlaku setelah aplikasi dibuka ulang.
- **Pencarian mengabaikan sembunyikan**, jadi rak kosong tetap bisa ditemukan lewat ID-nya (contoh: mengetik `B2` menemukan `B2-3`).
- Bila rak yang baru disimpan atau dikosongkan langsung tersembunyi, muncul pesan "Rak … kosong dan disembunyikan" supaya tidak terkesan hilang. Bila semua rak kosong, tabel menulis "Semua rak kosong disembunyikan".
- **Yang ikut tersembunyi:** pesan WhatsApp dan screenshot data, karena keduanya memakai baris yang tampil. **Yang tidak terpengaruh:** Ringkasan (hitungan "kosong" tetap lengkap), Ekspor JSON, dan semua data tersimpan.
- Perbaikan tampilan kecil: label sinkronisasi ("Lokal saja") tidak lagi terpecah jadi dua baris.
- `sw.js`: `VERSION` dinaikkan dari `v7` ke `v8`.

### 2026-12-19 - Service worker v7

**Diubah: format pesan WhatsApp** (didesain bersama, dipilih: tabel rata, dengan model dan style)

- Pesan kini berbentuk tabel monospace (blok kode WhatsApp) di bawah judul `*WAREHOUSE MAPS*` dan tanggal serta jam:
  ```
  IDRAK  LOTCODE        QTY
  A1-1   [500] J10T333   12
         AJ1 MID · S1
  A1-2   [500] J10T333    4
         AJ1 MID · S1

  A2-1   J10T444          7
         AJ1 LOW · S2
  ```
- Model dan style ada di baris kedua, sejajar di bawah lotcode. Satu baris lebar dengan semua kolom akan dipotong WhatsApp di layar HP (sekitar 32–36 karakter huruf monospace).
- Baris kosong disisipkan di antara kelompok rak, sama seperti garis pemisah di tabel. Rak tanpa lot ditulis `-` pada lotcode dan Qty.
- Lebar kolom menyesuaikan isi (biasanya 25 karakter). IDRak dipotong di 10 karakter dan lotcode di 18 dengan tanda `…`. Qty tidak pernah dipotong, supaya angkanya tidak berubah.
- Pesan mengikuti baris yang sedang tampil, jadi hasil pencarian dan urutan ikut terkirim.
- **Batas panjang:** teks setelah di-encode dibatasi 8000 karakter (`WA_MAX`). Bila lebih, model dan style dibuang lebih dulu dengan pemberitahuan. Bila masih lebih, baris dipotong dan pesan diakhiri `…dan N baris lain tidak muat`. Dengan 160 rak penuh, pesan tanpa model dan style sekitar 7.500 karakter. Angka 8000 adalah perkiraan hati-hati. Batas sebenarnya WhatsApp belum diverifikasi.
- `sw.js`: `VERSION` dinaikkan dari `v6` ke `v7`.

### 2026-12-19 - Service worker v6

Perbaikan hasil pemeriksaan bug lanjutan. Setiap perbaikan diuji di Chrome headless dengan klik sungguhan (jsdom untuk sinkronisasi).

**Diperbaiki**

1. **Saran di form rak tidak terbuka saat kolom diketuk.** Penyebabnya `sh.onfocusin`, yang bukan properti event standar. Diganti `addEventListener('focusin', ...)`. Saat diuji ditemukan masalah kedua: lembar form memanjang ke atas ketika daftar terbuka, sehingga kolom bergeser dari bawah jari dan ketukan mendarat di elemen lain dan menutup daftar. Penentuan buka/tutup daftar kini memakai elemen tempat sentuhan dimulai (`pointerdown`).
2. **Baris baru hilang dari layar saat sinkronisasi berjalan.** `pull()` kini membandingkan penghitung perubahan lokal (`rev`) dan isi antrean saat jawaban server tiba. Bila ada perubahan lokal di tengah jalan, hasil pull dibuang dan dijalankan ulang setelah perubahan terkirim (`again`). Pull juga dibatalkan bila form sedang terbuka, sehingga indeks `f.idx` tidak bisa menunjuk rak yang salah.
3. **Hapus lotcode di Ringkasan langsung menghapus.** Kini muncul konfirmasi "Hapus lotcode ...?" (Tidak / Ya, hapus). Escape menutupnya tanpa menghapus. Saat konfirmasi disetujui, lot dicek ulang: bila ternyata sudah dipakai di rak, tidak dihapus.
4. **Qty yang diketik hilang diam-diam bila lot kosong.** Kini ditolak dengan pesan "Isi lotcode dulu. Qty hanya untuk rak yang terisi."
5. **Garis pemisah merah di antara hampir semua baris untuk IDRak bebas.** Pengelompokan memakai teks sebelum tanda `-` hanya bila ID memang mengandung `-`. ID tanpa `-` (misalnya `RAK1`) dianggap satu kelompok.
6. **Validasi Qty.** Qty harus angka bulat 0 sampai 12 digit. `-5`, `2.5`, `1e3`, dan huruf ditolak dengan pesan. `007` disimpan sebagai `7`. Qty kosong tetap boleh. Baris lama yang Qty-nya tidak diubah tidak diperiksa ulang, sehingga baris dengan Qty lama seperti `2.5` tetap bisa disimpan.

**Perlu diketahui**

- Karena saran kini terbuka saat kolom diketuk, form Tambah baris langsung menampilkan daftar IDRak begitu dibuka (kolom IDRak otomatis terfokus). Ketuk judul atau area kosong untuk menutupnya.
- `sw.js`: `VERSION` dinaikkan dari `v5` ke `v6`.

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

Hasil pemeriksaan pada 2026-12-19. Poin 1 sampai 3 terbukti saat diuji. Poin 4 sampai 7 berasal dari pembacaan kode dan belum diuji di perangkat.

1. **Scrim form rak tidak menutup form** (form lotcode dan riwayat menutup). Perilakunya tidak konsisten.
2. **Mode edit selalu menulis ulang rak ke antrean sinkronisasi** walau tidak ada yang berubah, sehingga `updated_at` ikut berubah.
3. **Baris lama tanpa ID tidak bisa diberi ID**, karena form ubah tidak punya kolom IDRak.
4. **Screenshot data bisa gagal diam-diam di iPhone bila barisnya sangat banyak.** Dengan 160 baris, kanvasnya 22,5 juta piksel, di atas batas iOS Safari versi lama (16,7 juta). Bila gagal, tidak ada pesan karena hasil `toBlob` yang kosong diabaikan.
5. **Batas panjang pesan WhatsApp belum diverifikasi.** `WA_MAX` (8000 karakter ter-encode) adalah perkiraan hati-hati. Bila ternyata WhatsApp menolak pesan yang lebih pendek, turunkan nilainya.
6. **Service worker menyimpan halaman navigasi apa pun**, termasuk halaman error, karena tidak memeriksa `r.ok`.
7. **Perangkat lain bisa stuck di "Gagal sinkron"** bila rak terakhir dihapus di satu perangkat. Penjagaan `server kosong` di `pull()` menolak data kosong dari server.
