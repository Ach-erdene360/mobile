/// Product class - Бүтээгдэхүүний мэдээлэл хадгалах model
/// JSON serialization - API-аас авсан JSON-г Dart object болгох
class Product {
  final int id; // Бүтээгдэхүүний ID (unique)
  final String title; // Нэр
  final double price; // Үнэ (доллараар)
  final String description; // Тайлбар
  final String category; // Категори (electronics, jewelery гэх мэт)
  final String image; // Зургийн URL
  final Rating rating; // Үнэлгээ (nested object)

  /// Constructor - бүх талбарыг заавал оруулах (required)
  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  /// Factory constructor - JSON Map-аас Product object үүсгэх
  /// fromJson pattern - JSON deserialization
  /// API-аас авсан өгөгдлийг Dart object болгоход ашиглана
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int, // JSON-оос int авах
      title: json['title'] as String, // JSON-оос String авах
      price: (json['price'] as num).toDouble(), // num -> double хөрвүүлэх
      description: json['description'] as String,
      category: json['category'] as String,
      image: json['image'] as String,
      // Nested object - Rating.fromJson дуудах
      rating: Rating.fromJson(json['rating'] as Map<String, dynamic>),
    );
  }

  /// toJson - Dart object-г JSON Map болгох
  /// JSON serialization - өгөгдөл хадгалах, илгээхэд ашиглана
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'rating': rating.toJson(), // Nested object-г мөн JSON болгох
    };
  }
}

/// Rating class - Бүтээгдэхүүний үнэлгээ
/// Nested model - Product дотор ашиглагдана
class Rating {
  final double rate; // Үнэлгээ (1-5)
  final int count; // Үнэлгээ өгсөн хүний тоо

  /// Constructor
  Rating({required this.rate, required this.count});

  /// JSON-оос Rating үүсгэх
  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      rate: (json['rate'] as num).toDouble(), // num -> double
      count: json['count'] as int,
    );
  }

  /// Rating-г JSON болгох
  Map<String, dynamic> toJson() {
    return {'rate': rate, 'count': count};
  }
}
