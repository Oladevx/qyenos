// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hausa (`ha`).
class AppLocalizationsHa extends AppLocalizations {
  AppLocalizationsHa([String locale = 'ha']) : super(locale);

  @override
  String get appName => 'Qyenos';

  @override
  String get tagline => 'Mafi Wayo na Aikin Noma a Afirka';

  @override
  String get continueButton => 'Ci gaba';

  @override
  String get cancelButton => 'Soke';

  @override
  String get saveButton => 'Adana';

  @override
  String get retryButton => 'Sake gwadawa';

  @override
  String get doneButton => 'Kammala';

  @override
  String get nextButton => 'Na gaba';

  @override
  String get backButton => 'Baya';

  @override
  String get signOutButton => 'Fita';

  @override
  String get submitButton => 'Aika';

  @override
  String get loadingMessage => 'Ana lodawa...';

  @override
  String get errorGeneric => 'Wani abu ya yi kuskure. Da fatan a sake gwadawa.';

  @override
  String get noInternetConnection => 'Babu haɗin intanet';

  @override
  String get syncingChanges => 'Ana aika canje-canje...';

  @override
  String get welcomeBack => 'Barka da dawowa';

  @override
  String get signIn => 'Shiga';

  @override
  String get signInWithGoogle => 'Ci gaba da Google';

  @override
  String get signInWithPhone => 'Ci gaba da lambar waya';

  @override
  String get phoneNumber => 'Lambar waya';

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String otpSentTo(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get iAmA => 'Ni ne...';

  @override
  String get farmer => 'Manomi';

  @override
  String get buyer => 'Mai siye / Tara';

  @override
  String get logisticsProvider => 'Mai jigilar kaya';

  @override
  String get cooperative => 'Ƙungiya';

  @override
  String get roleDescription_farmer => 'Grow crops and sell to buyers';

  @override
  String get roleDescription_buyer => 'Source agricultural produce';

  @override
  String get roleDescription_logistics =>
      'Transport goods between farmers and buyers';

  @override
  String get roleDescription_cooperative => 'Manage a group of farmers';

  @override
  String get myFarms => 'Gonakina';

  @override
  String get addFarm => 'Ƙara gona';

  @override
  String get farmName => 'Farm name';

  @override
  String get farmSize => 'Farm size (hectares)';

  @override
  String get farmLocation => 'Farm location';

  @override
  String get pinFarmOnMap => 'Pin your farm on the map';

  @override
  String get primaryCrops => 'Primary crops';

  @override
  String get cropRecommendation => 'Shawarar Amfanin Gona';

  @override
  String get getCropAdvice => 'Get AI crop advice';

  @override
  String get whatCropDoYouGrow => 'What do you currently grow?';

  @override
  String get howLargeIsYourFarm => 'How large is your farm?';

  @override
  String get whatIsYourTargetSeason => 'What is your target season?';

  @override
  String get generatingRecommendations => 'Analyzing your farm...';

  @override
  String get recommendedCrops => 'Recommended Crops';

  @override
  String get expectedRevenue => 'Expected Revenue';

  @override
  String get expectedCost => 'Expected Cost';

  @override
  String get roi => 'ROI';

  @override
  String get riskScore => 'Risk Score';

  @override
  String get aiInsightLabel => 'AI Insight';

  @override
  String get riskDisclaimer =>
      'This is an AI estimate. Actual results may vary. Consult your local extension officer.';

  @override
  String get weather => 'Yanayi';

  @override
  String get todaysForecast => 'Today\'s Forecast';

  @override
  String get plantingWindowOpen => 'Planting window is open';

  @override
  String get plantingWindowClosed => 'Planting window is closed';

  @override
  String get floodRisk => 'Flood risk';

  @override
  String get droughtRisk => 'Drought risk';

  @override
  String get plantingCalendar => 'Jadawalin Shukawa';

  @override
  String get upcomingTasks => 'Upcoming Tasks';

  @override
  String get prepare => 'Prepare';

  @override
  String get plant => 'Plant';

  @override
  String get fertilize => 'Fertilize';

  @override
  String get harvest => 'Harvest';

  @override
  String get markets => 'Kasuwanni';

  @override
  String get buyerDemands => 'Buyer Demands';

  @override
  String get postDemand => 'Post Demand';

  @override
  String get cropType => 'Crop type';

  @override
  String get quantity => 'Quantity (kg)';

  @override
  String get pricePerKg => 'Price per kg';

  @override
  String get harvestWindow => 'Harvest window';

  @override
  String matchesFound(int count) {
    return '$count matches found';
  }

  @override
  String get aiAdvisor => 'Mai ba da shawara na AI';

  @override
  String get askAnything => 'Ask anything about your farm...';

  @override
  String get aiDisclaimer =>
      'Qyenos AI provides general agricultural guidance. For financial or legal advice, consult a professional.';

  @override
  String get notifications => 'Sanarwa';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get settings => 'Saitunan';

  @override
  String get language => 'Language';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get aboutApp => 'About Qyenos';

  @override
  String version(String version) {
    return 'Version $version';
  }
}
