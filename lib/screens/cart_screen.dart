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

// CartScreen class - Сагс дэлгэц
// StatelessWidget - State байхгүй widget
class CartScreen extends StatelessWidget {
  // const constructor
  const CartScreen({super.key});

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
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                    semanticLabel: 'Хоосон сагс',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Сагсаа харахын тулд нэвтэрнэ үү',
                    style: TextStyle(fontSize: 18),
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

        if (appState.cartItems.isEmpty) {
          return Semantics(
            label: 'Сагс хоосон байна',
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                    semanticLabel: 'Хоосон сагс',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Таны сагс хоосон байна',
                    style: TextStyle(fontSize: 18),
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
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(isTablet ? 16 : 8),
                itemCount: appState.cartItems.length,
                itemBuilder: (context, index) {
                  final item = appState.cartItems[index];
                  return Semantics(
                    label:
                        '${item.product.title}, тоо хэмжээ ${item.quantity}, үнэ ${item.totalPrice.toStringAsFixed(2)} доллар',
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 8),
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
                                  imageUrl: item.product.image,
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
                                    item.product.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTablet ? 16 : 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${item.product.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTablet ? 16 : 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Тоо хэмжээ
                                  Row(
                                    children: [
                                      Semantics(
                                        button: true,
                                        label: 'Тоо хэмжээ хасах',
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                          onPressed: () {
                                            appState.updateCartQuantity(
                                              item.product.id,
                                              item.quantity - 1,
                                            );
                                          },
                                        ),
                                      ),
                                      Semantics(
                                        label: 'Тоо хэмжээ: ${item.quantity}',
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.grey.shade300,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Semantics(
                                        button: true,
                                        label: 'Тоо хэмжээ нэмэх',
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                          onPressed: () {
                                            appState.updateCartQuantity(
                                              item.product.id,
                                              item.quantity + 1,
                                            );
                                          },
                                        ),
                                      ),
                                      const Spacer(),
                                      Semantics(
                                        button: true,
                                        label: 'Сагснаас устгах',
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            _showDeleteConfirmation(
                                              context,
                                              appState,
                                              item.product.id,
                                              item.product.title,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Нийт дүн
            _buildCartSummary(context, appState, isTablet),
          ],
        );
      },
    );
  }

  Widget _buildCartSummary(
    BuildContext context,
    ApplicationState appState,
    bool isTablet,
  ) {
    return Semantics(
      label:
          'Нийт дүн: ${appState.cartTotal.toStringAsFixed(2)} доллар, ${appState.cartItemCount} бүтээгдэхүүн',
      child: Container(
        padding: EdgeInsets.all(isTablet ? 24 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(51),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Нийт тоо, дүн
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Нийт (${appState.cartItemCount} бүтээгдэхүүн):',
                        style: TextStyle(
                          fontSize: isTablet ? 16 : 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '\$${appState.cartTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: isTablet ? 28 : 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: 'Сагс цэвэрлэх',
                      child: OutlinedButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Сагс цэвэрлэх'),
                              content: const Text(
                                'Сагсыг бүхэлд нь цэвэрлэх үү?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Үгүй'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Тийм'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await appState.clearCart();
                          }
                        },
                        child: const Text('Цэвэрлэх'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Semantics(
                      button: true,
                      label: 'Захиалга өгөх',
                      child: ElevatedButton(
                        onPressed: () {
                          _showOrderConfirmation(context, appState);
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Захиалах',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ApplicationState appState,
    int productId,
    String productTitle,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Устгах уу?'),
        content: Text('"$productTitle" бүтээгдэхүүнийг сагснаас устгах уу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Үгүй'),
          ),
          TextButton(
            onPressed: () {
              appState.removeFromCart(productId);
              Navigator.pop(context);
            },
            child: const Text('Тийм', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showOrderConfirmation(BuildContext context, ApplicationState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Захиалга'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Нийт: \$${appState.cartTotal.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text('${appState.cartItemCount} бүтээгдэхүүн'),
            const SizedBox(height: 16),
            const Text('Захиалга баталгаажуулах уу?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Буцах'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.clearCart();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Захиалга амжилттай!'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Баталгаажуулах'),
          ),
        ],
      ),
    );
  }
}
