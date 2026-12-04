import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/job.dart';

/// Peta OpenStreetMap untuk lokasi kerja. Pin hanya tampil jika koordinat tepat
/// tersedia. Jika tidak, peta hanya menunjukkan area kota perkiraan.
class JobLocationMap extends StatefulWidget {
  const JobLocationMap({super.key, required this.job, this.onTap});

  final Job job;

  /// Jika diisi, peta menjadi pratinjau statis yang tidak menangkap gestur
  /// geser, sehingga halaman induk tetap bisa digulir. Ketukan memanggil
  /// callback ini. Jika null, peta dapat digeser dan diperbesar.
  final VoidCallback? onTap;

  @override
  State<JobLocationMap> createState() => _JobLocationMapState();
}

class _JobLocationMapState extends State<JobLocationMap> {
  static const double _minZoom = 3.0;
  static const double _maxZoom = 19.0;

  late final MapController _mapController;
  late final ValueNotifier<double> _zoomNotifier;

  bool get _hasExactLocation {
    final access = widget.job.locationAccess;
    return access.latitude != null &&
        access.longitude != null &&
        access.latitude! >= -90 &&
        access.latitude! <= 90 &&
        access.longitude! >= -180 &&
        access.longitude! <= 180;
  }

  LatLng get _initialCenter {
    final access = widget.job.locationAccess;
    if (_hasExactLocation) {
      return LatLng(access.latitude!, access.longitude!);
    }
    return _cityCenter(widget.job.location) ?? const LatLng(-2.5, 118);
  }

  double get _initialZoom {
    if (_hasExactLocation) return 15.0;
    return _cityCenter(widget.job.location) == null ? 4.5 : 11.0;
  }

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _zoomNotifier = ValueNotifier<double>(_initialZoom);
  }

  @override
  void didUpdateWidget(covariant JobLocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.job.id != widget.job.id) {
      _zoomNotifier.value = _initialZoom;
      _mapController.move(_initialCenter, _initialZoom);
    }
  }

  @override
  void dispose() {
    _zoomNotifier.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(_minZoom, _maxZoom);
    _zoomNotifier.value = nextZoom;
    _mapController.move(camera.center, nextZoom);
  }

  String get _googleMapsQuery {
    final access = widget.job.locationAccess;
    if (_hasExactLocation) {
      return '${access.latitude},${access.longitude}';
    }
    if (access.mapQuery.trim().isNotEmpty) {
      return access.mapQuery.trim();
    }
    if (access.address.trim().isNotEmpty) {
      return access.address.trim();
    }
    return widget.job.location.trim();
  }

  Future<void> _openInGoogleMaps() async {
    final query = _googleMapsQuery;
    if (query.isEmpty) return;
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aplikasi peta tidak dapat dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exactLocation = _hasExactLocation;
    final center = _initialCenter;
    final zoom = _initialZoom;

    final map = FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: _minZoom,
        maxZoom: _maxZoom,
        onPositionChanged: (camera, hasGesture) {
          if ((_zoomNotifier.value - camera.zoom).abs() > 0.01) {
            _zoomNotifier.value = camera.zoom;
          }
        },
      ),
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
            child: Stack(
              children: [
                Positioned.fill(
                  child: widget.onTap == null
                      ? map
                      : Semantics(
                          button: true,
                          label: 'Buka halaman lokasi dan perjalanan',
                          child: InkWell(
                            onTap: widget.onTap,
                            child: IgnorePointer(child: map),
                          ),
                        ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: ValueListenableBuilder<double>(
                    valueListenable: _zoomNotifier,
                    builder: (context, currentZoom, _) {
                      final canZoomIn = currentZoom < _maxZoom - 0.01;
                      final canZoomOut = currentZoom > _minZoom + 0.01;
                      return Material(
                        color: theme.colorScheme.surfaceContainerLowest,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Perbesar peta',
                              onPressed: canZoomIn ? () => _zoomBy(1.0) : null,
                              icon: const Icon(Icons.add),
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                            ),
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: theme.colorScheme.outlineVariant,
                            ),
                            IconButton(
                              tooltip: 'Perkecil peta',
                              onPressed: canZoomOut
                                  ? () => _zoomBy(-1.0)
                                  : null,
                              icon: const Icon(Icons.remove),
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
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
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  exactLocation
                      ? 'Titik peta berdasarkan koordinat lowongan. Status verifikasi akses lokasi ditampilkan terpisah.'
                      : 'Peta hanya menunjukkan area perkiraan ${widget.job.location}. Titik kantor yang tepat belum tersedia; jangan anggap pin atau area ini sebagai lokasi terverifikasi.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _googleMapsQuery.isEmpty
                        ? null
                        : _openInGoogleMaps,
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Buka di Google Maps'),
                  ),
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
