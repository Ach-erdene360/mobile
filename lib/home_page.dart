// Flutter Material Design - UI widget-ууд
import 'package:flutter/material.dart';

// Provider - State management
import 'package:provider/provider.dart';
// Апп-ийн глобал state
import 'app_state.dart';
// Сагс дэлгэц
import 'screens/cart_screen.dart';
// Дуртай бүтээгдэхүн дэлгэц
import 'screens/favorites_screen.dart';
// Бүтээгдэхүн дэлгэц
import 'screens/products_screen.dart';
// Профайл дэлгэц
import 'screens/profile_screen.dart';

// HomePage class - Үндсэн дэлгэц (Tab navigation)
// StatelessWidget - State байхгүй widget
class HomePage extends StatelessWidget {
  // const constructor
  const HomePage({super.key});

  // build method - Widget tree бүтээх
  @override
  Widget build(BuildContext context) {
    // MediaQuery - Дэлгэцний хэмжээ авах
    final screenWidth = MediaQuery.of(context).size.width;
    // Таблет эсэх (600px-ээс их)
    final isTablet = screenWidth > 600;

    // DefaultTabController - Tab navigation удирдах
    return DefaultTabController(
      length: 4, // 4 таб (Бүтээгдэхүн, Сагс, Дуртай, Профайл)
      // Consumer - ApplicationState өөрчлөлтийг сонсох
      child: Consumer<ApplicationState>(
        builder: (context, appState, _) {
          // Scaffold - Material Design дэлгэцний бүтэц
          return Scaffold(
            // AppBar - Дээд хэсгийн баар
            appBar: AppBar(
              // Title - Гарчиг
              title: Semantics(
                header: true, // Screen reader-т header гэж мэдэгдэх
                child: Text(
                  'Shopping App', // Апп-ийн нэр
                  style: TextStyle(
                    fontSize: isTablet ? 24 : 20, // Таблет дээр том
                    fontWeight: FontWeight.bold, // Тод үсэг
                  ),
                ),
              ),
              elevation: 0, // Сүүдэр байхгүй
              centerTitle: false, // Гарчиг зүүн талд
              // actions - AppBar-ийн баруун талын товчлуурууд
              actions: [
                // Нэвтэрсэн бол сагс товч харуулах
                if (appState.loggedIn)
                  Semantics(
                    button: true, // Screen reader-т товч гэж мэдэгдэх
                    label: 'Сагс, ${appState.cartItemCount} бүтээгдэхүүн', // Accessibility label
                    // Stack - Widget-ууд давхарлах
                    child: Stack(
                      children: [
                        // Сагс icon товч
                        IconButton(
                          icon: const Icon(Icons.shopping_cart), // Сагс icon
                          onPressed: () {
                            // Сагс таб руу шилжих (index 1)
                            DefaultTabController.of(context).animateTo(1);
                          },
                          tooltip: 'Сагс', // Дээр нь дарахад гарах текст
                        ),
                        // Сагсан дахь бүтээгдэхүний тоо (badge)
                        if (appState.cartItemCount > 0)
                          // Positioned - Stack дотор байрлал заах
                          Positioned(
                            right: 4, // Баруунаас 4px
                            top: 4, // Дээрээс 4px
                            child: Container(
                              padding: const EdgeInsets.all(4), // Бүх талд 4px padding
                              decoration: const BoxDecoration(
                                color: Colors.red, // Улаан өнгө
                                shape: BoxShape.circle, // Дугуй хэлбэр
                              ),
                              // Тоо харуулах текст
                              child: Text(
                                '${appState.cartItemCount}', // Сагсан дахь тоо
                                style: const TextStyle(
                                  color: Colors.white, // Цагаан өнгө
                                  fontSize: 10, // Жижиг үсэг
                                  fontWeight: FontWeight.bold, // Тод үсэг
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),

            // body - Дэлгэцний гол хэсэг
            body: const TabBarView(
              // children - Таб бүрийн дэлгэц
              children: [
                ProductsScreen(), // Бүтээгдэхүн дэлгэц (index 0)
                CartScreen(), // Сагс дэлгэц (index 1)
                FavoritesScreen(), // Дуртай дэлгэц (index 2)
                ProfileScreen(), // Профайл дэлгэц (index 3)
              ],
            ),
            // bottomNavigationBar - Доод талын navigation
            bottomNavigationBar: Container(
              // decoration - Загвар тохиргоо
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor, // Theme-ийн үндсэн өнгө
                boxShadow: [
                  // Сүүдэр
                  BoxShadow(
                    color: Colors.black.withAlpha(26), // Хар өнгө (10% opacity)
                    blurRadius: 8, // Бүдгэрлэлт
                    offset: const Offset(0, -2), // Дээш 2px шилжих
                  ),
                ],
              ),
              // SafeArea - System UI-аас зайлсхийх
              child: SafeArea(
                // TabBar - Таб navigation
                child: TabBar(
                  labelColor: Colors.white, // Сонгогдсон табын өнгө
                  unselectedLabelColor: Colors.white70, // Сонгогдоогүй табын өнгө
                  indicatorColor: Colors.white, // Индикаторын өнгө
                  indicatorWeight: 3, // Индикаторын зузаан
                  // labelStyle - Сонгогдсон табын текст стиль
                  labelStyle: TextStyle(
                    fontSize: isTablet ? 14 : 12, // Таблет дээр том
                    fontWeight: FontWeight.w500, // Дунд жин
                  ),
                  // tabs - Таб-уудын жагсаалт
                  tabs: [
                    // Бүтээгдэхүн таб
                    Semantics(
                      button: true, // Screen reader-т товч гэж мэдэгдэх
                      label: 'Бүтээгдэхүн таб', // Accessibility label
                      child: const Tab(
                        icon: Icon(Icons.home), // Гэрийн icon
                        text: 'Бүтээгдэхүүн', // Табын текст
                      ),
                    ),
                    // Сагс таб
                    Semantics(
                      button: true,
                      label: 'Сагс таб, ${appState.cartItemCount} бүтээгдэхүүн',
                      child: Tab(
                        // Badge - Тоо харуулах
                        icon: Badge(
                          isLabelVisible: appState.cartItemCount > 0, // 0-ээс их бол харуулах
                          label: Text('${appState.cartItemCount}'), // Тоо
                          child: const Icon(Icons.shopping_cart), // Сагс icon
                        ),
                        text: 'Сагс', // Табын текст
                      ),
                    ),
                    // Дуртай таб
                    Semantics(
                      button: true,
                      label:
                          'Дуртай таб, ${appState.favoriteIds.length} бүтээгдэхүүн',
                      child: Tab(
                        // Badge - Тоо харуулах
                        icon: Badge(
                          isLabelVisible: appState.favoriteIds.isNotEmpty, // Хоосон биш бол харуулах
                          label: Text('${appState.favoriteIds.length}'), // Тоо
                          child: const Icon(Icons.favorite), // Зүрх icon
                        ),
                        text: 'Дуртай', // Табын текст
                      ),
                    ),
                    // Профайл таб
                    Semantics(
                      button: true,
                      label: 'Профайл таб',
                      child: const Tab(
                        icon: Icon(Icons.person), // Хүний icon
                        text: 'Профайл', // Табын текст
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
