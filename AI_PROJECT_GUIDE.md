# InclusiveCareer — Panduan Proyek untuk AI

## Ringkasan

InclusiveCareer adalah prototipe aplikasi Flutter yang membantu pencari kerja penyandang disabilitas di Indonesia untuk:

- Mencari dan menilai lowongan berdasarkan kebutuhan aksesibilitas.
- Memahami kondisi tempat kerja, rute perjalanan, dan fasilitas yang tersedia.
- Membaca pengalaman pelamar/karyawan lain melalui ulasan anonim.
- Mengirim lamaran dan menyimpan data secara lokal di perangkat.

Bahasa antarmuka: **Bahasa Indonesia**.

## Tech Stack

| Komponen | Teknologi |
|---|---|
| Framework | Flutter (Dart SDK ^3.12.2) |
| State management | Provider (`ChangeNotifier`) |
| Penyimpanan lokal | `shared_preferences` |
| Backend opsional | Supabase (`supabase_flutter`) |
| Peta | `flutter_map` + `latlong2` (ubin OpenStreetMap) |
| Pencarian suara | `speech_to_text` |
| Text-to-Speech | `flutter_tts` |
| File picker | `file_picker`, `image_picker` |
| Deploy web | GitHub Actions → Vercel |
| Testing | `flutter_test` (unit + widget) |

## Struktur Direktori

```
lib/
├── main.dart                       # Entry point, inisialisasi Provider & Supabase
├── app.dart                        # MaterialApp, tema, lokalisasi
├── config/
│   └── supabase_config.dart        # Konfigurasi Supabase dari --dart-define
├── data/
│   ├── job_repository.dart         # Abstraksi sumber data lowongan
│   ├── sample_jobs.dart            # 6 lowongan fiktif sebagai data contoh
│   └── supabase_job_repository.dart# Implementasi fetch dari tabel Supabase
├── models/
│   ├── job.dart                    # Model lowongan (inti aplikasi)
│   ├── company.dart                # CompanyProfile & CompanyReview
│   ├── disability.dart             # Enum 7 jenis disabilitas
│   ├── facility.dart               # Enum 24 fasilitas inklusif
│   ├── location_access.dart        # Informasi akses lokasi & verifikasi
│   ├── location_report.dart        # Laporan akses dari pengguna
│   ├── job_application.dart        # Data lamaran lokal
│   ├── saved_job_search.dart       # Kriteria pencarian tersimpan
│   └── user_profile.dart           # Profil personal pelamar
├── screens/
│   ├── home_shell.dart             # Shell navigasi (BottomNav / NavigationRail)
│   ├── job_search_page.dart        # Halaman pencarian utama + filter lanjutan
│   ├── job_detail_page.dart        # Detail lowongan lengkap
│   ├── apply_page.dart             # Formulir lamaran + unggah CV
│   ├── location_page.dart          # Peta, rute, akses gedung
│   ├── location_report_form_page.dart # Formulir laporan akses + foto
│   ├── company_reviews_page.dart   # Ulasan & survei anonim perusahaan
│   ├── saved_jobs_page.dart        # Lowongan yang disimpan pengguna
│   ├── saved_search_alerts_page.dart # Notifikasi lowongan cocok
│   ├── applications_page.dart      # Riwayat lamaran lokal
│   ├── profile_page.dart           # Profil personal + CV default
│   └── accessibility_settings_page.dart # Pengaturan tampilan & aksesibilitas
├── state/
│   ├── accessibility_controller.dart # Pengaturan aksesibilitas (persisted)
│   ├── job_catalog.dart            # Daftar lowongan dari repository
│   └── user_data_controller.dart   # Semua data pengguna lokal (persisted)
├── theme/
│   └── app_theme.dart              # Tema Material 3 dengan dukungan aksesibilitas
├── utils/
│   ├── job_filter.dart             # Logika filter multi-kriteria
│   ├── job_compatibility.dart      # Penilaian kecocokan lowongan vs profil
│   ├── accessibility_feedback.dart # Layanan haptic & TTS
│   ├── application_email.dart      # Pembuat draf email lamaran (mailto:)
│   ├── application_cv_storage*.dart# Penyimpanan CV (io/web/stub)
│   ├── location_photo_storage*.dart# Penyimpanan foto laporan (io/web/stub)
│   └── location_photo_view*.dart   # Tampilan foto (io/web/stub)
├── widgets/
│   ├── job_card.dart               # Kartu lowongan untuk daftar
│   ├── message_view.dart           # Pesan kosong / error
│   └── multi_select_dialog.dart    # Dialog pilihan ganda (fasilitas, disabilitas)
supabase/
└── migrations/
    └── 20261202000000_create_jobs.sql  # Skema tabel jobs + RLS
test/
├── job_serialization_test.dart     # Serialisasi roundtrip model
└── widget_test.dart                # Widget test seluruh fitur utama
assets/
└── images/logo.jpg
```

## Navigasi Aplikasi

Aplikasi memakai **shell navigasi** dengan 5 tab:

| Tab | Halaman | Deskripsi |
|---|---|---|
| Cari Kerja | `JobSearchPage` | Pencarian lowongan + filter + suara |
| Tersimpan | `SavedJobsPage` | Lowongan yang di-bookmark pengguna |
| Lamaran | `ApplicationsPage` | Riwayat lamaran yang tersimpan lokal |
| Profil | `ProfilePage` | Data diri, keahlian, CV default |
| Pengaturan | `AccessibilitySettingsPage` | Profil kebutuhan + setting tampilan |

Layout responsif: `NavigationBar` (layar < 840dp), `NavigationRail` (layar ≥ 840dp).

Halaman yang dibuka via push navigation:
- `JobDetailPage` → dari kartu lowongan
- `ApplyPage` → dari detail lowongan
- `LocationPage` → dari detail lowongan
- `LocationReportFormPage` → dari halaman lokasi
- `CompanyReviewsPage` → dari detail lowongan
- `CompanySurveyPage` → dari halaman ulasan
- `SavedSearchAlertsPage` → dari badge notifikasi di halaman pencarian

## Fitur Lengkap

### 1. Pencarian Lowongan (`JobSearchPage`)

- **Kata kunci teks** — cocokkan terhadap judul, perusahaan, lokasi, deskripsi, tugas, fasilitas, dan jenis disabilitas.
- **Pencarian suara** — `speech_to_text` dengan locale Indonesia (`id-ID`). Tombol mikrofon di search bar.
- **Filter lanjutan** melalui bottom sheet:
  - Cara kerja (Remote / Hibrida / Di kantor)
  - Jenis kontrak (Penuh waktu / Paruh waktu / dll.)
  - Gaji minimum bulanan (rupiah)
  - Pendidikan
  - Pengalaman
  - Jenis disabilitas yang didukung
  - Fasilitas inklusif
  - Akses kursi roda tersedia
  - Rute bebas tangga
  - Transportasi umum dalam 1 km
  - Hanya lokasi/perusahaan terverifikasi
  - Harus cocok dengan profil pengguna
- **Pencarian tersimpan** — satu pencarian aktif disimpan di `SharedPreferences`, dapat dipakai ulang.
- **Notifikasi badge** — jumlah lowongan yang cocok dari pencarian tersimpan ditampilkan di AppBar.
- **Profil otomatis sebagai filter** — jika profil disabilitas sudah diisi, ditampilkan sebagai chip dan langsung memfilter.
- Counter hasil: "Menampilkan X dari Y lowongan".

### 2. Detail Lowongan (`JobDetailPage`)

Informasi yang ditampilkan per lowongan:

| Bagian | Field |
|---|---|
| Header | `title`, `company`, `location`, `employmentType`, `workArrangement`, `salaryText`, `postedAt` |
| Deskripsi | `description` |
| Tugas harian | `dailyTasks` |
| Lingkungan kerja | `workEnvironment` |
| Aktivitas fisik | `physicalActivity`, `liftingRequirement` |
| Jadwal | `scheduleText` |
| Syarat wajib | `requirements` |
| Syarat tambahan | `preferredRequirements` |
| Pendidikan & pengalaman | `educationRequirement`, `experienceRequirement` |
| Tahapan rekrutmen | `recruitmentStages`, `assessmentFormat` |
| Fasilitas inklusif | `facilities` (chip) |
| Catatan aksesibilitas | `accessibilityNote` |
| Jenis disabilitas yang didukung | `supportedDisabilities` |
| Lokasi & alamat | `locationAccess.address` + tombol ke peta |
| Profil perusahaan | `companyProfile` (kebijakan inklusi, kontak rekrutmen) |

Fitur tambahan:
- **Penilaian kecocokan** — card yang menghitung skor % berdasarkan profil pengguna vs kondisi lowongan.
- **Ringkasan bahasa sederhana** — muncul jika setting "Bahasa lebih sederhana" aktif.
- **Text-to-Speech** — tombol baca seluruh lowongan.
- **Tombol lamar** / **Simpan lowongan** / **Lihat survei** / **Lihat lokasi**.

### 3. Penilaian Kecocokan (`job_compatibility.dart`)

Membandingkan profil pengguna (jenis disabilitas + fasilitas yang dibutuhkan) dengan data lowongan.

4 status hasil:

| Status | Kondisi |
|---|---|
| `suitable` | Semua kebutuhan tersedia |
| `partiallySuitable` | Ada yang tersedia, ada yang tidak |
| `unsuitable` | Semua kebutuhan tidak tersedia |
| `insufficientInformation` | Informasi belum dicantumkan oleh perusahaan |

Pembeda penting: **"tidak tersedia"** (`unsupportedDisabilities`, `unavailableFacilities`) berbeda dari **"belum diketahui"** (tidak ada di kedua set). Ini ditampilkan terpisah ke pengguna.

### 4. Peta & Lokasi (`LocationPage`)

- **Peta interaktif** — OpenStreetMap via `flutter_map` dengan marker lokasi jika `latitude`/`longitude` tersedia. Jika tidak, hanya menunjukkan area kota perkiraan.
- **Rute Google Maps** — 4 tombol (kendaraan, transportasi umum, jalan kaki, motor) membuka Google Maps directions.
- **Titik awal perjalanan** — pengguna simpan alamat asal (misal "Stasiun Bandung") untuk referensi rute.
- **Jarak transit** — `nearbyTransitDistanceMeters` ditampilkan jika tersedia.
- **Status verifikasi** — `verified` / `communityReported` / `notVerified`.
- **Akses gedung** — deskripsi pintu masuk, ramah kursi roda, bebas tangga, fitur aksesibel.
- **Laporan akses lokal** — daftar laporan yang dibuat pengguna untuk lokasi tersebut.

### 5. Laporan Akses Lokasi (`LocationReportFormPage`)

Formulir untuk melaporkan kondisi akses di lokasi:
- Ramah kursi roda? (Ya/Tidak/Belum diketahui)
- Rute tanpa tangga? (Ya/Tidak/Belum diketahui)
- Fasilitas yang ditemukan (checklist: landai, lift, toilet, parkir, pintu masuk aksesibel)
- Foto per area (Pintu masuk, Lobi, Lift, Toilet, Parkir) — kamera atau galeri via `image_picker`
- Catatan tambahan (teks bebas)
- Disimpan lokal di perangkat, **belum dikirim ke server**.

### 6. Ulasan Perusahaan (`CompanyReviewsPage`)

- **Profil perusahaan** — nama, deskripsi, kebijakan inklusi, terverifikasi atau tidak.
- **Metrik ringkasan** — rata-rata penilaian umum, aksesibilitas, rekrutmen, % rekomendasi.
- **Bukti per kategori** — 8 pertanyaan survei dirangkum menjadi statistik:
  - Akomodasi kerja disediakan
  - Proses rekrutmen aksesibel
  - Fasilitas aksesibel
  - Atasan mendukung
  - Pernah mengalami diskriminasi
  - Keluhan ditangani
  - Info lowongan akurat
  - Perusahaan merespons
- **Ringkasan berdasarkan kebutuhan aksesibilitas** — filter chip per jenis disabilitas.
- **Daftar ulasan** dengan fitur:
  - Pencarian komentar
  - Filter peran (Karyawan / Pelamar / Pekerja lepas)
  - Filter status verifikasi
  - Urutan waktu (terbaru/terlama)
  - Detail jawaban survei per ulasan (expandable)
- **Formulir survei anonim** (`CompanySurveyPage`) — pengguna bisa isi ulasan baru dengan rating slider, pertanyaan kategori, dan persetujuan.

### 7. Lamaran (`ApplyPage`)

- Formulir: nama, email, pesan lamaran, kebutuhan akomodasi (opsional).
- **Unggah CV** — PDF/DOC/DOCX, maksimal 2 MB via `file_picker`.
- CV default dari Profil bisa langsung dipakai.
- Lamaran disimpan lokal. **Belum dikirim ke perusahaan** (ditampilkan jelas ke pengguna).
- Draf email `mailto:` ke kontak rekrutmen perusahaan dapat dibuka.

### 8. Profil Pengguna (`ProfilePage`)

- Data diri: nama lengkap, email, nomor telepon, ringkasan, pengalaman.
- Keahlian: input + chip, bisa ditambah/hapus.
- CV default: unggah sekali, otomatis terpakai saat melamar.
- Semua tersimpan di `SharedPreferences`.

### 9. Pengaturan Aksesibilitas (`AccessibilitySettingsPage`)

**Profil kebutuhan:**
- Jenis disabilitas (multi-select dari 7 jenis)
- Fasilitas yang diperlukan (multi-select dari 24 fasilitas)
- Profil ini otomatis dipakai sebagai filter pencarian.

**Pengaturan tampilan:**

| Setting | Deskripsi |
|---|---|
| Ukuran teks | Slider 90%–200% |
| Kontras tinggi | Meningkatkan kontras warna |
| Teks lebih tebal | Semua font jadi bold |
| Mode gelap | Tema gelap |
| Bahasa lebih sederhana | Menampilkan ringkasan lowongan dengan bahasa yang mudah dipahami |
| Kurangi animasi | Mematikan transisi halaman dan animasi |

**Umpan balik aksesibilitas:**
- Mode: Otomatis (ikut sistem) / Manual
- Haptic feedback: on/off + tombol uji
- Text-to-Speech: on/off + kecepatan 25%–100% + tombol uji

## Model Data Utama

### Job

Field inti yang membedakan dari job board biasa:
- `supportedDisabilities: Set<DisabilityType>` — jenis disabilitas yang **sudah didukung**
- `unsupportedDisabilities: Set<DisabilityType>` — jenis disabilitas yang **diketahui belum didukung**
- `unavailableFacilities: Set<Facility>` — fasilitas yang **diketahui tidak tersedia**
- `facilities: Set<Facility>` — fasilitas yang **tersedia**
- `locationAccess: LocationAccess` — info lengkap akses lokasi
- `companyProfile: CompanyProfile` — termasuk ulasan

Pola tiga-status: tersedia / tidak tersedia / belum diketahui. Ini penting untuk transparansi terhadap pengguna.

### DisabilityType (7 jenis)

`physical`, `visual`, `hearing`, `sensory`, `cognitive`, `psychosocial`, `speech`

### Facility (24 jenis)

Mencakup akses fisik (kursi roda, landai, lift, toilet, parkir), cara kerja (remote, hibrida, fleksibel, paruh waktu), dukungan komunikasi (isyarat, caption, tertulis, pendamping), perangkat bantu, dan kebijakan (anti-diskriminasi, kesempatan setara, pelatihan inklusi).

## State Management

Tiga `ChangeNotifier` di-provide via `MultiProvider` di root:

| Controller | Tanggung Jawab |
|---|---|
| `AccessibilityController` | Pengaturan tampilan & umpan balik (persisted ke SharedPreferences) |
| `UserDataController` | Lowongan tersimpan, lamaran, profil disabilitas/fasilitas, ulasan, pencarian tersimpan, laporan lokasi, profil pengguna, titik awal perjalanan (semua persisted) |
| `JobCatalog` | Daftar lowongan dari repository, loading state, error handling |

## Sumber Data

Tanpa konfigurasi Supabase, aplikasi menggunakan `SampleJobRepository` yang mengembalikan 6 lowongan fiktif dari `sample_jobs.dart`. Lowongan mencakup skenario:
- Remote (Customer Service)
- On-site dengan akses fisik lengkap (Pengarsipan Data, Admin Kantor)
- Freelance/kontrak (Desain Grafis)
- Hospitality dengan juru bahasa isyarat (Resepsionis Hotel)
- Full remote tech (Flutter Developer)

Jika `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` di-define, aplikasi fetch dari tabel `public.jobs` via `SupabaseJobRepository`.

### Skema Supabase

```sql
create table public.jobs (
  id text primary key,
  is_published boolean not null default false,
  published_at timestamptz not null default now(),
  job_data jsonb not null,          -- objek JSON sesuai model Job
  constraint jobs_data_is_object check (jsonb_typeof(job_data) = 'object'),
  constraint jobs_data_id_matches  check (job_data ->> 'id' = id)
);
-- RLS: hanya izin SELECT pada lowongan terbit, untuk anon dan authenticated.
```

## Platform File Handling

Penyimpanan CV dan foto laporan menggunakan pola conditional import:
- `*_io.dart` — implementasi untuk Android/iOS/desktop (memakai `path_provider`)
- `*_web.dart` — implementasi untuk Flutter Web
- `*_stub.dart` — fallback jika platform tidak dikenali

## Testing

Dua file test:

**`job_serialization_test.dart`**
- Roundtrip JSON serialization untuk semua sample jobs
- Roundtrip untuk `JobApplication` termasuk field CV

**`widget_test.dart`**
- Render halaman pencarian dengan lowongan
- Filter fasilitas memperbarui hasil
- Filter gaji minimum
- Pencarian kata kunci
- Detail lowongan menampilkan semua seksi
- Mode bahasa sederhana menampilkan ringkasan
- Tahapan rekrutmen dan bentuk tes
- Survei kategori dan validasi consent
- Lamaran tersimpan dan navigasi antar tab
- Profil aksesibilitas disimpan dan diterapkan ke pencarian
- Pencarian tersimpan memunculkan notifikasi
- Titik awal perjalanan disimpan
- Laporan akses lokasi tersimpan dan tampil
- Pembersihan filter

Jalankan:
```
flutter test
```

## Menjalankan Aplikasi

```powershell
flutter pub get
flutter run
```

Dengan Supabase:
```powershell
flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

## Deploy Web (Vercel)

GitHub Actions workflow di `.github/workflows/deploy-vercel.yml`:
1. Build Flutter Web di CI
2. Deploy hasil statis ke Vercel
3. Trigger: push ke `main` atau manual

Secrets yang diperlukan: `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.

## Batasan yang Perlu Diketahui

- Semua data pengguna (profil, lamaran, CV, laporan, ulasan) **hanya tersimpan lokal** di perangkat.
- Lamaran **belum dikirim** ke perusahaan — belum ada backend sinkronisasi.
- Tidak ada autentikasi pengguna.
- Tidak ada notifikasi push.
- Ulasan tidak diverifikasi oleh perusahaan.
- Foto laporan hanya disimpan lokal.
- Pencarian suara bergantung pada layanan pengenalan suara perangkat.
- Peta memakai ubin publik OpenStreetMap (untuk prototipe).
- Rute Google Maps tidak menjamin aksesibilitas (misal bebas tangga).
- Jarak langsung belum dihitung oleh aplikasi.
