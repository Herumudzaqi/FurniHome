import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String orderId; // e.g., #FRN-9021
  final String userId;
  final List<Map<String, dynamic>> products;
  final Map<String, dynamic> address;
  final String paymentMethod;
  final double subtotal;
  final double serviceFee;
  final double shippingFee;
  final double total;
  final String shippingMethod;
  final String transferProofBase64;
  final String status;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.orderId,
    required this.userId,
    required this.products,
    required this.address,
    required this.paymentMethod,
    required this.subtotal,
    required this.serviceFee,
    required this.shippingFee,
    required this.total,
    required this.shippingMethod,
    required this.transferProofBase64,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> data, String documentId) {
    return OrderModel(
      id: documentId,
      orderId: data['orderId'] ?? '',
      userId: data['userId'] ?? '',
      products: List<Map<String, dynamic>>.from(data['products'] ?? []),
      address: Map<String, dynamic>.from(data['address'] ?? {}),
      paymentMethod: data['paymentMethod'] ?? '',
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      serviceFee: (data['serviceFee'] ?? 0).toDouble(),
      shippingFee: (data['shippingFee'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      shippingMethod: data['shippingMethod'] ?? 'Store Pickup',
      transferProofBase64: data['transferProofBase64'] ?? '',
      status: data['status'] ?? 'Menunggu Verifikasi',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'products': products,
      'address': address,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'serviceFee': serviceFee,
      'shippingFee': shippingFee,
      'total': total,
      'shippingMethod': shippingMethod,
      'transferProofBase64': transferProofBase64,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
