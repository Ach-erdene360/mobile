/// Comment class - Бүтээгдэхүүний сэтгэгдэл
/// Firebase Firestore-д хадгалагдана
class Comment {
  final String id; // Firestore document ID
  final String userName; // Сэтгэгдэл бичсэн хэрэглэгчийн нэр
  final String userId; // Хэрэглэгчийн Firebase UID
  final String text; // Сэтгэгдлийн текст
  final int productId; // Аль бүтээгдэхүүн дээр бичсэн
  final DateTime timestamp; // Бичсэн огноо/цаг

  /// Constructor
  Comment({
    required this.id,
    required this.userName,
    required this.userId,
    required this.text,
    required this.productId,
    required this.timestamp,
  });

  /// Factory constructor - Firestore document-оос Comment үүсгэх
  /// [id] - Firestore document ID
  /// [data] - Document data (Map)
  factory Comment.fromFirestore(String id, Map<String, dynamic> data) {
    return Comment(
      id: id,
      // Null safety - null байвал default утга ашиглах
      userName: data['userName'] as String? ?? 'Anonymous',
      userId: data['userId'] as String? ?? '',
      text: data['text'] as String? ?? '',
      productId: data['productId'] as int? ?? 0,
      // timestamp: milliseconds -> DateTime
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        data['timestamp'] as int? ?? 0,
      ),
    );
  }

  /// Firestore-д хадгалах Map болгох
  /// DateTime-г milliseconds болгож хадгална (Firestore Timestamp биш)
  Map<String, dynamic> toFirestore() {
    return {
      'userName': userName,
      'userId': userId,
      'text': text,
      'productId': productId,
      'timestamp': timestamp.millisecondsSinceEpoch, // DateTime -> int
    };
  }
}
