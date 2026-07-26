// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nigerian Pidgin (`pcm`).
class AppLocalizationsPcm extends AppLocalizations {
  AppLocalizationsPcm([String locale = 'pcm']) : super(locale);

  @override
  String get appName => 'Qyenos';

  @override
  String get tagline => 'Di Bren Wey Dey Run Afika Farm Business';

  @override
  String get continueButton => 'Make we go';

  @override
  String get cancelButton => 'Cancel am';

  @override
  String get saveButton => 'Save am';

  @override
  String get retryButton => 'Try again';

  @override
  String get doneButton => 'E don do';

  @override
  String get nextButton => 'Next';

  @override
  String get backButton => 'Go back';

  @override
  String get signOutButton => 'Log out';

  @override
  String get submitButton => 'Submit am';

  @override
  String get loadingMessage => 'E dey load...';

  @override
  String get errorGeneric => 'Wahala happen. Try again abeg.';

  @override
  String get noInternetConnection => 'Network no dey';

  @override
  String get syncingChanges => 'We dey sync your changes...';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInWithGoogle => 'Use Google to enter';

  @override
  String get signInWithPhone => 'Use your phone number';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String otpSentTo(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get iAmA => 'Na me be...';

  @override
  String get farmer => 'Farmer';

  @override
  String get buyer => 'Buyer / Aggregator';

  @override
  String get logisticsProvider => 'Transporter';

  @override
  String get cooperative => 'Cooperative';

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
  String get myFarms => 'My Farms';

  @override
  String get addFarm => 'Add Farm';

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
  String get cropRecommendation => 'Crop Advice';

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
  String get weather => 'Weather';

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
  String get plantingCalendar => 'Farm Calendar';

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
  String get markets => 'Markets';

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
  String get aiAdvisor => 'AI Advisor';

  @override
  String get askAnything => 'Ask anything about your farm...';

  @override
  String get aiDisclaimer =>
      'Qyenos AI provides general agricultural guidance. For financial or legal advice, consult a professional.';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get settings => 'Settings';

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
