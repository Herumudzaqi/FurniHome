class CartItemModel {
  final String id; // document ID
  final String productId;
  final String name;
  final double price;
  final String imageBase64;
  final String variant; // e.g., 'Grey Fabric'
  int quantity;
  bool isSelected;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageBase64,
    this.variant = '',
    this.quantity = 1,
    this.isSelected = true,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> data, String documentId) {
    return CartItemModel(
      id: documentId,
      productId: data['productId'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageBase64: data['imageBase64'] ?? '',
      variant: data['variant'] ?? '',
      quantity: data['quantity'] ?? 1,
      isSelected: data['isSelected'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'imageBase64': imageBase64,
      'variant': variant,
      'quantity': quantity,
      'isSelected': isSelected,
    };
  }
}
