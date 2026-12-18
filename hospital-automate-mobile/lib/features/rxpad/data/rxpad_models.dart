import 'package:flutter/foundation.dart';

import '../../patient/data/json_read.dart';

/// Lifecycle states of a handwritten prescription (server rxpad).
class RxStatus {
  static const draft = 'Draft';
  static const finalized = 'Finalized';
  static const signed = 'Signed';
  static const voided = 'Voided';
}

@immutable
class PadPage {
  const PadPage({
    required this.pageId,
    required this.pageNumber,
    required this.revision,
    required this.strokeCount,
  });

  factory PadPage.fromJson(Map<String, Object?> json) => PadPage(
    pageId: json['page_id'] as String,
    pageNumber: (json['page_number'] as num).toInt(),
    revision: (json['revision'] as num).toInt(),
    strokeCount: (json['stroke_count'] as num?)?.toInt() ?? 0,
  );

  final String pageId;
  final int pageNumber;
  final int revision;
  final int strokeCount;
}

/// The paper's header, exactly as the server read it from the HMS database.
@immutable
class PaperInfo {
  const PaperInfo({
    required this.hospitalName,
    required this.hospitalLines,
    required this.doctorName,
    required this.doctorLines,
    required this.patientName,
    required this.patientLines,
    required this.visitId,
    required this.visitDate,
    required this.vitals,
  });

  factory PaperInfo.fromJson(Map<String, Object?> json) {
    final hospital = asMap(json['hospital']);
    final doctor = asMap(json['doctor']);
    final patient = asMap(json['patient']);
    final visit = asMap(json['visit']);
    final age = patient['age'];
    return PaperInfo(
      hospitalName: '${hospital['name'] ?? ''}',
      hospitalLines: [
        for (final l in (hospital['lines'] as List? ?? const [])) '$l',
      ],
      doctorName: '${doctor['name'] ?? ''}',
      doctorLines: [
        for (final l in (doctor['lines'] as List? ?? const [])) '$l',
      ],
      patientName: '${patient['name'] ?? ''}',
      patientLines: [
        if ('${patient['uhid'] ?? ''}'.isNotEmpty) 'UHID: ${patient['uhid']}',
        [
          if (age != null) '$age yrs',
          if ('${patient['gender'] ?? ''}'.isNotEmpty) '${patient['gender']}',
        ].join(' / '),
      ].where((l) => l.isNotEmpty).toList(),
      visitId: (visit['id'] as num?)?.toInt() ?? 0,
      visitDate: DateTime.tryParse('${visit['date'] ?? ''}')?.toLocal(),
      vitals: '${json['vitals'] ?? ''}',
    );
  }

  final String hospitalName;
  final List<String> hospitalLines;
  final String doctorName;
  final List<String> doctorLines;
  final String patientName;
  final List<String> patientLines;
  final int visitId;
  final DateTime? visitDate;
  final String vitals;
}

@immutable
class HandwrittenRx {
  const HandwrittenRx({
    required this.id,
    required this.status,
    required this.pages,
    required this.paper,
    required this.isEditable,
    required this.canWrite,
    required this.canVoid,
    required this.canAmend,
    required this.amends,
    required this.voidReason,
    required this.version,
    this.updatedAt,
  });

  factory HandwrittenRx.fromJson(Map<String, Object?> json) {
    final can = asMap(json['can']);
    return HandwrittenRx(
      id: (json['id'] as num).toInt(),
      status: json['status'] as String,
      pages: [
        for (final p in (json['pages'] as List? ?? const []))
          PadPage.fromJson(asMap(p)),
      ],
      paper: PaperInfo.fromJson(asMap(json['paper'])),
      isEditable: json['is_editable'] == true,
      canWrite: can['write'] == true,
      canVoid: can['void'] == true,
      canAmend: can['amend'] == true,
      amends: (json['amends'] as num?)?.toInt(),
      voidReason: '${json['void_reason'] ?? ''}',
      version: (json['version'] as num?)?.toInt() ?? 1,
      updatedAt: DateTime.tryParse('${json['updated_at'] ?? ''}')?.toLocal(),
    );
  }

  final int id;
  final String status;
  final List<PadPage> pages;
  final PaperInfo paper;
  final bool isEditable;
  final bool canWrite;
  final bool canVoid;
  final bool canAmend;
  final int? amends;
  final String voidReason;
  final int version;
  final DateTime? updatedAt;

  String get reference =>
      'HRX-$id${amends == null ? '' : ' (amends HRX-$amends)'}';
}

/// One page as fetched: its ink and the revision to save against.
@immutable
class PageContent {
  const PageContent({required this.revision, required this.document});
  final int revision;
  final Map<String, Object?> document;
}

@immutable
class RxEvent {
  const RxEvent({
    required this.event,
    required this.version,
    required this.actor,
    required this.createdAt,
    required this.note,
  });

  factory RxEvent.fromJson(Map<String, Object?> json) => RxEvent(
    event: '${json['event']}',
    version: (json['version'] as num?)?.toInt() ?? 0,
    actor: '${asMap(json['actor'])['name'] ?? ''}',
    createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
    note: '${json['note'] ?? ''}',
  );

  final String event;
  final int version;
  final String actor;
  final DateTime? createdAt;
  final String note;
}
