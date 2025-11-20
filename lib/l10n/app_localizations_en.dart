// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FarmerSetu — Plant Scan';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get analysisDiagnosis => 'AI Diagnosis';

  @override
  String get recommendedAction => 'Recommended Action';

  @override
  String get actionPrompt => 'Take a photo of the affected leaf';

  @override
  String get welcomeTitle => 'Welcome to FarmerSetu!';

  @override
  String get welcomeSubtitle => 'Empowering farmers with smart AI insights.';

  @override
  String get featureDiagnosisTitle => 'Instant Disease Diagnosis';

  @override
  String get featureDiagnosisDesc =>
      'Just snap a photo of a plant leaf and our AI will quickly identify potential diseases.';

  @override
  String get featureLanguageTitle => 'Multilingual Support';

  @override
  String get featureLanguageDesc =>
      'Get advice and insights in English, Hindi, Telugu, and more languages to come!';

  @override
  String get featureAdviceTitle => 'Actionable Advice';

  @override
  String get featureAdviceDesc =>
      'Receive clear, step-by-step recommendations on how to treat your crops effectively.';

  @override
  String get getStartedButton => 'Get Started';
}
