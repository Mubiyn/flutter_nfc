import 'package:equatable/equatable.dart';

enum NdefRecordKind { text, uri, mime, unknown }

class NdefRecordView extends Equatable {
  const NdefRecordView({
    required this.kind,
    required this.displayValue,
    this.mimeType,
    this.languageCode,
    this.rawPayload = const [],
  });

  final NdefRecordKind kind;
  final String displayValue;
  final String? mimeType;
  final String? languageCode;
  final List<int> rawPayload;

  @override
  List<Object?> get props =>
      [kind, displayValue, mimeType, languageCode, rawPayload];
}

class SectorDump extends Equatable {
  const SectorDump({
    required this.index,
    required this.authenticated,
    required this.blocks,
  });

  final int index;
  final bool authenticated;
  final Map<int, List<int>> blocks;

  @override
  List<Object?> get props => [index, authenticated, blocks];
}

class NfcTagSnapshot extends Equatable {
  const NfcTagSnapshot({
    required this.id,
    required this.scannedAt,
    required this.uid,
    required this.technologies,
    this.techDetails = const {},
    this.ndefRecords = const [],
    this.rawNdefBytes = const [],
    this.tagTypeHint,
    this.warnings = const [],
    this.sectorDumps = const [],
    this.rawBlocks = const {},
  });

  final String id;
  final DateTime scannedAt;
  final String uid;
  final List<String> technologies;
  final Map<String, String> techDetails;
  final List<NdefRecordView> ndefRecords;
  final List<int> rawNdefBytes;
  final String? tagTypeHint;
  final List<String> warnings;
  final List<SectorDump> sectorDumps;
  final Map<String, List<int>> rawBlocks;

  NfcTagSnapshot copyWith({
    DateTime? scannedAt,
    List<NdefRecordView>? ndefRecords,
    List<int>? rawNdefBytes,
    String? tagTypeHint,
    List<String>? warnings,
    List<SectorDump>? sectorDumps,
    Map<String, List<int>>? rawBlocks,
    Map<String, String>? techDetails,
    List<String>? technologies,
  }) {
    return NfcTagSnapshot(
      id: id,
      scannedAt: scannedAt ?? this.scannedAt,
      uid: uid,
      technologies: technologies ?? this.technologies,
      techDetails: techDetails ?? this.techDetails,
      ndefRecords: ndefRecords ?? this.ndefRecords,
      rawNdefBytes: rawNdefBytes ?? this.rawNdefBytes,
      tagTypeHint: tagTypeHint ?? this.tagTypeHint,
      warnings: warnings ?? this.warnings,
      sectorDumps: sectorDumps ?? this.sectorDumps,
      rawBlocks: rawBlocks ?? this.rawBlocks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'scannedAt': scannedAt.toIso8601String(),
        'uid': uid,
        'technologies': technologies,
        'techDetails': techDetails,
        'tagTypeHint': tagTypeHint,
        'warnings': warnings,
        'ndefRecords': ndefRecords
            .map(
              (r) => {
                'kind': r.kind.name,
                'displayValue': r.displayValue,
                'mimeType': r.mimeType,
                'languageCode': r.languageCode,
                'rawPayload': r.rawPayload,
              },
            )
            .toList(),
        'rawNdefBytes': rawNdefBytes,
        'sectorDumps': sectorDumps
            .map(
              (s) => {
                'index': s.index,
                'authenticated': s.authenticated,
                'blocks': s.blocks.map(
                  (k, v) => MapEntry(k.toString(), v),
                ),
              },
            )
            .toList(),
        'rawBlocks': rawBlocks.map((k, v) => MapEntry(k, v)),
      };

  factory NfcTagSnapshot.fromJson(Map<String, dynamic> json) {
    return NfcTagSnapshot(
      id: json['id'] as String,
      scannedAt: DateTime.parse(json['scannedAt'] as String),
      uid: json['uid'] as String,
      technologies: (json['technologies'] as List<dynamic>).cast<String>(),
      techDetails: (json['techDetails'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v as String)) ??
          const {},
      tagTypeHint: json['tagTypeHint'] as String?,
      warnings: (json['warnings'] as List<dynamic>?)?.cast<String>() ?? const [],
      ndefRecords: (json['ndefRecords'] as List<dynamic>?)
              ?.map(
                (e) => NdefRecordView(
                  kind: NdefRecordKind.values.byName(e['kind'] as String),
                  displayValue: e['displayValue'] as String,
                  mimeType: e['mimeType'] as String?,
                  languageCode: e['languageCode'] as String?,
                  rawPayload:
                      (e['rawPayload'] as List<dynamic>?)?.cast<int>() ?? const [],
                ),
              )
              .toList() ??
          const [],
      rawNdefBytes:
          (json['rawNdefBytes'] as List<dynamic>?)?.cast<int>() ?? const [],
      sectorDumps: (json['sectorDumps'] as List<dynamic>?)
              ?.map(
                (e) => SectorDump(
                  index: e['index'] as int,
                  authenticated: e['authenticated'] as bool,
                  blocks: (e['blocks'] as Map<String, dynamic>).map(
                    (k, v) => MapEntry(
                      int.parse(k),
                      (v as List<dynamic>).cast<int>(),
                    ),
                  ),
                ),
              )
              .toList() ??
          const [],
      rawBlocks: (json['rawBlocks'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as List<dynamic>).cast<int>()),
          ) ??
          const {},
    );
  }

  @override
  List<Object?> get props => [
        id,
        scannedAt,
        uid,
        technologies,
        techDetails,
        ndefRecords,
        rawNdefBytes,
        tagTypeHint,
        warnings,
        sectorDumps,
        rawBlocks,
      ];
}

enum ScanSessionStateKind { idle, listening, reading, success, error }

class ScanSessionState extends Equatable {
  const ScanSessionState({
    required this.kind,
    this.message,
    this.snapshot,
  });

  final ScanSessionStateKind kind;
  final String? message;
  final NfcTagSnapshot? snapshot;

  static const idle = ScanSessionState(kind: ScanSessionStateKind.idle);
  static const listening =
      ScanSessionState(kind: ScanSessionStateKind.listening);
  static const reading = ScanSessionState(kind: ScanSessionStateKind.reading);

  static ScanSessionState success(NfcTagSnapshot snapshot) => ScanSessionState(
        kind: ScanSessionStateKind.success,
        snapshot: snapshot,
      );

  static ScanSessionState error(String message) => ScanSessionState(
        kind: ScanSessionStateKind.error,
        message: message,
      );

  @override
  List<Object?> get props => [kind, message, snapshot];
}

enum NfcAvailabilityStatus { enabled, disabled, unsupported }

class NfcAvailabilityInfo extends Equatable {
  const NfcAvailabilityInfo({required this.status});

  final NfcAvailabilityStatus status;

  bool get canScan => status == NfcAvailabilityStatus.enabled;

  @override
  List<Object?> get props => [status];
}
