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
- Petunjuk lokasi, pilihan rute Google Maps, jarak transportasi umum, dan status
  verifikasi aksesibilitas. Titik awal perjalanan dapat disimpan dan dipakai
  untuk meminta estimasi jarak/rute di Google Maps.
- Formulir laporan akses lokasi dengan pilihan kondisi akses, catatan, dan foto
  pintu masuk, lobi, lift, toilet, atau parkir yang disimpan di perangkat.
- Ulasan anonim dengan jawaban survei per kategori, ringkasan berdasarkan
  kebutuhan aksesibilitas, pencarian komentar, filter peran/status verifikasi,
  dan urutan waktu.
- Formulir lamaran dengan penyimpanan draf lokal atau pembukaan draf email
  untuk diperiksa dan dikirim sendiri oleh pengguna.
- Pengaturan ukuran teks, kontras, teks tebal, mode gelap, dan pengurangan
  animasi, serta ringkasan lowongan berbahasa sederhana.

## Menjalankan aplikasi

```powershell
flutter pub get
flutter run
```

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
lamaran, laporan lokasi, dan survei tetap disimpan di perangkat; integrasi
autentikasi dan sinkronisasi data tersebut belum tersedia. Belum ada notifikasi
otomatis atau verifikasi ulasan oleh perusahaan. Petunjuk rute membuka Google
Maps, tetapi tidak menjamin rute tersebut bebas tangga atau ramah kursi roda.
Informasi yang belum tersedia ditampilkan sebagai belum diketahui dan tidak
boleh dianggap sebagai aksesibilitas yang sudah terverifikasi.
Pencarian suara memakai layanan pengenalan suara yang tersedia di perangkat;
izin mikrofon diperlukan, dan ketersediaan serta pemrosesan audio mengikuti
platform perangkat. Aplikasi belum menghitung jarak langsung, menyediakan peta
internal, mengirim lamaran/draf email secara otomatis, mengirim laporan akses ke
perusahaan/pengguna lain, atau memverifikasi informasi tempat kerja. Foto
laporan hanya disimpan secara lokal.
