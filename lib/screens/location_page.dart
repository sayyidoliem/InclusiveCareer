import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/job.dart';
import '../models/location_access.dart';
import '../models/location_report.dart';
import '../state/user_data_controller.dart';
import '../utils/location_photo_view.dart';
import 'location_report_form_page.dart';

/// Menampilkan alamat, rute, dan kondisi aksesibilitas tempat kerja.
class LocationPage extends StatefulWidget {
  const LocationPage({super.key, required this.job});

  final Job job;

  static Route<void> route(Job job) {
    return MaterialPageRoute<void>(builder: (_) => LocationPage(job: job));
  }

  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  late final TextEditingController _originController;

  bool get _isRemote => widget.job.workArrangement == WorkArrangement.remote;

  @override
  void initState() {
    super.initState();
    _originController = TextEditingController(
      text: context.read<UserDataController>().travelOrigin,
    );
  }

  @override
  void dispose() {
    _originController.dispose();
    super.dispose();
  }

  Future<void> _openMaps(String travelMode) async {
    final query = widget.job.locationAccess.mapQuery.trim();
    if (query.isEmpty) return;
    final origin = _originController.text.trim();
    final directions = <String, String>{
      'api': '1',
      'destination': query,
      'travelmode': travelMode,
      if (origin.isNotEmpty) 'origin': origin,
    };
    final uri = Uri.https('www.google.com', '/maps/dir/', directions);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aplikasi peta tidak dapat dibuka.')),
      );
    }
  }

  Future<void> _openReportForm() async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(LocationReportFormPage.route(widget.job));
    if (!mounted || saved != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan akses disimpan di perangkat ini.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final access = job.locationAccess;
    final reports = context.watch<UserDataController>().locationReportsForJob(
      job.id,
    );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Lokasi dan perjalanan')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            key: const ValueKey('location-page-list'),
            padding: const EdgeInsets.all(16),
            children: [
              Semantics(
                header: true,
                child: Text(job.title, style: theme.textTheme.headlineSmall),
              ),
              const SizedBox(height: 4),
              Text(job.company, style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),
              if (_isRemote)
                _RemoteLocationCard(access: access)
              else ...[
                _TravelOriginCard(
                  controller: _originController,
                  onSave: () async {
                    final saved = await context
                        .read<UserDataController>()
                        .saveTravelOrigin(_originController.text);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          saved
                              ? 'Titik awal disimpan di perangkat ini.'
                              : 'Titik awal gagal disimpan. Coba lagi.',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _AddressCard(job: job, access: access, onOpenMaps: _openMaps),
                const SizedBox(height: 12),
                _LocationMapCard(job: job),
                const SizedBox(height: 20),
                _Section(
                  title: 'Pilihan menuju lokasi',
                  icon: Icons.directions_transit,
                  children: [
                    if (access.transportOptions.isEmpty)
                      const Text('Informasi transportasi belum tersedia.')
                    else
                      for (final option in access.transportOptions)
                        _BulletText(option),
                    if (access.nearbyTransitDistanceMeters != null)
                      _BulletText(
                        'Jarak halte atau stasiun terdekat: '
                        '${access.nearbyTransitDistanceMeters} meter.',
                      )
                    else
                      const _BulletText(
                        'Jarak halte atau stasiun terdekat belum dicantumkan.',
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                _Section(
                  title: 'Catatan perjalanan',
                  icon: Icons.info_outline,
                  children: [
                    if (access.travelNotes.isEmpty)
                      const Text('Belum ada catatan perjalanan dari pengguna.'),
                    for (final note in access.travelNotes) _BulletText(note),
                  ],
                ),
              ],
              const SizedBox(height: 20),
              _Section(
                title: 'Akses di gedung',
                icon: Icons.accessible,
                children: [
                  if (access.entranceDescription.isNotEmpty)
                    Text(access.entranceDescription),
                  const SizedBox(height: 8),
                  _AccessStatus(
                    icon: Icons.accessible,
                    label: 'Ramah kursi roda',
                    value: access.wheelchairFriendly,
                  ),
                  _AccessStatus(
                    icon: Icons.stairs,
                    label: 'Rute tanpa tangga',
                    value: access.stairsFree,
                  ),
                  const SizedBox(height: 8),
                  if (access.accessibleFeatures.isEmpty)
                    const Text('Fasilitas akses belum dicantumkan.')
                  else
                    for (final feature in access.accessibleFeatures)
                      _BulletText(feature),
                ],
              ),
              const SizedBox(height: 20),
              _VerificationCard(access: access),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openReportForm,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('Laporkan akses dan unggah foto'),
                ),
              ),
              const SizedBox(height: 12),
              _LocalReportsSection(reports: reports),
              const SizedBox(height: 20),
              Text(
                'Informasi perjalanan dapat berubah. Hubungi perusahaan sebelum berangkat jika Anda membutuhkan penyesuaian atau pendampingan.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationMapCard extends StatelessWidget {
  const _LocationMapCard({required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final access = job.locationAccess;
    final exactLocation =
        access.latitude != null &&
        access.longitude != null &&
        access.latitude! >= -90 &&
        access.latitude! <= 90 &&
        access.longitude! >= -180 &&
        access.longitude! <= 180;
    final center = exactLocation
        ? LatLng(access.latitude!, access.longitude!)
        : _cityCenter(job.location) ?? const LatLng(-2.5, 118);
    final zoom = exactLocation
        ? 15.0
        : (_cityCenter(job.location) == null ? 4.5 : 11.0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Peta lokasi kerja',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(initialCenter: center, initialZoom: zoom),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.inclusivecareer.inclusive_career',
                  maxNativeZoom: 19,
                ),
                if (exactLocation)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: center,
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.location_pin,
                          color: Theme.of(context).colorScheme.error,
                          size: 44,
                          semanticLabel: 'Titik lokasi kerja',
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '© OpenStreetMap contributors',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  exactLocation
                      ? 'Titik peta berdasarkan koordinat lowongan. Status verifikasi akses lokasi ditampilkan terpisah.'
                      : 'Peta hanya menunjukkan area perkiraan ${job.location}. Titik kantor yang tepat belum tersedia; jangan anggap pin atau area ini sebagai lokasi terverifikasi.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

LatLng? _cityCenter(String location) {
  final value = location.toLowerCase();
  if (value.contains('bandung')) return const LatLng(-6.9175, 107.6191);
  if (value.contains('surabaya')) return const LatLng(-7.2575, 112.7521);
  if (value.contains('yogyakarta')) return const LatLng(-7.7956, 110.3695);
  if (value.contains('denpasar')) return const LatLng(-8.65, 115.2167);
  return null;
}

class _LocalReportsSection extends StatelessWidget {
  const _LocalReportsSection({required this.reports});

  final List<LocationReport> reports;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Laporan akses di perangkat ini',
      icon: Icons.photo_camera_back_outlined,
      children: [
        if (reports.isEmpty)
          const Text('Belum ada laporan pengguna yang disimpan di perangkat.')
        else
          for (final report in reports) ...[
            Text(
              'Laporan ${_formatDate(report.reportedAt)} · belum dikirim atau diverifikasi',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            _LocalAccessAnswer(
              label: 'Ramah kursi roda',
              value: report.wheelchairFriendly,
            ),
            _LocalAccessAnswer(
              label: 'Rute tanpa tangga',
              value: report.stairsFree,
            ),
            if (report.facilities.isNotEmpty)
              _BulletText(
                'Fasilitas terlihat: '
                '${report.facilities.map((facility) => facility.label).join(', ')}',
              ),
            if (report.comment.isNotEmpty)
              _BulletText('Catatan: ${report.comment}'),
            for (final photo in report.photosByArea.entries) ...[
              const SizedBox(height: 8),
              Semantics(
                label: 'Foto laporan: ${photo.key}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: buildLocationPhoto(photo.value),
                  ),
                ),
              ),
              Text(photo.key, style: Theme.of(context).textTheme.bodySmall),
            ],
            if (report != reports.last) const Divider(height: 24),
          ],
        const SizedBox(height: 8),
        Text(
          'Laporan ini hanya terlihat di perangkat Anda. Data akses resmi di atas tidak berubah.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _LocalAccessAnswer extends StatelessWidget {
  const _LocalAccessAnswer({required this.label, required this.value});

  final String label;
  final bool? value;

  @override
  Widget build(BuildContext context) {
    final answer = switch (value) {
      true => 'Ya',
      false => 'Tidak',
      null => 'Belum diketahui',
    };
    return _BulletText('$label: $answer');
  }
}

class _TravelOriginCard extends StatelessWidget {
  const _TravelOriginCard({required this.controller, required this.onSave});

  final TextEditingController controller;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Titik awal perjalanan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Kota atau alamat awal',
                hintText: 'Contoh: Stasiun Bandung',
                prefixIcon: Icon(Icons.my_location_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Google Maps akan menghitung jarak dan waktu dari titik ini. Aplikasi belum memverifikasi aksesibilitas rute.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.bookmark_outline),
                label: const Text('Simpan titik awal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemoteLocationCard extends StatelessWidget {
  const _RemoteLocationCard({required this.access});

  final LocationAccess access;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.home_work_outlined,
              color: theme.colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kerja jarak jauh',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    access.address,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  if (access.travelNotes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final note in access.travelNotes)
                      Text(
                        '• $note',
                        style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.job,
    required this.access,
    required this.onOpenMaps,
  });

  final Job job;
  final LocationAccess access;
  final ValueChanged<String> onOpenMaps;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alamat kerja',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      SelectableText(access.address),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: access.mapQuery.trim().isEmpty
                      ? null
                      : () => onOpenMaps('driving'),
                  icon: const Icon(Icons.directions_car_outlined),
                  label: const Text('Kendaraan'),
                ),
                OutlinedButton.icon(
                  onPressed: access.mapQuery.trim().isEmpty
                      ? null
                      : () => onOpenMaps('transit'),
                  icon: const Icon(Icons.directions_transit),
                  label: const Text('Transportasi umum'),
                ),
                OutlinedButton.icon(
                  onPressed: access.mapQuery.trim().isEmpty
                      ? null
                      : () => onOpenMaps('walking'),
                  icon: const Icon(Icons.directions_walk),
                  label: const Text('Berjalan kaki'),
                ),
                OutlinedButton.icon(
                  onPressed: access.mapQuery.trim().isEmpty
                      ? null
                      : () => onOpenMaps('two-wheeler'),
                  icon: const Icon(Icons.two_wheeler_outlined),
                  label: const Text('Motor / ojek'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Titik awal mengikuti lokasi Anda di aplikasi peta. Rute peta belum menjamin bebas tangga atau ramah kursi roda; periksa status akses lokasi di bawah.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.access});

  final LocationAccess access;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = access.lastVerified;
    final dateText = date == null ? '' : ' · ${_formatDate(date)}';
    return Card(
      child: ListTile(
        leading: Icon(
          access.verificationStatus == VerificationStatus.notVerified
              ? Icons.help_outline
              : Icons.verified_outlined,
        ),
        title: Text(access.verificationStatus.label),
        subtitle: Text(
          'Status data lokasi$dateText. Informasi belum diverifikasi dapat berubah.',
        ),
        isThreeLine: true,
        iconColor: theme.colorScheme.primary,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _AccessStatus extends StatelessWidget {
  const _AccessStatus({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final bool? value;

  @override
  Widget build(BuildContext context) {
    final status = switch (value) {
      true => 'Ya',
      false => 'Tidak',
      null => 'Belum diverifikasi',
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Semantics(
        label: '$label: $status',
        child: Icon(
          switch (value) {
            true => Icons.check_circle,
            false => Icons.cancel_outlined,
            null => Icons.help_outline,
          },
          color: switch (value) {
            true => Theme.of(context).colorScheme.primary,
            false => Theme.of(context).colorScheme.error,
            null => Theme.of(context).colorScheme.outline,
          },
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$day-$month-${date.year}';
}
