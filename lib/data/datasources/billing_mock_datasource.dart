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

  Future<List<SubscriptionOption>> getAvailableSubscriptions() async {
    // Эмуляция получения списка доступных подписок
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      SubscriptionOption(
        type: SubscriptionType.month,
        price: '299 ₽/месяц',
        discount: null,
      ),
      SubscriptionOption(
        type: SubscriptionType.year,
        price: '2499 ₽/год',
        discount: '-20%',
      ),
    ];
  }
}

class SubscriptionOption {
  final SubscriptionType type;
  final String price;
  final String? discount;

  SubscriptionOption({required this.type, required this.price, this.discount});
}
