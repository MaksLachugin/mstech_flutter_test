enum SubscriptionType {
  month,
  year,
}

class Subscription {
  final SubscriptionType type;
  final bool isActive;
  final DateTime? expiryDate;

  const Subscription({
    required this.type,
    required this.isActive,
    this.expiryDate,
  });

  Subscription copyWith({
    SubscriptionType? type,
    bool? isActive,
    DateTime? expiryDate,
  }) {
    return Subscription(
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}
