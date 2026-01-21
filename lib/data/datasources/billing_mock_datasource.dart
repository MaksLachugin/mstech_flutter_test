import 'dart:async';
import '../../domain/entities/subscription.dart';

class BillingMockDatasource {
  Future<bool> purchaseSubscription(SubscriptionType type) async {
    // Эмуляция покупки с задержкой 1-2 секунды
    await Future.delayed(const Duration(seconds: 1));
    
    // В реальном приложении здесь был бы вызов API биллинга
    // Для эмуляции всегда возвращаем успех
    return true;
  }
}
