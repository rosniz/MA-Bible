import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage/user_store_provider.dart';

/// Langue de l'app choisie dans « Moi » : celle du téléphone, ou forcée.
enum AppLanguage { system, fr, en }

final appLanguageProvider = NotifierProvider<AppLanguageController, AppLanguage>(AppLanguageController.new);

class AppLanguageController extends Notifier<AppLanguage> {
  static const _key = 'app.language';

  @override
  AppLanguage build() =>
      AppLanguage.values.asNameMap()[ref.read(userStoreProvider).getSetting(_key)] ?? AppLanguage.system;

  void set(AppLanguage value) {
    ref.read(userStoreProvider).setSetting(_key, value == AppLanguage.system ? null : value.name);
    state = value;
  }
}

/// La langue effective : français ou anglais (français si le téléphone est dans une autre langue).
final appLocaleProvider = Provider<Locale>((ref) => switch (ref.watch(appLanguageProvider)) {
      AppLanguage.fr => const Locale('fr'),
      AppLanguage.en => const Locale('en'),
      AppLanguage.system =>
        PlatformDispatcher.instance.locale.languageCode == 'en' ? const Locale('en') : const Locale('fr'),
    });
