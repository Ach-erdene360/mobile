// Dart async library - Future, Stream, async/await
import 'dart:async';
// Cloud Firestore - Firebase NoSQL database
import 'package:cloud_firestore/cloud_firestore.dart';
// Firebase Auth - Authentication (EmailAuthProvider, PhoneAuthProvider-г нуух)
import 'package:firebase_auth/firebase_auth.dart'
    hide EmailAuthProvider, PhoneAuthProvider;
// Firebase UI Auth - Authentication UI компонентүүд
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
// Flutter Material Design
import 'package:flutter/material.dart';

// Сагсан дахь бүтээгдэхүний model
import 'models/cart_item.dart';
// Сэтгэгдлийн model
import 'models/comment.dart';
// Бүтээгдэхүний model
import 'models/product.dart';
// HTTP API сервис
import 'services/api_service.dart';

// ApplicationState class - Апп-ийн глобал state
// ChangeNotifier - Provider pattern-д ашиглах (notifyListeners() дуудах боломжтой)
class ApplicationState extends ChangeNotifier {
  // Constructor - init() дуудах
  ApplicationState() {
    init(); // Эхлүүлэх функц
  }

  // Нэвтэрсэн эсэх (private field)
  bool _loggedIn = false;
  // Нэвтэрсэн эсэхийг авах getter
  bool get loggedIn => _loggedIn;

  // Хэрэглэгчийн Firebase UID (nullable)
  String? _userId;
  // User ID авах getter
  String? get userId => _userId;

  // Хэрэглэгчийн нэр (nullable)
  String? _userName;
  // User name авах getter
  String? get userName => _userName;

  // Бүтээгдэхүний жагсаалт (private)
  List<Product> _products = [];
  // Бүтээгдэхүний жагсаалт авах getter
  List<Product> get products => _products;

  // Бүтээгдэхүн ачаалж байгаа эсэх (private)
  bool _isLoadingProducts = true;
  // Ачаалж байгаа эсэхийг авах getter
  bool get isLoadingProducts => _isLoadingProducts;

  // Бүтээгдэхүн ачаалахад гарсан алдаа (nullable)
  String? _productsError;
  // Алдааны мессеж авах getter
  String? get productsError => _productsError;

  // Сагсан дахь бүтээгдэхүнүүд (private)
  List<CartItem> _cartItems = [];
  // Сагсан дахь бүтээгдэхүнүүд авах getter
  List<CartItem> get cartItems => _cartItems;

  // Дуртай бүтээгдэхүний ID-ууд (private)
  List<int> _favoriteIds = [];
  // Дуртай бүтээгдэхүний ID-ууд авах getter
  List<int> get favoriteIds => _favoriteIds;

  // Бүтээгдэхүний сэтгэгдлүүд (productId -> Comments) (final = утга нэг л удаа өгөгдөнө)
  final Map<int, List<Comment>> _productComments = {};
  // Сэтгэгдэл сонсох subscription-ууд (productId -> StreamSubscription)
  final Map<int, StreamSubscription<QuerySnapshot>?> _commentSubscriptions = {};

  // Сагсны real-time subscription (nullable)
  StreamSubscription<QuerySnapshot>? _cartSubscription;
  // Дуртай бүтээгдэхүний real-time subscription (nullable)
  StreamSubscription<QuerySnapshot>? _favoritesSubscription;

  // init() - Апп эхлэхэд дуудагдах функц
  // async - асинхрон функц
  Future<void> init() async {
    // Firebase UI Auth-д EmailAuthProvider тохируулах
    FirebaseUIAuth.configureProviders([EmailAuthProvider()]);

    // Бүтээгдэхүнүүдийг ачаалах
    await loadProducts();

    // Firebase Auth user өөрчлөлтийг сонсох (real-time)
    FirebaseAuth.instance.userChanges().listen((user) {
      // User байвал (нэвтэрсэн)
      if (user != null) {
        _loggedIn = true; // Нэвтэрсэн гэж тэмдэглэх
        _userId = user.uid; // User ID хадгалах
        // Display name эсвэл имэйлийн @-ийн өмнөх хэсэг эсвэл 'User'
        _userName = user.displayName ?? user.email?.split('@')[0] ?? 'User';
        // Сагсыг Firebase-аас ачаалах
        _loadCartFromFirebase();
        // Дуртай бүтээгдэхүнүүдийг Firebase-аас ачаалах
        _loadFavoritesFromFirebase();
      } else {
        // User байхгүй бол (гараад байна)
        _loggedIn = false; // Нэвтэрээгүй гэж тэмдэглэх
        _userId = null; // User ID цэвэрлэх
        _userName = null; // User name цэвэрлэх
        _cartItems = []; // Сагсыг хоослох
        _favoriteIds = []; // Дуртай ID-уудыг хоослох
        // Сагсны subscription цуцлах (null check: ?.)
        _cartSubscription?.cancel();
        // Дуртай бүтээгдэхүний subscription цуцлах
        _favoritesSubscription?.cancel();
        // Бүх сэтгэгдлийн subscription-уудыг цуцлах
        _commentSubscriptions.forEach((_, sub) => sub?.cancel());
        // Subscription map-г цэвэрлэх
        _commentSubscriptions.clear();
        // Сэтгэгдлүүдийн map-г цэвэрлэх
        _productComments.clear();
      }
      // Provider-т мэдэгдэх (widget-ууд rebuild хийх)
      notifyListeners();
    });
  }

  // loadProducts() - Бүтээгдэхүнүүдийг API-аас ачаалах
  Future<void> loadProducts() async {
    _isLoadingProducts = true; // Ачаалж байгаа гэж тэмдэглэх
    _productsError = null; // Алдааны мессежийг цэвэрлэх
    notifyListeners(); // Widget-уудад мэдэгдэх

    try {
      // API-аас бүтээгдэхүнүүдийг авах
      _products = await ApiService.getProducts();
      _isLoadingProducts = false; // Ачаалж дууслаа
    } catch (e) {
      // Алдаа гарвал алдааны мессеж хадгалах
      _productsError = e.toString();
      _isLoadingProducts = false; // Ачаалж дууслаа (алдаатай ч)
    }
    // Widget-уудад мэдэгдэх
    notifyListeners();
  }

  // _loadCartFromFirebase() - Сагсыг Firebase-аас real-time ачаалах
  // Private method (_ prefix)
  void _loadCartFromFirebase() {
    // User ID байхгүй бол буцах
    if (_userId == null) return;
    // Firestore collection-д subscription үүсгэх
    _cartSubscription = FirebaseFirestore.instance
        .collection('users') // users collection
        .doc(_userId) // Хэрэглэгчийн document
        .collection('cart') // cart subcollection
        .snapshots() // Real-time snapshot stream
        .listen((snapshot) {
          // Сагсыг хоослох
          _cartItems = [];
          // Snapshot-ийн бүх document-уудыг давтах
          for (final doc in snapshot.docs) {
            // Document data-аас productId авах
            final productId = doc.data()['productId'] as int;
            // Document data-аас quantity авах (null бол 1)
            final quantity = doc.data()['quantity'] as int? ?? 1;
            // Product-ийг _products жагсаалтаас олох
            final product = _products.firstWhere(
              (p) => p.id == productId, // ID тохирох
              orElse: () => _products.first, // Олдохгүй бол эхнийх
            );
            // Product жагсаалтад байгаа эсэхийг шалгах
            if (_products.any((p) => p.id == productId)) {
              // CartItem үүсгэж сагсанд нэмэх
              _cartItems.add(CartItem(product: product, quantity: quantity));
            }
          }
          // Widget-уудад мэдэгдэх
          notifyListeners();
        });
  }

  // _loadFavoritesFromFirebase() - Дуртай бүтээгдэхүнүүдийг Firebase-аас real-time ачаалах
  void _loadFavoritesFromFirebase() {
    // User ID байхгүй бол буцах
    if (_userId == null) return;

    // Firestore collection-д subscription үүсгэх
    _favoritesSubscription = FirebaseFirestore.instance
        .collection('users') // users collection
        .doc(_userId) // Хэрэглэгчийн document
        .collection('favorites') // favorites subcollection
        .snapshots() // Real-time snapshot stream
        .listen((snapshot) {
          // Дуртай ID-уудыг хоослох
          _favoriteIds = [];
          // Snapshot-ийн бүх document-уудыг давтах
          for (final doc in snapshot.docs) {
            // Document data-аас productId авах
            final productId = doc.data()['productId'] as int;
            // Дуртай ID-уудын жагсаалтад нэмэх
            _favoriteIds.add(productId);
          }
          // Widget-уудад мэдэгдэх
          notifyListeners();
        });
  }

  // addToCart() - Бүтээгдэхүнийг сагсанд нэмэх
  // [product] - Нэмэх бүтээгдэхүн
  Future<void> addToCart(Product product) async {
    // Нэвтэрээгүй эсвэл user ID байхгүй бол алдаа өгөх
    if (!_loggedIn || _userId == null) {
      throw Exception('Нэвтэрч орно уу');
    }

    // Сагсан дахь ижил бүтээгдэхүний индексийг олох
    final existingIndex = _cartItems.indexWhere(
      (item) => item.product.id == product.id, // ID тохирох
    );

    // Аль хэдийн сагсандаа байвал тоо хэмжээг нэмэгдүүлэх
    if (existingIndex != -1) {
      // Шинэ тоо хэмжээ (одоогийн + 1)
      final newQuantity = _cartItems[existingIndex].quantity + 1;
      // Firestore-д update хийх
      await FirebaseFirestore.instance
          .collection('users') // users collection
          .doc(_userId) // Хэрэглэгчийн document
          .collection('cart') // cart subcollection
          .doc(product.id.toString()) // Бүтээгдэхүний ID document
          .set({
            'productId': product.id,
            'quantity': newQuantity,
          }); // Утга тохируулах
    } else {
      // Сагсандаа байхгүй бол шинээр нэмэх
      await FirebaseFirestore.instance
          .collection('users') // users collection
          .doc(_userId) // Хэрэглэгчийн document
          .collection('cart') // cart subcollection
          .doc(product.id.toString()) // Бүтээгдэхүний ID document
          .set({
            'productId': product.id,
            'quantity': 1,
          }); // Тоо хэмжээ 1-ээр эхлэх
    }
  }

  // removeFromCart() - Бүтээгдэхүнийг сагснаас устгах
  // [productId] - Устгах бүтээгдэхүний ID
  Future<void> removeFromCart(int productId) async {
    // Нэвтэрээгүй эсвэл user ID байхгүй бол буцах
    if (!_loggedIn || _userId == null) return;

    // Firestore-аас document устгах
    await FirebaseFirestore.instance
        .collection('users') // users collection
        .doc(_userId) // Хэрэглэгчийн document
        .collection('cart') // cart subcollection
        .doc(productId.toString()) // Бүтээгдэхүний ID document
        .delete(); // Document устгах
  }

  // updateCartQuantity() - Сагсан дахь бүтээгдэхүний тоо хэмжээг өөрчлөх
  // [productId] - Бүтээгдэхүний ID
  // [quantity] - Шинэ тоо хэмжээ
  Future<void> updateCartQuantity(int productId, int quantity) async {
    // Нэвтэрээгүй эсвэл user ID байхгүй бол буцах
    if (!_loggedIn || _userId == null) return;

    // Тоо хэмжээ 0 эсвэл бага бол устгах
    if (quantity <= 0) {
      // removeFromCart() дуудах
      await removeFromCart(productId);
    } else {
      // Тоо хэмжээ update хийх
      await FirebaseFirestore.instance
          .collection('users') // users collection
          .doc(_userId) // Хэрэглэгчийн document
          .collection('cart') // cart subcollection
          .doc(productId.toString()) // Бүтээгдэхүний ID document
          .update({'quantity': quantity}); // Тоо хэмжээг update хийх
    }
  }

  /// Сагсыг бүхэлд нь цэвэрлэх
  Future<void> clearCart() async {
    if (!_loggedIn || _userId == null) return;

    // Batch write - олон document-г нэг удаад устгах (илүү хурдан)
    final batch = FirebaseFirestore.instance.batch();
    // Бүх cart document-уудыг авах
    final cartDocs = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('cart')
        .get();

    // Batch-д delete үйлдлүүд нэмэх
    for (final doc in cartDocs.docs) {
      batch.delete(doc.reference);
    }
    // Batch-г commit хийх (нэг network request)
    await batch.commit();
  }

  /// Сагсны нийт үнэ тооцоолох
  /// getter - computed property
  double get cartTotal {
    // fold - жагсаалтыг нэг утга болгох (reduce гэж нэрлэдэг)
    return _cartItems.fold(0, (total, item) => total + item.totalPrice);
  }

  /// Сагсан дахь нийт бүтээгдэхүүний тоо
  int get cartItemCount {
    return _cartItems.fold(0, (total, item) => total + item.quantity);
  }

  /// Дуртай бүтээгдэхүүн нэмэх/хасах (toggle)
  /// [productId] - бүтээгдэхүүний ID
  Future<void> toggleFavorite(int productId) async {
    if (!_loggedIn || _userId == null) {
      throw Exception('Нэвтэрч орно уу');
    }

    // Document reference авах
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(_userId)
        .collection('favorites')
        .doc(productId.toString());

    if (_favoriteIds.contains(productId)) {
      // Аль хэдийн дуртайд байвал устгах
      await docRef.delete();
    } else {
      // Байхгүй бол нэмэх
      await docRef.set({'productId': productId});
    }
  }

  /// Бүтээгдэхүүн дуртайд байгаа эсэхийг шалгах
  bool isFavorite(int productId) {
    return _favoriteIds.contains(productId);
  }

  /// Дуртай бүтээгдэхүүнүүдийн жагсаалт авах
  /// where - шүүлтүүр хийх
  List<Product> get favoriteProducts {
    return _products.where((p) => _favoriteIds.contains(p.id)).toList();
  }

  /// Бүтээгдэхүүний сэтгэгдлүүдийг real-time сонсож эхлэх
  /// [productId] - бүтээгдэхүүний ID
  void listenToProductComments(int productId) {
    // Аль хэдийн сонсож байвал буцах
    if (_commentSubscriptions.containsKey(productId)) return;

    // Path: products/{productId}/comments
    _commentSubscriptions[productId] = FirebaseFirestore.instance
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .orderBy('timestamp', descending: true) // Шинэ нь эхэнд
        .snapshots()
        .listen((snapshot) {
          // Snapshot-оос Comment object-ууд үүсгэх
          _productComments[productId] = snapshot.docs
              .map((doc) => Comment.fromFirestore(doc.id, doc.data()))
              .toList();
          notifyListeners();
        });
  }

  /// Бүтээгдэхүүний сэтгэгдлүүдийг авах
  List<Comment> getProductComments(int productId) {
    return _productComments[productId] ?? []; // Байхгүй бол хоосон жагсаалт
  }

  /// Сэтгэгдэл нэмэх
  /// [productId] - бүтээгдэхүүний ID
  /// [text] - сэтгэгдлийн текст
  Future<void> addComment(int productId, String text) async {
    if (!_loggedIn || _userId == null) {
      throw Exception('Нэвтэрч орно уу');
    }

    // Comment object үүсгэх
    final comment = Comment(
      id: '', // Firestore автоматаар ID өгнө
      userName: _userName ?? 'Anonymous',
      userId: _userId!,
      text: text,
      productId: productId,
      timestamp: DateTime.now(), // Одоогийн цаг
    );

    // Firestore-д нэмэх
    // add() - автомат ID-тай document үүсгэнэ
    await FirebaseFirestore.instance
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .add(comment.toFirestore());
  }

  // deleteComment() - Сэтгэгдэл устгах (зөвхөн өөрийнхөө сэтгэгдлийг)
  // [productId] - Бүтээгдэхүний ID
  // [commentId] - Устгах сэтгэгдлийн ID
  Future<void> deleteComment(int productId, String commentId) async {
    // Нэвтэрээгүй эсвэл user ID байхгүй бол буцах
    if (!_loggedIn || _userId == null) return;

    // Firestore-аас сэтгэгдлийг устгах
    await FirebaseFirestore.instance
        .collection('products') // products collection
        .doc(productId.toString()) // Бүтээгдэхүний document
        .collection('comments') // comments subcollection
        .doc(commentId) // Сэтгэгдлийн document
        .delete(); // Document устгах
  }

  // stopListeningToProductComments() - Сэтгэгдэл сонсохоо зогсоох
  // [productId] - Бүтээгдэхүний ID
  void stopListeningToProductComments(int productId) {
    // Subscription цуцлах (null check: ?.)
    _commentSubscriptions[productId]?.cancel();
    // Map-аас устгах
    _commentSubscriptions.remove(productId);
  }

  // dispose() - Widget tree-ээс устахад дуудагдана
  // Санах ой чөлөөлөх, subscriptions цуцлах
  @override
  void dispose() {
    // Сагсны subscription цуцлах
    _cartSubscription?.cancel();
    // Дуртай бүтээгдэхүний subscription цуцлах
    _favoritesSubscription?.cancel();
    // Бүх сэтгэгдлийн subscription-уудыг цуцлах
    _commentSubscriptions.forEach((_, sub) => sub?.cancel());
    // Parent классын dispose дуудах
    super.dispose();
  }
}
