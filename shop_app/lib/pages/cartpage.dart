import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../models/cart_model.dart';
import '../providers/cart_provider.dart';
import '../services/api_services.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ApiService _apiService = ApiService();
  bool _isCouponTileExpanded = false;
  // متغیرهای وضعیت برای کوپن
  final _couponController = TextEditingController();
  String? _appliedCouponCode;
  Map<String, dynamic>? _discountInfo;
  bool _isApplyingCoupon = false;

  @override
  void initState() {
    super.initState();
    // در اولین بارگذاری، اطلاعات سبد خرید را از طریق Provider دریافت کن
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CartProvider>(context, listen: false).fetchCart();
    });
  }

  void _updateQuantity(
    CartProvider provider,
    CartItemModel item,
    int quantity,
  ) async {
    final attributeIds = item.attributes.map((attr) => attr.id).toList();
    try {
      if (quantity > 0) {
        await provider.addToCart(item.product.id, quantity, attributeIds);
      } else {
        await provider.removeFromCart(
          item.product.id,
          quantity.abs(),
          attributeIds,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _applyCoupon() async {
    if (_couponController.text.isEmpty) return;
    setState(() => _isApplyingCoupon = true);
    try {
      final result = await _apiService.applyCoupon(_couponController.text);
      setState(() {
        _discountInfo = result;
        _appliedCouponCode = _couponController.text;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isApplyingCoupon = false);
      }
    }
  }

  String _formatPrice(dynamic price) {
    try {
      final number = double.parse(price.toString());
      return NumberFormat('#,###').format(number);
    } catch (e) {
      return price.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سبد خرید شما'),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 1,
          automaticallyImplyLeading: false,
        ),
        backgroundColor: const Color(0xFFF5F5F5),
        body: Consumer<CartProvider>(
          builder: (context, cartProvider, child) {
            if (cartProvider.isLoading && cartProvider.cart == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (cartProvider.error != null) {
              return Center(child: Text('خطا: ${cartProvider.error}'));
            }
            if (cartProvider.cart == null || cartProvider.cart!.items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/icons/nothingfound.png',
                      width: 80,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'سبد خرید شما خالی است!',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            final cart = cartProvider.cart!;
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    padding: const EdgeInsets.all(8.0),
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return _buildCartItem(cartProvider, item);
                    },
                  ),
                ),
                _buildCheckoutBar(cart),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCartItem(CartProvider provider, CartItemModel item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 90,
              height: 90,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.product.primaryImageUrl ?? '',
                  fit: BoxFit.cover,
                  errorBuilder:
                      (_, __, ___) => Image.asset(
                        'assets/icons/placeholder.png',
                        color: Colors.grey,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (item.attributes.isNotEmpty)
                    Text(
                      item.attributes
                          .map(
                            (e) =>
                                '${e.attributeType.name}: ${e.attributeValue}',
                          )
                          .join(' , '),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    item.product.formattedFinalPrice,
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).primaryColorDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: Image.asset('assets/icons/plus.png', width: 28),
                  onPressed: () => _updateQuantity(provider, item, 1),
                ),
                Text(
                  item.quantity.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Image.asset('assets/icons/subtract.png', width: 28),
                  onPressed: () => _updateQuantity(provider, item, -1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutBar(CartModel cart) {
    String subtotal = _formatPrice(
      cart.items.fold<double>(
        0,
        (sum, item) =>
            sum +
            (double.tryParse(item.product.finalPrice) ?? 0) * item.quantity,
      ),
    );
    String finalTotal = subtotal;
    String? discountAmount;

    if (_discountInfo != null) {
      subtotal = _formatPrice(_discountInfo!['subtotal']);
      finalTotal = _formatPrice(_discountInfo!['final_total']);
      discountAmount = _formatPrice(_discountInfo!['discount_amount']);
    }

    void _clearCoupon() {
      setState(() {
        _couponController.clear();
        _appliedCouponCode = null;
        _discountInfo = null;
      });
    }

    return Container(
      padding: const EdgeInsets.all(
        16,
      ).copyWith(bottom: MediaQuery.of(context).padding.bottom + 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(blurRadius: 10, offset: Offset(0, -5))],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // --- MODIFIED ExpansionTile ---
          ExpansionTile(
            title: const Text(
              'کد تخفیف دارید؟',
              style: TextStyle(fontSize: 16),
            ),
            // Set the custom trailing icon
            trailing: RotatedBox(
              quarterTurns: _isCouponTileExpanded ? 2 : 0,
              child: Image.asset(
                'assets/icons/chevron_down.png',
                width: 20,
                color: Colors.grey[600],
              ),
            ),
            // Update the state when the tile is expanded/collapsed
            onExpansionChanged: (isExpanded) {
              setState(() {
                _isCouponTileExpanded = isExpanded;
              });
            },
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 8.0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponController,
                        decoration: const InputDecoration(
                          hintText: 'کد تخفیف را وارد کنید',
                          border: OutlineInputBorder(),
                        ),
                        enabled: _appliedCouponCode == null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed:
                          _isApplyingCoupon || _appliedCouponCode != null
                              ? null
                              : _applyCoupon,
                      child:
                          _isApplyingCoupon
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Text('اعمال'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (_discountInfo != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                children: [
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'جمع کل:',
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text('$subtotal تومان'),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'سود شما:',
                        style: TextStyle(color: Colors.green),
                      ),
                      Row(
                        children: [
                          Text(
                            '- $discountAmount تومان',
                            style: const TextStyle(color: Colors.green),
                          ),
                          IconButton(
                            icon: Image.asset(
                              'assets/icons/delete.png',
                              width: 18,
                              color: Colors.red,
                            ),
                            onPressed: _clearCoupon,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(),
                ],
              ),
            ),

          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'مبلغ نهایی:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '$finalTotal تومان',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _showCheckoutConfirmationDialog(finalTotal),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'تکمیل خرید و پرداخت',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutConfirmationDialog(String finalAmount) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        bool isProcessing = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('تایید نهایی خرید'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('مبلغ نهایی: $finalAmount تومان'),
                    const SizedBox(height: 16),
                    const Text(
                      'آیا از پرداخت این مبلغ و ثبت نهایی سفارش مطمئن هستید؟',
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('انصراف'),
                  ),
                  FilledButton(
                    onPressed:
                        isProcessing
                            ? null
                            : () async {
                              setDialogState(() => isProcessing = true);
                              try {
                                await _apiService.createOrderFromCart(
                                  couponCode: _appliedCouponCode,
                                );
                                if (mounted) Navigator.of(dialogContext).pop();
                                if (mounted) {
                                  Provider.of<CartProvider>(
                                    context,
                                    listen: false,
                                  ).fetchCart();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'سفارش شما با موفقیت ثبت شد!',
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  setState(() {
                                    // ریست کردن وضعیت کوپن
                                    _couponController.clear();
                                    _discountInfo = null;
                                    _appliedCouponCode = null;
                                  });
                                }
                              } catch (e) {
                                if (mounted) Navigator.of(dialogContext).pop();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('خطا: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              } finally {
                                if (mounted && !isProcessing)
                                  setDialogState(() => isProcessing = false);
                              }
                            },
                    child:
                        isProcessing
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : const Text('تایید و پرداخت'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
