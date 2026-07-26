// QYENOS — App Flavor Configuration
// Loop 002 acceptance criteria:
//   - AppFlavor enum (dev, staging, prod)
//   - AppConfig holding flavor-specific constants
//   - Build-time assertion if flavor not set

/// The three environment flavors of QYENOS.
enum AppFlavor { dev, staging, prod }

/// App-wide configuration per flavor.
/// Initialized once in each main_*.dart entry point.
class AppConfig {
  AppConfig._({
    required this.flavor,
    required this.appName,
    required this.firebaseProjectId,
    required this.enableLogging,
    required this.enableCrashReporting,
    required this.functionsRegion,
  });

  final AppFlavor flavor;
  final String appName;
  final String firebaseProjectId;
  final bool enableLogging;
  final bool enableCrashReporting;
  final String functionsRegion;

  // ── Singleton ──────────────────────────────────────────────
  static AppConfig? _instance;

  /// Access the app config singleton after [initialize] has been called.
  static AppConfig get instance {
    assert(
      _instance != null,
      'AppConfig.initialize() must be called before accessing AppConfig.instance.\n'
      'Add it to your main_<flavor>.dart entry point.',
    );
    return _instance!;
  }

  static bool get isInitialized => _instance != null;

  /// Initialize with the correct flavor constants.
  /// Called once at the top of main() in each flavor entry point.
  static void initialize(AppFlavor flavor) {
    _instance = switch (flavor) {
      AppFlavor.dev => AppConfig._(
          flavor: AppFlavor.dev,
          appName: 'Qyenos Dev',
          firebaseProjectId: 'qyenos-dev',
          enableLogging: true,
          enableCrashReporting: false,
          functionsRegion: 'us-central1',
        ),
      AppFlavor.staging => AppConfig._(
          flavor: AppFlavor.staging,
          appName: 'Qyenos Staging',
          firebaseProjectId: 'qyenos-staging',
          enableLogging: true,
          enableCrashReporting: true,
          functionsRegion: 'us-central1',
        ),
      AppFlavor.prod => AppConfig._(
          flavor: AppFlavor.prod,
          appName: 'Qyenos',
          firebaseProjectId: 'qyenos-prod',
          enableLogging: false,
          enableCrashReporting: true,
          functionsRegion: 'us-central1',
        ),
    };
  }

  // ── Convenience getters ────────────────────────────────────

  bool get isDev => flavor == AppFlavor.dev;
  bool get isStaging => flavor == AppFlavor.staging;
  bool get isProd => flavor == AppFlavor.prod;
  bool get isDebugBuild => isDev || isStaging;

  String get flavorLabel => switch (flavor) {
        AppFlavor.dev => 'DEV',
        AppFlavor.staging => 'STAGING',
        AppFlavor.prod => 'PROD',
      };

  @override
  String toString() => 'AppConfig(flavor: $flavorLabel, project: $firebaseProjectId)';
}
