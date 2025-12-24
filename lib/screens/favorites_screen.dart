// CachedNetworkImage - Интернэтээс зураг cache хийх
import 'package:cached_network_image/cached_network_image.dart';
// Flutter Material Design
import 'package:flutter/material.dart';
// GoRouter - Navigation
import 'package:go_router/go_router.dart';
// Provider - State management
import 'package:provider/provider.dart';

// Апп-ийн глобал state
import '../app_state.dart';

// FavoritesScreen class - Дуртай бүтээгдэхүн дэлгэц
// StatelessWidget - State байхгүй widget
class FavoritesScreen extends StatelessWidget {
  // const constructor
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // MediaQuery ашиглан responsive дизайн
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;

    return Consumer<ApplicationState>(
      builder: (context, appState, _) {
        if (!appState.loggedIn) {
          return Semantics(
            label: 'Нэвтрэх шаардлагатай',
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                    semanticLabel: 'Дуртай бүтээгдэхүүн хоосон',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Дуртай бүтээгдэхүүнүүдээ харахын тулд нэвтэрнэ үү',
                    style: TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    button: true,
                    label: 'Нэвтрэх товч',
                    child: ElevatedButton(
                      onPressed: () => context.push('/sign-in'),
                      child: const Text('Нэвтрэх'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final favorites = appState.favoriteProducts;

        if (favorites.isEmpty) {
          return Semantics(
            label: 'Дуртай бүтээгдэхүүн байхгүй',
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                    semanticLabel: 'Дуртай бүтээгдэхүүн хоосон',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Дуртай бүтээгдэхүүн байхгүй байна',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Зүрхэн дээр дарж дуртай бүтээгдэхүүнээ нэмээрэй',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    button: true,
                    label: 'Бүтээгдэхүүн үзэх',
                    child: ElevatedButton(
                      onPressed: () {
                        DefaultTabController.of(context).animateTo(0);
                      },
                      child: const Text('Бүтээгдэхүүн үзэх'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            // Дуртай бүтээгдэхүүний тоо
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Icons.favorite,
                    color: Colors.red[400],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${favorites.length} дуртай бүтээгдэхүүн',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: 'Бүгдийг сагсанд нэмэх',
                    child: TextButton.icon(
                      onPressed: () async {
                        for (final product in favorites) {
                          await appState.addToCart(product);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${favorites.length} бүтээгдэхүүн сагсанд нэмэгдлээ',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: const Text('Бүгдийг сагсанд'),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Жагсаалт
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(isTablet ? 16 : 8),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final product = favorites[index];
                  return Semantics(
                    label:
                        '${product.title}, үнэ ${product.price} доллар, үнэлгээ ${product.rating.rate}',
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () => context.push('/product/${product.id}'),
                        child: Padding(
                          padding: EdgeInsets.all(isTablet ? 12 : 8),
                          child: Row(
                            children: [
                              // Зураг
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: isTablet ? 100 : 80,
                                  height: isTablet ? 100 : 80,
                                  color: Colors.white,
                                  child: CachedNetworkImage(
                                    imageUrl: product.image,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              SizedBox(width: isTablet ? 16 : 12),
                              // Мэдээлэл
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: isTablet ? 16 : 14,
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
                                        fontSize: isTablet ? 18 : 16,
                                        color: Theme.of(context).primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Semantics(
                                    button: true,
                                    label: 'Дуртайгаас хасах',
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.favorite,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        _showRemoveConfirmation(
                                          context,
                                          appState,
                                          product.id,
                                          product.title,
                                        );
                                      },
                                    ),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: 'Сагсанд нэмэх',
                                    child: IconButton(
                                      icon: const Icon(Icons.add_shopping_cart),
                                      onPressed: () async {
                                        await appState.addToCart(product);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text('Сагсанд нэмэгдлээ'),
                                              duration: Duration(seconds: 1),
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
              ),
            ),
          ],
        );
      },
    );
  }

  void _showRemoveConfirmation(
    BuildContext context,
    ApplicationState appState,
    int productId,
    String productTitle,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Хасах уу?'),
        content: Text('"$productTitle" бүтээгдэхүүнийг дуртайгаас хасах уу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Үгүй'),
          ),
          TextButton(
            onPressed: () {
              appState.toggleFavorite(productId);
              Navigator.pop(context);
            },
            child: const Text('Тийм', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
