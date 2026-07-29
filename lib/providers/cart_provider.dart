import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../services/firestore_service.dart';

class CartProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<CartItemModel> _cartItems = [];
  List<CartItemModel> get cartItems => _cartItems;
  
  String? _userId;

  void updateUserId(String? userId) {
    _userId = userId;
    if (userId != null) {
      _fetchCartItems();
    } else {
      _cartItems = [];
      notifyListeners();
    }
  }

  void _fetchCartItems() {
    if (_userId == null) return;
    _firestoreService.getCartItems(_userId!).listen((items) {
      _cartItems = items;
      notifyListeners();
    });
  }
  
  double get totalSelectedPrice {
    double total = 0;
    for (var item in _cartItems) {
      if (item.isSelected) {
        total += item.price * item.quantity;
      }
    }
    return total;
  }
  
  int get selectedCount {
    return _cartItems.where((item) => item.isSelected).length;
  }

  Future<void> addToCart(CartItemModel item) async {
    if (_userId == null) return;
    await _firestoreService.addToCart(_userId!, item);
  }

  Future<void> updateQuantity(String cartItemId, int newQuantity) async {
    if (_userId == null || newQuantity < 1) return;
    await _firestoreService.updateCartItemQuantity(_userId!, cartItemId, newQuantity);
  }

  Future<void> toggleSelection(String cartItemId, bool isSelected) async {
    if (_userId == null) return;
    await _firestoreService.updateCartItemSelection(_userId!, cartItemId, isSelected);
  }

  Future<void> toggleAllSelection(bool isSelected) async {
    if (_userId == null) return;
    for (var item in _cartItems) {
      await _firestoreService.updateCartItemSelection(_userId!, item.id, isSelected);
    }
  }

  Future<void> removeItem(String cartItemId) async {
    if (_userId == null) return;
    await _firestoreService.removeFromCart(_userId!, cartItemId);
  }
  
  Future<void> clearSelected() async {
    if (_userId == null) return;
    List<String> selectedIds = _cartItems.where((i) => i.isSelected).map((i) => i.id).toList();
    await _firestoreService.clearSelectedCartItems(_userId!, selectedIds);
  }
}
