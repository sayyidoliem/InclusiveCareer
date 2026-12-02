import 'package:flutter/material.dart';

/// Jenis kebutuhan disabilitas yang dapat dipilih untuk personalisasi lowongan.
enum DisabilityType {
  physical('Fisik atau mobilitas', Icons.accessible),
  visual('Netra atau low vision', Icons.visibility_outlined),
  hearing('Tuli atau hard of hearing', Icons.hearing),
  sensory('Disabilitas sensorik', Icons.sensors),
  cognitive('Intelektual atau kognitif', Icons.psychology_outlined),
  psychosocial('Psikososial', Icons.self_improvement),
  speech('Komunikasi atau bicara', Icons.record_voice_over_outlined);

  const DisabilityType(this.label, this.icon);

  final String label;
  final IconData icon;
}
