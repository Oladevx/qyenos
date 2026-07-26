// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Igbo (`ig`).
class AppLocalizationsIg extends AppLocalizations {
  AppLocalizationsIg([String locale = 'ig']) : super(locale);

  @override
  String get appName => 'Qyenos';

  @override
  String get tagline => 'Ọkwa Amamihe nke Ọrụ Ugbo Afrika';

  @override
  String get continueButton => 'Gaa n\'ihu';

  @override
  String get cancelButton => 'Kagbuo';

  @override
  String get saveButton => 'Zachie';

  @override
  String get retryButton => 'Nwaa ọzọ';

  @override
  String get doneButton => 'Emechara';

  @override
  String get nextButton => 'Ọzọ';

  @override
  String get backButton => 'Laghachi';

  @override
  String get signOutButton => 'Pụọ';

  @override
  String get submitButton => 'Zipu';

  @override
  String get loadingMessage => 'Na-ebughere...';

  @override
  String get errorGeneric => 'Ihe ọjọọ mere. Biko nwaa ọzọ.';

  @override
  String get noInternetConnection => 'Enweghị njikọ ịntanetị';

  @override
  String get syncingChanges => 'Na-ezigara mgbanwe gị...';

  @override
  String get welcomeBack => 'Nnọọ ọzọ';

  @override
  String get signIn => 'Banye';

  @override
  String get signInWithGoogle => 'Gaa n\'ihu na Google';

  @override
  String get signInWithPhone => 'Gaa n\'ihu na nọmba ekwentị';

  @override
  String get phoneNumber => 'Nọmba ekwentị';

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String otpSentTo(String phone) {
    return 'Code sent to $phone';
  }

  @override
  String get iAmA => 'Abụ m...';

  @override
  String get farmer => 'Onye ọrụ ugbo';

  @override
  String get buyer => 'Onye na-azụ ahịa';

  @override
  String get logisticsProvider => 'Onye na-ebughari ihe';

  @override
  String get cooperative => 'Ọbụ';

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
  String get myFarms => 'Ugbo m';

  @override
  String get addFarm => 'Tinye ugbo';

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
  String get cropRecommendation => 'Ntụnye Ihe Ọkụkụ';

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
  String get weather => 'Ihu igwe';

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
  String get plantingCalendar => 'Kalenda Ịkụ Ihe';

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
  String get markets => 'Ahịa';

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
  String get aiAdvisor => 'Ndụmọdụ AI';

  @override
  String get askAnything => 'Ask anything about your farm...';

  @override
  String get aiDisclaimer =>
      'Qyenos AI provides general agricultural guidance. For financial or legal advice, consult a professional.';

  @override
  String get notifications => 'Ọkwa';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get settings => 'Ntọala';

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
