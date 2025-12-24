# Shopping App - Flutter + Firebase

Лаборатори-11 болон Лаборатори-15 дээр хийсэн ажлуудын нийлүүлсэн худалдааны апп.

## 📱 Онцлогууд (12 оноо)

### 1. Бүртгэл/Нэвтрэх - Firebase Auth (2 оноо) ✅
- Email/Password бүртгэл
- Нэвтрэх
- Нууц үг сэргээх
- Email баталгаажуулалт
- FirebaseUIAuth ашигласан

### 2. Бүтээгдэхүүний мэдээлэл - HTTP API (2 оноо) ✅
- `https://fakestoreapi.com/` API ашигласан
- HTTP package (`http: ^1.2.0`)
- JSON serialization (`Product.fromJson`, `toJson`)
- Категори шүүлт

### 3. Сагс - Firebase Firestore (2 оноо) ✅
- Сагсанд нэмэх
- Тоо хэмжээ өөрчлөх
- Сагснаас хасах
- Сагс цэвэрлэх
- Firebase Firestore-д хадгална

### 4. Дуртай бүтээгдэхүүн - Firebase Firestore (2 оноо) ✅
- Дуртай нэмэх/хасах
- Дуртай жагсаалт
- Firebase Firestore-д хадгална

### 5. Сэтгэгдэл бичих/унших - Firebase Firestore (2 оноо) ✅
- Бүтээгдэхүүн дээр сэтгэгдэл бичих
- Бусдын сэтгэгдэл унших
- Real-time update (snapshots)
- Өөрийн сэтгэгдэл устгах

### 6. Push Notification - Firebase Messaging (2 оноо) ✅
- Firebase Cloud Messaging (FCM)
- Local notifications (foreground)
- Topic subscription
- Background notification handling

## 🛠 Ашигласан технологиуд

### State Management
- **Provider** (`provider: ^6.1.5+1`) - Төлөв удирдлага

### Navigation
- **Go Router** (`go_router: ^17.0.0`) - Named routes, deep links
- **Bottom Navigation** - TabBar

### Firebase
- **firebase_core** - Firebase үндсэн
- **firebase_auth** - Authentication
- **cloud_firestore** - Database
- **firebase_messaging** - Push notifications
- **firebase_ui_auth** - Auth UI components

### Local Storage
- **shared_preferences** - Тохиргоо хадгалах (grid/list view, notifications)

### Network
- **http** - API дуудлага
- **cached_network_image** - Зураг cache хийх

### UI/UX
- **google_fonts** - Custom fonts
- **flutter_local_notifications** - Local notification харуулах

## 📂 Файлын бүтэц

```
lib/
├── main.dart                    # App entry point
├── app_state.dart               # Global state (Provider)
├── home_page.dart               # Bottom navigation tabs
├── firebase_options.dart        # Firebase config
├── models/
│   ├── product.dart             # Product model + JSON serialization
│   ├── cart_item.dart           # Cart item model
│   └── comment.dart             # Comment model + Firestore
├── screens/
│   ├── products_screen.dart     # Products grid/list + category filter
│   ├── product_detail_screen.dart # Product detail + comments
│   ├── cart_screen.dart         # Shopping cart
│   ├── favorites_screen.dart    # Favorites list
│   └── profile_screen.dart      # User profile + settings
└── services/
    ├── api_service.dart         # HTTP API service
    ├── notification_service.dart # FCM + local notifications
    └── preferences_service.dart  # SharedPreferences service
```

## 🎯 Mobile ойлголтууд

| Ойлголт | Хэрэгжүүлсэн |
|---------|-------------|
| shared_preferences | ✅ Тохиргоо хадгалах |
| HTTP package | ✅ API дуудлага |
| JSON serialization | ✅ Product.fromJson/toJson |
| Provider | ✅ ApplicationState |
| StatelessWidget | ✅ ProductCard, CartScreen |
| StatefulWidget | ✅ ProductsScreen, ProductDetailScreen |
| MediaQuery | ✅ Responsive design |
| Accessibility | ✅ Semantics labels |
| Named routes | ✅ GoRouter |
| Deep links | ✅ /product/:id |
| Bottom Navigation | ✅ TabBar |

## 🚀 Ажиллуулах

```bash
# Dependencies татах
flutter pub get

# Web дээр ажиллуулах
flutter run -d chrome

# Android дээр ажиллуулах
flutter run -d android

# iOS дээр ажиллуулах
flutter run -d ios
```

## 📸 Дэлгэцүүд

1. **Бүтээгдэхүүн** - Grid/List харагдац, категори шүүлт
2. **Дэлгэрэнгүй** - Бүтээгдэхүүний мэдээлэл, сэтгэгдэл
3. **Сагс** - Сагсан дахь бүтээгдэхүүнүүд
4. **Дуртай** - Дуртай бүтээгдэхүүнүүд
5. **Профайл** - Хэрэглэгчийн мэдээлэл, тохиргоо

## 🔥 Firebase тохиргоо

Firebase Console дээр:
1. Authentication → Email/Password enable
2. Firestore Database үүсгэх
3. Cloud Messaging enable

## 📝 Firestore бүтэц

```
users/
  └── {userId}/
      ├── cart/
      │   └── {productId}/
      │       ├── productId: int
      │       └── quantity: int
      └── favorites/
          └── {productId}/
              └── productId: int

products/
  └── {productId}/
      └── comments/
          └── {commentId}/
              ├── userName: string
              ├── userId: string
              ├── text: string
              ├── productId: int
              └── timestamp: int
```

## 👨‍💻 Хөгжүүлэгч

Лаборатори-15 даалгавар - Firebase + Flutter Shopping App

