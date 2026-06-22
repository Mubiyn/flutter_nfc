import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'NFC Scanner'**
  String get appTitle;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan tag'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Hold your device near an NFC tag or card'**
  String get scanHint;

  /// No description provided for @scanStart.
  ///
  /// In en, this message translates to:
  /// **'Start scanning'**
  String get scanStart;

  /// No description provided for @scanStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get scanStop;

  /// No description provided for @scanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanAgain;

  /// No description provided for @statusIdle.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusIdle;

  /// No description provided for @statusListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get statusListening;

  /// No description provided for @statusReading.
  ///
  /// In en, this message translates to:
  /// **'Reading tag…'**
  String get statusReading;

  /// No description provided for @statusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tag detected'**
  String get statusSuccess;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Scan failed'**
  String get statusError;

  /// No description provided for @nfcUnavailable.
  ///
  /// In en, this message translates to:
  /// **'NFC is not available on this device'**
  String get nfcUnavailable;

  /// No description provided for @nfcDisabled.
  ///
  /// In en, this message translates to:
  /// **'NFC is turned off. Enable it in system settings.'**
  String get nfcDisabled;

  /// No description provided for @demoMode.
  ///
  /// In en, this message translates to:
  /// **'Demo mode — tap Start to simulate a tag'**
  String get demoMode;

  /// No description provided for @tagDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Tag details'**
  String get tagDetailTitle;

  /// No description provided for @sectionOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get sectionOverview;

  /// No description provided for @sectionNdef.
  ///
  /// In en, this message translates to:
  /// **'NDEF records'**
  String get sectionNdef;

  /// No description provided for @sectionRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw data'**
  String get sectionRaw;

  /// No description provided for @sectionSectors.
  ///
  /// In en, this message translates to:
  /// **'Sectors'**
  String get sectionSectors;

  /// No description provided for @labelUid.
  ///
  /// In en, this message translates to:
  /// **'UID'**
  String get labelUid;

  /// No description provided for @labelTechnologies.
  ///
  /// In en, this message translates to:
  /// **'Technologies'**
  String get labelTechnologies;

  /// No description provided for @labelTagType.
  ///
  /// In en, this message translates to:
  /// **'Tag type'**
  String get labelTagType;

  /// No description provided for @labelScannedAt.
  ///
  /// In en, this message translates to:
  /// **'Scanned at'**
  String get labelScannedAt;

  /// No description provided for @noNdefRecords.
  ///
  /// In en, this message translates to:
  /// **'No NDEF records found on this tag'**
  String get noNdefRecords;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @openUrl.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get openUrl;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scans yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Scanned tags will appear here'**
  String get historyEmptyHint;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all saved scans?'**
  String get clearHistoryConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsExpertMode.
  ///
  /// In en, this message translates to:
  /// **'Expert mode'**
  String get settingsExpertMode;

  /// No description provided for @settingsExpertModeHint.
  ///
  /// In en, this message translates to:
  /// **'Show raw hex data and sector dumps'**
  String get settingsExpertModeHint;

  /// No description provided for @settingsKeyDictionary.
  ///
  /// In en, this message translates to:
  /// **'Key dictionary'**
  String get settingsKeyDictionary;

  /// No description provided for @settingsKeyDictionaryHint.
  ///
  /// In en, this message translates to:
  /// **'Import MCT-compatible .keys file for MIFARE Classic'**
  String get settingsKeyDictionaryHint;

  /// No description provided for @settingsImportKeys.
  ///
  /// In en, this message translates to:
  /// **'Import keys'**
  String get settingsImportKeys;

  /// No description provided for @settingsKeysLoaded.
  ///
  /// In en, this message translates to:
  /// **'{count} keys loaded'**
  String settingsKeysLoaded(int count);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsPlatformLimits.
  ///
  /// In en, this message translates to:
  /// **'Platform limitations'**
  String get settingsPlatformLimits;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get settingsLicenses;

  /// No description provided for @mifareClassicIosLimit.
  ///
  /// In en, this message translates to:
  /// **'MIFARE Classic is not supported on iOS due to Apple hardware limits.'**
  String get mifareClassicIosLimit;

  /// No description provided for @unsupportedTag.
  ///
  /// In en, this message translates to:
  /// **'This tag type has limited support on this platform'**
  String get unsupportedTag;

  /// No description provided for @ndefTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get ndefTypeText;

  /// No description provided for @ndefTypeUri.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get ndefTypeUri;

  /// No description provided for @ndefTypeMime.
  ///
  /// In en, this message translates to:
  /// **'MIME'**
  String get ndefTypeMime;

  /// No description provided for @ndefTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown record'**
  String get ndefTypeUnknown;

  /// No description provided for @expertHexTitle.
  ///
  /// In en, this message translates to:
  /// **'Hex dump'**
  String get expertHexTitle;

  /// No description provided for @sectorIndex.
  ///
  /// In en, this message translates to:
  /// **'Sector {index}'**
  String sectorIndex(int index);

  /// No description provided for @sectorAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Authenticated'**
  String get sectorAuthenticated;

  /// No description provided for @sectorLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get sectorLocked;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get exportJson;

  /// No description provided for @exportHex.
  ///
  /// In en, this message translates to:
  /// **'Export hex'**
  String get exportHex;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @lastScan.
  ///
  /// In en, this message translates to:
  /// **'Last scan'**
  String get lastScan;

  /// No description provided for @platformMatrixTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform capability matrix'**
  String get platformMatrixTitle;

  /// No description provided for @platformMatrixAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android: full NDEF, MIFARE Classic, ISO7816, FeliCa, ISO15693'**
  String get platformMatrixAndroid;

  /// No description provided for @platformMatrixIos.
  ///
  /// In en, this message translates to:
  /// **'iOS: NDEF, MiFare Ultralight/DESFire/Plus, ISO7816, FeliCa, ISO15693 — MIFARE Classic not supported on built-in NFC'**
  String get platformMatrixIos;

  /// No description provided for @settingsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get settingsAdvanced;

  /// No description provided for @settingsAdvancedHardware.
  ///
  /// In en, this message translates to:
  /// **'External NFC reader'**
  String get settingsAdvancedHardware;

  /// No description provided for @settingsAdvancedHardwareHint.
  ///
  /// In en, this message translates to:
  /// **'Enable Bluetooth readers such as Chameleon Ultra (experimental)'**
  String get settingsAdvancedHardwareHint;

  /// No description provided for @settingsExternalReader.
  ///
  /// In en, this message translates to:
  /// **'Reader source'**
  String get settingsExternalReader;

  /// No description provided for @scanSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan source'**
  String get scanSourceTitle;

  /// No description provided for @scanSourcePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone NFC'**
  String get scanSourcePhone;

  /// No description provided for @scanSourceChameleon.
  ///
  /// In en, this message translates to:
  /// **'Chameleon Ultra'**
  String get scanSourceChameleon;

  /// No description provided for @chameleonTitle.
  ///
  /// In en, this message translates to:
  /// **'Chameleon Ultra'**
  String get chameleonTitle;

  /// No description provided for @chameleonHint.
  ///
  /// In en, this message translates to:
  /// **'Connect a Chameleon Ultra over Bluetooth. Hold MIFARE tags on the Chameleon reader, not on your phone.'**
  String get chameleonHint;

  /// No description provided for @chameleonScanDevices.
  ///
  /// In en, this message translates to:
  /// **'Scan for devices'**
  String get chameleonScanDevices;

  /// No description provided for @chameleonConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get chameleonConnect;

  /// No description provided for @chameleonDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get chameleonDisconnect;

  /// No description provided for @chameleonConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to {name}'**
  String chameleonConnected(String name);

  /// No description provided for @chameleonNotConnected.
  ///
  /// In en, this message translates to:
  /// **'No Chameleon device connected'**
  String get chameleonNotConnected;

  /// No description provided for @chameleonNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No Chameleon Ultra devices found'**
  String get chameleonNoDevices;

  /// No description provided for @chameleonPlaceTag.
  ///
  /// In en, this message translates to:
  /// **'Place the tag on your Chameleon Ultra reader'**
  String get chameleonPlaceTag;

  /// No description provided for @chameleonNotConnectedError.
  ///
  /// In en, this message translates to:
  /// **'Connect a Chameleon Ultra in Settings first'**
  String get chameleonNotConnectedError;

  /// No description provided for @chameleonIosClassicPath.
  ///
  /// In en, this message translates to:
  /// **'MIFARE Classic on iPhone requires a Chameleon Ultra external reader.'**
  String get chameleonIosClassicPath;

  /// No description provided for @errorNoTagOnChameleon.
  ///
  /// In en, this message translates to:
  /// **'No tag detected on Chameleon — hold card on the reader'**
  String get errorNoTagOnChameleon;

  /// No description provided for @errorNotMifareClassic.
  ///
  /// In en, this message translates to:
  /// **'Tag on Chameleon is not MIFARE Classic'**
  String get errorNotMifareClassic;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
