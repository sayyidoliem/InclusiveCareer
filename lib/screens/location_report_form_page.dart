import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/facility.dart';
import '../models/job.dart';
import '../models/location_report.dart';
import '../state/user_data_controller.dart';
import '../utils/location_photo_storage.dart';
import '../utils/location_photo_view.dart';

class LocationReportFormPage extends StatefulWidget {
  const LocationReportFormPage({super.key, required this.job});

  final Job job;

  static Route<bool> route(Job job) {
    return MaterialPageRoute<bool>(
      builder: (_) => LocationReportFormPage(job: job),
    );
  }

  @override
  State<LocationReportFormPage> createState() => _LocationReportFormPageState();
}

class _LocationReportFormPageState extends State<LocationReportFormPage> {
  static const _photoAreas = [
    'Pintu masuk',
    'Lobi',
    'Lift',
    'Toilet',
    'Area parkir',
  ];
  static const _reportableFacilities = [
    Facility.ramp,
    Facility.lift,
    Facility.accessibleToilet,
    Facility.accessibleParking,
    Facility.accessibleEntrance,
    Facility.accessibleWorkstation,
  ];

  final ImagePicker _imagePicker = ImagePicker();
  final TextEditingController _commentController = TextEditingController();
  final Set<Facility> _selectedFacilities = {};
  final Map<String, String> _photosByArea = {};
  String _wheelchairAnswer = 'unknown';
  String _stairsAnswer = 'unknown';
  bool _isSaving = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(String area, ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1200,
      );
      if (image == null) return;

      final savedImage = await storeLocationPhoto(
        image,
        jobId: widget.job.id,
        categoryIndex: _photoAreas.indexOf(area),
      );

      if (!mounted) return;
      setState(() => _photosByArea[area] = savedImage);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Foto tidak dapat dipilih: ${error.message ?? error.code}',
          ),
        ),
      );
    } on LocationPhotoStorageException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Foto tidak dapat disimpan: ${error.message}')),
      );
    } on UnsupportedError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ??
                'Penyimpanan foto tidak didukung di perangkat ini.',
          ),
        ),
      );
    }
  }

  bool get _hasReportContent =>
      _wheelchairAnswer != 'unknown' ||
      _stairsAnswer != 'unknown' ||
      _selectedFacilities.isNotEmpty ||
      _photosByArea.isNotEmpty ||
      _commentController.text.trim().isNotEmpty;

  Future<void> _saveReport() async {
    if (_isSaving || !_hasReportContent) {
      if (!_hasReportContent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Isi setidaknya satu informasi sebelum menyimpan.'),
          ),
        );
      }
      return;
    }

    setState(() => _isSaving = true);
    final report = LocationReport(
      jobId: widget.job.id,
      wheelchairFriendly: _answerToBool(_wheelchairAnswer),
      stairsFree: _answerToBool(_stairsAnswer),
      facilities: Set.unmodifiable(_selectedFacilities),
      photosByArea: Map.unmodifiable(_photosByArea),
      comment: _commentController.text.trim(),
      reportedAt: DateTime.now(),
    );

    final saved = await context.read<UserDataController>().addLocationReport(
      report,
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan gagal disimpan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporkan akses lokasi')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            key: const ValueKey('location-report-form-list'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.job.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Laporan ini hanya tersimpan di perangkat Anda dan belum dikirim atau diverifikasi. Jangan sertakan wajah, nomor kendaraan, atau data pribadi orang lain dalam foto.',
              ),
              const SizedBox(height: 20),
              _AnswerDropdown(
                label: 'Lokasi ramah kursi roda?',
                value: _wheelchairAnswer,
                onChanged: (value) => setState(() => _wheelchairAnswer = value),
              ),
              const SizedBox(height: 12),
              _AnswerDropdown(
                label: 'Ada rute masuk tanpa tangga?',
                value: _stairsAnswer,
                onChanged: (value) => setState(() => _stairsAnswer = value),
              ),
              const SizedBox(height: 20),
              Text(
                'Fasilitas yang terlihat',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final facility in _reportableFacilities)
                    FilterChip(
                      avatar: Icon(facility.icon, size: 18),
                      label: Text(facility.label),
                      selected: _selectedFacilities.contains(facility),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedFacilities.add(facility);
                          } else {
                            _selectedFacilities.remove(facility);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Foto akses lokasi',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final area in _photoAreas)
                _PhotoAreaPicker(
                  area: area,
                  path: _photosByArea[area],
                  onCamera: () => _pickPhoto(area, ImageSource.camera),
                  onGallery: () => _pickPhoto(area, ImageSource.gallery),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _commentController,
                minLines: 3,
                maxLines: 6,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Catatan tambahan',
                  hintText:
                      'Jelaskan jalur masuk atau fasilitas yang terlihat.',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _isSaving ? null : _saveReport,
                icon: const Icon(Icons.save_outlined),
                label: Text(
                  _isSaving ? 'Menyimpan...' : 'Simpan laporan di perangkat',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerDropdown extends StatelessWidget {
  const _AnswerDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: const [
        DropdownMenuItem(value: 'unknown', child: Text('Belum diketahui')),
        DropdownMenuItem(value: 'yes', child: Text('Ya')),
        DropdownMenuItem(value: 'no', child: Text('Tidak')),
      ],
      onChanged: (answer) {
        if (answer != null) onChanged(answer);
      },
    );
  }
}

class _PhotoAreaPicker extends StatelessWidget {
  const _PhotoAreaPicker({
    required this.area,
    required this.path,
    required this.onCamera,
    required this.onGallery,
  });

  final String area;
  final String? path;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(area, style: Theme.of(context).textTheme.titleSmall),
            if (path != null) ...[
              const SizedBox(height: 8),
              Semantics(
                label: 'Foto $area',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: buildLocationPhoto(path!),
                  ),
                ),
              ),
            ],
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: onCamera,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
                TextButton.icon(
                  onPressed: onGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

bool? _answerToBool(String answer) => switch (answer) {
  'yes' => true,
  'no' => false,
  _ => null,
};
