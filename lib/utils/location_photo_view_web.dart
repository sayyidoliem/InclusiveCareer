import 'dart:convert';

import 'package:flutter/material.dart';

Widget buildLocationPhoto(String source) {
  final commaIndex = source.indexOf(',');
  if (!source.startsWith('data:image/') || commaIndex < 0) {
    return const Text('Foto tidak tersedia di penyimpanan browser.');
  }
  return Image.memory(
    base64Decode(source.substring(commaIndex + 1)),
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) =>
        const Text('Foto tidak dapat dibuka dari penyimpanan.'),
  );
}
