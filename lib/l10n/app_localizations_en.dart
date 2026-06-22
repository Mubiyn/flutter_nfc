// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'NFC Scanner';

  @override
  String get navScan => 'Scan';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get scanTitle => 'Scan tag';

  @override
  String get scanHint => 'Hold your device near an NFC tag or card';

  @override
  String get scanStart => 'Start scanning';

  @override
  String get scanStop => 'Stop';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get statusIdle => 'Ready';

  @override
  String get statusListening => 'Listening…';

  @override
  String get statusReading => 'Reading tag…';

  @override
  String get statusSuccess => 'Tag detected';

  @override
  String get statusError => 'Scan failed';

  @override
  String get nfcUnavailable => 'NFC is not available on this device';

  @override
  String get nfcDisabled => 'NFC is turned off. Enable it in system settings.';

  @override
  String get demoMode => 'Demo mode — tap Start to simulate a tag';

  @override
  String get tagDetailTitle => 'Tag details';

  @override
  String get sectionOverview => 'Overview';

  @override
  String get sectionNdef => 'NDEF records';

  @override
  String get sectionRaw => 'Raw data';

  @override
  String get sectionSectors => 'Sectors';

  @override
  String get labelUid => 'UID';

  @override
  String get labelTechnologies => 'Technologies';

  @override
  String get labelTagType => 'Tag type';

  @override
  String get labelScannedAt => 'Scanned at';

  @override
  String get noNdefRecords => 'No NDEF records found on this tag';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get share => 'Share';

  @override
  String get openUrl => 'Open link';

  @override
  String get historyTitle => 'Scan history';

  @override
  String get historyEmpty => 'No scans yet';

  @override
  String get historyEmptyHint => 'Scanned tags will appear here';

  @override
  String get delete => 'Delete';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clearHistoryConfirm => 'Remove all saved scans?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsExpertMode => 'Expert mode';

  @override
  String get settingsExpertModeHint => 'Show raw hex data and sector dumps';

  @override
  String get settingsKeyDictionary => 'Key dictionary';

  @override
  String get settingsKeyDictionaryHint =>
      'Import MCT-compatible .keys file for MIFARE Classic';

  @override
  String get settingsImportKeys => 'Import keys';

  @override
  String settingsKeysLoaded(int count) {
    return '$count keys loaded';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsPlatformLimits => 'Platform limitations';

  @override
  String get settingsLicenses => 'Open source licenses';

  @override
  String get mifareClassicIosLimit =>
      'MIFARE Classic is not supported on iOS due to Apple hardware limits.';

  @override
  String get unsupportedTag =>
      'This tag type has limited support on this platform';

  @override
  String get ndefTypeText => 'Text';

  @override
  String get ndefTypeUri => 'URL';

  @override
  String get ndefTypeMime => 'MIME';

  @override
  String get ndefTypeUnknown => 'Unknown record';

  @override
  String get expertHexTitle => 'Hex dump';

  @override
  String sectorIndex(int index) {
    return 'Sector $index';
  }

  @override
  String get sectorAuthenticated => 'Authenticated';

  @override
  String get sectorLocked => 'Locked';

  @override
  String get exportJson => 'Export JSON';

  @override
  String get exportHex => 'Export hex';

  @override
  String get back => 'Back';

  @override
  String get continueLabel => 'Continue';

  @override
  String get viewDetails => 'View details';

  @override
  String get lastScan => 'Last scan';

  @override
  String get platformMatrixTitle => 'Platform capability matrix';

  @override
  String get platformMatrixAndroid =>
      'Android: full NDEF, MIFARE Classic, ISO7816, FeliCa, ISO15693';

  @override
  String get platformMatrixIos =>
      'iOS: NDEF, MiFare Ultralight/DESFire/Plus, ISO7816, FeliCa, ISO15693 — MIFARE Classic not supported on built-in NFC';

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get settingsAdvancedHardware => 'External NFC reader';

  @override
  String get settingsAdvancedHardwareHint =>
      'Enable Bluetooth readers such as Chameleon Ultra (experimental)';

  @override
  String get settingsExternalReader => 'Reader source';

  @override
  String get scanSourceTitle => 'Scan source';

  @override
  String get scanSourcePhone => 'Phone NFC';

  @override
  String get scanSourceChameleon => 'Chameleon Ultra';

  @override
  String get chameleonTitle => 'Chameleon Ultra';

  @override
  String get chameleonHint =>
      'Connect a Chameleon Ultra over Bluetooth. Hold MIFARE tags on the Chameleon reader, not on your phone.';

  @override
  String get chameleonScanDevices => 'Scan for devices';

  @override
  String get chameleonConnect => 'Connect';

  @override
  String get chameleonDisconnect => 'Disconnect';

  @override
  String chameleonConnected(String name) {
    return 'Connected to $name';
  }

  @override
  String get chameleonNotConnected => 'No Chameleon device connected';

  @override
  String get chameleonNoDevices => 'No Chameleon Ultra devices found';

  @override
  String get chameleonPlaceTag =>
      'Place the tag on your Chameleon Ultra reader';

  @override
  String get chameleonNotConnectedError =>
      'Connect a Chameleon Ultra in Settings first';

  @override
  String get chameleonIosClassicPath =>
      'MIFARE Classic on iPhone requires a Chameleon Ultra external reader.';

  @override
  String get errorNoTagOnChameleon =>
      'No tag detected on Chameleon — hold card on the reader';

  @override
  String get errorNotMifareClassic => 'Tag on Chameleon is not MIFARE Classic';
}
