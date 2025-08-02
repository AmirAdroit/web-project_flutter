import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:shop_app/widgets/custom_search_delegate.dart';
import '../models/cart_model.dart';
import '../models/product_detail_model.dart';
import '../models/product_review_model.dart';
import '../models/user_model.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../services/api_services.dart';

class ProductDetailPage extends StatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  late Future<ProductDetail> _productDetailFuture;
  late Future<List<ProductReviewModel>> _reviewsFuture;
  final ApiService _apiService = ApiService();
  bool _isUpdatingCart = false;
  Map<String, String> _selectedAttributes = {};
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _productDetailFuture = _apiService.getProductDetails(widget.productId);
    _loadReviews();
    // لود کردن اطلاعات کاربر اگر از قبل وجود نداشت
    if (Provider.of<UserProvider>(context, listen: false).user == null) {
      Provider.of<UserProvider>(context, listen: false).fetchUser();
    }
  }

  void _loadReviews() {
    setState(() {
      _reviewsFuture = _apiService.getReviews(widget.productId);
    });
  }

  String _formatPrice(String price) {
    try {
      return NumberFormat('#,###').format(double.parse(price));
    } catch (e) {
      return price;
    }
  }

  Map<String, List<AttributeDetail>> _groupAttributes(
    List<AttributeDetail> attributes,
  ) {
    final map = <String, List<AttributeDetail>>{};
    for (var attr in attributes) {
      (map[attr.attributeType.name] ??= []).add(attr);
    }
    return map;
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder:
            (_, __, ___) => GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Scaffold(
                backgroundColor: Colors.black.withOpacity(0.9),
                body: Center(
                  child: Image.network(imageUrl, fit: BoxFit.contain),
                ),
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Image.asset('assets/icons/search.png', width: 20, height: 20),
            onPressed:
                () => showSearch(
                  context: context,
                  delegate: CustomSearchDelegate(),
                ),
          ),
          actions: [
            IconButton(
              icon: Image.asset('assets/icons/back.png', width: 20, height: 20),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          automaticallyImplyLeading: false,
        ),
        body: FutureBuilder<ProductDetail>(
          future: _productDetailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('خطا: ${snapshot.error}'));
            }
            if (snapshot.hasData) {
              final product = snapshot.data!;
              if (_selectedAttributes.isEmpty &&
                  product.attributes.isNotEmpty) {
                final grouped = _groupAttributes(product.attributes);
                for (var entry in grouped.entries) {
                  if (entry.value.isNotEmpty) {
                    _selectedAttributes[entry.key] =
                        entry.value.first.attributeValue;
                  }
                }
              }
              return _buildProductView(context, product);
            }
            return const Center(child: Text('محصولی یافت نشد.'));
          },
        ),
      ),
    );
  }

  Widget _buildProductView(BuildContext context, ProductDetail product) {
    Widget buildIndicator() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        product.images.length,
        (index) => Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color:
                _currentPageIndex == index
                    ? Colors.blueGrey
                    : Colors.grey.shade400,
          ),
        ),
      ),
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: PageView.builder(
                          itemCount:
                              product.images.isNotEmpty
                                  ? product.images.length
                                  : 1,
                          onPageChanged:
                              (index) =>
                                  setState(() => _currentPageIndex = index),
                          itemBuilder: (context, index) {
                            if (product.images.isEmpty)
                              return Image.asset(
                                'assets/icons/placeholder.png',
                                scale: 4,
                                color: Colors.grey,
                              );
                            final image = product.images.elementAt(index);
                            return GestureDetector(
                              onTap:
                                  () => _showFullScreenImage(
                                    context,
                                    image.imageUrl,
                                  ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Image.network(
                                  image.imageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder:
                                      (_, __, ___) => Image.asset(
                                        'assets/icons/nothingfound.png',
                                        width: 100,
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (product.isOnSale && product.discountPercentage != null)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${product.discountPercentage}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (product.images.length > 1) buildIndicator(),
                const SizedBox(height: 24),
                Text(
                  product.category.name,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Divider(height: 1, color: Colors.grey.shade300),
                ),
                _buildAllAttributes(product.attributes),
                if (product.attributes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(height: 1, color: Colors.grey.shade300),
                  ),
                const Text(
                  'توضیحات:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.7,
                    color: Colors.black54,
                  ),
                ),
                const Divider(height: 48),
                _buildReviewsSection(product.id),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        _buildBottomBar(context, product),
      ],
    );
  }

  Widget _buildAllAttributes(List<AttributeDetail> attributes) {
    if (attributes.isEmpty) return const SizedBox.shrink();
    final groupedAttributes = _groupAttributes(attributes);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          groupedAttributes.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key}:',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12.0,
                    runSpacing: 12.0,
                    children:
                        entry.value.map((attr) {
                          final isSelected =
                              _selectedAttributes[entry.key] ==
                              attr.attributeValue;
                          return ChoiceChip(
                            label: Text(attr.attributeValue),
                            selected: isSelected,
                            onSelected:
                                (selected) => setState(
                                  () =>
                                      _selectedAttributes[entry.key] =
                                          attr.attributeValue,
                                ),
                            backgroundColor: Colors.white,
                            selectedColor: Colors.blueGrey,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color:
                                    isSelected
                                        ? Colors.blueGrey
                                        : Colors.grey.shade300,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          );
                        }).toList(),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _buildReviewsSection(int productId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'نظرات کاربران',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            OutlinedButton(
              onPressed: () => _showSubmitReviewDialog(productId: productId),
              child: const Text('ثبت نظر شما'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<ProductReviewModel>>(
          future: _reviewsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError)
              return const Center(child: Text('خطا در دریافت نظرات'));
            if (!snapshot.hasData || snapshot.data!.isEmpty)
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text('هنوز نظری برای این محصول ثبت نشده است.'),
                ),
              );
            final reviews = snapshot.data!;
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                // UserProvider را در اینجا مصرف می‌کنیم
                return Consumer<UserProvider>(
                  builder: (context, userProvider, child) {
                    return _buildReviewItem(reviews[index], userProvider.user);
                  },
                );
              },
              separatorBuilder: (context, index) => const Divider(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewItem(ProductReviewModel review, User? currentUser) {
    final bool isOwner =
        currentUser != null && review.user.id == currentUser.id;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                review.user.username,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (isOwner)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Image.asset(
                        'assets/icons/edit.png',
                        width: 18,
                        color: Colors.blue.shade700,
                      ),
                      onPressed:
                          () => _showSubmitReviewDialog(
                            productId: review.product.id,
                            existingReview: review,
                          ),
                    ),
                    IconButton(
                      icon: Image.asset(
                        'assets/icons/delete.png',
                        width: 18,
                        color: Colors.red.shade700,
                      ),
                      onPressed: () => _handleDeleteReview(review.id),
                    ),
                  ],
                ),
            ],
          ),
          Row(
            children: [
              Row(
                children: List.generate(
                  5,
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Image.asset(
                      index < review.rating
                          ? 'assets/icons/star_filled.png'
                          : 'assets/icons/star_empty.png',
                      width: 20,
                      height: 20,
                      color:
                          Colors
                              .amber, // اختیاری: اگر آیکون مشکیه و می‌خوای رنگی بشه
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('yyyy/MM/dd').format(review.createdAt),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment, style: const TextStyle(height: 1.6)),
        ],
      ),
    );
  }

  Future<void> _handleDeleteReview(int reviewId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('حذف نظر'),
            content: const Text('آیا از حذف نظر خود مطمئن هستید؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('انصراف'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('حذف'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      try {
        await _apiService.deleteReview(reviewId);
        _loadReviews();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('نظر شما با موفقیت حذف شد.'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
          );
      }
    }
  }

  void _showSubmitReviewDialog({
    required int productId,
    ProductReviewModel? existingReview,
  }) {
    int _rating = existingReview?.rating ?? 0;
    final _commentController = TextEditingController(
      text: existingReview?.comment ?? '',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (
            BuildContext bottomSheetContext,
            StateSetter sheetSetState,
          ) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(bottomSheetContext).viewInsets.bottom,
                  top: 20,
                  left: 20,
                  right: 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        existingReview != null
                            ? 'ویرایش نظر شما'
                            : 'نظر خود را ثبت کنید',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('امتیاز شما:'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          5,
                          (index) => IconButton(
                            icon: Image.asset(
                              _rating > index
                                  ? 'assets/icons/star_filled.png'
                                  : 'assets/icons/star_empty.png',
                              width: 32,
                              height: 32,
                              color:
                                  Colors
                                      .amber, // اگر آیکون مشکیه و می‌خوای رنگش رو عوض کنی
                            ),
                            onPressed:
                                () => sheetSetState(() => _rating = index + 1),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _commentController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'متن نظر',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          if (_rating == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('لطفاً امتیاز خود را ثبت کنید.'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                            return;
                          }
                          try {
                            if (existingReview != null) {
                              await _apiService.updateReview(
                                reviewId: existingReview.id,
                                rating: _rating,
                                comment: _commentController.text,
                              );
                            } else {
                              await _apiService.submitReview(
                                productId: productId,
                                rating: _rating,
                                comment: _commentController.text,
                              );
                            }
                            Navigator.pop(ctx);
                            _loadReviews();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'نظر شما با موفقیت ${existingReview != null ? 'ویرایش شد' : 'ثبت شد'}.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('خطا: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Text(
                          existingReview != null ? 'ویرایش نظر' : 'ثبت نظر',
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context, ProductDetail product) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        CartItemModel? findCartItem() {
          if (cartProvider.cart == null) return null;
          final selectedAttributeIds = <int>{};
          for (var attr in product.attributes) {
            if (_selectedAttributes.containsKey(attr.attributeType.name) &&
                _selectedAttributes[attr.attributeType.name] ==
                    attr.attributeValue) {
              selectedAttributeIds.add(attr.id);
            }
          }
          for (var item in cartProvider.cart!.items) {
            if (item.product.id == product.id) {
              final itemAttributeIds = item.attributes.map((e) => e.id).toSet();
              if (Set.of(
                    itemAttributeIds,
                  ).difference(selectedAttributeIds).isEmpty &&
                  Set.of(
                    selectedAttributeIds,
                  ).difference(itemAttributeIds).isEmpty) {
                return item;
              }
            }
          }
          return null;
        }

        final cartItem = findCartItem();

        void updateCart(int quantity) async {
          setState(() => _isUpdatingCart = true);
          final attributeIds = <int>[];
          if (cartItem != null) {
            attributeIds.addAll(cartItem.attributes.map((e) => e.id));
          } else {
            for (var attr in product.attributes) {
              if (_selectedAttributes.containsKey(attr.attributeType.name) &&
                  _selectedAttributes[attr.attributeType.name] ==
                      attr.attributeValue) {
                attributeIds.add(attr.id);
              }
            }
          }
          try {
            if (quantity > 0) {
              await cartProvider.addToCart(product.id, quantity, attributeIds);
            } else {
              await cartProvider.removeFromCart(
                product.id,
                quantity.abs(),
                attributeIds,
              );
            }
          } catch (e) {
            if (mounted)
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$e'), backgroundColor: Colors.red),
              );
          } finally {
            if (mounted) setState(() => _isUpdatingCart = false);
          }
        }

        return Container(
          padding: const EdgeInsets.all(
            16,
          ).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
          decoration: BoxDecoration(
            color: const Color(0xd9d9d9d9),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 1,
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (product.isOnSale)
                      Text(
                        '${_formatPrice(product.price)} تومان',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      '${_formatPrice(product.finalPrice)} تومان',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color:
                            product.isOnSale
                                ? Colors.red.shade700
                                : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child:
                    _isUpdatingCart
                        ? const Center(child: CircularProgressIndicator())
                        : cartItem == null
                        ? ElevatedButton(
                          onPressed: () => updateCart(1),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            'افزودن به سبد',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                        : Container(
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton(
                                icon: Image.asset(
                                  'assets/icons/plus.png',
                                  width: 20,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => updateCart(1),
                              ),
                              Text(
                                cartItem.quantity.toString(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Image.asset(
                                  'assets/icons/subtract.png',
                                  width: 20,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => updateCart(-1),
                              ),
                            ],
                          ),
                        ),
              ),
            ],
          ),
        );
      },
    );
  }
}
