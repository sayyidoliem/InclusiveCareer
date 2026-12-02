import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job_application.dart';
import '../state/user_data_controller.dart';
import '../widgets/message_view.dart';

/// Riwayat lamaran yang tersimpan di perangkat.
class ApplicationsPage extends StatelessWidget {
  const ApplicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final applications = context.watch<UserDataController>().applications;

    return Scaffold(
      appBar: AppBar(title: const Text('Lamaran Saya')),
      body: applications.isEmpty
          ? const MessageView(
              icon: Icons.assignment_outlined,
              title: 'Belum ada lamaran',
              message:
                  'Lamaran yang Anda simpan di perangkat akan muncul di sini.',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: applications.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _ApplicationCard(application: applications[index]),
                ),
              ),
            ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application});

  final JobApplication application;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accommodation = application.accommodationNeeds;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(application.jobTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(application.company),
            const SizedBox(height: 8),
            Text(
              'Disimpan ${_formatDateTime(application.submittedAt)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Status: tersimpan di perangkat ini; belum diterima perusahaan',
              style: theme.textTheme.bodyMedium,
            ),
            if (application.cvFileName != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.description_outlined),
                  const SizedBox(width: 8),
                  Expanded(child: Text('CV: ${application.cvFileName}')),
                ],
              ),
            ],
            if (accommodation != null) ...[
              const SizedBox(height: 8),
              Text('Kebutuhan akomodasi: $accommodation'),
            ],
          ],
        ),
      ),
    );
  }
}

const List<String> _monthNames = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _formatDateTime(DateTime date) {
  final month = _monthNames[date.month - 1];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${date.day} $month ${date.year}, $hour:$minute';
}
