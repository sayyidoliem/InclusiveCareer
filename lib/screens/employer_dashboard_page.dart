import 'package:flutter/material.dart';
import 'auth_entry_page.dart';
import 'accessibility_settings_page.dart';
import '../utils/accessibility_feedback.dart';

class EmployerDashboardPage extends StatefulWidget {
  const EmployerDashboardPage({super.key});

  @override
  State<EmployerDashboardPage> createState() => _EmployerDashboardPageState();
}

class _EmployerDashboardPageState extends State<EmployerDashboardPage> {
  int _selectedIndex = 0;
  final _jobs = <_EmployerJob>[
    const _EmployerJob('Customer Support Specialist', 'Aktif', 18, 'Remote'),
    const _EmployerJob('Data Entry Associate', 'Aktif', 7, 'Hibrida'),
    const _EmployerJob('UI/UX Designer', 'Draft', 0, 'Remote'),
  ];

  void _showComingSoon(String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(message),
        content: Text(
          'Data $message berhasil dibuka dalam mode demo. Perubahan akan tersimpan selama sesi ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthEntryPage()),
      (route) => false,
    );
  }

  Future<void> _showCreateJobDialog() async {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final created = await showDialog<_EmployerJob>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buat lowongan baru'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Nama posisi'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama posisi wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Cara kerja',
                  hintText: 'Contoh: Remote',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Cara kerja wajib diisi.'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  context,
                  _EmployerJob(
                    titleController.text.trim(),
                    'Draft',
                    0,
                    locationController.text.trim(),
                  ),
                );
              }
            },
            child: const Text('Simpan draft'),
          ),
        ],
      ),
    );
    titleController.dispose();
    locationController.dispose();
    if (!mounted || created == null) return;
    setState(() => _jobs.insert(0, created));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Draft lowongan berhasil dibuat.')),
    );
  }

  void _showCandidateDialog(String name, String role, String status) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(role, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text('Status: $status'),
            const SizedBox(height: 12),
            const Text(
              'Kebutuhan akomodasi: belum diisi. Gunakan percakapan yang inklusif untuk mengonfirmasi kebutuhan kandidat.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showComingSoon('Jadwalkan wawancara');
            },
            child: const Text('Jadwalkan wawancara'),
          ),
        ],
      ),
    );
  }

  void _showCompanyEditor() {
    final controller = TextEditingController(
      text: 'PT Sinar Komunikasi Digital',
    );
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profil perusahaan'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nama perusahaan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('Profil perusahaan diperbarui.')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;
    final pages = [_overview(), _jobsPage(), _candidatesPage(), _companyPage()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pemberi Kerja'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => _showComingSoon('Notifikasi'),
            icon: const Badge(
              label: Text('3'),
              child: Icon(Icons.notifications_none),
            ),
          ),
          IconButton(
            tooltip: 'Pengaturan aksesibilitas',
            onPressed: () {
              AccessibilityFeedbackService.instance.triggerHaptic(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AccessibilitySettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.accessibility_new),
          ),
          IconButton(
            tooltip: 'Bacakan ringkasan dashboard',
            onPressed: () {
              AccessibilityFeedbackService.instance.triggerHaptic(context);
              AccessibilityFeedbackService.instance.speak(
                context,
                'Dashboard pemberi kerja. Dua lowongan aktif, dua puluh lima lamaran baru, dan profil inklusi delapan puluh dua persen.',
                force: true,
              );
            },
            icon: const Icon(Icons.volume_up_outlined),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: const CircleAvatar(
              backgroundImage: AssetImage('assets/images/logo.jpg'),
              child: SizedBox.shrink(),
            ),
          ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (value) {
                    AccessibilityFeedbackService.instance.triggerHaptic(
                      context,
                    );
                    setState(() => _selectedIndex = value);
                  },
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard),
                      label: Text('Ringkasan'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.work_outline),
                      selectedIcon: Icon(Icons.work),
                      label: Text('Lowongan'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people_outline),
                      selectedIcon: Icon(Icons.people),
                      label: Text('Kandidat'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.business_outlined),
                      selectedIcon: Icon(Icons.business),
                      label: Text('Perusahaan'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages[_selectedIndex]),
              ],
            )
          : pages[_selectedIndex],
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (value) {
                AccessibilityFeedbackService.instance.triggerHaptic(context);
                setState(() => _selectedIndex = value);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Ringkasan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  selectedIcon: Icon(Icons.work),
                  label: 'Lowongan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'Kandidat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.business_outlined),
                  selectedIcon: Icon(Icons.business),
                  label: 'Perusahaan',
                ),
              ],
            ),
    );
  }

  Widget _overview() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Selamat datang, Sinar Komunikasi Digital',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Berikut ringkasan aktivitas rekrutmen Anda minggu ini.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 650 ? 4 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: const [
                _MetricCard(
                  icon: Icons.work_outline,
                  label: 'Lowongan aktif',
                  value: '2',
                  color: Color(0xFF0E76A8),
                ),
                _MetricCard(
                  icon: Icons.people_outline,
                  label: 'Lamaran baru',
                  value: '25',
                  color: Color(0xFF34A853),
                ),
                _MetricCard(
                  icon: Icons.visibility_outlined,
                  label: 'Dilihat minggu ini',
                  value: '186',
                  color: Color(0xFFF57C00),
                ),
                _MetricCard(
                  icon: Icons.accessibility_new,
                  label: 'Profil inklusi',
                  value: '82%',
                  color: Color(0xFF7B61FF),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        _sectionHeader(
          'Perlu perhatian',
          'Lihat semua',
          () => setState(() => _selectedIndex = 2),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: const Text('7 kandidat menunggu ditinjau'),
                subtitle: const Text('Data Entry Associate'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() => _selectedIndex = 2),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.edit_outlined)),
                title: const Text('Lengkapi profil aksesibilitas'),
                subtitle: const Text('Profil perusahaan 82% lengkap'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() => _selectedIndex = 3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _sectionHeader(
          'Lowongan terbaru',
          'Kelola lowongan',
          () => setState(() => _selectedIndex = 1),
        ),
        Card(child: Column(children: [for (final job in _jobs) _jobTile(job)])),
      ],
    );
  }

  Widget _jobsPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _pageHeader(
          'Lowongan Anda',
          'Kelola dan pantau performa lowongan kerja.',
        ),
        FilledButton.icon(
          onPressed: _showCreateJobDialog,
          icon: const Icon(Icons.add),
          label: const Text('Buat lowongan baru'),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [for (final job in _jobs) _jobTile(job, detailed: true)],
          ),
        ),
      ],
    );
  }

  Widget _candidatesPage() {
    const candidates = [
      (
        'Rina Pratama',
        'Customer Support Specialist',
        'Baru',
        Icons.visibility_outlined,
      ),
      (
        'Dimas Setiawan',
        'Data Entry Associate',
        'Ditinjau',
        Icons.check_circle_outline,
      ),
      (
        'Sari Wulandari',
        'Data Entry Associate',
        'Wawancara',
        Icons.event_outlined,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _pageHeader(
          'Kandidat',
          'Tinjau kandidat dengan proses yang lebih inklusif.',
        ),
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Cari nama atau posisi',
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final candidate in candidates)
                ListTile(
                  leading: CircleAvatar(
                    child: Text(candidate.$1.substring(0, 1)),
                  ),
                  title: Text(candidate.$1),
                  subtitle: Text(candidate.$2),
                  trailing: Chip(label: Text(candidate.$3)),
                  onTap: () => _showCandidateDialog(
                    candidate.$1,
                    candidate.$2,
                    candidate.$3,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _companyPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _pageHeader(
          'Profil perusahaan',
          'Informasi ini membantu kandidat memahami lingkungan kerja Anda.',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: const Icon(Icons.business),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'PT Sinar Komunikasi Digital',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const LinearProgressIndicator(value: .82),
                const SizedBox(height: 8),
                const Text('Profil inklusi 82% lengkap'),
                const SizedBox(height: 16),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.verified_outlined),
                  title: Text('Perusahaan terverifikasi'),
                  subtitle: Text('Verifikasi terakhir: 12 Januari 2026'),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.accessible_forward),
                  title: Text('Kebijakan akomodasi tersedia'),
                  subtitle: Text(
                    'Permintaan akomodasi dapat diajukan kandidat',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _showCompanyEditor,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit profil perusahaan'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _pageHeader(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(subtitle),
      ],
    ),
  );
  Widget _sectionHeader(String title, String action, VoidCallback onTap) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge),
      TextButton(onPressed: onTap, child: Text(action)),
    ],
  );
  Widget _jobTile(_EmployerJob job, {bool detailed = false}) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: const Icon(Icons.work_outline),
    ),
    title: Text(job.title),
    subtitle: Text('${job.arrangement} · ${job.applications} lamaran'),
    trailing: Chip(label: Text(job.status)),
    onTap: () => _showComingSoon(detailed ? 'Detail lowongan' : 'Lowongan'),
  );
}

class _EmployerJob {
  const _EmployerJob(
    this.title,
    this.status,
    this.applications,
    this.arrangement,
  );
  final String title;
  final String status;
  final int applications;
  final String arrangement;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}
