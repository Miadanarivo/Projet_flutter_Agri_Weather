import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Délégué de secours qui intercepte les requêtes pour MaterialLocalizations
/// quand la locale n'est pas supportée (ex: malgache 'mg'), et fournit
/// les localisationsMaterial en français à la place.
class SystemLocalizationsFallbackDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const SystemLocalizationsFallbackDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // Pour mg, on utilise fr comme fallback
    final effectiveLocale = locale.languageCode == 'mg'
        ? const Locale('fr')
        : locale;
    return GlobalMaterialLocalizations.delegate.load(effectiveLocale);
  }

  @override
  bool shouldReload(SystemLocalizationsFallbackDelegate old) => false;
}
