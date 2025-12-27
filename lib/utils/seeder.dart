import 'package:uuid/uuid.dart';
import '../models/customer_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../repositories/customer_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/order_repository.dart';
import '../services/firebase_service.dart';

class FirestoreSeeder {
  final _customerRepo = CustomerRepository();
  final _productRepo = ProductRepository();
  final _orderRepo = OrderRepository();
  final _uuid = Uuid();

  /// Seeds customers, products and orders. Returns a summary string.
  Future<String> seedAll({bool skipIfExists = true}) async {
    try {
      // Ensure Firebase initialized
      await FirebaseService.initialize();

      // Check if there is already data
      final existingProducts = await _productRepo.getAllProducts();
      final existingCustomers = await _customerRepo.getAllCustomers();
      final existingOrders = await _orderRepo.getAllOrders();

      if (skipIfExists &&
          existingProducts.length >= 15 &&
          existingCustomers.length >= 5 &&
          existingOrders.length >= 8) {
        return 'Skip seeding: sufficient data already exists';
      }

      // --- Customers (5) ---
      final customers = <CustomerModel>[
        CustomerModel(
          customerId: _uuid.v4(),
          email: 'alice@example.com',
          fullName: 'Alice Nguyen',
          phoneNumber: '0900000001',
          address: '123 Le Loi',
          city: 'Ho Chi Minh',
          postalCode: '700000',
          createdAt: DateTime.now(),
          isActive: true,
        ),
        CustomerModel(
          customerId: _uuid.v4(),
          email: 'bob@example.com',
          fullName: 'Bob Tran',
          phoneNumber: '0900000002',
          address: '45 Nguyen Trai',
          city: 'Ha Noi',
          postalCode: '100000',
          createdAt: DateTime.now(),
          isActive: true,
        ),
        CustomerModel(
          customerId: _uuid.v4(),
          email: 'carol@example.com',
          fullName: 'Carol Le',
          phoneNumber: '0900000003',
          address: '78 Tran Hung Dao',
          city: 'Da Nang',
          postalCode: '550000',
          createdAt: DateTime.now(),
          isActive: true,
        ),
        CustomerModel(
          customerId: _uuid.v4(),
          email: 'david@example.com',
          fullName: 'David Pham',
          phoneNumber: '0900000004',
          address: '9 Hai Ba Trung',
          city: 'Hai Phong',
          postalCode: '180000',
          createdAt: DateTime.now(),
          isActive: true,
        ),
        CustomerModel(
          customerId: _uuid.v4(),
          email: 'eva@example.com',
          fullName: 'Eva Vo',
          phoneNumber: '0900000005',
          address: '56 Ly Thuong Kiet',
          city: 'Can Tho',
          postalCode: '940000',
          createdAt: DateTime.now(),
          isActive: true,
        ),
      ];

      for (final c in customers) {
        // avoid duplicate emails
        final exists = await _customerRepo.emailExists(c.email);
        if (!exists) await _customerRepo.addCustomer(c);
      }

      // --- Products (15 across categories) ---
      final categories = ['Clothing', 'Electronics', 'Home', 'Beauty', 'Sports'];
      final productSamples = <ProductModel>[];

      for (int i = 0; i < 15; i++) {
        final cat = categories[i % categories.length];
        final prod = ProductModel(
          productId: _uuid.v4(),
          name: '$cat Sample Product ${i + 1}',
          description: 'Mô tả cho $cat Sample Product ${i + 1}',
          price: 50000.0 + (i * 10000),
          category: cat,
          brand: 'Brand${(i % 5) + 1}',
          stock: 10 + (i % 5) * 5,
          imageUrl: '',
          rating: 4.0 + (i % 5) * 0.1,
          reviewCount: 5 + i,
          isAvailable: true,
          createdAt: DateTime.now(),
        );
        productSamples.add(prod);
      }

      for (final p in productSamples) {
        // simple dedupe: check by name
        final existing = (await _productRepo.getAllProducts())
            .where((e) => e.name == p.name)
            .toList();
        if (existing.isEmpty) await _productRepo.addProduct(p);
      }

      // Reload products to get updated stock and ids
      final savedProducts = await _productRepo.getAllProducts();

      // --- Orders (8) ---
      final statuses = [
        'pending',
        'confirmed',
        'processing',
        'shipped',
        'delivered',
        'cancelled'
      ];

      final customersSaved = await _customerRepo.getAllCustomers();

      int orderCount = 0;
      for (int i = 0; i < 8; i++) {
        if (savedProducts.isEmpty || customersSaved.isEmpty) break;

        final cust = customersSaved[i % customersSaved.length];

        // pick 1-3 items
        final items = <OrderItemModel>[];
        final pickCount = 1 + (i % 3);
        for (int j = 0; j < pickCount; j++) {
          final prod = savedProducts[(i + j) % savedProducts.length];
          final qty = 1 + ((i + j) % 3);
          items.add(OrderItemModel(
            productId: prod.productId,
            productName: prod.name,
            quantity: qty,
            price: prod.price,
            subtotal: prod.price * qty,
          ));
        }

        final subtotal = items.fold(0.0, (s, it) => s + it.subtotal);
        final order = OrderModel(
          orderId: _uuid.v4(),
          customerId: cust.customerId,
          items: items,
          shippingFee: 30000.0,
          total: subtotal + 30000.0,
          orderDate: DateTime.now().subtract(Duration(days: i)),
          shippingAddress: cust.address,
          status: statuses[i % statuses.length],
          paymentMethod: i % 2 == 0 ? 'card' : 'cash',
          paymentStatus: i % 3 == 0 ? 'paid' : 'pending',
        );

        // Create orders using repository (which will adjust stock)
        try {
          await _orderRepo.createOrder(order);
          orderCount++;
        } catch (e) {
          // continue on errors (e.g., insufficient stock)
        }
      }

      return 'Seed completed: ${customers.length} customers (attempted), ${productSamples.length} products (attempted), $orderCount orders created';
    } catch (e) {
      rethrow;
    }
  }
}

// Convenience top-level function used by UI
Future<String> seedFirestoreAll() async {
  final seeder = FirestoreSeeder();
  return await seeder.seedAll();
}
