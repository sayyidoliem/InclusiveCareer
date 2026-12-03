import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/job.dart';

/// Peta OpenStreetMap untuk lokasi kerja. Pin hanya tampil jika koordinat tepat
/// tersedia. Jika tidak, peta hanya menunjukkan area kota perkiraan.
class JobLocationMap extends StatelessWidget {
  const JobLocationMap({super.key, required this.job, this.onTap});

  final Job job;

  /// Jika diisi, peta menjadi pratinjau statis yang tidak menangkap gestur
  /// geser, sehingga halaman induk tetap bisa digulir. Ketukan memanggil
  /// callback ini. Jika null, peta dapat digeser dan diperbesar.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final access = job.locationAccess;
    final exactLocation =
        access.latitude != null &&
        access.longitude != null &&
        access.latitude! >= -90 &&
        access.latitude! <= 90 &&
        access.longitude! >= -180 &&
        access.longitude! <= 180;
    final cityCenter = _cityCenter(job.location);
    final center = exactLocation
        ? LatLng(access.latitude!, access.longitude!)
        : cityCenter ?? const LatLng(-2.5, 118);
    final zoom = exactLocation ? 15.0 : (cityCenter == null ? 4.5 : 11.0);

    final map = FlutterMap(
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
                  color: theme.colorScheme.error,
                  size: 44,
                  semanticLabel: 'Titik lokasi kerja',
                ),
              ),
            ],
          ),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Peta lokasi kerja',
              style: theme.textTheme.titleMedium,
            ),
          ),
          SizedBox(
            height: 260,
            child: onTap == null
                ? map
                : Semantics(
                    button: true,
                    label: 'Buka halaman lokasi dan perjalanan',
                    child: InkWell(
                      onTap: onTap,
                      child: IgnorePointer(child: map),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '© OpenStreetMap contributors',
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  exactLocation
                      ? 'Titik peta berdasarkan koordinat lowongan. Status verifikasi akses lokasi ditampilkan terpisah.'
                      : 'Peta hanya menunjukkan area perkiraan ${job.location}. Titik kantor yang tepat belum tersedia; jangan anggap pin atau area ini sebagai lokasi terverifikasi.',
                  style: theme.textTheme.bodySmall,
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
