import 'package:flutter/material.dart';
import 'employer_auth_page.dart';
import 'home_shell.dart';

/// Pintu masuk aplikasi. Semua pengguna memilih peran sebelum masuk.
class AuthEntryPage extends StatelessWidget {
  const AuthEntryPage({super.key});

  void _enterCandidate(BuildContext context) {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  void _enterEmployer(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EmployerAuthPage()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colors.primary, colors.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            semanticLabel: 'Logo InclusiveCareer',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'InclusiveCareer',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: colors.onPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Karier yang lebih terbuka dan inklusif untuk semua.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: colors.onPrimary.withValues(alpha: .9),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Masuk sebagai',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih peran untuk melanjutkan ke ruang kerja Anda.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: colors.primaryContainer,
                        child: Icon(
                          Icons.person_search,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      title: const Text('Pencari kerja'),
                      subtitle: const Text(
                        'Cari lowongan, simpan, dan kelola lamaran.',
                      ),
                      trailing: const Icon(Icons.arrow_forward),
                      onTap: () => _enterCandidate(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: colors.secondaryContainer,
                        child: Icon(
                          Icons.business_center,
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      title: const Text('Pemberi kerja'),
                      subtitle: const Text(
                        'Kelola lowongan, kandidat, dan profil perusahaan.',
                      ),
                      trailing: const Icon(Icons.arrow_forward),
                      onTap: () => _enterEmployer(context),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Autentikasi saat ini adalah dummy untuk prototipe.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
