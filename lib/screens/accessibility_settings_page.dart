import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/disability.dart';
import '../models/facility.dart';
import '../state/accessibility_controller.dart';
import '../state/language_controller.dart';
import '../state/user_data_controller.dart';
import '../utils/accessibility_feedback.dart';
import '../widgets/multi_select_dialog.dart';

/// Pengaturan tampilan dan profil kebutuhan aksesibilitas pengguna.
class AccessibilitySettingsPage extends StatelessWidget {
  const AccessibilitySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final displayController = context.watch<AccessibilityController>();
    final userData = context.watch<UserDataController>();
    final settings = displayController.settings;
    final theme = Theme.of(context);
    final percent = (settings.textScale * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Aksesibilitas')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Atur tampilan aplikasi dan simpan kebutuhan Anda. Pengaturan langsung berlaku dan disimpan di perangkat ini.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              _SectionHeading('Profil kebutuhan saya'),
              Text(
                'Pilihan ini dipakai untuk menghitung kecocokan lowongan. Anda tidak perlu memilih jenis disabilitas jika tidak ingin menyimpannya.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.accessibility_new),
                  title: const Text('Jenis kebutuhan'),
                  subtitle: Text(
                    userData.profileDisabilities.isEmpty
                        ? 'Belum dipilih'
                        : userData.profileDisabilities
                              .map((need) => need.label)
                              .join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: () async {
                    final selected =
                        await showMultiSelectDialog<DisabilityType>(
                          context: context,
                          title: 'Pilih jenis kebutuhan',
                          options: DisabilityType.values,
                          selected: userData.profileDisabilities,
                          labelFor: (need) => need.label,
                          iconFor: (need) => need.icon,
                        );
                    if (selected != null && context.mounted) {
                      await context
                          .read<UserDataController>()
                          .updateAccessibilityProfile(disabilities: selected);
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.add_location_alt_outlined),
                  title: const Text('Fasilitas yang saya perlukan'),
                  subtitle: Text(
                    userData.profileFacilities.isEmpty
                        ? 'Belum dipilih'
                        : userData.profileFacilities
                              .map((facility) => facility.label)
                              .join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: () async {
                    final selected = await showMultiSelectDialog<Facility>(
                      context: context,
                      title: 'Pilih fasilitas yang diperlukan',
                      options: Facility.values,
                      selected: userData.profileFacilities,
                      labelFor: (facility) => facility.label,
                      iconFor: (facility) => facility.icon,
                    );
                    if (selected != null && context.mounted) {
                      await context
                          .read<UserDataController>()
                          .updateAccessibilityProfile(facilities: selected);
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Text(
                userData.hasAccessibilityProfile
                    ? 'Profil aktif. Kecocokan akan terlihat di kartu dan detail lowongan.'
                    : 'Profil belum diisi. Anda tetap dapat mencari lowongan tanpa personalisasi.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 28),
              _SectionHeading('Bahasa / Language'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.translate),
                  title: const Text('Bahasa aplikasi'),
                  subtitle: Text(
                    context.watch<LanguageController?>()?.language.label ??
                        'Bahasa Indonesia',
                  ),
                  trailing: DropdownButton<AppLanguage>(
                    value:
                        context.watch<LanguageController?>()?.language ??
                        AppLanguage.indonesian,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final language in AppLanguage.values)
                        DropdownMenuItem(
                          value: language,
                          child: Text(language.label),
                        ),
                    ],
                    onChanged: (language) {
                      if (language != null) {
                        context.read<LanguageController?>()?.setLanguage(
                          language,
                        );
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 28),
              _SectionHeading('Tampilan aplikasi'),
              Semantics(
                header: true,
                child: Text(
                  'Ukuran teks: $percent%',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Slider(
                value: settings.textScale,
                min: AccessibilitySettings.minTextScale,
                max: AccessibilitySettings.maxTextScale,
                divisions: 11,
                label: '$percent%',
                semanticFormatterCallback: (value) =>
                    '${(value * 100).round()} persen',
                onChanged: displayController.setTextScale,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.colorScheme.outline),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contoh tampilan teks',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      settings.simpleLanguage
                          ? 'Cari pekerjaan yang sesuai. Baca tugas, jadwal, gaji, dan fasilitasnya.'
                          : 'Lowongan kerja yang ramah disabilitas, mudah dibaca, dan mudah dipahami.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('Kontras tinggi'),
                subtitle: const Text(
                  'Memperjelas warna teks dan latar belakang.',
                ),
                value: settings.highContrast,
                onChanged: displayController.setHighContrast,
              ),
              SwitchListTile(
                title: const Text('Teks lebih tebal'),
                subtitle: const Text(
                  'Membuat seluruh teks aplikasi lebih tebal.',
                ),
                value: settings.boldText,
                onChanged: displayController.setBoldText,
              ),
              SwitchListTile(
                title: const Text('Mode gelap'),
                subtitle: const Text(
                  'Mengurangi cahaya layar pada kondisi gelap.',
                ),
                value: settings.darkMode,
                onChanged: displayController.setDarkMode,
              ),
              SwitchListTile(
                title: const Text('Bahasa lebih sederhana'),
                subtitle: const Text(
                  'Menampilkan ringkasan lowongan dengan kalimat singkat di halaman detail.',
                ),
                value: settings.simpleLanguage,
                onChanged: displayController.setSimpleLanguage,
              ),
              SwitchListTile(
                title: const Text('Kurangi animasi'),
                subtitle: const Text(
                  'Menghilangkan efek transisi antarhalaman.',
                ),
                value: settings.reduceMotion,
                onChanged: displayController.setReduceMotion,
              ),
              const SizedBox(height: 28),
              _SectionHeading('Umpan balik & bantuan suara'),
              Text(
                'Pilih mode otomatis untuk mengikuti pengaturan sistem HP, atau mode manual untuk mengatur getar dan pembaca suara sendiri.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              SegmentedButton<AccessibilityFeedbackMode>(
                segments: const [
                  ButtonSegment(
                    value: AccessibilityFeedbackMode.auto,
                    icon: Icon(Icons.phone_android),
                    label: Text('Otomatis (Sistem HP)'),
                  ),
                  ButtonSegment(
                    value: AccessibilityFeedbackMode.manual,
                    icon: Icon(Icons.tune),
                    label: Text('Manual'),
                  ),
                ],
                selected: {settings.feedbackMode},
                onSelectionChanged: (selected) {
                  final mode = selected.first;
                  displayController.setFeedbackMode(mode);
                  AccessibilityFeedbackService.instance.triggerHaptic(context);
                },
              ),
              const SizedBox(height: 12),
              if (settings.feedbackMode == AccessibilityFeedbackMode.auto) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Mengikuti sistem HP',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Getar (Haptic): mengikuti pengaturan getar sentuhan di HP Anda.\n'
                          '• Text-to-Speech: aktif otomatis saat TalkBack / pembaca layar sistem menyala (${(MediaQuery.maybeAccessibleNavigationOf(context) ?? false) ? "Saat ini aktif" : "Saat ini tidak aktif"}).',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                SwitchListTile(
                  title: const Text('Umpan balik getar (Haptic)'),
                  subtitle: const Text(
                    'Memberikan getaran ringan saat menekan tombol atau memilih kartu.',
                  ),
                  value: settings.manualHapticEnabled,
                  onChanged: (value) {
                    displayController.setManualHapticEnabled(value);
                    if (value) {
                      AccessibilityFeedbackService.instance.triggerHaptic(
                        context,
                        force: true,
                      );
                    }
                  },
                ),
                SwitchListTile(
                  title: const Text('Text-to-Speech (Pembaca suara)'),
                  subtitle: const Text(
                    'Membacakan informasi lowongan dan tombol secara otomatis.',
                  ),
                  value: settings.manualTtsEnabled,
                  onChanged: (value) {
                    displayController.setManualTtsEnabled(value);
                    if (value) {
                      AccessibilityFeedbackService.instance.speak(
                        context,
                        'Pembaca suara diaktifkan.',
                        force: true,
                      );
                    } else {
                      AccessibilityFeedbackService.instance.stopSpeaking();
                    }
                  },
                ),
                if (settings.manualTtsEnabled) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Kecepatan bicara: ${(settings.ttsSpeechRate * 100).round()}%',
                    style: theme.textTheme.titleMedium,
                  ),
                  Slider(
                    value: settings.ttsSpeechRate,
                    min: AccessibilitySettings.minTtsSpeechRate,
                    max: AccessibilitySettings.maxTtsSpeechRate,
                    divisions: 6,
                    label: '${(settings.ttsSpeechRate * 100).round()}%',
                    semanticFormatterCallback: (value) =>
                        '${(value * 100).round()} persen',
                    onChanged: displayController.setTtsSpeechRate,
                  ),
                ],
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      AccessibilityFeedbackService.instance.triggerHaptic(
                        context,
                        type: HapticType.medium,
                        force: true,
                      );
                    },
                    icon: const Icon(Icons.vibration),
                    label: const Text('Uji Getar'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      AccessibilityFeedbackService.instance.speak(
                        context,
                        'Ini adalah contoh suara pembaca layar Inclusive Career.',
                        force: true,
                      );
                    },
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Uji Suara'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: displayController.resetToDefaults,
                child: const Text('Kembalikan tampilan ke standar'),
              ),
              const SizedBox(height: 16),
              Text(
                'Aplikasi mendukung pembaca layar melalui label semantik, teks yang dapat diperbesar, tombol besar, navigasi keyboard, dan informasi yang tidak hanya dibedakan dengan warna.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Data profil, lamaran, lowongan tersimpan, dan survei Anda saat ini hanya disimpan di perangkat ini.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
