import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/saved_job_search.dart';
import '../state/job_catalog.dart';
import '../state/user_data_controller.dart';
import '../utils/job_filter.dart';
import '../widgets/job_card.dart';
import '../widgets/message_view.dart';
import 'job_detail_page.dart';

/// Menampilkan lowongan yang cocok dengan pencarian tersimpan.
class SavedSearchAlertsPage extends StatelessWidget {
  const SavedSearchAlertsPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (_) => const SavedSearchAlertsPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<JobCatalog>();
    final userData = context.watch<UserDataController>();
    final search = userData.savedJobSearch;

    return Scaffold(
      appBar: AppBar(title: const Text('Lowongan yang cocok')),
      body: _buildBody(context, catalog, userData, search),
    );
  }

  Widget _buildBody(
    BuildContext context,
    JobCatalog catalog,
    UserDataController userData,
    SavedJobSearch? search,
  ) {
    if (catalog.isLoading && catalog.jobs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (catalog.error != null) {
      return MessageView(
        icon: Icons.cloud_off_outlined,
        title: 'Lowongan belum bisa dimuat',
        message: 'Periksa koneksi, lalu coba lagi.',
        actionLabel: 'Coba lagi',
        onAction: catalog.load,
      );
    }
    if (search == null) {
      return const MessageView(
        icon: Icons.notifications_none,
        title: 'Belum ada pencarian tersimpan',
        message:
            'Simpan filter dari halaman Cari Kerja untuk melihat lowongan yang cocok di sini.',
      );
    }

    final matches = filterSavedJobSearch(
      catalog.jobs,
      search: search,
      profileDisabilities: userData.profileDisabilities,
      profileFacilities: userData.profileFacilities,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${matches.length} lowongan cocok saat ini',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Daftar ini memakai filter tersimpan dan data lowongan yang tersedia. '
                          'Pembaruan hanya terjadi saat katalog dimuat; notifikasi push di latar belum tersedia.',
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: userData.clearSavedJobSearch,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Hapus pencarian tersimpan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (matches.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: MessageView(
                  icon: Icons.notifications_off_outlined,
                  title: 'Belum ada lowongan yang cocok',
                  message:
                      'Saat ini tidak ada lowongan yang memenuhi seluruh filter tersimpan.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList.separated(
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final job = matches[index];
                    return JobCard(
                      job: job,
                      onTap: () =>
                          Navigator.of(context).push(JobDetailPage.route(job)),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
