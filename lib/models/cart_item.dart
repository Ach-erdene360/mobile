// Product model импортлох
import 'product.dart';

/// CartItem class - Сагсан дахь бүтээгдэхүүн
/// Product болон тоо хэмжээг нэгтгэсэн
class CartItem {
  final Product product; // Бүтээгдэхүүн (reference)
  int quantity; // Тоо хэмжээ (өөрчлөх боломжтой - final биш)

  /// Constructor
  /// [product] - заавал оруулах
  /// [quantity] - default утга 1
  CartItem({required this.product, this.quantity = 1});

  /// Нийт үнэ тооцоолох
  /// getter - computed property (method биш)
  /// product.price * quantity
  double get totalPrice => product.price * quantity;

  /// JSON болгох - Firebase-д хадгалахад ашиглана
  /// Зөвхөн productId болон quantity хадгална (Product бүхэлд нь биш)
  Map<String, dynamic> toJson() {
    return {'productId': product.id, 'quantity': quantity};
  }
}
