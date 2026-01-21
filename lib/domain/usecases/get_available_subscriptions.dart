import '../../data/datasources/billing_mock_datasource.dart';

class GetAvailableSubscriptions {
  final BillingMockDatasource billingDatasource;

  GetAvailableSubscriptions(this.billingDatasource);

  Future<List<SubscriptionOption>> call() {
    return billingDatasource.getAvailableSubscriptions();
  }
}
