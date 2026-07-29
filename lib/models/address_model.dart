import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  final String addressId;
  final String userId;
  final String label;
  final String receiverName;
  final String phone;
  final String fullAddress;
  final String city;
  final String province;
  final String postalCode;
  final String notes;
  final double? latitude;
  final double? longitude;
  final bool isPrimary;
  final DateTime createdAt;

  AddressModel({
    required this.addressId,
    required this.userId,
    required this.label,
    required this.receiverName,
    required this.phone,
    required this.fullAddress,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.notes,
    this.latitude,
    this.longitude,
    required this.isPrimary,
    required this.createdAt,
  });

  factory AddressModel.fromMap(Map<String, dynamic> data, String documentId) {
    return AddressModel(
      addressId: documentId,
      userId: data['userId'] ?? '',
      label: data['label'] ?? '',
      receiverName: data['receiverName'] ?? '',
      phone: data['phone'] ?? '',
      fullAddress: data['fullAddress'] ?? '',
      city: data['city'] ?? '',
      province: data['province'] ?? '',
      postalCode: data['postalCode'] ?? '',
      notes: data['notes'] ?? '',
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      isPrimary: data['isPrimary'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'label': label,
      'receiverName': receiverName,
      'phone': phone,
      'fullAddress': fullAddress,
      'city': city,
      'province': province,
      'postalCode': postalCode,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'isPrimary': isPrimary,
      'createdAt': createdAt,
    };
  }
}
