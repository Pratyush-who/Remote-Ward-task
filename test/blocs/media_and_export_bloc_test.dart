import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remoteward/features/authentication/domain/auth_repository.dart';
import 'package:remoteward/features/export/data/csv_service.dart';
import 'package:remoteward/features/export/presentation/bloc/export_bloc.dart';
import 'package:remoteward/features/feedback_flow/feedback_flow_cubit.dart';
import 'package:remoteward/features/feedback_history/domain/entities/feedback.dart';
import 'package:remoteward/features/feedback_history/domain/repositories/feedback_repository.dart';
import 'package:remoteward/features/media_collection/presentation/bloc/media_collection_bloc.dart';
import 'package:remoteward/services/device/biometric_service.dart';
import 'package:remoteward/services/device/device_info_service.dart';
import 'package:remoteward/services/storage/export_storage_service.dart';
import 'package:remoteward/services/storage/media_storage_service.dart';

import '../helpers.dart';

class MockRepo extends Mock implements FeedbackRepository {}

class MockAuth extends Mock implements AuthRepository {}

class MockMedia extends Mock implements MediaStorageService {}

class MockDevice extends Mock implements DeviceInfoService {}

class MockBio extends Mock implements BiometricService {}

class MockStorage extends Mock implements ExportStorageService {}

void main() {
  setUpAll(() => registerFallbackValue(sampleFeedback()));

  group('MediaCollectionBloc', () {
    late MockRepo repo;
    late MockMedia media;
    late MockDevice device;
    late FeedbackFlowCubit flow;

    const img = MediaItem(
        path: '/app/a.png', name: 'a.png', type: MediaType.image, sizeBytes: 10);

    setUp(() {
      repo = MockRepo();
      media = MockMedia();
      device = MockDevice();
      flow = FeedbackFlowCubit()
        ..saveUserDetails(name: 'Jane', email: 'j@x.co', phone: '1234567')
        ..saveBugDescription('Broken');
      when(() => repo.add(any())).thenAnswer((_) async {});
      when(() => device.collect()).thenAnswer((_) async => const DeviceInfo(
          manufacturer: 'G',
          model: 'P',
          os: 'Android',
          osVersion: '14',
          appVersion: '1.0.0+1'));
    });

    MediaCollectionBloc build() => MediaCollectionBloc(
        flow: flow, media: media, repository: repo, deviceInfo: device);

    test('picked images are added and tracked in the flow', () async {
      when(() => media.pickImages()).thenAnswer((_) async => [img]);
      final b = build()..add(const MediaImagesRequested());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(b.state.items, [img]);
      expect(flow.state.mediaPaths, ['/app/a.png']);
      await b.close();
    });

    test('picker errors surface as failure', () async {
      when(() => media.pickImages())
          .thenThrow(MediaStorageException('Permission denied.'));
      final b = build()..add(const MediaImagesRequested());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(b.state.status, MediaStatus.failure);
      expect(b.state.error, 'Permission denied.');
      await b.close();
    });

    test('remove deletes the stored file', () async {
      when(() => media.pickImages()).thenAnswer((_) async => [img]);
      when(() => media.delete(any())).thenAnswer((_) async {});
      final b = build()
        ..add(const MediaImagesRequested())
        ..add(const MediaRemoved('/app/a.png'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.items, isEmpty);
      verify(() => media.delete('/app/a.png')).called(1);
      await b.close();
    });

    test('submit saves one feedback with the draft id; double tap is ignored',
        () async {
      final b = build()
        ..add(const MediaSubmitted())
        ..add(const MediaSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.status, MediaStatus.success);
      expect(b.state.submittedId, flow.state.submissionId);
      final saved = verify(() => repo.add(captureAny())).captured.single
          as Feedback;
      expect(saved.id, flow.state.submissionId);
      expect(saved.userDetails.name, 'Jane');
      expect(saved.deviceInformation, contains('Android'));
      await b.close();
    });
  });

  group('ExportBloc', () {
    late MockRepo repo;
    late MockAuth auth;
    late MockBio bio;
    late MockStorage storage;

    setUp(() {
      repo = MockRepo();
      auth = MockAuth();
      bio = MockBio();
      storage = MockStorage();
      when(() => repo.getAll()).thenAnswer((_) async => [sampleFeedback()]);
      when(() => auth.restoreSession()).thenAnswer((_) async => 'test@gmail.com');
    });

    ExportBloc build() => ExportBloc(
        repository: repo,
        auth: auth,
        biometrics: bio,
        csv: CsvService(),
        storage: storage,
        now: () => DateTime(2026, 1, 2, 3, 4, 5));

    for (final r in [
      AuthResult.cancelled,
      AuthResult.failed,
      AuthResult.unavailable
    ]) {
      test('blocks export when authentication is $r', () async {
        when(() => bio.authenticate(reason: any(named: 'reason')))
            .thenAnswer((_) async => r);
        final b = build()..add(const ExportRequested());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(b.state.status, ExportStatus.failure);
        verifyNever(() => storage.saveCsv(any(), any()));
        await b.close();
      });
    }

    test('exports after successful authentication', () async {
      when(() => bio.authenticate(reason: any(named: 'reason')))
          .thenAnswer((_) async => AuthResult.success);
      when(() => storage.saveCsv(any(), any())).thenAnswer((_) async =>
          const ExportSaveResult(
              displayLocation: 'Downloads/FeedbackHub', filePath: '/tmp/x.csv'));
      final b = build()..add(const ExportRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.status, ExportStatus.success);
      expect(b.state.count, 1);
      final args =
          verify(() => storage.saveCsv(captureAny(), captureAny())).captured;
      expect(args[0], 'feedbackhub_20260102_030405.csv');
      expect(args[1] as String, contains('test@gmail.com'));
      await b.close();
    });

    test('storage errors are reported', () async {
      when(() => bio.authenticate(reason: any(named: 'reason')))
          .thenAnswer((_) async => AuthResult.success);
      when(() => storage.saveCsv(any(), any()))
          .thenThrow(ExportStorageException('disk full'));
      final b = build()..add(const ExportRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(b.state.status, ExportStatus.failure);
      expect(b.state.message, 'disk full');
      await b.close();
    });
  });
}
