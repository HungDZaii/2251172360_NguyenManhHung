import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import 'product_repository.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProductRepository _productRepository = ProductRepository();
  static const String _collectionName = 'orders';
  static const double _shippingFee = 30000.0; // VND

  /// Đặt Hàng (Create Order)
  /// Kiểm tra stock đủ cho tất cả items
  /// Tính subtotal, shippingFee, total
  /// Tạo order với status = "pending"
  /// Giảm stock của từng product
  Future<String> createOrder(OrderModel order) async {
    try {
      // Validate: stock >= quantity cho mỗi product
      for (var item in order.items) {
        final product = await _productRepository.getProductById(item.productId);

        if (product == null) {
          throw Exception('Sản phẩm không tồn tại: ${item.productId}');
        }

        if (product.stock < item.quantity) {
          throw Exception(
              'Số lượng tồn kho không đủ cho sản phẩm: ${product.name}. Còn lại: ${product.stock}');
        }

        if (!product.isAvailable) {
          throw Exception('Sản phẩm không còn bán: ${product.name}');
        }
      }

      // Tính lại subtotal
      double subtotal = 0;
      for (var item in order.items) {
        subtotal += item.subtotal;
      }

      // Tính shippingFee và total
      final newOrder = order.copyWith(
        shippingFee: _shippingFee,
        total: subtotal + _shippingFee,
        status: 'pending',
        paymentStatus: 'pending',
      );

      // Lưu order vào Firestore
      await _firestore
          .collection(_collectionName)
          .doc(newOrder.orderId)
          .set(newOrder.toMap());

      // Giảm stock của từng product
      for (var item in order.items) {
        await _productRepository.decreaseStock(item.productId, item.quantity);
      }

      print('✅ Order created successfully: ${newOrder.orderId}');
      return newOrder.orderId;
    } catch (e) {
      print('❌ Error creating order: $e');
      rethrow;
    }
  }

  /// Cập nhật Trạng thái Đơn hàng
  /// Nếu cancel: tăng stock lại
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final orderSnapshot =
          await _firestore.collection(_collectionName).doc(orderId).get();

      if (!orderSnapshot.exists) {
        throw Exception('Đơn hàng không tồn tại: $orderId');
      }

      final order = OrderModel.fromSnapshot(orderSnapshot);

      // Nếu hủy đơn hàng, tăng stock lại
      if (newStatus == 'cancelled' && order.status != 'cancelled') {
        for (var item in order.items) {
          await _productRepository.increaseStock(item.productId, item.quantity);
        }
      }

      // Nếu phục hồi từ cancelled sang trạng thái khác, giảm stock lại
      if (order.status == 'cancelled' && newStatus != 'cancelled') {
        for (var item in order.items) {
          await _productRepository.decreaseStock(item.productId, item.quantity);
        }
      }

      await _firestore
          .collection(_collectionName)
          .doc(orderId)
          .update({'status': newStatus});

      print('✅ Order status updated: $orderId -> $newStatus');
    } catch (e) {
      print('❌ Error updating order status: $e');
      rethrow;
    }
  }

  /// Lấy đơn hàng của Customer
  /// Sắp xếp theo orderDate giảm dần
  Future<List<OrderModel>> getOrdersByCustomer(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('customerId', isEqualTo: customerId)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting orders by customer: $e');
      rethrow;
    }
  }

  /// Lấy đơn hàng của Customer theo stream (real-time)
  Stream<List<OrderModel>> getOrdersByCustomerStream(String customerId) {
    return _firestore
        .collection(_collectionName)
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList());
  }

  /// Lấy đơn hàng theo Trạng thái
  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('status', isEqualTo: status)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting orders by status: $e');
      rethrow;
    }
  }

  /// Lấy đơn hàng theo ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final snapshot =
          await _firestore.collection(_collectionName).doc(orderId).get();

      if (snapshot.exists) {
        return OrderModel.fromSnapshot(snapshot);
      }
      return null;
    } catch (e) {
      print('❌ Error getting order: $e');
      rethrow;
    }
  }

  /// Lấy tất cả đơn hàng
  Future<List<OrderModel>> getAllOrders() async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting all orders: $e');
      rethrow;
    }
  }

  /// Cập nhật Trạng thái Thanh toán
  Future<void> updatePaymentStatus(String orderId, String paymentStatus) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(orderId)
          .update({'paymentStatus': paymentStatus});

      print('✅ Payment status updated: $orderId -> $paymentStatus');
    } catch (e) {
      print('❌ Error updating payment status: $e');
      rethrow;
    }
  }

  /// Lấy doanh thu theo thời gian
  Future<double> getTotalRevenueByStatus(String status) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('status', isEqualTo: status)
          .get();

      double total = 0;
      for (var doc in snapshot.docs) {
        final order = OrderModel.fromSnapshot(doc);
        total += order.total;
      }

      return total;
    } catch (e) {
      print('❌ Error getting revenue: $e');
      rethrow;
    }
  }

  /// Xóa đơn hàng
  Future<void> deleteOrder(String orderId) async {
    try {
      final orderSnapshot =
          await _firestore.collection(_collectionName).doc(orderId).get();

      if (!orderSnapshot.exists) {
        throw Exception('Đơn hàng không tồn tại: $orderId');
      }

      final order = OrderModel.fromSnapshot(orderSnapshot);

      // Nếu không phải cancelled, tăng stock lại
      if (order.status != 'cancelled') {
        for (var item in order.items) {
          await _productRepository.increaseStock(item.productId, item.quantity);
        }
      }

      await _firestore.collection(_collectionName).doc(orderId).delete();

      print('✅ Order deleted: $orderId');
    } catch (e) {
      print('❌ Error deleting order: $e');
      rethrow;
    }
  }
}
