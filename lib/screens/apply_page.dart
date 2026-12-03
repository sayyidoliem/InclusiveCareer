import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../models/job_application.dart';
import '../state/user_data_controller.dart';
import '../utils/application_cv_storage.dart';

/// Formulir lamaran. Lamaran disimpan di perangkat karena backend belum tersedia.
class ApplyPage extends StatefulWidget {
  const ApplyPage({super.key, required this.job});

  final Job job;

  static Route<void> route(Job job) {
    return MaterialPageRoute<void>(builder: (_) => ApplyPage(job: job));
  }

  @override
  State<ApplyPage> createState() => _ApplyPageState();
}

class _ApplyPageState extends State<ApplyPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _accommodationController =
      TextEditingController();
  PlatformFile? _selectedCv;
  int? _selectedCvSize;
  String? _defaultCvFileName;
  String? _defaultCvStorageReference;
  bool _initializedFromProfile = false;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromProfile) return;
    _initializedFromProfile = true;
    final profile = context.read<UserDataController>().userProfile;
    if (_nameController.text.isEmpty && profile.fullName.isNotEmpty) {
      _nameController.text = profile.fullName;
    }
    if (_emailController.text.isEmpty && profile.email.isNotEmpty) {
      _emailController.text = profile.email;
    }
    if (_messageController.text.isEmpty) {
      final parts = <String>[
        if (profile.summary.isNotEmpty) profile.summary,
        if (profile.experience.isNotEmpty) profile.experience,
        if (profile.skills.isNotEmpty)
          'Keahlian: ${profile.skills.join(', ')}',
        if (profile.phone.isNotEmpty) 'Telepon: ${profile.phone}',
      ];
      if (parts.isNotEmpty) {
        _messageController.text = parts.join('\n\n');
      }
    }
    if (profile.hasDefaultCv) {
      _defaultCvFileName = profile.defaultCvFileName;
      _defaultCvStorageReference = profile.defaultCvStorageReference;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    _accommodationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    final cv = _selectedCv;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final userDataController = context.read<UserDataController>();

    setState(() => _isSubmitting = true);
    String? cvStorageReference;
    try {
      if (cv != null) {
        cvStorageReference = await storeApplicationCv(cv);
      }
      final accommodation = _accommodationController.text.trim();
      final application = JobApplication(
        jobId: widget.job.id,
        jobTitle: widget.job.title,
        company: widget.job.company,
        applicantName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        message: _messageController.text.trim(),
        accommodationNeeds: accommodation.isEmpty ? null : accommodation,
        cvFileName: cv?.name ?? _defaultCvFileName,
        cvStorageReference: cvStorageReference ?? _defaultCvStorageReference,
        submittedAt: DateTime.now(),
      );
      final saved = await userDataController.addApplication(application);
      if (!mounted) return;
      if (!saved) {
        if (cvStorageReference != null) {
          await deleteApplicationCv(cvStorageReference);
        }
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Lamaran gagal disimpan. Periksa ruang penyimpanan.'),
          ),
        );
        return;
      }

      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Lamaran disimpan di perangkat ini. Perusahaan belum menerima lamaran.',
          ),
        ),
      );
    } on ApplicationCvStorageException catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on PlatformException catch (error) {
      if (cvStorageReference != null) {
        await deleteApplicationCv(cvStorageReference);
      }
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Penyimpanan lamaran gagal: ${error.message ?? error.code}',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _pickCv() async {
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
      setState(() {
        _selectedCv = file;
        _selectedCvSize = size;
      });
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

  static String? _required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  static String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email wajib diisi.';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return pattern.hasMatch(email) ? null : 'Format email belum benar.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Lamar Lowongan')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    widget.job.title,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Text(widget.job.company),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Nama lengkap',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => _required(value, 'Nama wajib diisi.'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _messageController,
                  minLines: 4,
                  maxLines: 8,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: 'Pengalaman atau alasan melamar',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) =>
                      _required(value, 'Bagian ini wajib diisi.'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _accommodationController,
                  minLines: 2,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: 'Kebutuhan akomodasi (opsional)',
                    helperText:
                        'Contoh: juru bahasa isyarat saat wawancara, soal dalam format teks, atau waktu tambahan saat tes.',
                    helperMaxLines: 3,
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _isSubmitting ? null : _pickCv,
                  icon: const Icon(Icons.upload_file),
                  label: Text(
                    _selectedCv == null && _defaultCvFileName == null
                        ? 'Unggah CV opsional (PDF/DOC/DOCX)'
                        : 'Ganti CV',
                  ),
                ),
                if (_selectedCv == null && _defaultCvFileName != null) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(_defaultCvFileName!),
                    subtitle: const Text('CV default dari Profil Saya'),
                    trailing: IconButton(
                      tooltip: 'Hapus CV default untuk lamaran ini',
                      onPressed: _isSubmitting
                          ? null
                          : () => setState(() {
                              _defaultCvFileName = null;
                              _defaultCvStorageReference = null;
                            }),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
                if (_selectedCv != null) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(_selectedCv!.name),
                    subtitle: Text(
                      '${((_selectedCvSize ?? 0) / 1024).ceil()} KB · maksimal 2 MB',
                    ),
                    trailing: IconButton(
                      tooltip: 'Hapus CV yang dipilih',
                      onPressed: _isSubmitting
                          ? null
                          : () => setState(() {
                              _selectedCv = null;
                              _selectedCvSize = null;
                            }),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Lamaran disimpan di perangkat ini. Jika melampirkan CV, file juga disimpan lokal. Perusahaan belum menerima lamaran karena layanan pengiriman belum terhubung.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: Text(
                    _isSubmitting ? 'Menyimpan...' : 'Ajukan lamaran',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
