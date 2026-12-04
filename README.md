# InclusiveCareer

InclusiveCareer adalah aplikasi Flutter untuk membantu pencari kerja penyandang disabilitas menemukan lowongan, menilai aksesibilitas tempat kerja, menyimpan lamaran, dan memahami proses rekrutmen. Aplikasi ini juga menyediakan dashboard terpisah untuk pemberi kerja.

Nama produk yang digunakan di UI, Android, Web, logo, dan launcher adalah **InclusiveCareer**.

## Ringkasan fitur

### Pencari kerja

- Pencarian lowongan berdasarkan kata kunci, fasilitas aksesibilitas, jenis disabilitas, cara kerja, kontrak, pendidikan, pengalaman, gaji minimum, akses kursi roda, rute bebas tangga, transportasi umum, dan status verifikasi.
- Pencarian suara menggunakan layanan pengenalan suara perangkat.
- Penyimpanan lowongan dan filter pencarian di perangkat.
- Detail lowongan berisi deskripsi, tugas, lingkungan kerja, aktivitas fisik, jadwal, gaji, syarat, tahapan rekrutmen, bentuk tes, fasilitas, dan informasi lokasi.
- Penilaian kecocokan profil dengan pemisahan yang jelas antara informasi yang belum diketahui dan fasilitas yang diketahui tidak tersedia.
- Peta lokasi kerja berbasis OpenStreetMap serta tautan rute Google Maps.
- Laporan akses lokasi dengan catatan dan foto yang disimpan lokal.
- Ulasan perusahaan dan survei anonim.
- Formulir lamaran dan unggah CV PDF/DOC/DOCX maksimal 2 MB. Lamaran masih berupa draf lokal dan belum dikirim ke perusahaan.
- Pengaturan profil pribadi, keahlian, pengalaman, CV default, dan kebutuhan aksesibilitas.
- FAB **Tanya AI** di halaman pencarian dan tombol **Tanya dengan AI** di detail lowongan.
- Haptic feedback dan Text-to-Speech pada interaksi penting.

### Pemberi kerja

- Autentikasi dummy berbasis peran di halaman awal aplikasi.
- Dashboard ringkasan lowongan, lamaran, kandidat, dan kelengkapan profil inklusi.
- Pembuatan draft lowongan baru selama sesi berjalan.
- Daftar dan detail kandidat.
- Aksi demo untuk menjadwalkan wawancara.
- Profil perusahaan dan editor nama perusahaan.
- Notifikasi demo dan logout.
- Pengaturan aksesibilitas, haptic feedback, dan Text-to-Speech yang sama dengan area pencari kerja.

Kredensial dummy pemberi kerja:

```text
Email    : employer@example.com
Password : employer123
```

### Bahasa dan branding

- Bahasa yang tersedia: **Bahasa Indonesia** dan **English**.
- Pilihan bahasa tersedia di **Pengaturan → Bahasa / Language**.
- Pilihan bahasa disimpan di perangkat dan memengaruhi locale aplikasi serta label navigasi utama.
- Logo berasal dari `assets/images/logo.jpg` dan digunakan pada halaman autentikasi, dashboard, Android launcher, favicon, dan ikon Web PWA.

## AI

Halaman AI berada di `lib/screens/ai_chat_page.dart`.

- Tanpa API key, aplikasi memakai respons demo lokal.
- Dengan API key, aplikasi mengirim percakapan ke Gemini REST API menggunakan model `gemini-2.5-flash`.
- API key disimpan lokal dengan key `ai.apiKey` melalui `SharedPreferences`.
- Konteks judul dan perusahaan diteruskan saat AI dibuka dari detail lowongan.
- Respons dapat dibacakan melalui Text-to-Speech.

API key dapat dimasukkan melalui ikon kunci di halaman **Tanya AI**. Untuk produksi, jangan menyimpan API key provider langsung di aplikasi mobile atau Web. Gunakan backend proxy atau secret manager karena API key pada aplikasi klien dapat diekstrak.

## Arsitektur proyek

```text
lib/
├── main.dart                         Inisialisasi SharedPreferences, Provider, dan repository
├── app.dart                          MaterialApp, locale, tema, dan entry point autentikasi
├── config/
│   └── supabase_config.dart           Konfigurasi Supabase dari dart-define
├── data/
│   ├── job_repository.dart            Kontrak sumber data lowongan
│   ├── sample_jobs.dart               Data contoh lokal
│   └── supabase_job_repository.dart   Implementasi pembacaan dari Supabase
├── models/                            Model domain dan serialisasi JSON
├── screens/
│   ├── auth_entry_page.dart           Pemilihan peran di halaman awal
│   ├── employer_auth_page.dart        Login dummy pemberi kerja
│   ├── employer_dashboard_page.dart   Dashboard pemberi kerja
│   ├── ai_chat_page.dart              Chat AI dan pengaturan API key
│   ├── home_shell.dart                Navigasi pencari kerja
│   ├── job_search_page.dart           Pencarian lowongan dan FAB AI
│   ├── job_detail_page.dart            Detail lowongan dan diskusi AI
│   └── ...                            Halaman lamaran, lokasi, ulasan, profil, dan setting
├── state/
│   ├── accessibility_controller.dart  Preferensi aksesibilitas
│   ├── job_catalog.dart               Daftar lowongan dan status pemuatan
│   ├── language_controller.dart       Bahasa aplikasi yang tersimpan lokal
│   └── user_data_controller.dart      Data pengguna dan lamaran lokal
├── theme/
│   └── app_theme.dart                 Tema Material 3 dan palet InclusiveCareer
├── utils/
│   └── accessibility_feedback.dart    Haptic feedback dan Text-to-Speech
└── widgets/                           Komponen kartu, peta, dialog, dan pesan
```

## Skema data domain

### `Job`

Objek lowongan utama. Field wajib:

| Field | Tipe | Keterangan |
|---|---|---|
| `id` | `String` | ID unik lowongan |
| `title` | `String` | Judul posisi |
| `company` | `String` | Nama perusahaan |
| `location` | `String` | Ringkasan lokasi |
| `employmentType` | `String` | Jenis kontrak |
| `salaryText` | `String` | Informasi gaji yang ditampilkan |
| `description` | `String` | Deskripsi pekerjaan |
| `requirements` | `List<String>` | Syarat wajib |
| `facilities` | `Set<Facility>` | Fasilitas inklusif |
| `accessibilityNote` | `String` | Catatan aksesibilitas |

Field tambahan:

```json
{
  "workArrangement": "remote | hybrid | onSite",
  "dailyTasks": ["..."],
  "workEnvironment": ["..."],
  "physicalActivity": "...",
  "liftingRequirement": "...",
  "scheduleText": "...",
  "educationRequirement": "...",
  "experienceRequirement": "...",
  "preferredRequirements": ["..."],
  "recruitmentStages": ["..."],
  "assessmentFormat": "...",
  "minimumSalaryRupiah": 5000000,
  "supportedDisabilities": ["physical", "visual"],
  "unsupportedDisabilities": [],
  "unavailableFacilities": [],
  "locationAccess": {},
  "companyProfile": {},
  "postedAt": "2026-01-01T00:00:00.000Z"
}
```

### `LocationAccess`

Informasi lokasi kerja dan akses fisik:

```json
{
  "address": "Alamat kantor",
  "mapQuery": "Jakarta",
  "entranceDescription": "Pintu masuk lantai dasar",
  "accessibleFeatures": ["Jalur landai", "Lift"],
  "transportOptions": ["TransJakarta"],
  "travelNotes": ["Masuk dari pintu utara"],
  "wheelchairFriendly": true,
  "stairsFree": true,
  "nearbyTransitDistanceMeters": 450,
  "latitude": -6.2,
  "longitude": 106.8,
  "verificationStatus": "verified",
  "lastVerified": "2026-01-01T00:00:00.000Z"
}
```

`verificationStatus` dapat bernilai `verified`, `communityReported`, atau `notVerified`. Nilai `null` pada kondisi akses berarti informasinya belum diketahui, bukan berarti akses tersedia.

### `CompanyProfile` dan `CompanyReview`

`CompanyProfile` menyimpan nama, deskripsi, kebijakan inklusi, kontak rekrutmen, status verifikasi, tanggal tinjauan aksesibilitas, dan daftar ulasan. `CompanyReview` menyimpan tipe pemberi ulasan, rating umum, rating aksesibilitas, rating rekrutmen, rekomendasi, komentar, kebutuhan yang didukung, dan jawaban survei per kategori.

### `JobApplication`

Lamaran lokal memiliki field:

```json
{
  "jobId": "job-001",
  "jobTitle": "Customer Service Online",
  "company": "PT Sinar Komunikasi Digital",
  "applicantName": "Nama pelamar",
  "email": "pelamar@example.com",
  "message": "Pesan lamaran",
  "accommodationNeeds": "Kebutuhan akomodasi opsional",
  "cvFileName": "cv.pdf",
  "cvStorageReference": "referensi-penyimpanan-lokal",
  "submittedAt": "2026-01-01T00:00:00.000Z"
}
```

### `SavedJobSearch`

Menyimpan kata kunci, fasilitas, jenis disabilitas, cara kerja, kontrak, filter gaji, pendidikan, pengalaman, verifikasi, kecocokan profil, akses kursi roda, rute bebas tangga, dan jarak transportasi umum.

### `LocationReport`

Laporan lokal menyimpan `jobId`, status ramah kursi roda, status bebas tangga, fasilitas yang ditemukan, foto berdasarkan area, komentar, dan waktu laporan. Laporan belum dikirim ke server.

## Penyimpanan lokal

`UserDataController` memakai `SharedPreferences` dengan key berikut:

| Key | Isi |
|---|---|
| `userData.savedJobIds` | ID lowongan tersimpan |
| `userData.applications` | Array JSON lamaran lokal |
| `userData.profileDisabilities` | Nama enum kebutuhan aksesibilitas |
| `userData.profileFacilities` | Nama enum fasilitas |
| `userData.companyReviews` | Array JSON ulasan lokal |
| `userData.savedJobSearch` | JSON satu filter pencarian tersimpan |
| `userData.locationReports` | Array JSON laporan lokasi |
| `userData.travelOrigin` | Titik awal perjalanan |
| `userData.userProfile` | JSON profil pengguna |
| `accessibility.*` | Preferensi tampilan, haptic, TTS, dan kecepatan bicara |
| `app.language` | `indonesian` atau `english` |
| `ai.apiKey` | API key AI yang dimasukkan pengguna |

CV dan foto laporan memakai penyimpanan file lokal melalui utilitas platform. Data lokal tidak tersinkronisasi antarperangkat.

## Supabase opsional

Tanpa konfigurasi Supabase, aplikasi memakai `SampleJobRepository` dan data contoh lokal. Jika kedua environment variable berikut diisi, aplikasi menggunakan `SupabaseJobRepository`:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Jalankan dengan:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

Jangan mengisi hanya salah satu variable. Aplikasi akan berhenti dengan error konfigurasi jika konfigurasi parsial terdeteksi. Jangan gunakan `service_role` atau secret key di aplikasi Flutter.

### Skema tabel `public.jobs`

Migrasi berada di `supabase/migrations/20261202000000_create_jobs.sql`.

```sql
create table public.jobs (
  id text primary key,
  is_published boolean not null default false,
  published_at timestamptz not null default now(),
  job_data jsonb not null
);
```

Aturan database:

- `job_data` wajib berupa JSON object.
- `job_data.id` harus sama dengan `id` tabel.
- Row Level Security aktif.
- `anon` dan `authenticated` hanya mendapat izin `select`.
- Client hanya dapat membaca baris dengan `is_published = true`.
- Insert, update, dan delete harus dilakukan melalui Dashboard Supabase atau server tepercaya.

Contoh insert setelah migrasi:

```sql
insert into public.jobs (id, is_published, job_data)
values (
  'job-001',
  true,
  '{
    "id": "job-001",
    "title": "Customer Service Online",
    "company": "PT Sinar Komunikasi Digital",
    "location": "Remote (seluruh Indonesia)",
    "employmentType": "Penuh waktu",
    "salaryText": "Rp5.000.000–Rp6.500.000 per bulan",
    "description": "Membantu pelanggan melalui kanal digital.",
    "requirements": ["Komunikasi tertulis yang baik."],
    "facilities": ["remoteWork", "writtenCommunication"],
    "accessibilityNote": "Akomodasi dapat dibicarakan.",
    "workArrangement": "remote",
    "locationAccess": {
      "address": "Remote",
      "mapQuery": ""
    }
  }'::jsonb
);
```

Untuk objek yang lengkap, ikuti field pada model `Job.toJson()` dan model nested `LocationAccess`, `CompanyProfile`, serta `CompanyReview`.

## Menjalankan aplikasi

Persyaratan: Flutter SDK dengan Dart SDK sesuai batasan pada `pubspec.yaml`.

```powershell
flutter pub get
flutter run
```

Pemeriksaan lokal:

```powershell
flutter analyze
flutter test
```

## Batasan saat ini

- Autentikasi pencari kerja dan pemberi kerja masih dummy dan belum memakai backend.
- Dashboard pemberi kerja memakai data demo dalam memori; perubahan belum tersimpan ke Supabase.
- Lamaran, CV, ulasan, laporan lokasi, dan survei belum dikirim ke server.
- API key AI disimpan lokal untuk prototipe. Produksi membutuhkan backend proxy.
- Bahasa English tersedia pada locale aplikasi dan navigasi utama; sebagian konten domain yang masih berupa string langsung di halaman tetap berbahasa Indonesia dan perlu diinventarisasi jika ingin terjemahan penuh.
- Data contoh lowongan, perusahaan, dan ulasan bersifat fiktif.
- Ubin peta memakai OpenStreetMap publik untuk prototipe. Ikuti kebijakan penggunaan ubin sebelum produksi.
- Rute Google Maps tidak menjamin rute bebas tangga atau aksesibel.
- Pencarian suara memerlukan izin mikrofon dan mengikuti kemampuan platform perangkat.
- Informasi aksesibilitas yang kosong ditampilkan sebagai belum diketahui dan tidak boleh dianggap sudah terverifikasi.
