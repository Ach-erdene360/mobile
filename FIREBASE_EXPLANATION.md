# Firebase Flutter Project - Техникийн Тайлбар

## Төслийн Ерөнхий Тойм

Энэ төсөл нь Firebase-тай Flutter-ийг холбож, хэрэглэгчийн нэвтрэлт (Authentication) болон мессеж хадгалах (Firestore) функцуудыг хэрэгжүүлсэн.

---

## 🔥 Firebase Packages (Багцууд)

### 1. `firebase_core` - Үндсэн Багц
**Хаана ашигласан:** `lib/app_state.dart`

```dart
await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform);
```

**Юу хийдэг вэ:**
- Firebase-ийн бүх үйлчилгээг эхлүүлэх үндсэн багц
- Аппликейшн эхлэхдээ **заавал** дуудагдах ёстой
- `firebase_options.dart` файлаас платформ тус бүрийн тохиргоог уншдаг

**Яагаад хэрэгтэй вэ:**
Firebase-ийн бусад багцууд (`firebase_auth`, `cloud_firestore`) ажиллахын тулд энэ багц заавал эхлээд суусан байх ёстой.

---

### 2. `firebase_auth` - Нэвтрэлтийн Систем
**Хаана ашигласан:** `lib/app_state.dart`, `lib/home_page.dart`

```dart
FirebaseAuth.instance.userChanges().listen((user) {
  if (user != null) {
    _loggedIn = true;
  } else {
    _loggedIn = false;
  }
});
```

**Юу хийдэг вэ:**
- Хэрэглэгч нэвтрэх/гарах
- Хэрэглэгчийн мэдээлэл хадгалах (email, displayName, uid гэх мэт)
- Нэвтэрсэн хэрэглэгчийн төлөвийг хянах

**Хэрэглэгчийн мэдээлэл авах:**
```dart
FirebaseAuth.instance.currentUser!.displayName  // Нэр
FirebaseAuth.instance.currentUser!.email        // Email
FirebaseAuth.instance.currentUser!.uid          // Давтагдашгүй ID
```

**Гарах:**
```dart
FirebaseAuth.instance.signOut();
```

---

### 3. `firebase_ui_auth` - Бэлэн Нэвтрэлтийн UI
**Хаана ашигласан:** `lib/main.dart`, `lib/app_state.dart`

```dart
FirebaseUIAuth.configureProviders([
  EmailAuthProvider(),
]);
```

**Юу хийдэг вэ:**
- Бэлэн нэвтрэлтийн дэлгэцүүд өгдөг (`SignInScreen`, `ProfileScreen`)
- Email/Password нэвтрэлтийн форм автоматаар үүсгэдэг
- Алдааны мессежүүдийг өөрөө удирддаг

**Ашигласан Дэлгэцүүд:**
- `SignInScreen` - Нэвтрэх дэлгэц
- `ForgotPasswordScreen` - Нууц үг сэргээх
- `ProfileScreen` - Профайл дэлгэц

---

### 4. `cloud_firestore` - Өгөгдлийн Сан
**Хаана ашигласан:** `lib/app_state.dart`

**Өгөгдөл бичих:**
```dart
FirebaseFirestore.instance
    .collection('guestbook')
    .add({
      'text': message,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'name': FirebaseAuth.instance.currentUser!.displayName,
      'userId': FirebaseAuth.instance.currentUser!.uid,
    });
```

**Өгөгдөл унших (Real-time):**
```dart
FirebaseFirestore.instance
    .collection('guestbook')
    .orderBy('timestamp', descending: true)
    .snapshots()
    .listen((snapshot) {
      // Мессеж шинэчлэгдэх бүрд автоматаар дуудагдана
      for (final document in snapshot.docs) {
        // document.data() - Мессежийн өгөгдөл
      }
    });
```

**Юу хийдэг вэ:**
- NoSQL өгөгдлийн санд өгөгдөл хадгалах
- Real-time (бодит цагийн) өөрчлөлтийг сонсох
- Collection (цуглуулга) болон Document (баримт) ашиглан өгөгдөл зохион байгуулах

---

## 🏗️ Төслийн Бүтэц

### `lib/app_state.dart` - Аппликейшны Төлөв

Энэ файл нь Firebase-ийн бүх үндсэн логикыг агуулдаг.

```dart
class ApplicationState extends ChangeNotifier {
  ApplicationState() {
    init();  // Объект үүсэхэд Firebase эхлүүлнэ
  }

  bool _loggedIn = false;
  bool get loggedIn => _loggedIn;

  StreamSubscription<QuerySnapshot>? _guestBookSubscription;
  List<GuestBookMessage> _guestBookMessages = [];
  List<GuestBookMessage> get guestBookMessages => _guestBookMessages;

  Future<void> init() async {
    // 1. Firebase эхлүүлэх
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);

    // 2. Email нэвтрэлт идэвхжүүлэх
    FirebaseUIAuth.configureProviders([
      EmailAuthProvider(),
    ]);

    // 3. Хэрэглэгчийн өөрчлөлтийг сонсох
    FirebaseAuth.instance.userChanges().listen((user) {
      if (user != null) {
        _loggedIn = true;
        
        // 4. Нэвтэрсэн бол мессежүүдийг сонсож эхлэх
        _guestBookSubscription = FirebaseFirestore.instance
            .collection('guestbook')
            .orderBy('timestamp', descending: true)
            .snapshots()
            .listen((snapshot) {
          _guestBookMessages = [];
          for (final document in snapshot.docs) {
            _guestBookMessages.add(
              GuestBookMessage(
                name: document.data()['name'] as String,
                message: document.data()['text'] as String,
              ),
            );
          }
          notifyListeners();  // UI-г шинэчлэх
        });
      } else {
        _loggedIn = false;
        _guestBookMessages = [];
        _guestBookSubscription?.cancel();  // Гарахад subscription цуцлах
      }
      notifyListeners();
    });
  }

  // Мессеж нэмэх функц
  Future<DocumentReference> addMessageToGuestBook(String message) {
    if (!_loggedIn) {
      throw Exception('Must be logged in');
    }

    return FirebaseFirestore.instance
        .collection('guestbook')
        .add(<String, dynamic>{
      'text': message,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'name': FirebaseAuth.instance.currentUser!.displayName,
      'userId': FirebaseAuth.instance.currentUser!.uid,
    });
  }
}
```

**Үндсэн Ажиллагаа:**
1. Firebase эхлүүлэх
2. Нэвтрэлтийн provider тохируулах
3. Хэрэглэгчийн төлөв өөрчлөгдөхийг сонсох
4. Нэвтэрсэн үед Firestore-оос мессежүүдийг real-time-аар авах
5. UI руу мэдээлэл дамжуулах (`notifyListeners()`)

---

### `lib/main.dart` - GoRouter болон Navigation

**GoRouter гэж юу вэ:**
Flutter-д дэлгэцүүд хооронд шилжих (navigation) системийг удирддаг багц.

```dart
final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',                          // Үндсэн хаяг
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'sign-in',                // /sign-in хаяг
          builder: (context, state) {
            return SignInScreen(
              actions: [
                // Нууц үг мартсан үед
                ForgotPasswordAction(((context, email) {
                  context.push('/sign-in/forgot-password?email=$email');
                })),
                
                // Амжилттай нэвтэрсэн үед
                AuthStateChangeAction(((context, state) {
                  final user = switch (state) {
                    SignedIn state => state.user,
                    UserCreated state => state.credential.user,
                    _ => null
                  };
                  if (user == null) return;
                  
                  if (state is UserCreated) {
                    // Шинэ хэрэглэгчид нэр өгөх
                    user.updateDisplayName(user.email!.split('@')[0]);
                  }
                  
                  context.pushReplacement('/');  // Нүүр хуудас руу буцах
                })),
              ],
            );
          },
        ),
        GoRoute(
          path: 'profile',                // /profile хаяг
          builder: (context, state) {
            return ProfileScreen(
              providers: const [],
              actions: [
                SignedOutAction((context) {
                  context.pushReplacement('/');  // Гарсны дараа нүүр хуудас
                }),
              ],
            );
          },
        ),
      ],
    ),
  ],
);
```

**Provider Setup:**
```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ChangeNotifierProvider(
      create: (context) => ApplicationState(),  // ApplicationState үүсгэх
      builder: ((context, child) => const App()),
    ),
  );
}
```

**Юу болж байна вэ:**
- `ChangeNotifierProvider` нь `ApplicationState`-ийг бүх app-д хүртээмжтэй болгоно
- `ApplicationState()` үүсэхэд Firebase автоматаар эхэлнэ
- Widget модны хаанаас ч `ApplicationState`-ийг ашиглаж болно

---

### `lib/home_page.dart` - UI болон State холболт

**Consumer Widget:**
```dart
Consumer<ApplicationState>(
  builder: (context, appState, _) => AuthFunc(
      loggedIn: appState.loggedIn,
      signOut: () {
        FirebaseAuth.instance.signOut();
      }),
)
```

**Юу хийдэг вэ:**
- `Consumer` нь `ApplicationState`-ийн өөрчлөлтийг сонсоно
- `appState.loggedIn` өөрчлөгдөх бүрд UI шинэчлэгдэнэ
- `notifyListeners()` дуудагдах бүрд `builder` дахин ажиллана

**Мессеж харуулах:**
```dart
Consumer<ApplicationState>(
  builder: (context, appState, _) => Column(
    children: [
      if (appState.loggedIn) ...[
        const Header('Discussion'),
        GuestBook(
          addMessage: (message) => appState.addMessageToGuestBook(message),
          messages: appState.guestBookMessages,
        ),
      ],
    ],
  ),
)
```

---

## 🔄 Өгөгдлийн Урсгал (Data Flow)

### 1. Аппликейшн эхлэх үе
```
main.dart
  ↓
ChangeNotifierProvider создает ApplicationState
  ↓
ApplicationState() constructor дуудагдана
  ↓
init() метод ажиллана
  ↓
Firebase.initializeApp() - Firebase эхэлнэ
  ↓
FirebaseAuth.userChanges() - Хэрэглэгчийн төлөвийг сонсож эхэлнэ
```

### 2. Хэрэглэгч нэвтрэх үе
```
Хэрэглэгч "RSVP" товч дарна
  ↓
GoRouter /sign-in хуудас руу шилжинэ
  ↓
SignInScreen харагдана (firebase_ui_auth)
  ↓
Хэрэглэгч email/password оруулна
  ↓
Firebase Authentication баталгаажуулна
  ↓
AuthStateChangeAction ажиллана
  ↓
userChanges().listen() шинэ хэрэглэгчийг илрүүлнэ
  ↓
_loggedIn = true болно
  ↓
Firestore subscription эхэлнэ
  ↓
notifyListeners() UI-г шинэчилнэ
  ↓
Consumer widget дахин бүтээгдэнэ
  ↓
GuestBook widget харагдана
```

### 3. Мессеж бичих үе
```
Хэрэглэгч мессеж бичиж SEND дарна
  ↓
GuestBook.addMessage() дуудагдана
  ↓
appState.addMessageToGuestBook() ажиллана
  ↓
FirebaseFirestore.instance.collection('guestbook').add()
  ↓
Firestore-д мессеж хадгалагдана
  ↓
snapshots().listen() шинэ мессежийг илрүүлнэ (real-time)
  ↓
_guestBookMessages list шинэчлэгдэнэ
  ↓
notifyListeners() дуудагдана
  ↓
GuestBook widget дахин бүтээгдэж шинэ мессеж харагдана
```

---

## 📊 Firestore Өгөгдлийн Бүтэц

### Collection: `guestbook`
```json
{
  "document_id_1": {
    "text": "Hey there!",
    "timestamp": 1702540800000,
    "name": "user",
    "userId": "abc123xyz"
  },
  "document_id_2": {
    "text": "Hello world!",
    "timestamp": 1702544400000,
    "name": "john",
    "userId": "def456uvw"
  }
}
```

**Талбаруудын тайлбар:**
- `text` - Мессежийн агуулга
- `timestamp` - Мессеж үүссэн цаг (milliseconds)
- `name` - Мессеж бичсэн хүний нэр
- `userId` - Firebase Authentication-ээс авсан давтагдашгүй ID


## 🔒 Security Rules

Firebase Console дээр тохируулах дүрэм:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /guestbook/{entry} {
      // Зөвхөн нэвтэрсэн хүн унших боломжтой
      allow read: if request.auth.uid != null;
      
      // Зөвхөн өөрийн мессежийг бичих боломжтой
      allow write:
        if request.auth.uid == request.resource.data.userId
            && "name" in request.resource.data
            && "text" in request.resource.data
            && "timestamp" in request.resource.data;
    }
  }
}
```

**Тайлбар:**
- `request.auth.uid != null` - Хэрэглэгч нэвтэрсэн эсэхийг шалгана
- `request.auth.uid == request.resource.data.userId` - Мессежийн userId нь одоогийн хэрэглэгчтэй тохирч байгаа эсэхийг шалгана
- `"name" in request.resource.data` - Шаардлагатай талбарууд байгаа эсэхийг шалгана

---

## 🎯 Хамгийн Чухал Ойлголтууд

### 1. Stream & Subscription
```dart
StreamSubscription<QuerySnapshot>? _guestBookSubscription;
```
- **Stream** нь цаг хугацааны явцад ирж буй өгөгдлийн урсгал
- **Subscription** нь stream-ийг сонсож байгаа холболт
- `.listen()` - Stream-ийг сонсож эхлэх
- `.cancel()` - Subscription-ийг зогсоох (санах ойг чөлөөлөх)

### 2. ChangeNotifier & Provider
```dart
class ApplicationState extends ChangeNotifier {
  void updateData() {
    // ... өгөгдөл өөрчлөх ...
    notifyListeners();  // UI-д мэдэгдэх
  }
}
```
- **ChangeNotifier** - Өөрчлөлт болсон үед мэдэгддэг класс
- **notifyListeners()** - Бүх listener-үүдэд өөрчлөлт болсон гэж мэдэгдэх
- **Provider** - ChangeNotifier-ийг widget модонд хүргэх
- **Consumer** - Provider-оос өгөгдөл авч, өөрчлөлтийг харуулах

### 3. Future & async/await
```dart
Future<void> init() async {
  await Firebase.initializeApp();  // Дуусахыг хүлээх
}
```
- **Future** - Ирээдүйд гүйцэтгэгдэх үйлдэл
- **async** - Функц асинхрон гэдгийг зарлах
- **await** - Future дуусахыг хүлээх

---

## 🛠️ Дасгалууд

1. **Мессежид цаг харуулах:**
   - `timestamp` талбараас `DateTime` үүсгэж харуулах
   
2. **Мессеж устгах:**
   - Delete товч нэмж, зөвхөн өөрийн мессежийг устгах боломжтой болгох
   
3. **Мессеж засах:**
   - Edit товч нэмж, мессежийн текстийг өөрчлөх

4. **Online хэрэглэгчдийг харуулах:**
   - Firestore-д хэрэглэгчийн "online" төлөв хадгалах
   - Real-time-аар online хэрэглэгчдийг жагсаах

---

Энэ нь Firebase Flutter төслийн техникийн дэлгэрэнгүй тайлбар юм. Асуулт байвал лавлана уу! 🚀
