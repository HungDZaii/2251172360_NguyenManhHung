import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collectionName = 'customers';

  /// Thêm Customer mới
  /// Validate: email không để trống, fullName không để trống
  Future<void> addCustomer(CustomerModel customer) async {
    try {
      // Validate input
      if (customer.email.isEmpty) {
        throw Exception('Email không được để trống');
      }
      if (customer.fullName.isEmpty) {
        throw Exception('Họ và tên không được để trống');
      }

      await _firestore
          .collection(_collectionName)
          .doc(customer.customerId)
          .set(customer.toMap());

      print('✅ Customer added: ${customer.customerId}');
    } catch (e) {
      print('❌ Error adding customer: $e');
      rethrow;
    }
  }

  /// Lấy Customer theo ID
  Future<CustomerModel?> getCustomerById(String customerId) async {
    try {
      final snapshot =
          await _firestore.collection(_collectionName).doc(customerId).get();

      if (snapshot.exists) {
        return CustomerModel.fromSnapshot(snapshot);
      }
      return null;
    } catch (e) {
      print('❌ Error getting customer: $e');
      rethrow;
    }
  }

  /// Lấy tất cả Customers
  Future<List<CustomerModel>> getAllCustomers() async {
    try {
      final snapshot = await _firestore.collection(_collectionName).get();

      return snapshot.docs
          .map((doc) => CustomerModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting all customers: $e');
      rethrow;
    }
  }

  /// Lấy Customers theo stream (real-time)
  Stream<List<CustomerModel>> getAllCustomersStream() {
    return _firestore.collection(_collectionName).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => CustomerModel.fromSnapshot(doc)).toList());
  }

  /// Cập nhật Customer
  Future<void> updateCustomer(String customerId, CustomerModel customer) async {
    try {
      // Validate input
      if (customer.email.isEmpty) {
        throw Exception('Email không được để trống');
      }
      if (customer.fullName.isEmpty) {
        throw Exception('Họ và tên không được để trống');
      }

      await _firestore
          .collection(_collectionName)
          .doc(customerId)
          .update(customer.toMap());

      print('✅ Customer updated: $customerId');
    } catch (e) {
      print('❌ Error updating customer: $e');
      rethrow;
    }
  }

  /// Xóa Customer
  /// Kiểm tra có đơn hàng đang xử lý không
  Future<void> deleteCustomer(String customerId) async {
    try {
      // Kiểm tra có đơn hàng với status != cancelled, delivered không
      final ordersSnapshot = await _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .where('status',
              whereIn: ['pending', 'confirmed', 'processing', 'shipped'])
          .get();

      if (ordersSnapshot.docs.isNotEmpty) {
        throw Exception(
            'Không thể xóa khách hàng có đơn hàng đang xử lý. Có ${ordersSnapshot.docs.length} đơn hàng đang xử lý');
      }

      await _firestore.collection(_collectionName).doc(customerId).delete();

      print('✅ Customer deleted: $customerId');
    } catch (e) {
      print('❌ Error deleting customer: $e');
      rethrow;
    }
  }

  /// Kiểm tra email tồn tại
  Future<bool> emailExists(String email) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('email', isEqualTo: email)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Error checking email: $e');
      rethrow;
    }
  }
}
