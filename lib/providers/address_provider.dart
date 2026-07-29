import 'package:flutter/material.dart';
import 'dart:async';
import '../services/firestore_service.dart';
import '../models/address_model.dart';

class AddressProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  String? _userId;
  List<AddressModel> _addresses = [];
  StreamSubscription? _addressSubscription;
  bool _isLoading = false;

  List<AddressModel> get addresses => _addresses;
  bool get isLoading => _isLoading;

  void updateUserId(String? userId) {
    _userId = userId;
    _addressSubscription?.cancel();
    
    if (_userId != null) {
      _addressSubscription = _firestoreService.getAddresses(_userId!).listen((addresses) {
        _addresses = addresses;
        notifyListeners();
      });
    } else {
      _addresses = [];
      notifyListeners();
    }
  }

  Future<bool> addAddress(AddressModel address) async {
    _setLoading(true);
    try {
      await _firestoreService.addAddress(address);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateAddress(String addressId, AddressModel address) async {
    _setLoading(true);
    try {
      await _firestoreService.updateAddress(addressId, address);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      return false;
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    _setLoading(true);
    try {
      await _firestoreService.deleteAddress(addressId);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      return false;
    }
  }

  Future<bool> setPrimaryAddress(String addressId) async {
    if (_userId == null) return false;
    _setLoading(true);
    try {
      await _firestoreService.setPrimaryAddress(_userId!, addressId);
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _addressSubscription?.cancel();
    super.dispose();
  }
}
