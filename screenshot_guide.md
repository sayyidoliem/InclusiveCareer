# Screenshot Guide - InclusiveCareer

Panduan untuk mengambil screenshot semua halaman aplikasi.

## Daftar Screenshot yang Perlu Diambil

### 1. Auth & Entry (2 screenshots)

| File | Screenshot Name | Halaman | Cara Akses |
|------|----------------|---------|------------|
| `auth_entry_page.dart` | `01-auth-entry.png` | Pemilihan peran (Pencari Kerja / Pemberi Kerja) | App pertama dibuka |
| `employer_auth_page.dart` | `02-employer-login.png` | Login pemberi kerja | Klik "Masuk sebagai Pemberi Kerja" di entry page |

### 2. Job Seeker - Main Navigation (5 screenshots)

| File | Screenshot Name | Halaman | Cara Akses |
|------|----------------|---------|------------|
| `job_search_page.dart` | `03-job-search.png` | Pencarian lowongan dengan filter | Tab "Cari Kerja" (default setelah masuk sebagai pencari kerja) |
| `saved_jobs_page.dart` | `04-saved-jobs.png` | Lowongan tersimpan | Tab "Tersimpan" di bottom nav |
| `applications_page.dart` | `05-applications.png` | Riwayat lamaran | Tab "Lamaran" di bottom nav |
| `profile_page.dart` | `06-profile.png` | Profil pengguna + kebutuhan aksesibilitas | Tab "Profil" di bottom nav |
| `accessibility_settings_page.dart` | `07-settings.png` | Pengaturan aksesibilitas & bahasa | Tab "Pengaturan" di bottom nav |

### 3. Job Details & Application Flow (5 screenshots)

| File | Screenshot Name | Halaman | Cara Akses |
|------|----------------|---------|------------|
| `job_detail_page.dart` | `08-job-detail-overview.png` | Detail lowongan - Tab Ringkasan | Klik kartu lowongan di halaman pencarian |
| `job_detail_page.dart` | `09-job-detail-compatibility.png` | Detail lowongan - Tab Kecocokan | Tab "Kecocokan" di detail lowongan |
| `location_page.dart` | `10-location-map.png` | Peta lokasi kantor | Tab "Lokasi" di detail lowongan |
| `apply_page.dart` | `11-apply-form.png` | Form lamaran | Tombol "Lamar Sekarang" di detail lowongan |
| `saved_search_alerts_page.dart` | `12-saved-search.png` | Filter pencarian tersimpan | Icon bookmark di halaman pencarian setelah set filter |

### 4. Community Features (3 screenshots)

| File | Screenshot Name | Halaman | Cara Akses |
|------|----------------|---------|------------|
| `company_reviews_page.dart` | `13-company-reviews.png` | Ulasan & survei perusahaan | Tab "Ulasan" di detail lowongan |
| `location_report_form_page.dart` | `14-location-report.png` | Form laporan akses lokasi | Tombol "Laporkan Akses" di halaman Lokasi |
| `ai_chat_page.dart` | `15-ai-chat.png` | Chat dengan AI assistant | FAB "Tanya AI" di job search, atau tombol di detail lowongan |

### 5. Employer Dashboard (4 screenshots)

| File | Screenshot Name | Halaman | Cara Akses |
|------|----------------|---------|------------|
| `employer_dashboard_page.dart` | `16-employer-dashboard.png` | Dashboard pemberi kerja | Setelah login sebagai employer |
| `employer_dashboard_page.dart` | `17-employer-candidates.png` | Daftar kandidat | Tab/Section "Kandidat" di dashboard |
| `employer_dashboard_page.dart` | `18-employer-profile.png` | Profil perusahaan | Tab/Section "Profil" di dashboard |
| `employer_dashboard_page.dart` | `19-employer-new-job.png` | Form buat lowongan baru | Tombol "Buat Lowongan Baru" di dashboard |

### 6. Accessibility Features (3 screenshots)

| Screenshot Name | Konten | Cara Setup |
|----------------|--------|------------|
| `20-dark-mode.png` | Job search dalam mode gelap | Settings → Toggle "Mode Gelap" ON, kembali ke job search |
| `21-high-contrast.png` | Settings dengan high contrast | Settings → Toggle "Kontras Tinggi" ON |
| `22-language-english.png` | Settings dalam bahasa English | Settings → Bahasa → English |

### 7. Special States (3 screenshots)

| Screenshot Name | Konten | Cara Setup |
|----------------|--------|------------|
| `23-job-search-filtered.png` | Job search dengan filter aktif | Set beberapa filter (aksesibilitas, disabilitas, remote) |
| `24-profile-with-data.png` | Profil dengan data lengkap | Isi profil lengkap: nama, email, skills, kebutuhan aksesibilitas |
| `25-ai-chat-context.png` | AI chat dengan konteks lowongan | Buka AI dari detail lowongan (bukan FAB umum) |

---

## Total Screenshots: 25 file

## Instruksi Pengambilan Screenshot

### Persiapan

1. **Buat data dummy yang konsisten**:
   ```dart
   // Di profile:
   - Nama: "Budi Santoso"
   - Email: "budi.santoso@example.com"
   - Kebutuhan: Fisik/Mobilitas, Akses kursi roda
   
   // Di job search:
   - Set filter: Remote Work, Fisik/Mobilitas, Verifikasi
   - Simpan 2-3 lowongan
   
   // Di aplikasi:
   - Buat 1-2 lamaran ke lowongan berbeda
   
   // Di review:
   - Buat 1 ulasan demo untuk PT Sinar Komunikasi
   ```

2. **Jalankan aplikasi**:
   ```bash
   flutter run -d chrome --web-renderer html
   # atau
   flutter run  # untuk Android/iOS emulator
   ```

3. **Set browser/emulator**:
   - Web: Chrome DevTools → Responsive mode → 375 x 812 (iPhone X)
   - Android: Pixel 5 emulator
   - iOS: iPhone 14 simulator

### Cara Screenshot

#### Web (Chrome)
1. Buka DevTools (F12)
2. Toggle Device Toolbar (Ctrl+Shift+M)
3. Set device: Responsive → 375 x 812
4. Navigate ke halaman
5. Screenshot: Ctrl+Shift+P → "Capture screenshot" atau extension

#### Android Emulator
1. Navigate ke halaman
2. Click camera icon di toolbar emulator
3. Atau: Ctrl+S (Windows) / Cmd+S (Mac)

#### iOS Simulator
1. Navigate ke halaman
2. Cmd+S untuk save screenshot
3. Screenshots tersimpan di Desktop

### Post-Processing

1. **Crop** jika perlu (remove browser chrome, status bar jika tidak relevan)
2. **Resize** ke width 1080px (maintain aspect ratio)
3. **Compress** dengan TinyPNG jika >500KB
4. **Rename** sesuai tabel di atas
5. **Save** ke `assets/screenshots/`

### Checklist Screenshot Quality

- ✅ Resolusi minimal 1080px width
- ✅ Teks terbaca jelas (tidak blur)
- ✅ Data dummy realistis (bukan lorem ipsum)
- ✅ Tidak ada informasi sensitif (API key terlihat)
- ✅ Format PNG (lossless)
- ✅ Ukuran file <500KB per file

---

## Automation Option (Advanced)

Jika ingin otomatis, bisa gunakan Flutter integration test:

```dart
// test_driver/screenshot_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('Take screenshots', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    
    // Navigate dan screenshot setiap halaman
    await tester.tap(find.text('Masuk sebagai Pencari Kerja'));
    await tester.pumpAndSettle();
    await takeScreenshot(tester, '03-job-search');
    
    // ... dst untuk semua halaman
  });
}
```

Tapi cara manual lebih cepat untuk 25 screenshot.

---

## Timeline Estimasi

- Persiapan data dummy: **5 menit**
- Ambil 25 screenshots: **15-20 menit**
- Crop & rename: **10 menit**
- Compress & verify: **5 menit**

**Total: ~35-40 menit**

---

## Notes

- Ambil screenshot dalam **mode terang** (kecuali yang spesifik dark mode)
- Gunakan **Bahasa Indonesia** (kecuali yang spesifik English)
- **Sembunyikan keyboard** saat screenshot form input
- **Scroll ke posisi yang menunjukkan konten penting** (jangan empty state)
- Untuk long page (detail lowongan), ambil bagian **atas yang paling informatif**

Selamat mengambil screenshot! 📸
