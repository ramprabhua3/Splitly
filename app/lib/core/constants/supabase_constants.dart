// Supabase project configuration.
// In production, these values are injected via --dart-define at build time.
// Never hard-code the service-role key here — that lives in Edge Functions only.
abstract final class SupabaseConstants {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://gnphgwywktugoaepuixc.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_SuVQqNSOvRZPUZTlS7aYVg_EBBJ3dj4',
  );

  // Edge function base path
  static const String functionsBase = '$url/functions/v1';

  // Table names
  static const String usersTable = 'users';
  static const String vpasTable = 'user_upi_vpas';
  static const String groupsTable = 'groups';
  static const String membersTable = 'group_members';
  static const String expensesTable = 'expenses';
  static const String splitsTable = 'expense_splits';
  static const String expenseItemsTable = 'expense_items';
  static const String attachmentsTable = 'expense_attachments';
  static const String settlementsTable = 'settlements';
  static const String activityTable = 'activity_logs';
  static const String reactionsTable = 'reactions';
  static const String notificationsTable = 'notifications';
  static const String pushTokensTable = 'push_tokens';

  // Edge function names
  static const String fnAddExpense = 'add-expense';
  static const String fnInitiateSettlement = 'initiate-settlement';
  static const String fnConfirmSettlement = 'confirm-settlement';
  static const String fnOcrProcessReceipt = 'ocr-process-receipt';
  static const String fnRegisterPushToken = 'register-push-token';
  static const String fnExportCsv = 'export-csv';
  static const String fnSearch = 'search';
  static const String fnJoinGroup = 'join-group';
  static const String fnInviteMember = 'invite-member';
}
