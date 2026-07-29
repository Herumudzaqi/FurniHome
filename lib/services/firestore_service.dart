import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/address_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream all products
  Stream<List<ProductModel>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ProductModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // Stream cart items for a user
  Stream<List<CartItemModel>> getCartItems(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('carts')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => CartItemModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  // Add to cart
  Future<void> addToCart(String userId, CartItemModel item) async {
    // Check if product already in cart
    var query = await _firestore
        .collection('users')
        .doc(userId)
        .collection('carts')
        .where('productId', isEqualTo: item.productId)
        .where('variant', isEqualTo: item.variant)
        .get();

    if (query.docs.isNotEmpty) {
      // Update quantity
      var doc = query.docs.first;
      int newQuantity = doc['quantity'] + item.quantity;
      await doc.reference.update({'quantity': newQuantity});
    } else {
      // Add new
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('carts')
          .add(item.toMap());
    }
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(String userId, String cartItemId, int newQuantity) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('carts')
        .doc(cartItemId)
        .update({'quantity': newQuantity});
  }

  // Update cart item selection
  Future<void> updateCartItemSelection(String userId, String cartItemId, bool isSelected) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('carts')
        .doc(cartItemId)
        .update({'isSelected': isSelected});
  }

  // Remove from cart
  Future<void> removeFromCart(String userId, String cartItemId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('carts')
        .doc(cartItemId)
        .delete();
  }
  
  // Clear cart after checkout (only selected items)
  Future<void> clearSelectedCartItems(String userId, List<String> cartItemIds) async {
    WriteBatch batch = _firestore.batch();
    for (String id in cartItemIds) {
      DocumentReference docRef = _firestore.collection('users').doc(userId).collection('carts').doc(id);
      batch.delete(docRef);
    }
    await batch.commit();
  }

  // Create Order
  Future<String> createOrder(OrderModel order) async {
    DocumentReference docRef = await _firestore.collection('orders').add(order.toMap());
    return docRef.id;
  }
  
  // Update Order Proof of Payment & Status
  Future<void> updateOrderPaymentProof(String orderId, String transferProofBase64) async {
    await _firestore.collection('orders').doc(orderId).update({
      'transferProofBase64': transferProofBase64,
      'status': 'Menunggu Verifikasi', // Update status
    });
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      var list = snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Get User Profile
  Future<UserModel?> getUserProfile(String userId) async {
    DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  // Update User Profile
  Future<void> updateUserProfile(String userId, String name, String phone, String? photoBase64) async {
    Map<String, dynamic> data = {
      'name': name,
      'phone': phone,
    };
    if (photoBase64 != null) {
      data['photoBase64'] = photoBase64;
    }
    await _firestore.collection('users').doc(userId).update(data);
  }

  Stream<List<AddressModel>> getAddresses(String userId) {
    return _firestore
        .collection('addresses')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      var list = snapshot.docs.map((doc) => AddressModel.fromMap(doc.data(), doc.id)).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // Add Address
  Future<void> addAddress(AddressModel address) async {
    if (address.isPrimary) {
      await _resetPrimaryAddresses(address.userId);
    }
    await _firestore.collection('addresses').add(address.toMap());
  }

  // Update Address
  Future<void> updateAddress(String addressId, AddressModel address) async {
    if (address.isPrimary) {
      await _resetPrimaryAddresses(address.userId);
    }
    await _firestore.collection('addresses').doc(addressId).update(address.toMap());
  }

  // Delete Address
  Future<void> deleteAddress(String addressId) async {
    await _firestore.collection('addresses').doc(addressId).delete();
  }

  // Set Primary Address
  Future<void> setPrimaryAddress(String userId, String addressId) async {
    await _resetPrimaryAddresses(userId);
    await _firestore.collection('addresses').doc(addressId).update({'isPrimary': true});
  }

  // Helper method to set all addresses to not primary
  Future<void> _resetPrimaryAddresses(String userId) async {
    var query = await _firestore
        .collection('addresses')
        .where('userId', isEqualTo: userId)
        .where('isPrimary', isEqualTo: true)
        .get();
        
    WriteBatch batch = _firestore.batch();
    for (var doc in query.docs) {
      batch.update(doc.reference, {'isPrimary': false});
    }
    await batch.commit();
  }

  // ==========================================
  // ADMIN METHODS
  // ==========================================

  // Dashboard Stats
  Stream<int> getTotalProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) => snapshot.size);
  }

  Stream<int> getTotalOrders() {
    return _firestore.collection('orders').snapshots().map((snapshot) => snapshot.size);
  }

  Stream<int> getTotalUsers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'user')
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  Stream<double> getTotalRevenue() {
    return _firestore
        .collection('orders')
        .where('status', isNotEqualTo: 'Dibatalkan')
        .snapshots()
        .map((snapshot) {
      double totalAmt = 0;
      for (var doc in snapshot.docs) {
        if (doc.data().containsKey('total')) {
           totalAmt += (doc.data()['total'] as num).toDouble();
        } else {
           List items = doc.data()['items'] ?? [];
           double orderTotal = 0;
           for(var item in items) {
             orderTotal += (item['price'] as num) * (item['quantity'] as num);
           }
           totalAmt += orderTotal;
        }
      }
      return totalAmt;
    });
  }

  // Admin Product Management
  Future<void> addProduct(ProductModel product) async {
    await _firestore.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(String productId, ProductModel product) async {
    await _firestore.collection('products').doc(productId).update(product.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  // Admin Order Management
  Stream<List<OrderModel>> getAllOrders() {
    return _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _firestore.collection('orders').doc(orderId).update({'status': newStatus});
  }
}
