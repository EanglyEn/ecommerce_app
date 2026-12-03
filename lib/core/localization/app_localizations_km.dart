// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get settings => 'ការកំណត់';

  @override
  String get notifications => 'ការជូនដំណឹង';

  @override
  String get pushNotifications => 'ការជូនដំណឹង Push';

  @override
  String get emailNotifications => 'ការជូនដំណឹងតាមអ៊ីមែល';

  @override
  String get appearance => 'រូបរាង';

  @override
  String get theme => 'រូបរាង';

  @override
  String get system => 'ប្រព័ន្ធ';

  @override
  String get light => 'ភ្លឺ';

  @override
  String get dark => 'ងងឹត';

  @override
  String get language => 'ភាសា';

  @override
  String get chooseLanguage => 'ជ្រើសរើសភាសា';

  @override
  String get account => 'គណនី';

  @override
  String get changePassword => 'ប្តូរពាក្យសម្ងាត់';

  @override
  String get deleteAccount => 'លុបគណនី';

  @override
  String get accountDeleted => 'បានលុបគណនីពីឧបករណ៍នេះ។';

  @override
  String get passwordChanged => 'បានប្តូរពាក្យសម្ងាត់។';

  @override
  String get currentPassword => 'ពាក្យសម្ងាត់បច្ចុប្បន្ន';

  @override
  String get newPassword => 'ពាក្យសម្ងាត់ថ្មី';

  @override
  String get confirmNewPassword => 'បញ្ជាក់ពាក្យសម្ងាត់ថ្មី';

  @override
  String get enterPassword => 'សូមបញ្ចូលពាក្យសម្ងាត់បច្ចុប្បន្ន។';

  @override
  String get passwordTooShort => 'សូមប្រើយ៉ាងតិច ៦ តួអក្សរ។';

  @override
  String get passwordMismatch => 'ពាក្យសម្ងាត់ថ្មីទាំងពីរមិនត្រូវគ្នាទេ។';

  @override
  String get incorrectPassword => 'ពាក្យសម្ងាត់បច្ចុប្បន្នមិនត្រឹមត្រូវទេ។';

  @override
  String get accountSaveFailed => 'មិនអាចបញ្ចប់ការផ្លាស់ប្តូរបានទេ។ សូមបើកកម្មវិធីឡើងវិញ ហើយព្យាយាមម្តងទៀត។';

  @override
  String deleteAccountPrompt(String email) {
    return 'តើអ្នកចង់លុបគណនី $email រួមទាំងអាសយដ្ឋាន ការបញ្ជាទិញ និងការជូនដំណឹងរបស់គណនីនេះពីឧបករណ៍នេះជាអចិន្ត្រៃយ៍មែនទេ?';
  }
}
