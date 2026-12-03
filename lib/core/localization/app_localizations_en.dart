// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settings => 'Settings';

  @override
  String get notifications => 'NOTIFICATIONS';

  @override
  String get pushNotifications => 'Push notifications';

  @override
  String get emailNotifications => 'Email notifications';

  @override
  String get appearance => 'APPEARANCE';

  @override
  String get theme => 'Theme';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get account => 'ACCOUNT';

  @override
  String get changePassword => 'Change password';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get accountDeleted => 'Local account deleted.';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get enterPassword => 'Enter your current password.';

  @override
  String get passwordTooShort => 'Use at least 6 characters.';

  @override
  String get passwordMismatch => 'The new passwords do not match.';

  @override
  String get incorrectPassword => 'The current password is incorrect.';

  @override
  String get accountSaveFailed => 'Could not finish the change. Reopen the app and try again.';

  @override
  String deleteAccountPrompt(String email) {
    return 'Permanently delete $email and its saved addresses, orders, and notifications from this device?';
  }
}
