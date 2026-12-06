import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward/features/export/data/csv_service.dart';

import '../helpers.dart';

void main() {
  final csv = CsvService();

  test('escape handles commas, quotes and newlines', () {
    expect(CsvService.escape('plain'), 'plain');
    expect(CsvService.escape('a,b'), '"a,b"');
    expect(CsvService.escape('say "hi"'), '"say ""hi"""');
    expect(CsvService.escape('l1\nl2'), '"l1\nl2"');
  });

  test('build emits header, 5 columns and media links', () {
    final out = csv.build([
      sampleFeedback(
          desc: 'Crash, "badly"\nsecond line', media: ['/m/a.png', '/m/b.mp4']),
    ], deviceOwner: 'test@gmail.com');
    expect(out.startsWith('\uFEFF'), isTrue);
    final lines = out.substring(1).split('\r\n');
    expect(lines.first,
        'Device Owner,User Details,Bug/Issue,User Device,Description and Media Links');
    expect(out, contains('"Crash, ""badly""\nsecond line'));
    expect(out, contains('- /m/a.png'));
    expect(out, contains('- /m/b.mp4'));
    expect(out, contains('test@gmail.com'));
  });

  test('no media is stated explicitly', () {
    final out = csv.build([sampleFeedback()], deviceOwner: 'o');
    expect(out, contains('No media attached'));
  });
}
