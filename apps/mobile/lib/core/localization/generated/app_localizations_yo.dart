// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Yoruba (`yo`).
class AppLocalizationsYo extends AppLocalizations {
  AppLocalizationsYo([String locale = 'yo']) : super(locale);

  @override
  String get appName => 'Qyenos';

  @override
  String get tagline => 'Ipele Oye ti Ogbin Afrika';

  @override
  String get continueButton => 'Tẹsiwaju';

  @override
  String get cancelButton => 'Fagilé';

  @override
  String get saveButton => 'Fi pamọ';

  @override
  String get retryButton => 'Gbiyanju lẹẹkansí';

  @override
  String get doneButton => 'Ṣetan';

  @override
  String get nextButton => 'Tẹle';

  @override
  String get backButton => 'Pada';

  @override
  String get signOutButton => 'Jáde';

  @override
  String get submitButton => 'Fi ranṣẹ';

  @override
  String get loadingMessage => 'Ń gbéru...';

  @override
  String get errorGeneric => 'Nkan kan ṣẹ. Jọwọ gbiyanju lẹẹkansí.';

  @override
  String get noInternetConnection => 'Ko si asopọ intanẹẹti';

  @override
  String get syncingChanges => 'Ń fi iyipada rẹ ranṣẹ...';

  @override
  String get welcomeBack => 'Káàbọ̀ padà';

  @override
  String get signIn => 'Wọlé';

  @override
  String get signInWithGoogle => 'Tẹsiwaju pẹlu Google';

  @override
  String get signInWithPhone => 'Tẹsiwaju pẹlu nọmba foonu';

  @override
  String get phoneNumber => 'Nọmba foonu';

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String otpSentTo(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get iAmA => 'Mo jẹ...';

  @override
  String get farmer => 'Agbẹ';

  @override
  String get buyer => 'Olura / Agbopọ';

  @override
  String get logisticsProvider => 'Olupese ẹru';

  @override
  String get cooperative => 'Ajọ';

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
  String get myFarms => 'Oko mi';

  @override
  String get addFarm => 'Ṣafikun oko';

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
  String get cropRecommendation => 'Àbá Irugbin Oko';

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
  String get weather => 'Oju Ojo';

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
  String get plantingCalendar => 'Kalẹnda Gbingbin';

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
  String get markets => 'Ọjà';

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
  String get aiAdvisor => 'Olùdámọ̀ràn AI';

  @override
  String get askAnything => 'Ask anything about your farm...';

  @override
  String get aiDisclaimer =>
      'Qyenos AI provides general agricultural guidance. For financial or legal advice, consult a professional.';

  @override
  String get notifications => 'Ìwífun';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get settings => 'Ètò';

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
