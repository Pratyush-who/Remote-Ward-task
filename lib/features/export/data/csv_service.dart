import '../../feedback_history/domain/entities/feedback.dart';

/// Builds RFC 4180-compliant CSV. Pure and side-effect free.
class CsvService {
  static const headers = [
    'Device Owner',
    'User Details',
    'Bug/Issue',
    'User Device',
    'Description and Media Links',
  ];

  String build(List<Feedback> items, {required String deviceOwner}) {
    final rows = <List<String>>[
      headers,
      for (final f in items) _row(f, deviceOwner),
    ];
    // CRLF line endings per RFC 4180; BOM so Excel detects UTF-8.
    return '\uFEFF${rows.map((r) => r.map(escape).join(',')).join('\r\n')}\r\n';
  }

  List<String> _row(Feedback f, String owner) {
    final u = f.userDetails;
    final firstLine = f.bugDescription.trim().split(RegExp(r'\r?\n')).first;
    final summary =
        firstLine.length > 80 ? '${firstLine.substring(0, 80)}…' : firstLine;
    final media = f.mediaPaths.isEmpty
        ? 'No media attached'
        : f.mediaPaths.map((m) => '- $m').join('\n');
    return [
      owner,
      'Name: ${u.name}\nEmail: ${u.email}\nPhone: ${u.phone}',
      'Ref ${f.id}: $summary',
      f.deviceInformation,
      '${f.bugDescription}\n\nMedia:\n$media',
    ];
  }

  static String escape(String v) {
    if (v.contains(RegExp(r'[",\r\n]'))) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }
}
