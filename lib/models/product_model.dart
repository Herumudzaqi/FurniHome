class ProductModel {
  final String id;
  final String name;
  final double price;
  final String imageBase64;
  final String description;
  final Map<String, dynamic> specifications;
  final String category;
  final int stock;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imageBase64,
    required this.description,
    required this.specifications,
    required this.category,
    this.stock = 0,
  });

  factory ProductModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ProductModel(
      id: documentId,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageBase64: data['imageBase64'] ?? '',
      description: data['description'] ?? '',
      specifications: data['specifications'] ?? {},
      category: data['category'] ?? '',
      stock: data['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'imageBase64': imageBase64,
      'description': description,
      'specifications': specifications,
      'category': category,
      'stock': stock,
    };
  }
}
