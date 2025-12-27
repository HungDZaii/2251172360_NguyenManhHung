import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';
import '../utils/seeder.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({Key? key}) : super(key: key);

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _repo = ProductRepository();
  bool _isLoading = false;

  Future<void> _addSampleProduct() async {
    setState(() => _isLoading = true);
    try {
      final uuid = Uuid();
      final product = ProductModel(
        productId: uuid.v4(),
        name: 'Áo Len Nữ - Sample',
        description: 'Áo len mềm mại, phù hợp mùa đông. Mẫu demo.',
        price: 150000.0,
        category: 'Clothing',
        brand: 'DemoBrand',
        stock: 10,
        imageUrl: '',
        rating: 4.5,
        reviewCount: 12,
        isAvailable: true,
        createdAt: DateTime.now(),
      );

      await _repo.addProduct(product);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Sample product added')),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _seedAllData() async {
    setState(() => _isLoading = true);
    try {
      final result = await seedFirestoreAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result)),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Sample Data'),
        backgroundColor: Colors.grey.shade800,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Thao tác tạo dữ liệu mẫu (debug only)'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: kDebugMode && !_isLoading ? _addSampleProduct : null,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.add),
              label: const Text('Add Sample Product'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: kDebugMode && !_isLoading ? _seedAllData : null,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.cloud_upload),
              label: const Text('Seed All Data (customers/products/orders)'),
            ),
            const SizedBox(height: 12),
            if (!kDebugMode)
              const Text(
                'Admin tools chỉ khả dụng khi chạy ở chế độ debug.',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}
