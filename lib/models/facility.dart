import 'package:flutter/material.dart';

/// Fasilitas dan dukungan inklusif yang bisa dicari pengguna.
enum Facility {
  wheelchairAccess('Akses kursi roda', Icons.accessible),
  ramp('Jalur landai', Icons.trending_down),
  lift('Lift aksesibel', Icons.elevator),
  accessibleToilet('Toilet aksesibel', Icons.wc),
  accessibleParking('Parkir aksesibel', Icons.local_parking),
  accessibleEntrance('Pintu masuk aksesibel', Icons.door_front_door_outlined),
  accessibleWorkstation('Meja kerja ramah kursi roda', Icons.table_restaurant),
  remoteWork('Kerja jarak jauh', Icons.home_work_outlined),
  hybridWork('Kerja hibrida', Icons.sync_alt),
  flexibleHours('Jam kerja fleksibel', Icons.schedule),
  partTime('Paruh waktu tersedia', Icons.timelapse),
  signLanguage('Juru bahasa isyarat', Icons.sign_language),
  supportPerson('Pendamping dapat hadir', Icons.support),
  captions('Caption atau transkrip', Icons.closed_caption_outlined),
  writtenCommunication('Komunikasi tertulis', Icons.chat_outlined),
  assistiveTech('Perangkat bantu', Icons.accessibility_new),
  screenReaderFriendly('Kompatibel pembaca layar', Icons.record_voice_over),
  quietEnvironment('Lingkungan tenang', Icons.volume_off),
  accessibleSelection('Seleksi aksesibel', Icons.fact_check_outlined),
  workAccommodation(
    'Akomodasi kerja dapat dibicarakan',
    Icons.handshake_outlined,
  ),
  extraTime('Waktu tambahan saat tes', Icons.more_time),
  antiDiscrimination('Kebijakan anti-diskriminasi', Icons.gavel),
  equalOpportunity('Kesempatan kerja setara', Icons.balance_outlined),
  training('Pelatihan inklusi', Icons.school_outlined);

  const Facility(this.label, this.icon);

  final String label;
  final IconData icon;
}
