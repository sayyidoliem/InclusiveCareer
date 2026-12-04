# InclusiveCareer

> **Cari kerja yang bisa dijangkau dan dijalani.**

InclusiveCareer adalah aplikasi Flutter yang menilai kelayakan pekerjaan bagi penyandang disabilitas berdasarkan **skill & preferensi**, **tuntutan kerja**, **akomodasi**, dan **akses kantor**. Platform ini membantu pencari kerja membuat keputusan berbasis bukti sebelum melamar, sekaligus membantu perusahaan menyusun lowongan yang lebih inklusif dan tepat sasaran.

**Subtema**: Inclusive Economic Transformation  
**Tim**: terserah apa aja yg penting lolos  
**Live Demo**: https://inclusivecareer.vercel.app/

---

## Problem Statement

### Akses kerja disabilitas masih tidak setara

<cite index="1-3,1-4,1-9">Di Indonesia, 17 juta penyandang disabilitas berada dalam rentang usia produktif, namun hanya 45% yang bekerja. Sebanyak 72-85% fasilitas publik dan gedung perkantoran tidak memiliki fasilitas yang akomodatif dan inklusif, sehingga tidak ramah bagi penyandang disabilitas.</cite>

### <cite index="1-5,1-6,1-7">Mengapa job board dan platform inklusif saat ini belum cukup?</cite>

- <cite index="1-6">Hanya berfokus pada CV: mencocokkan jabatan, skill, dan gaji, tanpa menjelaskan tuntutan fisik/sensorik dalam pekerjaan</cite>
- <cite index="1-7">Tidak mencantumkan akomodasi atau fasilitas yang aksesibel</cite>
- Informasi akses kantor dan rute komuter tidak tersedia atau tidak terverifikasi
- Pelamar sering ditolak di tahap akhir karena hambatan lingkungan yang sebenarnya bisa diakomodasi

---

## Solution Overview

### <cite index="1-11">InclusiveCareer menilai kelayakan pekerjaan</cite>

**<cite index="1-11">Skill & preferensi + Tuntutan kerja + Akomodasi + Akses kantor</cite>**  
= Hasil rekomendasi kelayakan pekerjaan bagi para penyandang disabilitas

### Alur utama

#### <cite index="1-13,1-14">1. Tampilan lowongan pekerjaan</cite>

- <cite index="1-13">Website/app menampilkan list lowongan pekerjaan yang tersedia</cite>
- <cite index="1-14">Pelamar kerja dapat mencari lowongan berdasarkan filter yang tersedia</cite>
- Filter mencakup: kebutuhan aksesibilitas, jenis disabilitas, cara kerja (remote/hybrid/onsite), tipe kontrak, pendidikan, pengalaman, gaji minimum, akses kursi roda, rute bebas tangga, jarak transportasi umum

#### <cite index="1-16">2. Nilai kelayakan</cite>

- <cite index="1-16">Pelamar dapat melihat deskripsi pekerjaan lengkap: tugas harian, lingkungan kerja, aktivitas fisik, jadwal, akomodasi, tahapan rekrutmen, bentuk tes</cite>
- <cite index="1-16">Sistem memberikan rekomendasi lowongan berdasarkan biodata pengguna pada bagian profil</cite>
- Skoring kecocokan berdasarkan enam dimensi: skill, preferensi, tuntutan kerja, akomodasi, akses kantor, dan verifikasi komunitas
- Pembedaan transparan antara fasilitas yang **belum diketahui** dan yang **diketahui tidak tersedia**

#### <cite index="1-18,1-19">3. Lamar Langsung</cite>

- <cite index="1-18">Pelamar dapat melamar langsung dengan mengisi data diri serta mengunggah CV mereka</cite>
- <cite index="1-19">Lamaran akan otomatis terkirim kepada perusahaan</cite> _(saat ini lamaran tersimpan lokal; integrasi backend untuk pengiriman sedang dikembangkan)_

### Fitur tambahan

- **AI Assistant**: Tanya AI tentang lowongan, proses rekrutmen, atau akomodasi yang tersedia
- **Peta akses lokasi**: Berbasis OpenStreetMap dengan tautan rute Google Maps dan informasi transportasi umum
- **Laporan akses komunitas**: Pengguna dapat melaporkan kondisi akses kantor dengan foto dan catatan
- **Ulasan perusahaan**: Survei anonim pengalaman kandidat tentang aksesibilitas rekrutmen dan tempat kerja
- **Dashboard pemberi kerja**: Kelola lowongan, kandidat, profil inklusi, dan audit kesiapan kantor
- **Aksesibilitas penuh**: Mode gelap, ukuran teks, kontras tinggi, haptic feedback, Text-to-Speech, dukungan pembaca layar

---

## Technical Architecture

### <cite index="1-22,1-23,1-24">Komponen sistem</cite>

| Komponen | Teknologi | Keterangan |
|----------|-----------|------------|
| <cite index="1-22">**Multi-platform aksesibel**</cite> | <cite index="1-22">Flutter Mobile + Web</cite> | Aplikasi native Android, iOS, dan Web PWA dengan UI yang accessible |
| <cite index="1-22">**Backend API**</cite> | <cite index="1-22">Supabase API</cite> | REST API untuk lowongan, autentikasi, dan data perusahaan |
| <cite index="1-23">**Database**</cite> | <cite index="1-23">Supabase, SQLite</cite> | PostgreSQL untuk backend, SQLite lokal untuk data offline |
| <cite index="1-22">**Lapisan analisis**</cite> | <cite index="1-22">Constraint engine deterministik</cite> | <cite index="1-22">Skoring enam dimensi, ekstraksi tuntutan kerja, penjelasan</cite> |
| <cite index="1-23">**Adapter peta**</cite> | <cite index="1-23">Google Maps atau Mapbox</cite> | <cite index="1-23">Rute simulasi di MVP, dengan alternatif teks</cite> |
| <cite index="1-24">**LLM terstruktur**</cite> | Gemini API | <cite index="1-24">Output JSON divalidasi skema; kalimat diskriminatif ditolak</cite> |

### Arsitektur data

```text
lib/
├── main.dart                         Inisialisasi SharedPreferences, Provider, repository
├── app.dart                          MaterialApp, locale, tema, entry point autentikasi
├── config/
│   └── supabase_config.dart          Konfigurasi Supabase dari dart-define
├── data/
│   ├── job_repository.dart           Kontrak sumber data lowongan
│   ├── sample_jobs.dart              Data contoh lokal
│   └── supabase_job_repository.dart  Implementasi pembacaan dari Supabase
├── models/                           Model domain dan serialisasi JSON
│   ├── job.dart                      Lowongan dengan field aksesibilitas
│   ├── location_access.dart          Akses kantor dan transportasi
│   ├── company.dart                  Profil perusahaan dan ulasan
│   ├── job_application.dart          Lamaran lokal
│   ├── saved_job_search.dart         Filter pencarian tersimpan
│   └── location_report.dart          Laporan akses komunitas
├── screens/                          Halaman UI
│   ├── auth_entry_page.dart          Pemilihan peran (pencari kerja/pemberi kerja)
│   ├── employer_dashboard_page.dart  Dashboard pemberi kerja
│   ├── ai_chat_page.dart             Chat AI dengan konteks lowongan
│   ├── job_search_page.dart          Pencarian dan filter lowongan
│   ├── job_detail_page.dart          Detail lowongan dan skor kecocokan
│   └── accessibility_settings_page.dart  Pengaturan aksesibilitas
├── state/                            State management (Provider)
│   ├── accessibility_controller.dart Preferensi aksesibilitas
│   ├── job_catalog.dart              Daftar lowongan dan status loading
│   ├── language_controller.dart      Pilihan bahasa (ID/EN)
│   └── user_data_controller.dart     Data pengguna dan lamaran lokal
├── theme/
│   └── app_theme.dart                Tema Material 3 inklusif
├── utils/
│   └── accessibility_feedback.dart   Haptic feedback dan TTS
└── widgets/                          Komponen reusable
```

---

## Impact & Relevance

### <cite index="1-26,1-27,1-28">Bagi Pencari Kerja</cite>

- <cite index="1-26">**Keputusan berbasis bukti**: Mengetahui tuntutan fisik/sensorik nyata & rute komuter sebelum melamar</cite>
- <cite index="1-27">**Bebas stigma diagnosis**: Peluang kerja tidak dibatasi label medis; opsi modifikasi/akomodasi ditampilkan transparan</cite>
- <cite index="1-28">**Efisiensi waktu & energi**: Menghindari penolakan di tahap akhir akibat tangga kantor atau trotoar tidak aksesibel</cite>

### <cite index="1-31,1-32,1-33">Bagi Perusahaan</cite>

- <cite index="1-31">**Panduan akomodasi spesifik**: Mengetahui penyesuaian berbiaya rendah (screen reader, pembagian kanal, hybrid) per posisi</cite>
- <cite index="1-32">**Audit kesiapan kantor**: Memetakan gap fasilitas fisik secara terstruktur</cite>
- <cite index="1-33">**Lowongan lebih tepat sasaran**: Mengurangi mis-hire karena ekspektasi yang tidak terpenuhi</cite>

### <cite index="1-29,1-30">Relevansi dengan tema: Economic Resilience</cite>

<cite index="1-29">Ketahanan ekonomi (Economic Resilience) hanya tercapai jika 17+ juta penyandang disabilitas usia produktif dapat berpartisipasi secara setara dan berkelanjutan.</cite> <cite index="1-30">Dengan mengubah hambatan lingkungan dan informasi menjadi data yang dapat diverifikasi dan diakomodasi, InclusiveCareer memperkuat ketahanan tenaga kerja sekaligus ekosistem bisnis inklusif.</cite>

---

## Tim

### <cite index="1-35">Peran anggota</cite>

| Nama | Peran |
|------|-------|
| <cite index="1-35">**Sayyid Muhammad Muslim As'ad Sunarko**</cite> | <cite index="1-35">Lead, Hacker, Hustler</cite> |
| <cite index="1-35">**Benard Dimitri Tasidjawa**</cite> | <cite index="1-35">Hacker</cite> |
| <cite index="1-35">**Jessica Ganda**</cite> | <cite index="1-35">Hustler, Hipster</cite> |

---

## Menjalankan Aplikasi

### Persyaratan

- Flutter SDK 3.5.0 atau lebih baru
- Dart SDK sesuai batasan pada `pubspec.yaml`

### Setup lokal

```powershell
flutter pub get
flutter run
```

Aplikasi akan berjalan dengan data contoh lokal. Untuk integrasi Supabase:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

### Testing

```powershell
flutter test
flutter analyze
```

Semua 32 test harus lulus sebelum deployment.

### Deploy ke Vercel

Workflow GitHub Actions di `.github/workflows/deploy-vercel.yml` melakukan build Flutter Web dan production deploy ke Vercel setiap push ke `main`.

**Setup secrets** di GitHub repository:

1. `VERCEL_TOKEN`: Token dari akun Vercel
2. `VERCEL_ORG_ID`: Dari `.vercel/project.json`
3. `VERCEL_PROJECT_ID`: Dari `.vercel/project.json`

Aplikasi sudah live di: **https://inclusivecareer.vercel.app/**

---

## Skema Data Domain

### Model `Job`

Objek lowongan dengan field aksesibilitas lengkap:

| Field | Tipe | Keterangan |
|-------|------|------------|
| `id` | `String` | ID unik lowongan |
| `title` | `String` | Judul posisi |
| `company` | `String` | Nama perusahaan |
| `location` | `String` | Ringkasan lokasi |
| `employmentType` | `String` | Jenis kontrak (Penuh waktu, Paruh waktu, Kontrak) |
| `workArrangement` | `String` | `remote`, `hybrid`, atau `onSite` |
| `salaryText` | `String` | Informasi gaji yang ditampilkan |
| `minimumSalaryRupiah` | `int?` | Gaji minimum numerik untuk filter |
| `description` | `String` | Deskripsi pekerjaan |
| `dailyTasks` | `List<String>` | Tugas harian |
| `workEnvironment` | `List<String>` | Lingkungan kerja (misalnya: "Ruang terbuka", "Cahaya redup") |
| `physicalActivity` | `String` | Aktivitas fisik yang dibutuhkan |
| `liftingRequirement` | `String` | Kebutuhan angkat beban |
| `scheduleText` | `String` | Jadwal kerja |
| `requirements` | `List<String>` | Syarat wajib |
| `preferredRequirements` | `List<String>` | Syarat tambahan (opsional) |
| `educationRequirement` | `String` | Pendidikan minimal |
| `experienceRequirement` | `String` | Pengalaman minimal |
| `recruitmentStages` | `List<String>` | Tahapan rekrutmen |
| `assessmentFormat` | `String` | Bentuk tes dan akomodasi yang tersedia |
| `facilities` | `Set<Facility>` | Fasilitas inklusif yang tersedia |
| `unavailableFacilities` | `Set<Facility>` | Fasilitas yang diketahui tidak tersedia |
| `supportedDisabilities` | `Set<DisabilityType>` | Jenis disabilitas yang didukung |
| `unsupportedDisabilities` | `Set<DisabilityType>` | Jenis disabilitas yang tidak dapat didukung |
| `accessibilityNote` | `String` | Catatan aksesibilitas tambahan |
| `locationAccess` | `LocationAccess?` | Informasi akses kantor |
| `companyProfile` | `CompanyProfile?` | Profil perusahaan dan ulasan |
| `postedAt` | `DateTime` | Waktu posting lowongan |

### Model `LocationAccess`

Informasi akses kantor dan transportasi:

| Field | Tipe | Keterangan |
|-------|------|------------|
| `address` | `String` | Alamat lengkap kantor |
| `mapQuery` | `String` | Query untuk peta (nama kota/landmark) |
| `latitude` | `double?` | Koordinat lintang |
| `longitude` | `double?` | Koordinat bujur |
| `entranceDescription` | `String` | Deskripsi pintu masuk |
| `accessibleFeatures` | `List<String>` | Fitur aksesibel (misalnya: "Jalur landai", "Lift") |
| `transportOptions` | `List<String>` | Opsi transportasi umum |
| `travelNotes` | `List<String>` | Catatan perjalanan |
| `wheelchairFriendly` | `bool?` | Ramah kursi roda (`null` = belum diketahui) |
| `stairsFree` | `bool?` | Bebas tangga (`null` = belum diketahui) |
| `nearbyTransitDistanceMeters` | `int?` | Jarak ke transportasi umum (meter) |
| `verificationStatus` | `VerificationStatus` | `verified`, `communityReported`, atau `notVerified` |
| `lastVerified` | `DateTime?` | Tanggal verifikasi terakhir |

### Model `CompanyProfile` dan `CompanyReview`

`CompanyProfile` menyimpan:
- `name`: Nama perusahaan
- `about`: Deskripsi perusahaan
- `inclusivePolicy`: Kebijakan inklusi
- `recruitmentContact`: Kontak rekrutmen
- `reviews`: Array ulasan karyawan/kandidat
- `verified`: Status verifikasi perusahaan
- `lastAccessibilityReview`: Tanggal tinjauan aksesibilitas

`CompanyReview` menyimpan:
- Rating umum, aksesibilitas, dan rekrutmen (1-5)
- Rekomendasi (ya/tidak)
- Komentar anonim
- Survei per kategori: akomodasi, fasilitas, dukungan manajer, penanganan keluhan, keakuratan informasi lowongan

### Model `JobApplication`

Lamaran lokal tersimpan di perangkat:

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

### Penyimpanan Lokal

Data pengguna disimpan di `SharedPreferences`:

| Key | Isi |
|-----|-----|
| `userData.savedJobIds` | ID lowongan tersimpan |
| `userData.applications` | Array JSON lamaran lokal |
| `userData.profileDisabilities` | Nama enum kebutuhan aksesibilitas |
| `userData.profileFacilities` | Nama enum fasilitas |
| `userData.companyReviews` | Array JSON ulasan lokal |
| `userData.savedJobSearch` | JSON satu filter pencarian tersimpan |
| `userData.locationReports` | Array JSON laporan lokasi |
| `userData.travelOrigin` | Titik awal perjalanan |
| `userData.userProfile` | JSON profil pengguna |
| `accessibility.*` | Preferensi tampilan, haptic, TTS |
| `app.language` | `indonesian` atau `english` |
| `ai.apiKey` | API key Gemini (opsional) |

---

## Supabase Backend (Opsional)

Aplikasi dapat berjalan tanpa backend dengan data contoh lokal. Untuk integrasi Supabase:

### Skema tabel `public.jobs`

```sql
create table public.jobs (
  id text primary key,
  is_published boolean not null default false,
  published_at timestamptz not null default now(),
  job_data jsonb not null,
  constraint jobs_data_is_object check (jsonb_typeof(job_data) = 'object'),
  constraint jobs_data_id_matches check (job_data ->> 'id' = id)
);

create index jobs_published_at_idx
  on public.jobs (published_at desc)
  where is_published = true;

alter table public.jobs enable row level security;

create policy "Anyone can read published jobs"
  on public.jobs for select
  to anon, authenticated
  using (is_published = true);
```

**Aturan keamanan**:
- Client hanya dapat membaca lowongan dengan `is_published = true`
- Insert/update/delete hanya melalui Dashboard Supabase atau server backend
- Jangan gunakan `service_role` key di aplikasi Flutter

---

## Fitur Aksesibilitas

- **Mode gelap otomatis** atau manual
- **Ukuran teks** dapat disesuaikan (0.8x - 1.4x)
- **Kontras tinggi** dan **teks tebal**
- **Pengurangan animasi** untuk sensitivitas gerakan
- **Haptic feedback** (otomatis/manual) pada interaksi penting
- **Text-to-Speech** (otomatis/manual) dengan kecepatan bicara dapat diatur
- **Pembaca layar** mendukung label semantik pada semua elemen UI
- **Navigasi keyboard** dan **focus management**
- **Pencarian suara** menggunakan speech-to-text perangkat

---

## AI Assistant

- Tombol **"Tanya AI"** di halaman pencarian
- Tombol **"Tanya dengan AI tentang lowongan ini"** di detail lowongan
- Konteks lowongan otomatis diteruskan ke AI
- Tanpa API key: respons demo lokal
- Dengan API key Gemini: integrasi penuh dengan validasi output terstruktur
- Text-to-Speech untuk membacakan respons AI
- API key tersimpan lokal (untuk produksi gunakan backend proxy)

---

## Bahasa

- **Bahasa Indonesia** (default)
- **English** (tersedia untuk locale aplikasi dan navigasi utama)
- Pilihan tersimpan lokal dan memengaruhi locale sistem
- Konten domain lowongan masih dalam bahasa Indonesia

---

## Batasan Saat Ini

- Autentikasi masih dummy (belum terintegrasi backend)
- Dashboard pemberi kerja memakai data demo dalam memori
- Lamaran, ulasan, dan laporan lokasi belum dikirim ke server
- Peta memakai OpenStreetMap publik (sesuaikan untuk produksi)
- Rute Google Maps tidak menjamin aksesibilitas penuh
- Data contoh lowongan dan perusahaan bersifat fiktif
- Bahasa English belum lengkap pada semua konten domain

---

## Referensi

- <cite index="1-8">Jatmiko (2026)</cite>: Statistik penyandang disabilitas di Indonesia
- Flutter: https://flutter.dev
- Supabase: https://supabase.com
- OpenStreetMap: https://www.openstreetmap.org/copyright
- Google Gemini API: https://ai.google.dev/

---

## Lisensi & Kontribusi

Proyek ini dikembangkan untuk kompetisi **Building Resilience in an Uncertain World**.

**Repository**: https://github.com/sayyidoliem/InclusiveCareer 
**Live Demo**: https://inclusivecareer.vercel.app/

Untuk pertanyaan atau kontribusi, hubungi tim melalui GitHub repository.

---

<cite index="1-35">**Terima kasih · App**: https://inclusivecareer.vercel.app/</cite>
