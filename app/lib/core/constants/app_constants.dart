abstract final class AppConstants {
  // App info
  static const String appName = 'Splitly';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.splitly.app';

  // Currency
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';
  static const int paisePerRupee = 100;

  // UPI
  static const String upiScheme = 'upi://pay';
  static const String upiTransactionNotePrefix = 'Splitly-';

  // Pagination
  static const int pageSize = 20;

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration ocrTimeout = Duration(seconds: 15);

  // OCR
  static const double ocrConfidenceThreshold = 0.70;
  static const double ocrMinUsableConfidence = 0.40;

  // Settlement
  static const Duration settlementAutoConfirmDuration = Duration(hours: 48);
  static const int settlementReminderThresholdPaise = 10000; // ₹100

  // Cache
  static const String hiveGroupsBox = 'groups_box';
  static const String hiveExpensesBox = 'expenses_box';
  static const String hivePendingQueueBox = 'pending_queue_box';
  static const String hiveUserBox = 'user_box';
  static const String hiveSettingsBox = 'settings_box';

  // Storage buckets
  static const String avatarsBucket = 'avatars';
  static const String receiptsBucket = 'receipts';
  static const String proofsBucket = 'settlement-proofs';

  // Notification channels
  static const String fcmHighPriorityChannelId = 'splitly_high_priority';
  static const String fcmHighPriorityChannelName = 'Splitly Alerts';
  static const String fcmDefaultChannelId = 'splitly_default';

  // Deep link host
  static const String deepLinkHost = 'splitly.app';
  static const String appScheme = 'splitly';
}
