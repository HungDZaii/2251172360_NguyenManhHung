import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class CustomerModel extends Equatable {
  final String customerId;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String city;
  final String postalCode;
  final DateTime createdAt;
  final bool isActive;

  const CustomerModel({
    required this.customerId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.createdAt,
    required this.isActive,
  });

  // Convert to JSON for Firestore
  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'city': city,
      'postalCode': postalCode,
      'createdAt': createdAt,
      'isActive': isActive,
    };
  }

  // Create from Firestore document
  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      customerId: map['customerId'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      postalCode: map['postalCode'] ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  // Create from Firestore snapshot
  factory CustomerModel.fromSnapshot(DocumentSnapshot snapshot) {
    final raw = snapshot.data() as Map<String, dynamic>? ?? {};
    final data = Map<String, dynamic>.from(raw);
    // Ensure customerId is populated (use doc id if field missing)
    data['customerId'] = (data['customerId'] ?? '').toString().isNotEmpty
        ? data['customerId']
        : snapshot.id;
    return CustomerModel.fromMap(data);
  }

  // CopyWith for updating
  CustomerModel copyWith({
    String? customerId,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? address,
    String? city,
    String? postalCode,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return CustomerModel(
      customerId: customerId ?? this.customerId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      city: city ?? this.city,
      postalCode: postalCode ?? this.postalCode,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [
        customerId,
        email,
        fullName,
        phoneNumber,
        address,
        city,
        postalCode,
        createdAt,
        isActive,
      ];

  @override
  String toString() => 'CustomerModel(customerId: $customerId, email: $email)';
}
