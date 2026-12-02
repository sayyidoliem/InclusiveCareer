import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/job.dart';
import '../state/job_catalog.dart';
import '../state/user_data_controller.dart';
import '../widgets/job_card.dart';
import '../widgets/message_view.dart';
import 'job_detail_page.dart';

/// Daftar lowongan yang disimpan pengguna.
class SavedJobsPage extends StatelessWidget {
  const SavedJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<JobCatalog>();
    final savedIds = context.watch<UserDataController>().savedJobIds;

    final savedJobs = <Job>[
      for (final id in savedIds) ?catalog.findById(id),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Tersimpan')),
      body: _buildBody(context, catalog, savedJobs),
    );
  }

  Widget _buildBody(
    BuildContext context,
    JobCatalog catalog,
    List<Job> savedJobs,
  ) {
    if (catalog.isLoading && catalog.jobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.error != null) {
      return MessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Lowongan belum bisa dimuat',
        message: 'Periksa koneksi Anda, lalu buka ulang aplikasi.',
      );
    }
    if (savedJobs.isEmpty) {
      return const MessageView(
        icon: Icons.bookmark_border,
        title: 'Belum ada lowongan tersimpan',
        message: 'Tekan ikon penanda pada lowongan untuk menyimpannya di sini.',
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: savedJobs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final job = savedJobs[index];
            return JobCard(
              job: job,
              onTap: () {
                Navigator.of(context).push(JobDetailPage.route(job));
              },
            );
          },
        ),
      ),
    );
  }
}
