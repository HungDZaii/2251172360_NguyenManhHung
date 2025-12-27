import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collectionName = 'products';

  /// Thêm Product mới
  Future<void> addProduct(ProductModel product) async {
    try {
      // Validate input
      if (product.name.isEmpty) {
        throw Exception('Tên sản phẩm không được để trống');
      }
      if (product.price <= 0) {
        throw Exception('Giá sản phẩm phải lớn hơn 0');
      }

      await _firestore
          .collection(_collectionName)
          .doc(product.productId)
          .set(product.toMap());

      print('✅ Product added: ${product.productId}');
    } catch (e) {
      print('❌ Error adding product: $e');
      rethrow;
    }
  }

  /// Lấy Product theo ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final snapshot =
          await _firestore.collection(_collectionName).doc(productId).get();

      if (snapshot.exists) {
        return ProductModel.fromSnapshot(snapshot);
      }
      return null;
    } catch (e) {
      print('❌ Error getting product: $e');
      rethrow;
    }
  }

  /// Lấy tất cả Products
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final snapshot = await _firestore.collection(_collectionName).get();

      return snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting all products: $e');
      rethrow;
    }
  }

  /// Lấy Products theo stream (real-time)
  Stream<List<ProductModel>> getAllProductsStream() {
    return _firestore.collection(_collectionName).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ProductModel.fromSnapshot(doc)).toList());
  }

  /// Tìm kiếm Products (trong name, description, brand)
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      if (query.isEmpty) {
        return getAllProducts();
      }

      final snapshot = await _firestore.collection(_collectionName).get();

      final results = snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .where((product) {
        final nameMatch =
            product.name.toLowerCase().contains(query.toLowerCase());
        final descriptionMatch =
            product.description.toLowerCase().contains(query.toLowerCase());
        final brandMatch =
            product.brand.toLowerCase().contains(query.toLowerCase());

        return nameMatch || descriptionMatch || brandMatch;
      }).toList();

      return results;
    } catch (e) {
      print('❌ Error searching products: $e');
      rethrow;
    }
  }

  /// Lọc Products theo Category
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('category', isEqualTo: category)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting products by category: $e');
      rethrow;
    }
  }

  /// Lọc Products theo khoảng giá
  Future<List<ProductModel>> getProductsByPriceRange(
      double minPrice, double maxPrice) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('price', isGreaterThanOrEqualTo: minPrice)
          .where('price', isLessThanOrEqualTo: maxPrice)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting products by price range: $e');
      rethrow;
    }
  }

  /// Cập nhật Product
  Future<void> updateProduct(String productId, ProductModel product) async {
    try {
      // Validate input
      if (product.name.isEmpty) {
        throw Exception('Tên sản phẩm không được để trống');
      }
      if (product.price <= 0) {
        throw Exception('Giá sản phẩm phải lớn hơn 0');
      }

      await _firestore
          .collection(_collectionName)
          .doc(productId)
          .update(product.toMap());

      print('✅ Product updated: $productId');
    } catch (e) {
      print('❌ Error updating product: $e');
      rethrow;
    }
  }

  /// Cập nhật stock sản phẩm
  Future<void> updateStock(String productId, int newStock) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(productId)
          .update({'stock': newStock});

      print('✅ Stock updated for product: $productId');
    } catch (e) {
      print('❌ Error updating stock: $e');
      rethrow;
    }
  }

  /// Giảm stock (khi đặt hàng)
  Future<void> decreaseStock(String productId, int quantity) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(productId)
          .update({
        'stock': FieldValue.increment(-quantity),
      });

      print('✅ Stock decreased for product: $productId by $quantity');
    } catch (e) {
      print('❌ Error decreasing stock: $e');
      rethrow;
    }
  }

  /// Tăng stock (khi hủy đơn hàng)
  Future<void> increaseStock(String productId, int quantity) async {
    try {
      await _firestore
          .collection(_collectionName)
          .doc(productId)
          .update({
        'stock': FieldValue.increment(quantity),
      });

      print('✅ Stock increased for product: $productId by $quantity');
    } catch (e) {
      print('❌ Error increasing stock: $e');
      rethrow;
    }
  }

  /// Lấy các sản phẩm có rating cao nhất
  Future<List<ProductModel>> getTopRatedProducts({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting top rated products: $e');
      rethrow;
    }
  }

  /// Xóa Product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection(_collectionName).doc(productId).delete();

      print('✅ Product deleted: $productId');
    } catch (e) {
      print('❌ Error deleting product: $e');
      rethrow;
    }
  }
}
