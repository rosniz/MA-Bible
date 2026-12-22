import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/user_store_provider.dart';

/// Profil choisi au premier lancement : il adapte le ton de l'IA,
/// les prières et les parcours proposés.
enum UserProfile { child, youth, adult, family, ministry }

final userProfileProvider = NotifierProvider<UserProfileController, UserProfile?>(UserProfileController.new);

class UserProfileController extends Notifier<UserProfile?> {
  static const _key = 'user.profile';

  @override
  UserProfile? build() => UserProfile.values.asNameMap()[ref.read(userStoreProvider).getSetting(_key)];

  void choose(UserProfile profile) {
    ref.read(userStoreProvider).setSetting(_key, profile.name);
    state = profile;
  }
}

/// Vrai une fois l'accueil terminé (avec ou sans compte).
final onboardingDoneProvider = NotifierProvider<OnboardingDone, bool>(OnboardingDone.new);

class OnboardingDone extends Notifier<bool> {
  static const _key = 'onboarding.done';

  @override
  bool build() => ref.read(userStoreProvider).getSetting(_key) == '1';

  void complete() {
    ref.read(userStoreProvider).setSetting(_key, '1');
    state = true;
  }
}
