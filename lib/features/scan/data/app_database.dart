import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/nfc_models.dart';

part 'app_database.g.dart';

class ScanRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get snapshotJson => text()();
  DateTimeColumn get scannedAt => dateTime()();
  TextColumn get uid => text()();
}

@DriftDatabase(tables: [ScanRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<int> insertScan(NfcTagSnapshot snapshot) {
    return into(scanRecords).insert(
      ScanRecordsCompanion.insert(
        snapshotJson: jsonEncode(snapshot.toJson()),
        scannedAt: snapshot.scannedAt,
        uid: snapshot.uid,
      ),
    );
  }

  Future<List<({int id, NfcTagSnapshot snapshot})>> allScanEntries() async {
    final rows = await (select(scanRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.scannedAt)]))
        .get();
    return rows
        .map(
          (row) => (
            id: row.id,
            snapshot: NfcTagSnapshot.fromJson(
              jsonDecode(row.snapshotJson) as Map<String, dynamic>,
            ),
          ),
        )
        .toList();
  }

  Future<List<NfcTagSnapshot>> allScans() async {
    final rows = await (select(scanRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.scannedAt)]))
        .get();
    return rows
        .map(
          (row) => NfcTagSnapshot.fromJson(
            jsonDecode(row.snapshotJson) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<NfcTagSnapshot?> scanById(int id) async {
    final row = await (select(scanRecords)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return null;
    return NfcTagSnapshot.fromJson(
      jsonDecode(row.snapshotJson) as Map<String, dynamic>,
    );
  }

  Future<void> deleteScan(int id) async {
    await (delete(scanRecords)..where((t) => t.id.equals(id))).go();
  }

  Future<void> clearAll() async {
    await delete(scanRecords).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'nfc_scanner.sqlite'));
    return NativeDatabase(file);
  });
}
