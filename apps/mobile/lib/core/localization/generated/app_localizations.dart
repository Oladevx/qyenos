import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ha.dart';
import 'app_localizations_ig.dart';
import 'app_localizations_pcm.dart';
import 'app_localizations_yo.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ha'),
    Locale('ig'),
    Locale('pcm'),
    Locale('yo')
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'Qyenos'**
  String get appName;

  /// App tagline
  ///
  /// In en, this message translates to:
  /// **'The Intelligence Layer of African Agriculture'**
  String get tagline;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get retryButton;

  /// No description provided for @doneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButton;

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @signOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOutButton;

  /// No description provided for @submitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitButton;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingMessage;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get noInternetConnection;

  /// No description provided for @syncingChanges.
  ///
  /// In en, this message translates to:
  /// **'Syncing your changes...'**
  String get syncingChanges;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with phone number'**
  String get signInWithPhone;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get enterOtp;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @iAmA.
  ///
  /// In en, this message translates to:
  /// **'I am a...'**
  String get iAmA;

  /// No description provided for @farmer.
  ///
  /// In en, this message translates to:
  /// **'Farmer'**
  String get farmer;

  /// No description provided for @buyer.
  ///
  /// In en, this message translates to:
  /// **'Buyer / Aggregator'**
  String get buyer;

  /// No description provided for @logisticsProvider.
  ///
  /// In en, this message translates to:
  /// **'Logistics Provider'**
  String get logisticsProvider;

  /// No description provided for @cooperative.
  ///
  /// In en, this message translates to:
  /// **'Cooperative'**
  String get cooperative;

  /// No description provided for @roleDescription_farmer.
  ///
  /// In en, this message translates to:
  /// **'Grow crops and sell to buyers'**
  String get roleDescription_farmer;

  /// No description provided for @roleDescription_buyer.
  ///
  /// In en, this message translates to:
  /// **'Source agricultural produce'**
  String get roleDescription_buyer;

  /// No description provided for @roleDescription_logistics.
  ///
  /// In en, this message translates to:
  /// **'Transport goods between farmers and buyers'**
  String get roleDescription_logistics;

  /// No description provided for @roleDescription_cooperative.
  ///
  /// In en, this message translates to:
  /// **'Manage a group of farmers'**
  String get roleDescription_cooperative;

  /// No description provided for @myFarms.
  ///
  /// In en, this message translates to:
  /// **'My Farms'**
  String get myFarms;

  /// No description provided for @addFarm.
  ///
  /// In en, this message translates to:
  /// **'Add Farm'**
  String get addFarm;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmName;

  /// No description provided for @farmSize.
  ///
  /// In en, this message translates to:
  /// **'Farm size (hectares)'**
  String get farmSize;

  /// No description provided for @farmLocation.
  ///
  /// In en, this message translates to:
  /// **'Farm location'**
  String get farmLocation;

  /// No description provided for @pinFarmOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pin your farm on the map'**
  String get pinFarmOnMap;

  /// No description provided for @primaryCrops.
  ///
  /// In en, this message translates to:
  /// **'Primary crops'**
  String get primaryCrops;

  /// No description provided for @cropRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Crop Recommendation'**
  String get cropRecommendation;

  /// No description provided for @getCropAdvice.
  ///
  /// In en, this message translates to:
  /// **'Get AI crop advice'**
  String get getCropAdvice;

  /// No description provided for @whatCropDoYouGrow.
  ///
  /// In en, this message translates to:
  /// **'What do you currently grow?'**
  String get whatCropDoYouGrow;

  /// No description provided for @howLargeIsYourFarm.
  ///
  /// In en, this message translates to:
  /// **'How large is your farm?'**
  String get howLargeIsYourFarm;

  /// No description provided for @whatIsYourTargetSeason.
  ///
  /// In en, this message translates to:
  /// **'What is your target season?'**
  String get whatIsYourTargetSeason;

  /// No description provided for @generatingRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your farm...'**
  String get generatingRecommendations;

  /// No description provided for @recommendedCrops.
  ///
  /// In en, this message translates to:
  /// **'Recommended Crops'**
  String get recommendedCrops;

  /// No description provided for @expectedRevenue.
  ///
  /// In en, this message translates to:
  /// **'Expected Revenue'**
  String get expectedRevenue;

  /// No description provided for @expectedCost.
  ///
  /// In en, this message translates to:
  /// **'Expected Cost'**
  String get expectedCost;

  /// No description provided for @roi.
  ///
  /// In en, this message translates to:
  /// **'ROI'**
  String get roi;

  /// No description provided for @riskScore.
  ///
  /// In en, this message translates to:
  /// **'Risk Score'**
  String get riskScore;

  /// No description provided for @aiInsightLabel.
  ///
  /// In en, this message translates to:
  /// **'AI Insight'**
  String get aiInsightLabel;

  /// No description provided for @riskDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is an AI estimate. Actual results may vary. Consult your local extension officer.'**
  String get riskDisclaimer;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @todaysForecast.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Forecast'**
  String get todaysForecast;

  /// No description provided for @plantingWindowOpen.
  ///
  /// In en, this message translates to:
  /// **'Planting window is open'**
  String get plantingWindowOpen;

  /// No description provided for @plantingWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'Planting window is closed'**
  String get plantingWindowClosed;

  /// No description provided for @floodRisk.
  ///
  /// In en, this message translates to:
  /// **'Flood risk'**
  String get floodRisk;

  /// No description provided for @droughtRisk.
  ///
  /// In en, this message translates to:
  /// **'Drought risk'**
  String get droughtRisk;

  /// No description provided for @plantingCalendar.
  ///
  /// In en, this message translates to:
  /// **'Planting Calendar'**
  String get plantingCalendar;

  /// No description provided for @upcomingTasks.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tasks'**
  String get upcomingTasks;

  /// No description provided for @prepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get prepare;

  /// No description provided for @plant.
  ///
  /// In en, this message translates to:
  /// **'Plant'**
  String get plant;

  /// No description provided for @fertilize.
  ///
  /// In en, this message translates to:
  /// **'Fertilize'**
  String get fertilize;

  /// No description provided for @harvest.
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get harvest;

  /// No description provided for @markets.
  ///
  /// In en, this message translates to:
  /// **'Markets'**
  String get markets;

  /// No description provided for @buyerDemands.
  ///
  /// In en, this message translates to:
  /// **'Buyer Demands'**
  String get buyerDemands;

  /// No description provided for @postDemand.
  ///
  /// In en, this message translates to:
  /// **'Post Demand'**
  String get postDemand;

  /// No description provided for @cropType.
  ///
  /// In en, this message translates to:
  /// **'Crop type'**
  String get cropType;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity (kg)'**
  String get quantity;

  /// No description provided for @pricePerKg.
  ///
  /// In en, this message translates to:
  /// **'Price per kg'**
  String get pricePerKg;

  /// No description provided for @harvestWindow.
  ///
  /// In en, this message translates to:
  /// **'Harvest window'**
  String get harvestWindow;

  /// No description provided for @matchesFound.
  ///
  /// In en, this message translates to:
  /// **'{count} matches found'**
  String matchesFound(int count);

  /// No description provided for @aiAdvisor.
  ///
  /// In en, this message translates to:
  /// **'AI Farm Advisor'**
  String get aiAdvisor;

  /// No description provided for @askAnything.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about your farm...'**
  String get askAnything;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Qyenos AI provides general agricultural guidance. For financial or legal advice, consult a professional.'**
  String get aiDisclaimer;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Qyenos'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);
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
      <String>['en', 'ha', 'ig', 'pcm', 'yo'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ha':
      return AppLocalizationsHa();
    case 'ig':
      return AppLocalizationsIg();
    case 'pcm':
      return AppLocalizationsPcm();
    case 'yo':
      return AppLocalizationsYo();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
