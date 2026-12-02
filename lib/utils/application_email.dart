import '../models/job.dart';

/// Membuat draf email lamaran; pengiriman tetap dikonfirmasi oleh pengguna.
Uri? buildApplicationEmailDraft(
  Job job, {
  required String applicantName,
  required String applicantEmail,
  required String message,
  String? accommodationNeeds,
}) {
  final recipient = job.companyProfile?.recruitmentContact.trim() ?? '';
  if (recipient.isEmpty) return null;

  final body = StringBuffer()
    ..writeln('Nama: $applicantName')
    ..writeln('Email: $applicantEmail')
    ..writeln()
    ..writeln('Posisi: ${job.title}')
    ..writeln('Perusahaan: ${job.company}')
    ..writeln()
    ..writeln(message);
  if (accommodationNeeds != null && accommodationNeeds.trim().isNotEmpty) {
    body
      ..writeln()
      ..writeln('Kebutuhan akomodasi:')
      ..writeln(accommodationNeeds.trim());
  }

  return Uri(
    scheme: 'mailto',
    path: recipient,
    queryParameters: {
      'subject': 'Lamaran: ${job.title}',
      'body': body.toString(),
    },
  );
}
