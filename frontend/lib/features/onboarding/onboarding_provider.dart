import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

/// Provider to check if onboarding has been completed
final hasCompletedOnboardingProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool("has_completed_onboarding") ?? false;
});

/// Provider to mark onboarding as completed
final onboardingServiceProvider = Provider((ref) => OnboardingService());

class OnboardingService {
  static const String _key = "has_completed_onboarding";

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
