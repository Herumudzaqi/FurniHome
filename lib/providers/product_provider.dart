import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';

class ProductProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  ProductProvider() {
    _fetchProducts();
  }

  void _fetchProducts() {
    _firestoreService.getProducts().listen((productList) {
      _products = productList;
      notifyListeners();
    });
  }
  
  // Method to add dummy data if needed
}
