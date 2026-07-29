import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';

class OrderProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;
  
  String? _userId;

  void updateUserId(String? userId) {
    _userId = userId;
    if (userId != null) {
      _fetchOrders();
    } else {
      _orders = [];
      notifyListeners();
    }
  }

  void _fetchOrders() {
    if (_userId == null) return;
    _firestoreService.getUserOrders(_userId!).listen((orderList) {
      _orders = orderList;
      notifyListeners();
    });
  }

  Future<String?> createOrder(OrderModel order) async {
    try {
      String orderId = await _firestoreService.createOrder(order);
      return orderId;
    } catch (e) {
      print("Error creating order: $e");
      return null;
    }
  }
  
  Future<bool> uploadPaymentProof(String orderId, String transferProofBase64) async {
    try {
      await _firestoreService.updateOrderPaymentProof(orderId, transferProofBase64);
      return true;
    } catch (e) {
      print("Error uploading proof: $e");
      return false;
    }
  }
}
