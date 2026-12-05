import 'order_model.dart';
import 'promo_model.dart';
import 'service_model.dart';

abstract class OrderRepository {
  Future<List<ServiceModel>> getServices();
  Future<ServiceModel?> getServiceById(String id);
  Future<OrderModel?> getActiveOrder();
  Future<List<OrderModel>> getOrderHistory();
  Future<void> updateCourierTip(String orderId, int tipAmount);
  Future<List<PromoModel>> getPromos();
  Future<PromoModel?> getPromoByCode(String code);
  Future<void> updateOrderPayment(String orderId, {required String method, required String status});
  Future<void> confirmCourierWeight(String orderId, double weightKg, {int? calculatedPrice});
  Future<void> createOrder(OrderModel order);
}
