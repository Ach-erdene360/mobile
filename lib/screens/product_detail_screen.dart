import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../models/comment.dart';
import '../models/product.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _commentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Сэтгэгдлүүдийг сонсож эхлэх
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApplicationState>().listenToProductComments(
        widget.productId,
      );
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // MediaQuery ашиглан responsive дизайн
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    final isLandscape = screenWidth > screenHeight;

    return Consumer<ApplicationState>(
      builder: (context, appState, _) {
        final product = appState.products.firstWhere(
          (p) => p.id == widget.productId,
          orElse: () => appState.products.first,
        );
        final isFavorite = appState.isFavorite(product.id);
        final comments = appState.getProductComments(product.id);

        return Scaffold(
          appBar: AppBar(
            title: Semantics(
              header: true,
              child: const Text('Бүтээгдэхүүний дэлгэрэнгүй'),
            ),
            actions: [
              Semantics(
                button: true,
                label: isFavorite ? 'Дуртайгаас хасах' : 'Дуртайд нэмэх',
                child: IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : null,
                  ),
                  onPressed: () async {
                    if (!appState.loggedIn) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Нэвтэрч орно уу')),
                      );
                      return;
                    }
                    await appState.toggleFavorite(product.id);
                  },
                ),
              ),
              Semantics(
                button: true,
                label: 'Хуваалцах',
                child: IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Хуваалцах функц')),
                    );
                  },
                ),
              ),
            ],
          ),
          body: isLandscape && isTablet
              ? _buildLandscapeLayout(context, appState, product, comments)
              : _buildPortraitLayout(
                  context,
                  appState,
                  product,
                  comments,
                  isTablet,
                ),
          bottomNavigationBar: _buildBottomBar(context, appState, product),
        );
      },
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    ApplicationState appState,
    Product product,
    List<Comment> comments,
    bool isTablet,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Бүтээгдэхүүний зураг
          _buildProductImage(product, isTablet ? 400 : 300),
          Padding(
            padding: EdgeInsets.all(isTablet ? 24.0 : 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductInfo(context, product, isTablet),
                const SizedBox(height: 24),
                _buildDescription(context, product),
                const SizedBox(height: 32),
                _buildCommentsSection(context, appState, product, comments),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    ApplicationState appState,
    Product product,
    List<Comment> comments,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Зүүн тал - зураг
        Expanded(flex: 1, child: _buildProductImage(product, double.infinity)),
        // Баруун тал - мэдээлэл
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductInfo(context, product, true),
                const SizedBox(height: 24),
                _buildDescription(context, product),
                const SizedBox(height: 32),
                _buildCommentsSection(context, appState, product, comments),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductImage(Product product, double height) {
    return Semantics(
      image: true,
      label: '${product.title} зураг',
      child: Container(
        height: height,
        width: double.infinity,
        color: Colors.white,
        child: Hero(
          tag: 'product-${product.id}',
          child: CachedNetworkImage(
            imageUrl: product.image,
            fit: BoxFit.contain,
            placeholder: (context, url) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (context, url, error) =>
                const Icon(Icons.error, size: 64),
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(
    BuildContext context,
    Product product,
    bool isTablet,
  ) {
    return Semantics(
      label:
          '${product.title}, категори ${product.category}, үнэ ${product.price} доллар, үнэлгээ ${product.rating.rate}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Категори
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withAlpha(26),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              product.category.toUpperCase(),
              style: TextStyle(
                fontSize: isTablet ? 14 : 12,
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Нэр
          Text(
            product.title,
            style: TextStyle(
              fontSize: isTablet ? 24 : 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Үнэлгээ
          Row(
            children: [
              ...List.generate(5, (index) {
                return Icon(
                  index < product.rating.rate.floor()
                      ? Icons.star
                      : index < product.rating.rate
                      ? Icons.star_half
                      : Icons.star_border,
                  color: Colors.amber[700],
                  size: isTablet ? 24 : 20,
                  semanticLabel: 'Одны үнэлгээ',
                );
              }),
              const SizedBox(width: 8),
              Text(
                '${product.rating.rate}',
                style: TextStyle(
                  fontSize: isTablet ? 18 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' (${product.rating.count} үнэлгээ)',
                style: TextStyle(
                  fontSize: isTablet ? 16 : 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Үнэ
          Row(
            children: [
              Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: isTablet ? 32 : 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Нөөцөнд байгаа',
                  style: TextStyle(
                    color: Colors.green[800],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context, Product product) {
    return Semantics(
      label: 'Бүтээгдэхүүний тайлбар',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Тайлбар',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            product.description,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsSection(
    BuildContext context,
    ApplicationState appState,
    Product product,
    List<Comment> comments,
  ) {
    return Semantics(
      label: 'Сэтгэгдлүүд хэсэг',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.comment),
              const SizedBox(width: 8),
              Text(
                'Сэтгэгдлүүд (${comments.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Сэтгэгдэл бичих хэсэг
          if (appState.loggedIn) ...[
            _buildCommentInput(appState, product),
            const SizedBox(height: 16),
          ] else ...[
            Semantics(
              label: 'Сэтгэгдэл бичихийн тулд нэвтрэх шаардлагатай',
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('Сэтгэгдэл бичихийн тулд нэвтэрнэ үү'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Сэтгэгдлүүдийн жагсаалт
          _buildCommentsList(comments, appState, product.id),
        ],
      ),
    );
  }

  Widget _buildCommentInput(ApplicationState appState, Product product) {
    return Semantics(
      label: 'Сэтгэгдэл бичих хэсэг',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${appState.userName ?? "Та"} сэтгэгдэл бичих:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _commentController,
                    decoration: InputDecoration(
                      hintText: 'Сэтгэгдэл бичих...',
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Сэтгэгдэл бичнэ үү';
                      }
                      if (value.trim().length < 3) {
                        return 'Хэт богино байна';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Сэтгэгдэл илгээх',
                  child: IconButton(
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    onPressed: _isSubmitting
                        ? null
                        : () async {
                            if (_formKey.currentState!.validate()) {
                              setState(() {
                                _isSubmitting = true;
                              });
                              try {
                                await appState.addComment(
                                  product.id,
                                  _commentController.text.trim(),
                                );
                                _commentController.clear();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Сэтгэгдэл нэмэгдлээ'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Алдаа: $e')),
                                  );
                                }
                              } finally {
                                if (mounted) {
                                  setState(() {
                                    _isSubmitting = false;
                                  });
                                }
                              }
                            }
                          },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentsList(
    List<Comment> comments,
    ApplicationState appState,
    int productId,
  ) {
    if (comments.isEmpty) {
      return Semantics(
        label: 'Сэтгэгдэл байхгүй',
        child: Container(
          padding: const EdgeInsets.all(32),
          child: const Center(
            child: Column(
              children: [
                Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text(
                  'Одоогоор сэтгэгдэл байхгүй байна',
                  style: TextStyle(color: Colors.grey),
                ),
                SizedBox(height: 4),
                Text(
                  'Эхний сэтгэгдэл бичээрэй!',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: comments.length,
      itemBuilder: (context, index) {
        final comment = comments[index];
        final isMyComment = comment.userId == appState.userId;

        return Semantics(
          label:
              '${comment.userName} сэтгэгдэл: ${comment.text}, ${_formatDate(comment.timestamp)}',
          child: Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: isMyComment ? Colors.blue[50] : null,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: isMyComment
                            ? Theme.of(context).primaryColor
                            : Colors.grey[400],
                        child: Text(
                          comment.userName.isNotEmpty
                              ? comment.userName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  comment.userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (isMyComment) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Та',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            Text(
                              _formatDate(comment.timestamp),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isMyComment)
                        Semantics(
                          button: true,
                          label: 'Сэтгэгдэл устгах',
                          child: IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Устгах уу?'),
                                  content: const Text(
                                    'Энэ сэтгэгдлийг устгах уу?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Үгүй'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Тийм'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await appState.deleteComment(
                                  productId,
                                  comment.id,
                                );
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(comment.text),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    ApplicationState appState,
    Product product,
  ) {
    return Semantics(
      label: 'Сагсанд нэмэх хэсэг',
      child: Container(
        padding: const EdgeInsets.all(16),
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
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Үнэ:', style: TextStyle(color: Colors.grey)),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'Сагсанд нэмэх',
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (!appState.loggedIn) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Нэвтэрч орно уу')),
                        );
                        return;
                      }
                      await appState.addToCart(product);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Row(
                              children: [
                                Icon(Icons.check, color: Colors.white),
                                SizedBox(width: 8),
                                Text('Сагсанд нэмэгдлээ'),
                              ],
                            ),
                            duration: Duration(seconds: 1),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Сагсанд нэмэх'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} өдрийн өмнө';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} цагийн өмнө';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} минутын өмнө';
    } else {
      return 'Дөнгөж сая';
    }
  }
}
