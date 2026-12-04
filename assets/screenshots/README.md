# Screenshots Directory

Folder ini berisi screenshot aplikasi InclusiveCareer untuk dokumentasi README.

## Daftar Screenshot yang Dibutuhkan

### Pencari Kerja (9 screenshots)

1. **job-search.png**
   - Halaman pencarian lowongan dengan filter
   - Tampilkan: search bar, filter chips, dan kartu lowongan
   - Dimensi: 1080 x 1920 (portrait) atau 1920 x 1080 (landscape)

2. **job-detail.png**
   - Halaman detail lowongan lengkap
   - Tampilkan: judul lowongan, skor kecocokan, deskripsi, akomodasi
   - Tab: Ringkasan atau Lokasi

3. **job-compatibility.png**
   - Detail skor kecocokan lowongan
   - Tampilkan: matched items (hijau), missing items (merah), unknown items (abu-abu)
   - Close-up pada section "Kecocokan Profil"

4. **location-map.png**
   - Peta lokasi kantor dengan OpenStreetMap
   - Tampilkan: marker lokasi, info transportasi, tombol "Buka di Google Maps"

5. **apply-form.png**
   - Form lamaran kerja
   - Tampilkan: input nama/email, pesan, kebutuhan akomodasi, tombol upload CV

6. **ai-chat.png**
   - Halaman chat dengan AI assistant
   - Tampilkan: percakapan tentang lowongan atau akomodasi, tombol TTS

7. **company-review.png**
   - Halaman ulasan perusahaan dan survei
   - Tampilkan: rating, komentar, dan pertanyaan survei aksesibilitas

8. **location-report.png**
   - Form laporan akses lokasi
   - Tampilkan: input kondisi akses, upload foto, komentar

9. **profile.png**
   - Halaman profil pengguna
   - Tampilkan: data diri, kebutuhan aksesibilitas, CV default

### Dashboard Pemberi Kerja (3 screenshots)

10. **employer-dashboard.png**
    - Dashboard pemberi kerja
    - Tampilkan: statistik lowongan aktif, lamaran pending, kandidat total, skor inklusi

11. **employer-candidates.png**
    - Daftar kandidat yang melamar
    - Tampilkan: kartu kandidat dengan info singkat, tombol aksi

12. **employer-profile.png**
    - Profil perusahaan
    - Tampilkan: nama perusahaan, kebijakan inklusi, kontak rekrutmen

### Fitur Aksesibilitas (3 screenshots)

13. **accessibility-settings.png**
    - Halaman pengaturan aksesibilitas
    - Tampilkan: toggle mode gelap, slider ukuran teks, switch kontras tinggi, haptic, TTS

14. **dark-mode.png**
    - Halaman pencarian dalam mode gelap
    - Tampilkan: tema gelap Material 3 dengan high contrast

15. **language-settings.png**
    - Halaman pengaturan bahasa
    - Tampilkan: pilihan "Bahasa Indonesia" dan "English"

## Cara Mengambil Screenshot

### Mobile (Android/iOS)

1. Jalankan aplikasi:
   ```bash
   flutter run
   ```

2. Navigasi ke halaman yang ingin di-screenshot

3. Ambil screenshot:
   - **Android**: Power + Volume Down
   - **iOS Simulator**: Cmd + S
   - **Android Emulator**: Toolbar screenshot button

4. Crop dan resize ke dimensi optimal (1080 x 1920 portrait atau sesuai kebutuhan)

### Web

1. Jalankan aplikasi:
   ```bash
   flutter run -d chrome --web-renderer html
   ```

2. Buka DevTools (F12), set device mode ke "Responsive" atau pilih device preset

3. Navigasi ke halaman yang ingin di-screenshot

4. Ambil screenshot:
   - Browser screenshot tool
   - Cmd/Ctrl + Shift + 4 (macOS/Windows screenshot)
   - Extension seperti "Full Page Screen Capture"

5. Crop dan optimize file size

## Panduan Screenshot yang Baik

### Konten

- **Gunakan data dummy yang realistis** (bukan lorem ipsum)
- **Tampilkan fitur utama** yang ingin ditonjolkan
- **Hindari informasi sensitif** (email/nama asli, API key terlihat)
- **Konsisten**: gunakan akun dummy yang sama untuk semua screenshot

### Visual

- **Resolusi tinggi**: minimal 1080p
- **Fokus pada UI**: crop bagian yang tidak relevan
- **Kontras jelas**: pastikan teks terbaca dengan baik
- **Mode terang** untuk sebagian besar screenshot (kecuali dark-mode.png)

### Format

- **Format**: PNG untuk UI screenshot (lossless)
- **Ukuran file**: kompres jika >500KB per file (gunakan TinyPNG atau ImageOptim)
- **Naming**: sesuai daftar di atas (lowercase, dash-separated)

## Setelah Screenshot Diambil

1. Simpan semua file di folder `assets/screenshots/`
2. Update `pubspec.yaml` jika belum ada:
   ```yaml
   flutter:
     assets:
       - assets/screenshots/
   ```
3. Verifikasi di README bahwa semua gambar tampil dengan benar
4. Commit dan push ke repository

## Alternatif: Mockup Generator

Jika ingin hasil lebih profesional, gunakan:
- **Figma**: Frame screenshot dalam device mockup
- **Mockuphone**: https://mockuphone.com/
- **Smartmockups**: https://smartmockups.com/

Export sebagai PNG dan simpan di folder ini.
