<p align="center">
  <img src="assets/images/logo.jpg" alt="InclusiveCareer Logo" width="120" />
</p>

# InclusiveCareer

> **Cari kerja yang bisa dijangkau dan dijalani.**

InclusiveCareer adalah aplikasi Flutter yang menilai kelayakan pekerjaan bagi penyandang disabilitas berdasarkan **skill & preferensi**, **tuntutan kerja**, **akomodasi**, dan **akses kantor**. Platform ini membantu pencari kerja membuat keputusan berbasis bukti sebelum melamar, sekaligus membantu perusahaan menyusun lowongan yang lebih inklusif dan tepat sasaran.

**Subtema**: Inclusive Economic Transformation  
**Tim**: terserah apa aja yg penting lolos  
**Live Demo**: https://inclusivecareer.vercel.app/

---

## Problem Statement

### Akses kerja disabilitas masih tidak setara

Di Indonesia, **17 juta** penyandang disabilitas berada dalam rentang usia produktif, namun hanya **45%** yang bekerja. Sebanyak **72-85%** fasilitas publik dan gedung perkantoran tidak memiliki fasilitas yang akomodatif dan inklusif.

### Mengapa job board existing belum cukup?

- **Hanya fokus CV**: mencocokkan jabatan, skill, dan gaji tanpa menjelaskan tuntutan fisik/sensorik dalam pekerjaan
- **Tidak mencantumkan akomodasi** atau fasilitas yang aksesibel
- Informasi akses kantor dan rute komuter tidak tersedia atau tidak terverifikasi
- Pelamar sering ditolak di tahap akhir karena hambatan lingkungan yang sebenarnya bisa diakomodasi

---

## Solution Overview

### InclusiveCareer menilai kelayakan pekerjaan

**Skill & preferensi + Tuntutan kerja + Akomodasi + Akses kantor**  
= Hasil rekomendasi kelayakan pekerjaan bagi para penyandang disabilitas

### Alur utama

#### 1. Tampilan lowongan pekerjaan

- Website/app menampilkan list lowongan pekerjaan yang tersedia
- Pelamar kerja dapat mencari lowongan berdasarkan filter yang tersedia:
  - Kebutuhan aksesibilitas (26 fasilitas inklusif)
  - Jenis disabilitas (7 kategori)
  - Cara kerja (remote/hybrid/onsite)
  - Tipe kontrak, pendidikan, pengalaman
  - Gaji minimum, akses kursi roda, rute bebas tangga
  - Jarak transportasi umum, status verifikasi

#### 2. Nilai kelayakan

- **Deskripsi lengkap**: tugas harian, lingkungan kerja, aktivitas fisik, jadwal, akomodasi, tahapan rekrutmen, bentuk tes
- **Scoring kecocokan**: sistem menghitung compatibility score berdasarkan profil pengguna
- **Pembedaan transparan**: memisahkan informasi yang **belum diketahui** vs yang **diketahui tidak tersedia**
- **Peta akses**: lokasi kantor dengan OpenStreetMap, tautan Google Maps, info transportasi umum

#### 3. Lamar Langsung

- Pelamar dapat melamar langsung dengan mengisi data diri dan mengunggah CV (PDF/DOC/DOCX, max 2 MB)
- CV tersimpan lokal dan dapat digunakan untuk lamaran lain
- _Catatan: lamaran saat ini tersimpan lokal; integrasi backend untuk pengiriman sedang dikembangkan_

### Fitur tambahan

- **AI Assistant**: Tanya AI tentang lowongan, proses rekrutmen, atau akomodasi (powered by Gemini API)
- **Laporan akses komunitas**: Pengguna dapat melaporkan kondisi akses kantor dengan foto dan catatan
- **Ulasan perusahaan**: Survei anonim pengalaman kandidat tentang aksesibilitas rekrutmen dan tempat kerja
- **Dashboard pemberi kerja**: Kelola lowongan, kandidat, profil inklusi, dan audit kesiapan kantor
- **Aksesibilitas penuh**: Mode gelap, ukuran teks, kontras tinggi, haptic feedback, Text-to-Speech, dukungan pembaca layar

---

## Technical Architecture

### Tech Stack

#### Frontend

| Teknologi | Versi | Fungsi |
|-----------|-------|--------|
| **Flutter** | SDK ^3.5.0 | Multi-platform framework (Android, iOS, Web) |
| **Dart** | SDK ^3.12.2 | Programming language |
| **Provider** | ^6.1.5 | State management |
| **Material 3** | - | Design system dengan komponen aksesibel |
| **Google Fonts** | ^6.2.1 | Typography (Poppins & Inter) |

#### Backend & Database

| Teknologi | Fungsi |
|-----------|--------|
| **Supabase** | Backend-as-a-Service (PostgreSQL + REST API) |
| **SQLite** | Local storage fallback |
| **SharedPreferences** | Key-value storage untuk user data |

#### Maps & Location

| Teknologi | Fungsi |
|-----------|--------|
| **flutter_map** | OpenStreetMap rendering |
| **latlong2** | Koordinat geolokasi |
| **url_launcher** | Deep link ke Google Maps |

#### Accessibility

| Teknologi | Fungsi |
|-----------|--------|
| **flutter_tts** | Text-to-Speech engine |
| **speech_to_text** | Voice search |
| **HapticFeedback** | Tactile feedback |

#### AI & HTTP

| Teknologi | Fungsi |
|-----------|--------|
| **http** | REST API client untuk Gemini |
| **Gemini API** | LLM untuk AI assistant (model: gemini-2.5-flash) |

#### File Handling

| Teknologi | Fungsi |
|-----------|--------|
| **file_picker** | CV upload (PDF/DOC/DOCX) |
| **image_picker** | Photo capture untuk laporan akses |
| **path_provider** | Local file system access |

### Arsitektur sistem

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Application                       │
│  (Android, iOS, Web - Material 3 + Accessibility Features)  │
└────────────────┬────────────────────────────────────────────┘
                 │
    ┌────────────┴────────────┐
    │                         │
┌───▼──────────┐    ┌────────▼─────────┐
│   Provider   │    │  SharedPreferences│
│ State Mgmt   │    │   Local Storage   │
└───┬──────────┘    └──────────────────┘
    │
┌───▼─────────────────────────────────────────────────────┐
│              Business Logic Layer                        │
│  • JobFilter: Filter & search lowongan                   │
│  • JobCompatibility: Scoring 6 dimensi kecocokan         │
│  • AccessibilityFeedback: Haptic + TTS controller        │
└───┬─────────────────────────────────────────────────────┘
    │
┌───▼──────────────────────────────┬──────────────────────┐
│                                   │                      │
│  ┌────────────────────────────┐  │  ┌────────────────┐ │
│  │   JobRepository            │  │  │  Gemini API    │ │
│  │  (SampleJobRepository      │  │  │  (AI Chat)     │ │
│  │   atau SupabaseRepository) │  │  └────────────────┘ │
│  └────────────┬───────────────┘  │                      │
│               │                   │                      │
│  ┌────────────▼───────────────┐  │                      │
│  │   Supabase Backend         │  │                      │
│  │   • PostgreSQL (jobs)      │  │                      │
│  │   • Row Level Security     │  │                      │
│  │   • REST API               │  │                      │
│  └────────────────────────────┘  │                      │
└───────────────────────────────────┴──────────────────────┘
```

### Lapisan analisis: Constraint Engine

Sistem penilaian kecocokan lowongan menggunakan **constraint engine deterministik** (bukan ML/AI) di `lib/utils/job_compatibility.dart`:

#### 6 Dimensi Scoring

1. **Fasilitas wajib** (`requiredFacilities`): Fasilitas yang harus tersedia berdasarkan profil user
2. **Fasilitas yang tidak tersedia** (`unavailableFacilities`): Fasilitas yang diketahui tidak ada
3. **Disabilitas yang didukung** (`supportedDisabilities`): Jenis disabilitas yang dapat diakomodasi
4. **Disabilitas yang tidak didukung** (`unsupportedDisabilities`): Jenis disabilitas yang tidak dapat didukung
5. **Verifikasi akses** (`verificationStatus`): Level kepercayaan data akses (verified / communityReported / notVerified)
6. **Cara kerja** (`workArrangement`): Remote/hybrid lebih fleksibel untuk akses fisik

#### Formula Compatibility

```dart
JobCompatibility calculateJobCompatibility(Job job, {
  Set<DisabilityType> disabilities,
  Set<Facility> facilities,
})
```

Output: `JobCompatibility` dengan field:
- `overallMatch`: Enum (excellent/good/partial/poor)
- `matchPercentage`: 0-100
- `reasons`: List penjelasan cocok/tidak cocok
- `missingFacilities`: Fasilitas yang dibutuhkan tapi tidak tersedia
- `unsupportedNeeds`: Kebutuhan yang tidak dapat diakomodasi

**Keunggulan constraint engine**:
- Transparan dan dapat diaudit (bukan black box)
- Penjelasan per dimensi dapat ditampilkan ke user
- Tidak memerlukan training data
- Konsisten dan reproducible

### Model Data Domain

```
Job
├── id, title, company, location
├── employmentType, workArrangement (remote/hybrid/onSite)
├── salaryText, minimumSalaryRupiah
├── description, dailyTasks, workEnvironment
├── physicalActivity, liftingRequirement, scheduleText
├── requirements, preferredRequirements
├── educationRequirement, experienceRequirement
├── recruitmentStages, assessmentFormat
├── facilities (Set<Facility>)              // 26 enum fasilitas
├── unavailableFacilities (Set<Facility>)
├── supportedDisabilities (Set<DisabilityType>)  // 7 kategori
├── unsupportedDisabilities (Set<DisabilityType>)
├── accessibilityNote
├── locationAccess (LocationAccess)
├── companyProfile (CompanyProfile)
└── postedAt

LocationAccess
├── address, mapQuery
├── latitude, longitude
├── entranceDescription
├── accessibleFeatures, transportOptions, travelNotes
├── wheelchairFriendly (bool?)
├── stairsFree (bool?)
├── nearbyTransitDistanceMeters (int?)
├── verificationStatus (verified/communityReported/notVerified)
└── lastVerified

CompanyProfile
├── name, about
├── inclusivePolicy, recruitmentContact
├── verified (bool)
├── lastAccessibilityReview
├── response (dari perusahaan)
└── reviews (List<CompanyReview>)

CompanyReview
├── reviewerType, reviewerLabel
├── supportedNeeds (Set<DisabilityType>)
├── overallRating, accessibilityRating, recruitmentRating (1-5)
├── recommend (bool)
├── comment, submittedAt, verified
└── survei boolean fields (8 kategori)
   ├── accommodationProvided
   ├── recruitmentAccessible
   ├── facilitiesAccessible
   ├── managerSupport
   ├── discriminationExperienced
   ├── complaintHandled
   ├── jobInformationAccurate
   └── companyResponded

JobApplication (local only)
├── jobId, jobTitle, company
├── applicantName, email, message
├── accommodationNeeds
├── cvFileName, cvStorageReference
└── submittedAt

SavedJobSearch (local only)
├── query, facilities, disabilities
├── workArrangements, employmentTypes
├── educationRequirements, experienceRequirements
├── minimumSalaryRupiah
├── wheelchairAccessibleOnly, stairsFreeOnly, nearPublicTransportOnly
├── onlyVerified, onlyProfileMatch
└── (disimpan sebagai JSON di SharedPreferences)

LocationReport (local only)
├── jobId
├── wheelchairFriendly, stairsFree
├── facilities (Set<Facility>)
├── photosByArea (Map<String, String>)
├── comment, reportedAt
└── (belum dikirim ke server)

UserProfile (local only)
├── fullName, email, phone
├── summary, skills, experience
├── defaultCvFileName, defaultCvStorageReference
└── (disimpan di SharedPreferences)
```

### Enum & Constants

#### DisabilityType (7 kategori)
```dart
enum DisabilityType {
  physical,      // Fisik atau mobilitas
  visual,        // Netra atau low vision
  hearing,       // Tuli atau hard of hearing
  sensory,       // Disabilitas sensorik
  cognitive,     // Intelektual atau kognitif
  psychosocial,  // Psikososial
  speech,        // Komunikasi atau bicara
}
```

#### Facility (26 fasilitas inklusif)
```dart
enum Facility {
  wheelchairAccess, ramp, lift, accessibleToilet, accessibleParking,
  accessibleEntrance, accessibleWorkstation,
  remoteWork, hybridWork, flexibleHours, partTime,
  signLanguage, supportPerson, captions, writtenCommunication,
  assistiveTech, screenReaderFriendly, quietEnvironment,
  accessibleSelection, workAccommodation, extraTime,
  antiDiscrimination, equalOpportunity, training
}
```

#### WorkArrangement
```dart
enum WorkArrangement { remote, hybrid, onSite }
```

#### VerificationStatus
```dart
enum VerificationStatus { verified, communityReported, notVerified }
```

### Struktur Direktori

```text
lib/
├── main.dart                           Entry point, Provider setup
├── app.dart                            MaterialApp, locale, tema
├── config/
│   └── supabase_config.dart            Supabase URL & key dari dart-define
├── data/
│   ├── job_repository.dart             Interface JobRepository
│   ├── sample_jobs.dart                6 lowongan contoh lokal
│   └── supabase_job_repository.dart    Implementasi Supabase
├── models/                             9 model domain + JSON serialization
│   ├── company.dart                    CompanyProfile, CompanyReview
│   ├── disability.dart                 DisabilityType enum
│   ├── facility.dart                   Facility enum
│   ├── job.dart                        Job, WorkArrangement
│   ├── job_application.dart            JobApplication
│   ├── location_access.dart            LocationAccess, VerificationStatus
│   ├── location_report.dart            LocationReport
│   ├── saved_job_search.dart           SavedJobSearch
│   └── user_profile.dart               UserProfile
├── screens/                            15 halaman UI
│   ├── auth_entry_page.dart            Pemilihan peran (pencari/pemberi kerja)
│   ├── employer_auth_page.dart         Login dummy pemberi kerja
│   ├── employer_dashboard_page.dart    Dashboard pemberi kerja
│   ├── ai_chat_page.dart               Chat AI dengan konteks lowongan
│   ├── home_shell.dart                 NavigationBar/Rail pencari kerja
│   ├── job_search_page.dart            Pencarian + filter lowongan
│   ├── job_detail_page.dart            Detail lowongan + skor kecocokan
│   ├── apply_page.dart                 Form lamaran + upload CV
│   ├── applications_page.dart          Riwayat lamaran
│   ├── saved_jobs_page.dart            Lowongan tersimpan
│   ├── saved_search_alerts_page.dart   Pencarian tersimpan
│   ├── company_reviews_page.dart       Ulasan & survei perusahaan
│   ├── location_page.dart              Peta akses + rute
│   ├── location_report_form_page.dart  Form laporan akses
│   ├── profile_page.dart               Profil pengguna + CV default
│   └── accessibility_settings_page.dart Pengaturan aksesibilitas & bahasa
├── state/                              4 controller Provider
│   ├── accessibility_controller.dart   Display settings + TTS/haptic mode
│   ├── job_catalog.dart                Daftar lowongan + loading state
│   ├── language_controller.dart        Locale (ID/EN)
│   └── user_data_controller.dart       User data local storage
├── theme/
│   └── app_theme.dart                  Material 3 theme, AppColors, spacing
├── utils/                              3 utility modules
│   ├── accessibility_feedback.dart     HapticFeedback + FlutterTts service
│   ├── job_compatibility.dart          Constraint engine scoring
│   └── job_filter.dart                 Filter & search logic
└── widgets/                            4 reusable components
    ├── job_card.dart                   Kartu lowongan dengan badge
    ├── job_location_map.dart           OpenStreetMap widget
    ├── message_view.dart               Empty state / error messages
    └── multi_select_dialog.dart        Dialog pilihan multiple
```

**Total**:
- 15 screens
- 9 models
- 4 state controllers
- 4 reusable widgets
- 3 utility modules

---

## Demo & Screenshots

### Live Demo

🌐 **https://inclusivecareer.vercel.app/**

Aplikasi dapat diakses langsung melalui browser (Web PWA) atau dijalankan sebagai aplikasi native Android/iOS.

### Screenshots

#### Pencari Kerja

<table>
  <tr>
    <td width="33%">
      <img src="assets/screenshots/job-search.png" alt="Pencarian Lowongan" />
      <p align="center"><strong>Pencarian Lowongan</strong><br/>Filter berdasarkan aksesibilitas, disabilitas, cara kerja, dan verifikasi</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/job-detail.png" alt="Detail Lowongan" />
      <p align="center"><strong>Detail Lowongan</strong><br/>Skor kecocokan, tuntutan kerja, akomodasi, dan akses kantor</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/job-compatibility.png" alt="Skor Kecocokan" />
      <p align="center"><strong>Skor Kecocokan</strong><br/>Pembedaan transparan: matched, missing, dan unknown items</p>
    </td>
  </tr>
  <tr>
    <td width="33%">
      <img src="assets/screenshots/location-map.png" alt="Peta Lokasi" />
      <p align="center"><strong>Peta Lokasi</strong><br/>OpenStreetMap dengan info transportasi dan rute Google Maps</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/apply-form.png" alt="Form Lamaran" />
      <p align="center"><strong>Form Lamaran</strong><br/>Upload CV dan cantumkan kebutuhan akomodasi</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/ai-chat.png" alt="AI Assistant" />
      <p align="center"><strong>AI Assistant</strong><br/>Tanya tentang lowongan, akomodasi, atau proses rekrutmen</p>
    </td>
  </tr>
  <tr>
    <td width="33%">
      <img src="assets/screenshots/company-review.png" alt="Ulasan Perusahaan" />
      <p align="center"><strong>Ulasan Perusahaan</strong><br/>Survei aksesibilitas dan pengalaman kandidat</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/location-report.png" alt="Laporan Akses" />
      <p align="center"><strong>Laporan Akses</strong><br/>Crowdsourced verification dengan foto lokasi</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/profile.png" alt="Profil Pengguna" />
      <p align="center"><strong>Profil Pengguna</strong><br/>Kebutuhan aksesibilitas dan CV default</p>
    </td>
  </tr>
</table>

#### Dashboard Pemberi Kerja

<table>
  <tr>
    <td width="33%">
      <img src="assets/screenshots/employer-dashboard.png" alt="Dashboard Pemberi Kerja" />
      <p align="center"><strong>Dashboard</strong><br/>Statistik lowongan, lamaran, kandidat, dan profil inklusi</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/employer-candidates.png" alt="Daftar Kandidat" />
      <p align="center"><strong>Daftar Kandidat</strong><br/>Kelola lamaran dan jadwalkan wawancara</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/employer-profile.png" alt="Profil Perusahaan" />
      <p align="center"><strong>Profil Perusahaan</strong><br/>Kebijakan inklusi dan audit aksesibilitas</p>
    </td>
  </tr>
</table>

#### Fitur Aksesibilitas

<table>
  <tr>
    <td width="33%">
      <img src="assets/screenshots/accessibility-settings.png" alt="Pengaturan Aksesibilitas" />
      <p align="center"><strong>Pengaturan Aksesibilitas</strong><br/>Mode gelap, ukuran teks, kontras tinggi, TTS, haptic</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/dark-mode.png" alt="Mode Gelap" />
      <p align="center"><strong>Mode Gelap</strong><br/>High contrast design dengan Material 3</p>
    </td>
    <td width="33%">
      <img src="assets/screenshots/language-settings.png" alt="Pengaturan Bahasa" />
      <p align="center"><strong>Pilihan Bahasa</strong><br/>Bahasa Indonesia dan English</p>
    </td>
  </tr>
</table>

<!-- ### Video Demo

📹 **[Link video demo akan ditambahkan]**

Demonstrasi lengkap fitur:
1. Pencarian lowongan dengan filter aksesibilitas
2. Evaluasi kecocokan berdasarkan profil
3. Peta akses dan rute komuter
4. Form lamaran dengan upload CV
5. AI assistant untuk konsultasi
6. Laporan akses komunitas
7. Dashboard pemberi kerja
8. Pengaturan aksesibilitas

--- -->

## Impact & Relevance

### Bagi Pencari Kerja

- **Keputusan berbasis bukti**: Mengetahui tuntutan fisik/sensorik nyata & rute komuter sebelum melamar
- **Bebas stigma diagnosis**: Peluang kerja tidak dibatasi label medis; opsi modifikasi/akomodasi ditampilkan transparan
- **Efisiensi waktu & energi**: Menghindari penolakan di tahap akhir akibat tangga kantor atau trotoar tidak aksesibel

### Bagi Perusahaan

- **Panduan akomodasi spesifik**: Mengetahui penyesuaian berbiaya rendah (screen reader, pembagian kanal, hybrid) per posisi
- **Audit kesiapan kantor**: Memetakan gap fasilitas fisik secara terstruktur
- **Lowongan lebih tepat sasaran**: Mengurangi mis-hire karena ekspektasi yang tidak terpenuhi

### Relevansi dengan tema: Economic Resilience

Ketahanan ekonomi (Economic Resilience) hanya tercapai jika 17+ juta penyandang disabilitas usia produktif dapat berpartisipasi secara setara dan berkelanjutan. Dengan mengubah hambatan lingkungan dan informasi menjadi data yang dapat diverifikasi dan diakomodasi, InclusiveCareer memperkuat ketahanan tenaga kerja sekaligus ekosistem bisnis inklusif.

---

## Challenges & Mitigation

| Kendala | Strategi Mitigasi |
|---------|-------------------|
| **Data akses tidak lengkap** | Level verifikasi dan confidence ditampilkan terpisah; pembedaan jelas antara "belum diketahui" vs "tidak tersedia" |
| **Risiko bias AI** | Validator menolak kesimpulan diskriminatif; output JSON divalidasi skema; responsible AI checklist |
| **Kondisi jalan berubah** | Laporan komunitas dengan bobot menurun; timestamp verifikasi ditampilkan; crowdsourced updates |
| **Privasi** | Profil fungsional privat, tanpa diagnosis; data disimpan lokal; opsional sinkronisasi backend dengan enkripsi |

---

## Tim

| Nama | Peran |
|------|-------|
| **Sayyid Muhammad Muslim As'ad Sunarko** | Product, Responsible AI |
| **Benard Dimitri Tasidjawa** | Full-stack, API, database |
| **Jessica Ganda** | AI, scoring, validasi output |

---

## Menjalankan Aplikasi

### Persyaratan

- Flutter SDK 3.5.0 atau lebih baru
- Dart SDK ^3.12.2

### Setup lokal

```powershell
# Clone repository
git clone <repo-url>
cd InclusiveCareer

# Install dependencies
flutter pub get

# Run dengan data contoh lokal
flutter run
```

Aplikasi akan berjalan dengan 6 lowongan contoh dari `lib/data/sample_jobs.dart`.

### Integrasi Supabase (opsional)

Untuk membaca lowongan dari backend:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=eyJ...
```

**Catatan**: Jangan gunakan `service_role` key di aplikasi Flutter (high-risk).

### Testing

```powershell
flutter test          # Run 32 unit & widget tests
flutter analyze       # Static analysis
```

### Deploy ke Vercel

Workflow GitHub Actions di `.github/workflows/deploy-vercel.yml` melakukan build Flutter Web dan production deploy ke Vercel setiap push ke `main`.

**Setup secrets** di GitHub repository:

1. `VERCEL_TOKEN`: Token dari akun Vercel
2. `VERCEL_ORG_ID`: Dari `.vercel/project.json`
3. `VERCEL_PROJECT_ID`: Dari `.vercel/project.json`

Aplikasi sudah live di: **https://inclusivecareer.vercel.app/**

---

## Database Schema (Supabase)

### Tabel `public.jobs`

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
- `job_data` adalah JSONB berisi objek `Job` lengkap sesuai model Flutter

**Contoh insert**:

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
    "workArrangement": "remote",
    "salaryText": "Rp5.000.000–Rp6.500.000 per bulan",
    "minimumSalaryRupiah": 5000000,
    "description": "Membantu pelanggan melalui kanal digital.",
    "requirements": ["Komunikasi tertulis yang baik."],
    "facilities": ["remoteWork", "writtenCommunication"],
    "supportedDisabilities": ["physical", "visual", "hearing"],
    "accessibilityNote": "Akomodasi dapat dibicarakan.",
    "locationAccess": {
      "address": "Remote",
      "mapQuery": "",
      "verificationStatus": "verified"
    }
  }'::jsonb
);
```

---

## Local Storage (SharedPreferences)

| Key | Type | Isi |
|-----|------|-----|
| `userData.savedJobIds` | `List<String>` | ID lowongan tersimpan |
| `userData.applications` | `List<String>` | Array JSON lamaran lokal |
| `userData.profileDisabilities` | `List<String>` | Nama enum kebutuhan aksesibilitas |
| `userData.profileFacilities` | `List<String>` | Nama enum fasilitas |
| `userData.companyReviews` | `List<String>` | Array JSON ulasan lokal |
| `userData.savedJobSearch` | `String` | JSON satu filter pencarian tersimpan |
| `userData.locationReports` | `List<String>` | Array JSON laporan lokasi |
| `userData.travelOrigin` | `String` | Titik awal perjalanan |
| `userData.userProfile` | `String` | JSON profil pengguna |
| `accessibility.textScale` | `double` | Ukuran teks (0.8-1.4) |
| `accessibility.useDarkMode` | `bool` | Mode gelap |
| `accessibility.useHighContrast` | `bool` | Kontras tinggi |
| `accessibility.useBoldText` | `bool` | Teks tebal |
| `accessibility.reduceMotion` | `bool` | Kurangi animasi |
| `accessibility.feedbackMode` | `String` | `auto` atau `manual` |
| `accessibility.manualHapticEnabled` | `bool` | Haptic feedback manual |
| `accessibility.manualTtsEnabled` | `bool` | TTS manual |
| `accessibility.ttsSpeechRate` | `double` | Kecepatan bicara TTS |
| `app.language` | `String` | `indonesian` atau `english` |
| `ai.apiKey` | `String` | API key Gemini (opsional) |

CV dan foto laporan menggunakan file system lokal melalui `path_provider`. Data tidak tersinkronisasi antarperangkat.

---

## Fitur Aksesibilitas

### Display Settings

- **Mode gelap**: Otomatis (sistem) atau manual
- **Ukuran teks**: 0.8x - 1.4x (8 preset)
- **Kontras tinggi**: Meningkatkan rasio kontras warna
- **Teks tebal**: FontWeight.w600 untuk semua teks
- **Pengurangan animasi**: Menonaktifkan transisi antarhalaman

### Feedback & Assistive Features

- **Haptic feedback**: Mode otomatis (ikuti sistem HP) atau manual
  - Tipe: selection, light, medium, heavy
  - Trigger: tap kartu, tombol, navigasi
- **Text-to-Speech**: Mode otomatis (ikuti TalkBack/VoiceOver) atau manual
  - Bahasa: id-ID fallback
  - Kecepatan bicara: 0.5x - 2.0x
  - Tombol "Bacakan ringkasan" di detail lowongan
- **Pencarian suara**: Speech-to-text via `speech_to_text` package
- **Semantic labels**: Semua widget interaktif memiliki label untuk screen reader
- **Focus management**: Navigasi keyboard support
- **Non-color indicators**: Status tidak hanya dibedakan dengan warna

---

## AI Assistant

### Fitur

- Tombol **"Tanya AI"** (FAB) di halaman pencarian
- Tombol **"Tanya dengan AI tentang lowongan ini"** di detail lowongan
- Konteks lowongan otomatis diteruskan ke AI
- Text-to-Speech untuk membacakan respons AI
- Riwayat percakapan per sesi

### Implementasi

**Tanpa API key**: Respons demo lokal dari `_makeDemoResponse()`

**Dengan API key**:
```dart
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent
Headers: { Content-Type: application/json }
Body: {
  systemInstruction: {
    parts: [{
      text: "Anda adalah asisten InclusiveCareer yang membantu pencari kerja penyandang disabilitas..."
    }]
  },
  contents: [ { role: "user", parts: [{text: "..."}] } ]
}
```

**Security note**: API key tersimpan lokal (`ai.apiKey`) untuk prototipe. Untuk produksi, gunakan backend proxy agar key tidak dapat diekstrak dari aplikasi.

---

## Bahasa

- **Bahasa Indonesia** (default): Locale `id`, UI lengkap
- **English**: Locale `en`, label navigasi utama (Find Jobs, Saved, Applications, Profile, Settings)
- Konten domain lowongan masih dalam bahasa Indonesia
- Pilihan bahasa tersimpan di `app.language` dan memengaruhi `MaterialApp.locale`

---

## Batasan Saat Ini

### Backend & Auth
- Autentikasi masih dummy (belum terintegrasi backend)
- Dashboard pemberi kerja memakai data demo dalam memori
- Lamaran, ulasan, dan laporan lokasi belum dikirim ke server
- Kredensial employer: `employer@example.com` / `employer123`

### Data & AI
- Data contoh lowongan dan perusahaan bersifat fiktif (6 lowongan di `sample_jobs.dart`)
- API key AI disimpan lokal (produksi butuh backend proxy)
- LLM validation untuk output diskriminatif ada di system instruction, belum ada post-processing validator

### Maps & Routes
- Peta memakai OpenStreetMap publik (sesuaikan tile server untuk produksi)
- Rute Google Maps tidak menjamin aksesibilitas penuh (bebas tangga/ramah kursi roda)
- Koordinat lokasi akurat hanya jika disediakan; jika kosong hanya menampilkan area kota

### Localization
- Bahasa English belum lengkap pada semua konten domain (deskripsi lowongan, error messages, dll)
- Full i18n memerlukan inventarisasi dan ekstraksi semua string

---

## Referensi

- **Jatmiko (2026)**: Statistik penyandang disabilitas di Indonesia
- **Flutter**: https://flutter.dev
- **Supabase**: https://supabase.com
- **OpenStreetMap**: https://www.openstreetmap.org/copyright
- **Google Gemini API**: https://ai.google.dev/
- **Material Design 3**: https://m3.material.io/

---

## Lisensi & Kontribusi

Proyek ini dikembangkan untuk kompetisi **Building Resilience in an Uncertain World**.

**Repository**: _[GitHub URL]_  
**Live Demo**: https://inclusivecareer.vercel.app/

Untuk pertanyaan atau kontribusi, hubungi tim melalui GitHub repository.

---

**Terima kasih · App**: https://inclusivecareer.vercel.app/
