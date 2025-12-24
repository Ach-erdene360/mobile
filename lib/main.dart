// Firebase Core - Firebase үндсэн функцүүд
import 'package:firebase_core/firebase_core.dart';
// Firebase UI Auth - Authentication UI компонентүүд
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
// Flutter Material Design - UI widget-ууд
import 'package:flutter/material.dart';
// GoRouter - Named routes, deep linking
import 'package:go_router/go_router.dart';
// Google Fonts - Google-ийн фонтууд
import 'package:google_fonts/google_fonts.dart';
// Provider - State management pattern
import 'package:provider/provider.dart';

// Апп-ийн глобал state класс
import 'app_state.dart';
// Firebase тохиргоо (platform-specific)
import 'firebase_options.dart';
// Үндсэн дэлгэц (HomePage)
import 'home_page.dart';
// Бүтээгдэхүүний дэлгэрэнгүй дэлгэц
import 'screens/product_detail_screen.dart';
// Push notification сервис
import 'services/notification_service.dart';
// SharedPreferences wrapper сервис
import 'services/preferences_service.dart';

// main() - Апп-ийн entry point функц
// async - асинхрон функц (await ашиглах боломжтой)
void main() async {
  // Flutter binding-ийг эхлүүлэх (заавал эхэнд дуудах)
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase-г эхлүүлэх (platform-аас хамаарч тохиргоо сонгох)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // SharedPreferences-г эхлүүлэх (локал хадгалалт)
  await PreferencesService.init();

  // Push notification-г эхлүүлэх (алдаа гарвал catch хийх)
  try {
    await NotificationService.initialize();
  } catch (e) {
    // Алдааны мессежийг console-д хэвлэх
    debugPrint('Notification init error: $e');
  }

  // Апп-г ажиллуулах
  runApp(
    // ChangeNotifierProvider - ApplicationState-г бүх widget tree-д хүртээмжтэй болгох
    ChangeNotifierProvider(
      // ApplicationState instance үүсгэх
      create: (context) => ApplicationState(),
      // Provider-тэй App widget-г бүтээх
      builder: ((context, child) => const App()),
    ),
  );
}

// GoRouter тохиргоо - Named routes, deep linking
// _router - private variable (underscore prefix)
final _router = GoRouter(
  // routes - Бүх route-уудын жагсаалт
  routes: [
    // Үндсэн route (root path)
    GoRoute(
      path: '/', // Root path
      // builder - Route-д очиход ямар widget харуулах
      builder: (context, state) => const HomePage(),
      // routes - Nested routes (child routes)
      routes: [
        // Нэвтрэх дэлгэц
        GoRoute(
          path: 'sign-in', // Relative path: /sign-in
          builder: (context, state) {
            // Firebase UI Auth-ийн SignInScreen
            return SignInScreen(
              // actions - Authentication үйлдлүүд
              actions: [
                // Нууц үг мартсан үйлдэл
                ForgotPasswordAction(((context, email) {
                  // URI үүсгэх (query parameter-тэй)
                  final uri = Uri(
                    path: '/sign-in/forgot-password', // Нууц үг сэргээх path
                    queryParameters: <String, String?>{'email': email}, // Имэйл query parameter
                  );
                  // Нууц үг сэргээх дэлгэц рүү шилжих
                  context.push(uri.toString());
                })),
                // Authentication state өөрчлөгдөхөд дуудагдах функц
                AuthStateChangeAction(((context, state) {
                  // Switch expression - state-аас хамаарч user авах
                  final user = switch (state) {
                    // Нэвтэрсэн state - user авах
                    SignedIn state => state.user,
                    // Шинэ хэрэглэгч үүссэн state - credential-оос user авах
                    UserCreated state => state.credential.user,
                    // Бусад state - null
                    _ => null,
                  };
                  // User байхгүй бол буцах
                  if (user == null) {
                    return;
                  }
                  // Шинэ хэрэглэгч үүссэн бол display name тохируулах
                  if (state is UserCreated) {
                    // Имэйлийн @-ийн өмнөх хэсгийг display name болгох
                    user.updateDisplayName(user.email!.split('@')[0]);
                  }
                  // Имэйл баталгаажуулаагүй бол баталгаажуулах имэйл илгээх
                  if (!user.emailVerified) {
                    // Баталгаажуулах имэйл илгээх
                    user.sendEmailVerification();
                    // Хэрэглэгчид мэдэгдэх SnackBar
                    const snackBar = SnackBar(
                      content: Text(
                        'Имэйлээ баталгаажуулах холбоосыг илгээлээ',
                      ),
                    );
                    // SnackBar харуулах
                    ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  }
                  // Үндсэн дэлгэц рүү шилжих (stack-аас бүх route-г арилгаад)
                  context.pushReplacement('/');
                })),
              ],
            );
          },
          // Nested routes - sign-in доторх route-ууд
          routes: [
            // Нууц үг сэргээх дэлгэц
            GoRoute(
              path: 'forgot-password', // Relative: /sign-in/forgot-password
              builder: (context, state) {
                // URI-аас query parameters авах
                final arguments = state.uri.queryParameters;
                // ForgotPasswordScreen widget буцаах
                return ForgotPasswordScreen(
                  email: arguments['email'], // Query parameter-оос имэйл авах
                  headerMaxExtent: 200, // Header-ийн хамгийн их өндөр
                );
              },
            ),
          ],
        ),
        // Профайл дэлгэц
        GoRoute(
          path: 'profile', // /profile
          builder: (context, state) {
            // ProfileScreen widget буцаах
            return ProfileScreen(
              providers: const [], // Auth providers (хоосон)
              // actions - Authentication үйлдлүүд
              actions: [
                // Гарах үйлдэл
                SignedOutAction((context) {
                  // Үндсэн дэлгэц рүү шилжих (stack арилгаад)
                  context.pushReplacement('/');
                }),
              ],
            );
          },
        ),

        // Бүтээгдэхүний дэлгэрэнгүй дэлгэц
        GoRoute(
          path: 'product/:id', // Dynamic route: /product/123 (:id = parameter)
          builder: (context, state) {
            // Path parameter-оос product ID авах (string -> int)
            final productId = int.parse(state.pathParameters['id']!);
            // ProductDetailScreen widget буцаах
            return ProductDetailScreen(productId: productId);
          },
        ),
      ],
    ),
  ],
);

// App class - Үндсэн апп widget
// StatelessWidget - State байхгүй widget (immutable)
class App extends StatelessWidget {
  // const constructor - compile-time constant
  const App({super.key});

  // build method - Widget tree бүтээх
  @override
  Widget build(BuildContext context) {
    // MaterialApp.router - GoRouter ашиглах MaterialApp
    return MaterialApp.router(
      title: 'Shopping App', // Апп-ийн нэр
      debugShowCheckedModeBanner: false, // Debug banner нуух
      // theme - Material Design theme тохиргоо
      theme: ThemeData(
        // buttonTheme - Товчлуурын theme
        buttonTheme: Theme.of(
          context,
        ).buttonTheme.copyWith(highlightColor: Colors.deepPurple), // Highlight өнгө
        // colorScheme - Өнгөний схем (seed color-аас үүсгэх)
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        // textTheme - Текст theme (Google Fonts Roboto ашиглах)
        textTheme: GoogleFonts.robotoTextTheme(Theme.of(context).textTheme),
        // visualDensity - Platform-аас хамаарч нягтрал тохируулах
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true, // Material Design 3 ашиглах
      ),
      // routerConfig - GoRouter тохиргоо
      routerConfig: _router,
    );
  }
}
