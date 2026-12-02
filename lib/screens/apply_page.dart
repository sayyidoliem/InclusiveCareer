import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/job.dart';
import '../models/job_application.dart';
import '../state/user_data_controller.dart';
import '../utils/application_email.dart';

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
  bool _isSubmitting = false;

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

    setState(() => _isSubmitting = true);

    final accommodation = _accommodationController.text.trim();
    final application = JobApplication(
      jobId: widget.job.id,
      jobTitle: widget.job.title,
      company: widget.job.company,
      applicantName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      message: _messageController.text.trim(),
      accommodationNeeds: accommodation.isEmpty ? null : accommodation,
      submittedAt: DateTime.now(),
    );

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await context.read<UserDataController>().addApplication(application);

    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Draf lamaran disimpan di perangkat ini.')),
    );
  }

  Future<void> _openEmailDraft() async {
    if (_isSubmitting) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final accommodation = _accommodationController.text.trim();
    final uri = buildApplicationEmailDraft(
      widget.job,
      applicantName: _nameController.text.trim(),
      applicantEmail: _emailController.text.trim(),
      message: _messageController.text.trim(),
      accommodationNeeds: accommodation,
    );
    if (uri == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kontak email rekrutmen belum tersedia.')),
      );
      return;
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          opened
              ? 'Draf email dibuka. Periksa isinya lalu tekan Kirim di aplikasi email.'
              : 'Aplikasi email tidak dapat dibuka. Draf belum dikirim.',
        ),
      ),
    );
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
                Text(
                  'Anda dapat menyimpan draf di perangkat atau membuka draf email. Email tidak terkirim sebelum Anda menekan Kirim di aplikasi email.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: const Text('Simpan draf di perangkat'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _openEmailDraft,
                  icon: const Icon(Icons.email_outlined),
                  label: const Text('Buka draf email lamaran'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
