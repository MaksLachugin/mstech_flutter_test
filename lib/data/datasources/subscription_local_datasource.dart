import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/subscription.dart';

class SubscriptionLocalDatasource {
  static const String _keyHasSubscription = 'has_subscription';
  static const String _keySubscriptionType = 'subscription_type';
  static const String _keySubscriptionExpiry = 'subscription_expiry';
  static const String _keyOnboardingSeen = 'onboarding_seen';

  Future<bool> hasSubscription() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasSubscription) ?? false;
  }

  Future<SubscriptionType?> getSubscriptionType() async {
    final prefs = await SharedPreferences.getInstance();
    final typeString = prefs.getString(_keySubscriptionType);
    if (typeString == null) return null;
    return typeString == 'month'
        ? SubscriptionType.month
        : SubscriptionType.year;
  }

  Future<DateTime?> getSubscriptionExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    final expiryString = prefs.getString(_keySubscriptionExpiry);
    if (expiryString == null) return null;
    return DateTime.parse(expiryString);
  }

  Future<void> saveSubscription(Subscription subscription) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHasSubscription, subscription.isActive);
    await prefs.setString(_keySubscriptionType, subscription.type.name);
    if (subscription.expiryDate != null) {
      await prefs.setString(
        _keySubscriptionExpiry,
        subscription.expiryDate!.toIso8601String(),
      );
    }
  }

  Future<void> deleteSubscription() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHasSubscription);
    await prefs.remove(_keySubscriptionType);
    await prefs.remove(_keySubscriptionExpiry);
  }

  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingSeen) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingSeen, true);
  }

  Future<void> resetOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyOnboardingSeen);
  }
}
