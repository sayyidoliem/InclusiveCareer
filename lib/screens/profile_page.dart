import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../state/user_data_controller.dart';
import '../utils/application_cv_storage.dart';
import 'employer_auth_page.dart';

/// Halaman Profil Saya untuk menyimpan data diri, keahlian, pengalaman, dan CV default.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _skillInputController = TextEditingController();

  final List<String> _skills = [];
  String? _cvFileName;
  String? _cvStorageReference;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final profile = context.read<UserDataController>().userProfile;
    _nameController.text = profile.fullName;
    _emailController.text = profile.email;
    _phoneController.text = profile.phone;
    _summaryController.text = profile.summary;
    _experienceController.text = profile.experience;
    _skills.addAll(profile.skills);
    _cvFileName = profile.defaultCvFileName;
    _cvStorageReference = profile.defaultCvStorageReference;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _summaryController.dispose();
    _experienceController.dispose();
    _skillInputController.dispose();
    super.dispose();
  }

  void _addSkill() {
    final raw = _skillInputController.text.trim();
    if (raw.isEmpty) return;
    final parts = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    setState(() {
      for (final skill in parts) {
        if (!_skills.any((s) => s.toLowerCase() == skill.toLowerCase())) {
          _skills.add(skill);
        }
      }
      _skillInputController.clear();
    });
  }

  Future<void> _pickDefaultCv() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx'],
      );
      if (!mounted || files.isEmpty) return;
      final file = files.single;
      if (!const {
        'pdf',
        'doc',
        'docx',
      }.contains(file.extension?.toLowerCase())) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Pilih CV berformat PDF, DOC, atau DOCX.'),
          ),
        );
        return;
      }
      final size = await file.length();
      if (!mounted) return;
      if (size == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Ukuran file CV tidak dapat dibaca.')),
        );
        return;
      }
      if (size > maxApplicationCvBytes) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Ukuran CV maksimal 2 MB.')),
        );
        return;
      }
      final ref = await storeApplicationCv(file);
      if (!mounted) return;
      if (_cvStorageReference != null && _cvStorageReference != ref) {
        await deleteApplicationCv(_cvStorageReference!);
      }
      setState(() {
        _cvFileName = file.name;
        _cvStorageReference = ref;
      });
    } on ApplicationCvStorageException catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on PlatformException catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'File CV tidak dapat dipilih: ${error.message ?? error.code}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _removeDefaultCv() async {
    final ref = _cvStorageReference;
    setState(() {
      _cvFileName = null;
      _cvStorageReference = null;
    });
    if (ref != null) {
      await deleteApplicationCv(ref);
    }
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    final controller = context.read<UserDataController>();
    try {
      final profile = UserProfile(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        summary: _summaryController.text.trim(),
        skills: List<String>.unmodifiable(_skills),
        experience: _experienceController.text.trim(),
        defaultCvFileName: _cvFileName,
        defaultCvStorageReference: _cvStorageReference,
      );
      await controller.updateUserProfile(profile);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil berhasil disimpan.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  static String? _validateOptionalEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return null;
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return pattern.hasMatch(email) ? null : 'Format email belum benar.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            tooltip: 'Dashboard pemberi kerja',
            icon: const Icon(Icons.business_center_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const EmployerAuthPage())),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Data profil ini digunakan untuk mengisi formulir lamaran kerja secara otomatis.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text('Data Diri', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama lengkap',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: _validateOptionalEmail,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nomor telepon',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(
                    'Ringkasan & Pengalaman',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _summaryController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Ringkasan diri',
                    hintText:
                        'Ceritakan secara singkat latar belakang dan minat karier Anda.',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _experienceController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Pengalaman kerja / proyek',
                    hintText:
                        'Contoh: Admin Operasional di PT Maju (2022–2024)',
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text('Keahlian', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _skillInputController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addSkill(),
                        decoration: const InputDecoration(
                          labelText: 'Tambah keahlian',
                          hintText: 'Contoh: Desain UI, Excel, Komunikasi',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      onPressed: _addSkill,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                if (_skills.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final skill in _skills)
                        InputChip(
                          label: Text(skill),
                          onDeleted: () =>
                              setState(() => _skills.remove(skill)),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text('CV Default', style: theme.textTheme.titleMedium),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_cvFileName != null)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              Icons.description_outlined,
                              color: colorScheme.primary,
                            ),
                            title: Text(_cvFileName!),
                            subtitle: const Text('Siap digunakan saat melamar'),
                            trailing: IconButton(
                              tooltip: 'Hapus CV default',
                              onPressed: _removeDefaultCv,
                              icon: const Icon(Icons.delete_outline),
                            ),
                          )
                        else
                          Text(
                            'Belum ada CV default. Unggah PDF, DOC, atau DOCX (maks. 2 MB).',
                            style: theme.textTheme.bodySmall,
                          ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _pickDefaultCv,
                          icon: const Icon(Icons.upload_file),
                          label: Text(
                            _cvFileName == null ? 'Unggah CV' : 'Ganti CV',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'Menyimpan...' : 'Simpan profil'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
