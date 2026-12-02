# InclusiveCareer

InclusiveCareer adalah prototipe Flutter untuk membantu pencari kerja penyandang
disabilitas menilai lowongan, akses tempat kerja, dan pengalaman kandidat lain.

## Fitur

- Pencarian lowongan dengan filter kebutuhan akses, disabilitas, cara kerja,
  jenis kontrak, pendidikan, pengalaman, gaji minimum bulanan, dan kondisi rute.
- Pencarian suara bahasa Indonesia melalui pengenalan suara perangkat.
- Pencarian tersimpan pada perangkat untuk dipakai kembali.
- Detail lowongan yang memisahkan syarat wajib dan tambahan serta menjelaskan
  tugas, lingkungan, aktivitas fisik, jadwal, fasilitas, dan kebutuhan yang
  belum diketahui, termasuk tahapan rekrutmen dan bentuk tes.
- Penilaian kecocokan dengan alasan, termasuk pembeda antara kondisi yang
  diketahui tidak tersedia dan informasi yang belum dicantumkan.
- Peta lokasi interaktif berbasis OpenStreetMap, pilihan rute Google Maps,
  jarak transportasi umum, dan status verifikasi aksesibilitas. Bila koordinat
  tepat belum tersedia, peta hanya menunjukkan area perkiraan kota.
- Profil aksesibilitas dipilih melalui dialog dan langsung dipakai sebagai
  filter pencarian lowongan.
- Formulir laporan akses lokasi dengan pilihan kondisi akses, catatan, dan foto
  pintu masuk, lobi, lift, toilet, atau parkir yang disimpan di perangkat.
- Ulasan anonim dengan jawaban survei per kategori, ringkasan berdasarkan
  kebutuhan aksesibilitas, pencarian komentar, filter peran/status verifikasi,
  dan urutan waktu.
- Formulir lamaran langsung dengan unggah CV PDF/DOC/DOCX (maksimal 2 MB),
  disimpan di perangkat bersama data lamaran.
- Pengaturan ukuran teks, kontras, teks tebal, mode gelap, dan pengurangan
  animasi, serta ringkasan lowongan berbahasa sederhana.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter run
```

## Deploy otomatis ke Vercel

Workflow GitHub Actions di `.github/workflows/deploy-vercel.yml` membangun
Flutter Web dan melakukan production deploy ke Vercel setiap ada push ke branch
`main`. Workflow ini juga dapat dijalankan manual dari tab **Actions** di GitHub.

1. Pasang Vercel CLI (`npm install --global vercel`), lalu dari folder proyek
   jalankan `vercel link` dan pilih proyek Vercel yang sudah dibuat. Baca
   `orgId` dan `projectId` dari `.vercel/project.json`.
2. Buat token di pengaturan akun Vercel.
3. Di repository GitHub, buka **Settings > Secrets and variables > Actions**,
   lalu tambahkan repository secrets berikut:
   - `VERCEL_TOKEN`: token dari akun Vercel.
   - `VERCEL_ORG_ID`: nilai `orgId`.
   - `VERCEL_PROJECT_ID`: nilai `projectId`.
4. Commit dan push perubahan ke `main`. Status build/deploy dapat dilihat di
   tab **Actions**.

Workflow membangun aplikasi di GitHub Actions dan mengirim hasil statis ke
Vercel, jadi Flutter SDK tidak perlu dipasang di Vercel dan build command di
pengaturan Vercel tidak perlu diubah. Jangan commit token atau file `.vercel`
ke repository.

## Supabase (opsional)

Tanpa konfigurasi, aplikasi memakai data contoh lokal. Untuk membaca lowongan
dari Supabase:

1. Terapkan `supabase/migrations/20261202000000_create_jobs.sql` melalui SQL
   Editor Supabase atau Supabase CLI.
2. Jalankan aplikasi dengan URL proyek dan publishable key:

```powershell
flutter run --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

Masukkan baris ke `public.jobs` dengan `job_data` berisi objek JSON lowongan
sesuai model aplikasi dan `is_published = true`. Client hanya memiliki izin
membaca lowongan terbit; tulis/pengelolaan data lowongan dilakukan melalui
Dashboard atau server tepercaya. Jangan gunakan `service_role` atau secret key
di aplikasi Flutter.

Jalankan pengujian dan pemeriksaan statis dengan:

```powershell
flutter test
flutter analyze
```

## Batasan

Lowongan lokal dan ulasan contoh bersifat fiktif. Profil, pencarian tersimpan,
lamaran, CV, laporan lokasi, dan survei tetap disimpan di perangkat; integrasi
autentikasi dan sinkronisasi lamaran belum tersedia. Pengajuan dalam aplikasi
belum diterima perusahaan sampai layanan backend terhubung. Belum ada notifikasi
otomatis atau verifikasi ulasan oleh perusahaan. Peta memakai ubin
OpenStreetMap; lokasi kantor hanya akurat jika koordinat disediakan. Server ubin
publik dipakai untuk prototipe; untuk penggunaan produksi, pilih penyedia ubin
yang sesuai kebijakan dan skala penggunaan. Petunjuk rute Google Maps tidak
menjamin rute bebas tangga atau ramah kursi roda.
Informasi yang belum tersedia ditampilkan sebagai belum diketahui dan tidak
boleh dianggap sebagai aksesibilitas yang sudah terverifikasi.
Pencarian suara memakai layanan pengenalan suara yang tersedia di perangkat;
izin mikrofon diperlukan, dan ketersediaan serta pemrosesan audio mengikuti
platform perangkat. Aplikasi belum menghitung jarak langsung, mengirim lamaran
atau CV ke perusahaan, mengirim laporan akses ke perusahaan/pengguna lain, atau
memverifikasi informasi tempat kerja. Foto laporan hanya disimpan secara lokal.
