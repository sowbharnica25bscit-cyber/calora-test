import 'package:material_ui/material_ui.dart';

/// Supported languages for Callora including an RTL locale (Arabic).
enum CalloraLanguage {
  english(code: 'en', label: 'English', nativeLabel: 'English', isRtl: false),
  spanish(code: 'es', label: 'Spanish', nativeLabel: 'Español', isRtl: false),
  arabic(code: 'ar', label: 'Arabic (RTL)', nativeLabel: 'العربية', isRtl: true),
  tamil(code: 'ta', label: 'Tamil', nativeLabel: 'தமிழ்', isRtl: false);

  const CalloraLanguage({
    required this.code,
    required this.label,
    required this.nativeLabel,
    required this.isRtl,
  });

  final String code;
  final String label;
  final String nativeLabel;
  final bool isRtl;

  Locale get locale => Locale(code);
  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;
}

/// Lightweight offline-first localization table for Callora core UI strings.
class CalloraStrings {
  const CalloraStrings(this.language);

  final CalloraLanguage language;

  static CalloraStrings of(CalloraLanguage language) =>
      CalloraStrings(language);

  String _pick({
    required String en,
    required String es,
    required String ar,
    required String ta,
  }) {
    switch (language) {
      case CalloraLanguage.english:
        return en;
      case CalloraLanguage.spanish:
        return es;
      case CalloraLanguage.arabic:
        return ar;
      case CalloraLanguage.tamil:
        return ta;
    }
  }

  String get appName => 'Callora';

  String get dashboard => _pick(
        en: 'Dashboard',
        es: 'Panel',
        ar: 'لوحة التحكم',
        ta: 'முகப்பு',
      );

  String get community => _pick(
        en: 'Community',
        es: 'Comunidad',
        ar: 'المجتمع',
        ta: 'சமூகம்',
      );

  String get contacts => _pick(
        en: 'Contacts',
        es: 'Contactos',
        ar: 'جهات الاتصال',
        ta: 'தொடர்புகள்',
      );

  String get alerts => _pick(
        en: 'Alerts',
        es: 'Alertas',
        ar: 'التنبيهات',
        ta: 'எச்சரிக்கைகள்',
      );

  String get settingsTitle => _pick(
        en: 'Settings & Accessibility',
        es: 'Ajustes y Accesibilidad',
        ar: 'الإعدادات وإمكانية الوصول',
        ta: 'அமைப்புகள் & அணுகல்தன்மை',
      );

  String get languageLabel => _pick(
        en: 'Language & Layout Direction',
        es: 'Idioma y Dirección',
        ar: 'اللغة واتجاه العرض',
        ta: 'மொழி & திசை',
      );

  String get privacyTitle => _pick(
        en: 'Privacy & Permissions',
        es: 'Privacidad y Permisos',
        ar: 'الخصوصية والأذونات',
        ta: 'தனியுரிமை & அனுமதிகள்',
      );

  String get diagnosticsTitle => _pick(
        en: 'Error Logs & Analytics',
        es: 'Registros y Analítica',
        ar: 'سجلات الأخطاء والتحليلات',
        ta: 'பிழை பதிவுகள் & பகுப்பாய்வு',
      );

  String get screenReaderHint => _pick(
        en: 'Semantic labels, large tap targets, high contrast, and RTL mirroring are active.',
        es: 'Etiquetas semánticas, botones grandes, alto contraste y RTL compatibles.',
        ar: 'تسميات قارئ الشاشة والأزرار الكبيرة والتباين العالي واتجاه من اليمين إلى اليسار مفعّلة.',
        ta: 'திரை வாசிப்பான் குறிப்புகள், பெரிய பொத்தான்கள் மற்றும் உயர் மாறுபாடு ஆதரவு உள்ளது.',
      );

  String get rtlBadge => _pick(
        en: 'LTR Layout',
        es: 'Diseño LTR',
        ar: 'اتجاه RTL (من اليمين لليسار)',
        ta: 'LTR அமைப்பு',
      );

  String get appearanceTitle => _pick(
        en: 'Appearance & Dark Mode',
        es: 'Apariencia y Modo Oscuro',
        ar: 'المظهر والوضع الداكن',
        ta: 'தோற்றம் & இருண்ட பயன்முறை',
      );

  String get accessibilityTitle => _pick(
        en: 'Accessibility Styles',
        es: 'Estilos de Accesibilidad',
        ar: 'أنماط إمكانية الوصول',
        ta: 'அணுகல்தன்மை பாணிகள்',
      );
}
