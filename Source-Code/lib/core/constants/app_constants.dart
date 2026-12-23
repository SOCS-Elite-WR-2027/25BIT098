class AppConstants {
  AppConstants._();

  static const String appName = 'Trackiva';
  static const String appTagline = 'Structured Awareness & Status Tracker';
  static const String appVersion = '1.0.0';

  // Local persistence keys (SharedPreferences)
  static const String recordsStorageKey = 'trackiva_records_v1';
  static const String checkedRespStorageKey = 'trackiva_checked_resp_v1';
  static const String bookmarksStorageKey = 'trackiva_bookmarks_v1';
  static const String themeModeStorageKey = 'trackiva_theme_mode_v1';
  static const String authEmailStorageKey = 'trackiva_auth_email_v1';
  static const String rememberMeStorageKey = 'trackiva_remember_me_v1';

  // Responsive layout breakpoints
  static const double maxContentWidth = 1040.0;
  static const double tabletBreakpoint = 700.0;
}
