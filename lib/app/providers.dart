import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/platform/platform_capabilities.dart';
import '../features/chameleon/application/chameleon_providers.dart';
import '../features/chameleon/application/chameleon_scanner_service.dart';
import '../features/scan/application/fake_nfc_scanner_service.dart';
import '../features/scan/application/nfc_manager_scanner_service.dart';
import '../features/scan/application/nfc_scanner_service.dart';
import '../features/scan/application/tag_handler_registry.dart';
import '../features/scan/data/app_database.dart';
import '../features/scan/data/scan_export_service.dart';
import '../features/scan/domain/nfc_models.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

final appDatabaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final scanExportServiceProvider =
    Provider<ScanExportService>((ref) => ScanExportService());

final tagHandlerRegistryProvider =
    Provider<TagHandlerRegistry>((ref) => TagHandlerRegistry());

final advancedHardwareProvider =
    NotifierProvider<AdvancedHardwareNotifier, bool>(AdvancedHardwareNotifier.new);

class AdvancedHardwareNotifier extends Notifier<bool> {
  static const _key = 'advanced_hardware';

  @override
  bool build() {
    return ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;
  }

  Future<void> set(bool enabled) async {
    if (!enabled) {
      await ref.read(scanSourceProvider.notifier).set(ScanSource.phoneNfc);
      await ref.read(chameleonConnectionProvider.notifier).disconnect();
    }
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}

final scanSourceProvider =
    NotifierProvider<ScanSourceNotifier, ScanSource>(ScanSourceNotifier.new);

class ScanSourceNotifier extends Notifier<ScanSource> {
  static const _key = 'scan_source';

  @override
  ScanSource build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_key);
    return ScanSource.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => ScanSource.phoneNfc,
    );
  }

  Future<void> set(ScanSource source) async {
    state = source;
    await ref.read(sharedPreferencesProvider).setString(_key, source.name);
  }
}

final expertModeProvider =
    NotifierProvider<ExpertModeNotifier, bool>(ExpertModeNotifier.new);

class ExpertModeNotifier extends Notifier<bool> {
  static const _key = 'expert_mode';

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_key) ?? false;
  }

  Future<void> set(bool value) async {
    state = value;
    await ref.read(sharedPreferencesProvider).setBool(_key, value);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(_key);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await ref.read(sharedPreferencesProvider).setString(_key, value);
  }
}

final keyDictionaryProvider =
    NotifierProvider<KeyDictionaryNotifier, List<List<int>>>(
  KeyDictionaryNotifier.new,
);

class KeyDictionaryNotifier extends Notifier<List<List<int>>> {
  static const _key = 'key_dictionary';

  @override
  List<List<int>> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getStringList(_key) ?? const [];
    return raw.map(_parseKey).whereType<List<int>>().toList();
  }

  Future<void> setKeys(List<List<int>> keys) async {
    state = keys;
    await ref.read(sharedPreferencesProvider).setStringList(
          _key,
          keys.map((k) => k.map((b) => b.toRadixString(16).padLeft(2, '0')).join()).toList(),
        );
  }

  List<int>? _parseKey(String line) {
    final cleaned = line.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');
    if (cleaned.length != 12) return null;
    final bytes = <int>[];
    for (var i = 0; i < 12; i += 2) {
      bytes.add(int.parse(cleaned.substring(i, i + 2), radix: 16));
    }
    return bytes;
  }
}

final nfcScannerServiceProvider = Provider<NfcScannerService>((ref) {
  final expertMode = ref.watch(expertModeProvider);
  final keys = ref.watch(keyDictionaryProvider);
  final registry = ref.watch(tagHandlerRegistryProvider);
  final advancedHardware = ref.watch(advancedHardwareProvider);
  final scanSource = ref.watch(scanSourceProvider);
  final chameleon = ref.watch(chameleonConnectionProvider);

  if (advancedHardware &&
      scanSource == ScanSource.chameleonUltra &&
      chameleon.isConnected) {
    return ChameleonScannerService(
      transport: ref.watch(chameleonTransportProvider),
      keyDictionary: keys,
    );
  }

  if (!isMobileNfcPlatform) {
    return FakeNfcScannerService();
  }

  return NfcManagerScannerService(
    registry: registry,
    expertMode: expertMode,
    keyDictionary: keys,
  );
});

final scanSessionProvider =
    NotifierProvider<ScanSessionNotifier, ScanSessionState>(
  ScanSessionNotifier.new,
);

class ScanSessionNotifier extends Notifier<ScanSessionState> {
  @override
  ScanSessionState build() => ScanSessionState.idle;

  Future<NfcTagSnapshot?> scan() async {
    final service = ref.read(nfcScannerServiceProvider);
    state = ScanSessionState.listening;

    state = ScanSessionState.reading;

    final result = await service.scanOnce(timeout: const Duration(seconds: 60));
    return result.fold(
      (snapshot) {
        state = ScanSessionState.success(snapshot);
        return snapshot;
      },
      (failure) {
        state = ScanSessionState.error(failure.message);
        return null;
      },
    );
  }

  void reset() => state = ScanSessionState.idle;
}

final scanHistoryProvider = FutureProvider<List<({int id, NfcTagSnapshot snapshot})>>((ref) async {
  return ref.watch(appDatabaseProvider).allScanEntries();
});
