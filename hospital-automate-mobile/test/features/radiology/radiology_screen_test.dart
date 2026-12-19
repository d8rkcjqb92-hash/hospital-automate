import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/core/platform/device_files.dart';
import 'package:hms_mobile/features/radiology/data/imaging_repository.dart';

import '../../support/test_app.dart';

// /radiology, web parity (src/pages/Radiology.jsx). Synthetic data only.

const ordered = ImagingStudy(
  id: 1,
  status: ImagingStatus.ordered,
  accession: 'IMG-SYN-1',
  patientName: 'Synthetic Patient One',
  modality: 'X-ray',
  bodyPart: 'Chest PA',
  indication: 'Synthetic cough for 3 weeks',
);
const performed = ImagingStudy(
  id: 2,
  status: ImagingStatus.performed,
  accession: 'IMG-SYN-2',
  patientName: 'Synthetic Patient Two',
  modality: 'Ultrasound',
  bodyPart: 'Abdomen',
  indication: 'Synthetic pain',
  priority: 'Urgent',
);

Future<FakeImagingRepository> openRadiology(
  WidgetTester tester, {
  required String role,
  FakeImagingRepository? repo,
  List<PatientSummary> patients = const [],
  Size size = phoneSize,
  FakeDeviceFiles? files,
}) async {
  final imaging =
      repo ?? FakeImagingRepository(studies: const [ordered, performed]);
  await pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      imaging: imaging,
      doctor: FakeDoctorRepository(patients: patients),
      deviceFiles: files,
    ),
    size: size,
    location: '/radiology',
  );
  return imaging;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> typeInto(WidgetTester tester, String key, String text) async {
  final field = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the technician schedules and then performs a scan', (
    tester,
  ) async {
    final repo = await openRadiology(tester, role: 'Lab Staff');

    expect(find.text('Synthetic Patient One'), findsOneWidget);
    expect(find.text('Synthetic Patient Two'), findsNothing);
    expect(find.byKey(const ValueKey('img-new')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('img-schedule-1')));
    await tapVisible(tester, find.byKey(const ValueKey('img-save')));
    expect(repo.calls, ['schedule:1']);
    expect(find.text('Scan scheduled.'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('img-perform-1')));
    await typeInto(tester, 'img-notes', 'Synthetic: good inspiration');
    await tapVisible(tester, find.byKey(const ValueKey('img-save')));
    expect(repo.calls.last, 'perform:1:Synthetic: good inspiration');
    expect(find.text('Scan performed; awaiting report.'), findsOneWidget);
  });

  testWidgets('a doctor reports a performed scan; both parts are required', (
    tester,
  ) async {
    final repo = await openRadiology(tester, role: 'Doctor');

    expect(find.text('Synthetic Patient Two'), findsOneWidget);
    expect(find.text('Synthetic Patient One'), findsNothing);
    await tapVisible(tester, find.byKey(const ValueKey('img-report-2')));
    await tapVisible(tester, find.byKey(const ValueKey('img-save')));
    expect(find.text('Write the findings and the impression.'), findsOneWidget);

    await typeInto(tester, 'img-findings', 'Synthetic findings');
    await typeInto(tester, 'img-impression', 'Synthetic impression');
    await tapVisible(tester, find.byKey(const ValueKey('img-save')));

    expect(repo.calls, ['report:2:Synthetic findings|Synthetic impression']);
    expect(find.text('Report signed.'), findsOneWidget);
  });

  testWidgets('a doctor orders imaging for a searched patient', (tester) async {
    final repo = await openRadiology(
      tester,
      role: 'Doctor',
      patients: const [PatientSummary(id: 4, name: 'Synthetic Ravi')],
    );

    await tapVisible(tester, find.byKey(const ValueKey('img-new')));
    await typeInto(tester, 'img-patient-search', 'ravi');
    await tapVisible(tester, find.byKey(const ValueKey('img-patient-find')));
    await tapVisible(tester, find.text('Synthetic Ravi'));
    await typeInto(tester, 'img-body-part', 'Left knee');
    await typeInto(tester, 'img-indication', 'Synthetic swelling');
    await tapVisible(tester, find.byKey(const ValueKey('img-save')));

    final sent = repo.orders.single;
    expect(sent.toJson(), {
      'patient': 4,
      'visit': null,
      'modality': 'X-ray',
      'body_part': 'Left knee',
      'indication': 'Synthetic swelling',
      'priority': 'Routine',
    });
    expect(find.text('Imaging ordered.'), findsOneWidget);
  });

  testWidgets('a doctor cancels an order after confirming', (tester) async {
    final repo = await openRadiology(tester, role: 'Doctor');

    await tapVisible(tester, find.text('All (2)'));
    await tapVisible(tester, find.byKey(const ValueKey('img-cancel-1')));
    expect(find.text('The order stays on record as cancelled.'), findsOne);
    await tapVisible(tester, find.text('Cancel order'));

    expect(repo.calls, ['cancel:1']);
    expect(find.text('Order cancelled.'), findsOneWidget);
  });

  testWidgets('a study\'s images are listed', (tester) async {
    final repo = FakeImagingRepository(studies: const [ordered])
      ..imageRows = [
        StudyImage(
          id: 9,
          title: 'Synthetic chest film',
          fileSize: 2048,
          uploadedAt: DateTime(2026, 11, 30, 9),
        ),
      ];
    await openRadiology(tester, role: 'Lab Staff', repo: repo);

    await tapVisible(tester, find.byKey(const ValueKey('img-images-1')));

    expect(find.text('Study images'), findsOneWidget);
    expect(find.text('Synthetic chest film'), findsOneWidget);
  });

  testWidgets('the worklist and forms lay out at the suite standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openRadiology(tester, role: 'Admin', size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('img-new')));
      expect(tester.takeException(), isNull, reason: 'order $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  group('study images (web StudyImages)', () {
    StudyImage film(int id, String title) => StudyImage(
      id: id,
      title: title,
      fileSize: 2048,
      uploadedAt: DateTime(2026, 11, 30, 9),
    );

    Future<(FakeImagingRepository, FakeDeviceFiles)> openImages(
      WidgetTester tester, {
      String role = 'Radiology Staff',
      ImagingStudy study = ordered,
      PickedUpload? pick,
      List<StudyImage> images = const [],
    }) async {
      final files = FakeDeviceFiles()..next = pick;
      final repo = FakeImagingRepository(studies: [study])..imageRows = images;
      await openRadiology(tester, role: role, repo: repo, files: files);
      if (study.status == ImagingStatus.reported) {
        await tapVisible(tester, find.textContaining('Reported ('));
      }
      await tapVisible(tester, find.byKey(ValueKey('img-images-${study.id}')));
      return (repo, files);
    }

    testWidgets('the technician attaches a scan and it is listed', (
      tester,
    ) async {
      final (repo, files) = await openImages(
        tester,
        pick: PickedUpload(name: 'Chest.PNG', bytes: Uint8List(10)),
      );

      await tapVisible(tester, find.byKey(const Key('img-attach')));

      expect(files.pickRequests.single, imageUploadExtensions);
      expect(repo.uploads.single, (1, 'Chest.PNG', 10));
      expect(find.text('Chest.PNG attached.'), findsOneWidget);
      expect(find.text('Chest.PNG'), findsOneWidget);
    });

    testWidgets('a file of another type is refused before upload', (
      tester,
    ) async {
      final (repo, _) = await openImages(
        tester,
        pick: PickedUpload(name: 'notes.txt', bytes: Uint8List(10)),
      );

      await tapVisible(tester, find.byKey(const Key('img-attach')));

      expect(repo.uploads, isEmpty);
      expect(
        find.text('Choose a PNG, JPEG, DICOM (.dcm) or PDF file.'),
        findsOneWidget,
      );
    });

    testWidgets('the server\'s reason for a refused file is shown', (
      tester,
    ) async {
      final (repo, _) = await openImages(
        tester,
        pick: PickedUpload(name: 'scan.png', bytes: Uint8List(10)),
      );
      repo.uploadError = const ApiException(
        kind: ApiErrorKind.validation,
        statusCode: 400,
        fieldErrors: {
          'file': ["The file's content does not match its type."],
        },
      );

      await tapVisible(tester, find.byKey(const Key('img-attach')));

      expect(
        find.text("The file's content does not match its type."),
        findsOneWidget,
      );
    });

    testWidgets('a reported study takes no more images', (tester) async {
      await openImages(
        tester,
        role: 'Doctor',
        study: const ImagingStudy(
          id: 3,
          status: ImagingStatus.reported,
          accession: 'IMG-SYN-3',
          patientName: 'Synthetic Patient Three',
          modality: 'X-ray',
          bodyPart: 'Knee',
          indication: 'Synthetic fall',
        ),
      );

      expect(find.byKey(const Key('img-attach')), findsNothing);
      expect(
        find.text('A signed or cancelled study takes no more images.'),
        findsOneWidget,
      );
    });

    testWidgets('a PDF opens in the print dialog; DICOM is explained', (
      tester,
    ) async {
      final (repo, files) = await openImages(
        tester,
        images: [film(9, 'Report scan'), film(10, 'Series 1')],
      );
      repo.files = {
        9: StudyFile(bytes: Uint8List(4), contentType: 'application/pdf'),
        10: StudyFile(bytes: Uint8List(4), contentType: 'application/dicom'),
      };

      await tapVisible(tester, find.byKey(const Key('img-open-9')));
      expect(files.pdfs.single.$1, 'Report scan');

      await tapVisible(tester, find.byKey(const Key('img-open-10')));
      expect(
        find.text(
          'This file type cannot be shown on the phone. Open it on the web.',
        ),
        findsOneWidget,
      );
    });
  });
}
