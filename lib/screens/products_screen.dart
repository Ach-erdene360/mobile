import 'package:cached_network_image/cached_network_image.dart'; // Интернэтээс зураг cache хийх
import 'package:flutter/material.dart'; // Flutter-ийн үндсэн widget-ууд
import 'package:go_router/go_router.dart'; // Named routes, deep link navigation
import 'package:provider/provider.dart'; // State management - Provider pattern

import '../app_state.dart'; // Апп-ийн глобал state
import '../models/product.dart'; // Product model class
import '../services/preferences_service.dart'; // SharedPreferences wrapper

/// ProductsScreen - Бүтээгдэхүүний жагсаалт харуулах дэлгэц
/// StatefulWidget - Өөрийн state-тэй widget (категори сонголт, grid/list горим)
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key}); // const constructor - immutable object

  @override
  State<ProductsScreen> createState() => _ProductsScreenState(); // State үүсгэх
}

/// _ProductsScreenState - ProductsScreen-ийн state класс
/// Underscore (_) prefix = private класс (зөвхөн энэ файлд харагдана)
class _ProductsScreenState extends State<ProductsScreen> {
  String? _selectedCategory; // Сонгогдсон категори (null = бүгд)
  bool _isGridView = true; // Grid эсвэл List харагдац

  // Категориудын жагсаалт (fakestoreapi.com-ийн категориуд)
  final List<String> _categories = [
    'all', // Бүгд
    'electronics', // Цахилгаан бараа
    'jewelery', // Үнэт эдлэл
    "men's clothing", // Эрэгтэй хувцас
    "women's clothing", // Эмэгтэй хувцас
  ];

  /// initState - Widget анх үүсэхэд дуудагдана
  /// SharedPreferences-ээс хадгалсан тохиргоог ачаална
  @override
  void initState() {
    super.initState(); // Эцэг классын initState дуудах (заавал)
    _isGridView = PreferencesService.isGridView; // Хадгалсан grid/list горим
    _selectedCategory =
        PreferencesService.lastViewedCategory; // Сүүлд үзсэн категори
  }

  /// build - Widget-ийг бүтээх method
  /// BuildContext = widget tree дэх байрлал, ancestor widget-үүдэд хандах боломж
  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // MEDIAQUERY - RESPONSIVE ДИЗАЙН
    // MediaQuery.of(context) - Дэлгэцний мэдээлэл авах
    // =========================================================================
    final screenWidth = MediaQuery.of(
      context,
    ).size.width; // Дэлгэцний өргөн (пиксел)
    final screenHeight = MediaQuery.of(context).size.height; // Дэлгэцний өндөр
    final isTablet = screenWidth > 600; // Таблет эсэх (600px-ээс их)
    final isLandscape = screenWidth > screenHeight; // Хэвтээ эргүүлсэн эсэх

    // Grid-ийн багана тоо - дэлгэцний хэмжээнээс хамаарч өөрчлөгдөнө
    int crossAxisCount = 2; // Default: 2 багана
    if (isTablet && isLandscape) {
      crossAxisCount = 4; // Таблет + хэвтээ = 4 багана
    } else if (isTablet || isLandscape) {
      crossAxisCount = 3; // Таблет эсвэл хэвтээ = 3 багана
    }

    // =========================================================================
    // CONSUMER - PROVIDER PATTERN
    // Consumer<ApplicationState> - ApplicationState өөрчлөгдөхөд rebuild хийнэ
    // builder callback нь (context, appState, child) авна
    // =========================================================================
    return Consumer<ApplicationState>(
      builder: (context, appState, _) {
        // _ = child parameter ашиглахгүй
        // Ачаалж байгаа бол CircularProgressIndicator харуулах
        if (appState.isLoadingProducts) {
          return Semantics(
            label: 'Бүтээгдэхүүн ачаалж байна', // Screen reader-т унших текст
            child: const Center(
              // Төвд байрлуулах
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center, // Босоо чиглэлд төвлөрүүлэх
                children: [
                  CircularProgressIndicator(), // Эргэлдэх loading indicator
                  SizedBox(height: 16), // 16px зай
                  Text('Бүтээгдэхүүнүүдийг ачааллаж байна...'),
                ],
              ),
            ),
          );
        }

        // Алдаа гарсан бол алдааны мессеж харуулах
        if (appState.productsError != null) {
          return Semantics(
            label: 'Алдаа гарлаа', // Accessibility label
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ), // Алдааны icon
                  const SizedBox(height: 16),
                  Text(
                    'Алдаа гарлаа',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall, // Theme-ээс текст стиль
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appState.productsError!,
                  ), // Алдааны мессеж (! = null биш гэдгийг баталгаажуулах)
                  const SizedBox(height: 16),
                  Semantics(
                    button: true, // Энэ бол товч гэдгийг screen reader-т хэлэх
                    label: 'Дахин оролдох товч',
                    child: ElevatedButton(
                      onPressed: () => appState.loadProducts(), // Дахин ачаалах
                      child: const Text('Дахин оролдох'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // =====================================================================
        // КАТЕГОРИОР ШҮҮХ - List.where() method
        // where() = filter функц, condition-д тохирох элементүүдийг авна
        // =====================================================================
        List<Product> filteredProducts = appState.products; // Бүх бүтээгдэхүүн
        if (_selectedCategory != null && _selectedCategory != 'all') {
          filteredProducts = appState.products
              .where((p) => p.category == _selectedCategory) // Категори тохирох
              .toList(); // Iterable -> List руу хөрвүүлэх
        }

        return Column(
          // Босоо чиглэлд байрлуулах
          children: [
            // Категори dropdown болон grid/list toggle
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ), // Хэвтээ, босоо padding
              child: Row(
                // Хэвтээ чиглэлд байрлуулах
                children: [
                  // DropdownButton - Унждаг цэс
                  Expanded(
                    // Үлдсэн зайг бүгдийг эзлэх
                    child: Semantics(
                      label: 'Категори сонгох',
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          // Container-ийн загвар
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ), // Хүрээ
                          borderRadius: BorderRadius.circular(8), // Дугуй булан
                        ),
                        // DropdownButtonHideUnderline - Доод зураасыг нуух
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            // String төрлийн dropdown
                            value:
                                _selectedCategory ??
                                'all', // Одоогийн утга (?? = null бол 'all')
                            isExpanded: true, // Бүх өргөнийг эзлэх
                            hint: const Text(
                              'Бүх категори',
                            ), // Placeholder текст
                            // items - Dropdown-ийн сонголтууд
                            items: _categories.map((category) {
                              // map = transform функц
                              return DropdownMenuItem<String>(
                                value: category, // Сонгоход буцаах утга
                                child: Text(
                                  _getCategoryName(category),
                                ), // Харуулах текст
                              );
                            }).toList(),
                            // onChanged - Сонголт өөрчлөгдөхөд дуудагдана
                            onChanged: (value) {
                              setState(() {
                                // State өөрчилж rebuild хийх
                                _selectedCategory = value;
                              });
                              if (value != null) {
                                PreferencesService.setLastViewedCategory(
                                  value,
                                ); // SharedPreferences-д хадгалах
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // 8px зай
                  // Grid/List toggle товч
                  Semantics(
                    label: _isGridView ? 'Жагсаалт харах' : 'Grid харах',
                    button: true,
                    child: IconButton(
                      icon: Icon(
                        _isGridView ? Icons.list : Icons.grid_view,
                      ), // Conditional icon
                      onPressed: () {
                        setState(() {
                          _isGridView =
                              !_isGridView; // Toggle (true -> false, false -> true)
                        });
                        PreferencesService.setGridView(_isGridView); // Хадгалах
                      },
                      tooltip: _isGridView
                          ? 'Жагсаалт'
                          : 'Grid', // Дээр нь дарахад гарах текст
                    ),
                  ),
                ],
              ),
            ),

            // Бүтээгдэхүүний тоо харуулах
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  Text(
                    '${filteredProducts.length} бүтээгдэхүүн', // String interpolation
                    style: TextStyle(
                      color: Colors.grey[600], // Саарал өнгө (600 = intensity)
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // ===================================================================
            // EXPANDED + REFRESHINDICATOR
            // Expanded - Үлдсэн бүх зайг эзлэх
            // RefreshIndicator - Pull to refresh (доош татаж refresh хийх)
            // ===================================================================
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => appState.loadProducts(), // Future буцаах функц
                // Тернар оператор: condition ? true : false
                child: _isGridView
                    ? _buildGridView(
                        // Grid харагдац
                        filteredProducts,
                        crossAxisCount,
                        appState,
                      )
                    : _buildListView(
                        filteredProducts,
                        appState,
                      ), // List харагдац
              ),
            ),
          ],
        );
      },
    );
  }

  /// Категорийн нэрийг Монгол хэл рүү хөрвүүлэх
  /// switch statement - олон condition шалгах
  String _getCategoryName(String category) {
    switch (category) {
      case 'all':
        return 'Бүгд';
      case 'electronics':
        return 'Цахилгаан бараа';
      case 'jewelery':
        return 'Үнэт эдлэл';
      case "men's clothing":
        return 'Эрэгтэй хувцас';
      case "women's clothing":
        return 'Эмэгтэй хувцас';
      default: // Дээрхээс өөр бол
        return category;
    }
  }

  /// ==========================================================================
  /// GRIDVIEW.BUILDER - LAZY LOADING GRID
  /// builder = зөвхөн дэлгэцэнд харагдах элементүүдийг л бүтээнэ
  /// Санах ой хэмнэнэ, их өгөгдөлд тохиромжтой
  /// ==========================================================================
  Widget _buildGridView(
    List<Product> products,
    int crossAxisCount,
    ApplicationState appState,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.all(8), // Бүх талд 8px padding
      // SliverGridDelegateWithFixedCrossAxisCount - Grid-ийн тохиргоо
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount, // Баганы тоо
        childAspectRatio: 0.65, // Өргөн / Өндөр харьцаа (0.65 = өндөр)
        crossAxisSpacing: 8, // Хэвтээ зай
        mainAxisSpacing: 8, // Босоо зай
      ),
      itemCount: products.length, // Нийт элементийн тоо
      // itemBuilder - Элемент бүрийг бүтээх функц
      itemBuilder: (context, index) {
        final product = products[index]; // index дэх бүтээгдэхүүн
        return ProductCard(product: product); // ProductCard widget буцаах
      },
    );
  }

  /// ==========================================================================
  /// LISTVIEW.BUILDER - LAZY LOADING LIST
  /// GridView.builder-тэй ижил зарчим
  /// ==========================================================================
  Widget _buildListView(List<Product> products, ApplicationState appState) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(product: product);
      },
    );
  }
}

/// ============================================================================
/// PRODUCTCARD - GRID ДАХЬ БҮТЭЭГДЭХҮҮНИЙ КАРТ
/// StatelessWidget - State байхгүй, зөвхөн UI харуулна
/// ============================================================================
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
  }); // required = заавал өгөх

  final Product product; // final = утга нэг л удаа өгөгдөнө (immutable)

  @override
  Widget build(BuildContext context) {
    return Consumer<ApplicationState>(
      // State сонсох
      builder: (context, appState, _) {
        final isFavorite = appState.isFavorite(
          product.id,
        ); // Дуртай эсэхийг шалгах

        return Semantics(
          // Screen reader-т унших текст
          label:
              '${product.title}, үнэ ${product.price} доллар, үнэлгээ ${product.rating.rate}',
          button: true, // Энэ бол товч
          // ===================================================================
          // CARD - MATERIAL DESIGN КАРТ
          // clipBehavior: Clip.antiAlias - Зургийг булангаар таслах
          // (antiAlias = гөлгөр ирмэг)
          // ===================================================================
          child: Card(
            clipBehavior: Clip.antiAlias,
            // =================================================================
            // INKWELL - RIPPLE EFFECT (ДОЛГИОН ЭФФЕКТ)
            // Хэрэглэгч дарахад Material Design долгион үзүүлнэ
            // GestureDetector-ээс ялгаа: визуал feedback өгдөг
            // onTap - Нэг удаа дарах
            // onDoubleTap - Хоёр удаа дарах
            // onLongPress - Удаан дарах
            // =================================================================
            child: InkWell(
              onTap: () {
                // ==============================================================
                // GOROUTER NAVIGATION
                // context.push() - Navigation stack-д шинэ page нэмэх
                // context.go() - Stack арилгаад шинэ page-руу очих
                // '/product/${product.id}' - Deep link URL (main.dart дээр route тодорхойлогдсон)
                // ==============================================================
                context.push('/product/${product.id}');
              },
              child: Column(
                // Босоо чиглэлд байрлуулах
                crossAxisAlignment:
                    CrossAxisAlignment.start, // Зүүн талд зэрэгцүүлэх
                children: [
                  // ===========================================================
                  // EXPANDED + FLEX
                  // Expanded = үлдсэн зайг эзлэх
                  // flex: 3 = нийт зайны 3 хэсгийг эзлэх (3/(3+2) = 60%)
                  // ===========================================================
                  Expanded(
                    flex: 3, // Зурагт 60%
                    // =========================================================
                    // STACK - WIDGET ДАВХАРЛАХ
                    // children нь бие биенийхээ дээр давхарлагдана
                    // Эхний child = хамгийн доор, сүүлийнх = хамгийн дээр
                    // =========================================================
                    child: Stack(
                      children: [
                        // Зураг (доор)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            // =================================================
                            // CACHEDNETWORKIMAGE - ЗУРАГ CACHE ХИЙХ
                            // Интернэтээс зураг татаж local-д хадгална
                            // Дахин татахгүй = хурдан + data хэмнэнэ
                            // =================================================
                            child: CachedNetworkImage(
                              imageUrl: product.image, // Зургийн URL
                              fit: BoxFit
                                  .contain, // Харьцаа хадгалах, бүтнээр багтах
                              // placeholder - Ачаалж байхад харуулах widget
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              // errorWidget - Алдаа гарахад харуулах widget
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                        ),
                        // =====================================================
                        // POSITIONED - STACK ДОТОР БАЙРЛАЛ ЗААХ
                        // top, bottom, left, right - пикселээр байрлал
                        // Энд: баруун дээд буланд
                        // =====================================================
                        Positioned(
                          top: 4, // Дээрээс 4px
                          right: 4, // Баруунаас 4px
                          child: Semantics(
                            label: isFavorite
                                ? 'Дуртайгаас хасах'
                                : 'Дуртайд нэмэх',
                            button: true,
                            child: IconButton(
                              icon: Icon(
                                // Conditional icon - isFavorite-аас хамаарч өөрчлөгдөнө
                                isFavorite
                                    ? Icons
                                          .favorite // Дүүрэн зүрх
                                    : Icons.favorite_border, // Хоосон зүрх
                                color: isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: () async {
                                // async = Promise буцаана
                                // Нэвтрээгүй бол SnackBar харуулах
                                if (!appState.loggedIn) {
                                  // ==========================================
                                  // SCAFFOLDMESSENGER - SNACKBAR ХАРУУЛАХ
                                  // Дэлгэцний доод талд түр мессеж харуулна
                                  // ==========================================
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Нэвтэрч орно уу'),
                                    ),
                                  );
                                  return; // Функцээс гарах
                                }
                                await appState.toggleFavorite(
                                  product.id,
                                ); // Firebase дээр хадгалах
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Мэдээллийн хэсэг (40%)
                  Expanded(
                    flex: 2, // 40%
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Бүтээгдэхүүний нэр
                          Text(
                            product.title,
                            maxLines: 2, // Хамгийн ихдээ 2 мөр
                            overflow:
                                TextOverflow.ellipsis, // Урт бол "..." харуулах
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold, // Тод үсэг
                            ),
                          ),
                          const Spacer(), // Үлдсэн зайг эзлэх (flexible space)
                          // Үнэлгээ
                          Row(
                            children: [
                              Icon(
                                Icons.star, // Од icon
                                size: 14,
                                color: Colors.amber[700], // Алтан өнгө
                                semanticLabel: 'Үнэлгээ', // Screen reader-т
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${product.rating.rate}', // String interpolation
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${product.rating.count})', // Үнэлгээний тоо
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Үнэ
                          Text(
                            '\$${product.price.toStringAsFixed(2)}', // 2 орон нарийвчлалтай
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(
                                context,
                              ).primaryColor, // Theme-ийн үндсэн өнгө
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ============================================================================
/// PRODUCTLISTITEM - LIST ДАХЬ БҮТЭЭГДЭХҮҮН
/// ============================================================================
class ProductListItem extends StatelessWidget {
  const ProductListItem({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Consumer<ApplicationState>(
      builder: (context, appState, _) {
        final isFavorite = appState.isFavorite(product.id);

        return Semantics(
          label:
              '${product.title}, үнэ ${product.price} доллар, үнэлгээ ${product.rating.rate}',
          button: true,
          child: Card(
            margin: const EdgeInsets.only(bottom: 8), // Зөвхөн доод талд margin
            // ===================================================================
            // INKWELL - RIPPLE EFFECT
            // Card дотор InkWell ашиглах нь Material Design стандарт
            // ===================================================================
            child: InkWell(
              onTap: () {
                context.push('/product/${product.id}'); // Navigation
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  // Хэвтээ чиглэлд байрлуулах
                  children: [
                    // ===========================================================
                    // CLIPRRECT - БУЛАНТАЙ CLIP
                    // borderRadius - Булангийн радиус (пиксел)
                    // Child widget-ийг булантай болгоно
                    // ===========================================================
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8), // 8px радиус
                      child: Container(
                        width: 80, // Тогтмол өргөн
                        height: 80, // Тогтмол өндөр
                        color: Colors.white, // Арын өнгө
                        child: CachedNetworkImage(
                          imageUrl: product.image,
                          fit: BoxFit.contain, // Зургийг бүтнээр багтаах
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Expanded - Үлдсэн хэвтээ зайг бүгдийг эзлэх
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis, // Урт бол "..."
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                size: 16,
                                color: Colors.amber[700],
                                semanticLabel: 'Үнэлгээ',
                              ),
                              const SizedBox(width: 4),
                              Text('${product.rating.rate}'),
                              const SizedBox(width: 4),
                              Text(
                                '(${product.rating.count})',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Товчлуурууд (баруун талд)
                    Column(
                      children: [
                        // Дуртай товч
                        Semantics(
                          label: isFavorite
                              ? 'Дуртайгаас хасах'
                              : 'Дуртайд нэмэх',
                          button: true,
                          child: IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite ? Colors.red : Colors.grey,
                            ),
                            onPressed: () async {
                              if (!appState.loggedIn) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Нэвтэрч орно уу'),
                                  ),
                                );
                                return;
                              }
                              await appState.toggleFavorite(product.id);
                            },
                          ),
                        ),
                        // Сагсанд нэмэх товч
                        Semantics(
                          label: 'Сагсанд нэмэх',
                          button: true,
                          child: IconButton(
                            icon: const Icon(Icons.add_shopping_cart),
                            onPressed: () async {
                              if (!appState.loggedIn) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Нэвтэрч орно уу'),
                                  ),
                                );
                                return;
                              }
                              await appState.addToCart(
                                product,
                              ); // Firebase-д хадгалах
                              // ===============================================
                              // CONTEXT.MOUNTED - WIDGET БАЙГАА ЭСЭХ
                              // async функц дуусахад widget unmount болсон байж болно
                              // context.mounted шалгаж BuildContext хүчинтэй эсэхийг мэдэх
                              // ===============================================
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Сагсанд нэмэгдлээ'),
                                    duration: Duration(
                                      seconds: 1,
                                    ), // 1 секунд харуулах
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
