import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

abstract final class UpiLauncher {
  /// Builds a UPI deep-link and opens the user's default UPI app.
  ///
  /// [vpa]            — payee's UPI Virtual Payment Address (e.g. meera@ybl)
  /// [payeeName]      — display name shown in the UPI app
  /// [amountPaise]    — amount in paise (₹1 = 100)
  /// [transactionRef] — short settlement ID suffix for tracking
  static Future<void> pay({
    required String vpa,
    required String payeeName,
    required int amountPaise,
    required String transactionRef,
  }) async {
    final amountRupees = (amountPaise / AppConstants.paisePerRupee)
        .toStringAsFixed(2);
    final note = Uri.encodeComponent(
      '${AppConstants.upiTransactionNotePrefix}$transactionRef',
    );

    final upiUrl = Uri.parse(
      '${AppConstants.upiScheme}'
      '?pa=${Uri.encodeComponent(vpa)}'
      '&pn=${Uri.encodeComponent(payeeName)}'
      '&am=$amountRupees'
      '&cu=${AppConstants.currencyCode}'
      '&tn=$note',
    );

    final canLaunch = await canLaunchUrl(upiUrl);
    if (!canLaunch) throw const UpiException();

    await launchUrl(upiUrl, mode: LaunchMode.externalApplication);
  }

  /// Returns true if at least one UPI app is installed on the device.
  static Future<bool> isUpiAvailable() async {
    final testUrl = Uri.parse('upi://pay');
    return canLaunchUrl(testUrl);
  }
}
