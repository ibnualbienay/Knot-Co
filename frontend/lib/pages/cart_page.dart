import 'package:flutter/material.dart';

import '../services/cart_manager.dart';
import 'cart_checkout_page.dart';
import 'product_detail_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<bool> _selectedItems = [];

  static const Color cream = Color(0xFFFFF9F1);
  static const Color brown = Color(0xFF382D27);
  static const Color terracotta = Color(0xFFB96848);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();
    _initSelection();
  }

  // INITIALIZE CHECKBOX (INI YANG DIBENERIN JADI GROWABLE)
  void _initSelection() {
    _selectedItems = List<bool>.generate(
      CartManager.cartItems.length,
      (index) => true, // Set default jadi true (dicentang)
      growable: true, // <--- INI KUNCINYA BIAR BISA DIHAPUS
    );
  }

  // FORMAT PRICE
  String _formatPrice(dynamic price) {
    final numPrice =
        double.tryParse(price?.toString() ?? '0') ?? 0;

    return numPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  // SELECTED TOTAL
  double _getSelectedTotalPrice() {
    double total = 0;

    for (int i = 0; i < CartManager.cartItems.length; i++) {
      if (i < _selectedItems.length && _selectedItems[i]) {
        final item = CartManager.cartItems[i];

        final double price = double.tryParse(
              item['product']['price'].toString(),
            ) ??
            0;

        total += price * (item['quantity'] ?? 1);
      }
    }

    return total;
  }

  // SELECTED ITEM COUNT
  int _getSelectedCount() {
    int count = 0;

    for (final selected in _selectedItems) {
      if (selected) count++;
    }

    return count;
  }

  // SELECT ALL (UBAH JUGA JADI GROWABLE)
  void _toggleSelectAll(bool? value) {
    setState(() {
      _selectedItems = List<bool>.generate(
        CartManager.cartItems.length,
        (index) => value ?? false,
        growable: true, 
      );
    });
  }

  // EMPTY CART
  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 105,
              height: 105,
              decoration: BoxDecoration(
                color: beige.withOpacity(0.7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 43,
                color: terracotta,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontFamily: 'CormorantGaramond',
                color: brown,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 9),

            const Text(
              'Belum ada produk yang kamu pilih.\n'
              'Yuk, temukan rajutan favoritmu!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DMSans',
                color: mutedBrown,
                fontSize: 13,
                height: 1.7,
              ),
            ),

            const SizedBox(height: 25),

            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: terracotta,
                side: const BorderSide(color: terracotta),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Jelajahi Produk',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PRODUCT IMAGE
  Widget _buildProductImage(String? imageUrl) {
    return Container(
      width: 92,
      height: 105,
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl.isNotEmpty
          ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;

                return const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: terracotta,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.image_outlined,
                  color: mutedBrown,
                  size: 30,
                );
              },
            )
          : const Icon(
              Icons.shopping_bag_outlined,
              color: mutedBrown,
              size: 30,
            ),
    );
  }

  // PRODUCT CARD
  Widget _buildCartItem(
    Map<String, dynamic> item,
    int index,
  ) {
    final product = item['product'] ?? {};
    final int qty = item['quantity'] ?? 1;
    final String? imageUrl = product['image_url']?.toString();

    final bool selected = _selectedItems[index];

    final String name =
        product['name']?.toString() ?? 'Tanpa Nama';

    final String price =
        _formatPrice(product['price']);

    return Container(
      key: ValueKey(product['id']), 
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: selected ? beige : beige.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: brown.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // CHECKBOX
            Checkbox(
              value: selected,
              activeColor: terracotta,
              checkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (value) {
                setState(() {
                  _selectedItems[index] = value ?? false;
                });
              },
            ),

            // PRODUCT DETAIL
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProductDetailPage(product: product),
                    ),
                  );

                  if (result == true && mounted) {
                    setState(() {
                      _initSelection(); // Refresh centang kalau ada perubahan
                    });
                  }
                },
                child: Row(
                  children: [
                    _buildProductImage(imageUrl),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'DMSans',
                              color: brown,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Rp $price',
                            style: const TextStyle(
                              fontFamily: 'DMSans',
                              color: terracotta,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 9),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius:
                                  BorderRadius.circular(7),
                            ),
                            child: Text(
                              'Jumlah: $qty',
                              style: const TextStyle(
                                fontFamily: 'DMSans',
                                color: mutedBrown,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 5),

            // DELETE BUTTON
            IconButton(
              tooltip: 'Hapus produk',
              onPressed: () {
                setState(() {
                  CartManager.removeFromCart(index);
                  _selectedItems.removeAt(index);
                });
              },
              icon: Icon(
                Icons.delete_outline_rounded,
                color: Colors.red.shade300,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BOTTOM CHECKOUT SUMMARY
  Widget _buildBottomBar() {
    final selectedCount = _getSelectedCount();

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 17, 20, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: beige),
          ),
          boxShadow: [
            BoxShadow(
              color: brown.withOpacity(0.045),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // SELECT ALL
            Row(
              children: [
                Checkbox(
                  value: _selectedItems.isNotEmpty &&
                      _selectedItems.every((item) => item),
                  tristate: true,
                  activeColor: terracotta,
                  checkColor: Colors.white,
                  onChanged: _toggleSelectAll,
                ),

                const Expanded(
                  child: Text(
                    'Pilih semua produk',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      color: brown,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                Text(
                  '$selectedCount/${CartManager.cartItems.length} dipilih',
                  style: const TextStyle(
                    fontFamily: 'DMSans',
                    color: mutedBrown,
                    fontSize: 11,
                  ),
                ),
              ],
            ),

            const Divider(color: beige, height: 15),

            // TOTAL AND CHECKOUT
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL HARGA',
                        style: TextStyle(
                          fontFamily: 'DMSans',
                          color: mutedBrown,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Rp ${_formatPrice(_getSelectedTotalPrice())}',
                        style: const TextStyle(
                          fontFamily: 'DMSans',
                          color: terracotta,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final List<Map<String, dynamic>>
                          selectedToCheckout = [];

                      for (int i = 0;
                          i < CartManager.cartItems.length;
                          i++) {
                        if (_selectedItems[i]) {
                          selectedToCheckout.add(
                            CartManager.cartItems[i],
                          );
                        }
                      }

                      if (selectedToCheckout.isEmpty) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Pilih minimal 1 barang buat di-checkout!',
                            ),
                          ),
                        );
                        return;
                      }

                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CartCheckoutPage(
                            selectedItems: selectedToCheckout,
                          ),
                        ),
                      );

                      if (result == true && mounted) {
                        setState(() {
                          _initSelection();
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: terracotta,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Checkout',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = CartManager.cartItems;

    // SYNC SELECTION WITH CART ITEMS
    if (_selectedItems.length != items.length) {
      _initSelection();
    }

    return Scaffold(
      backgroundColor: cream,

      // APP BAR
      appBar: AppBar(
        backgroundColor: cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'MY BAG',
          style: TextStyle(
            fontFamily: 'DMSans',
            color: brown,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),

      // BODY
      body: items.isEmpty
          ? _buildEmptyCart()
          : LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide =
                    constraints.maxWidth >= 750;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 1000,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            isWide ? 25 : 20,
                            12,
                            isWide ? 25 : 20,
                            20,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Your Selection',
                                style: TextStyle(
                                  fontFamily:
                                      'CormorantGaramond',
                                  color: brown,
                                  fontSize: 31,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                '${items.length} produk di keranjangmu',
                                style: const TextStyle(
                                  fontFamily: 'DMSans',
                                  color: mutedBrown,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: isWide ? 25 : 16,
                              vertical: 5,
                            ),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              return _buildCartItem(
                                items[index],
                                index,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      // CHECKOUT BAR
      bottomNavigationBar: items.isEmpty
          ? null
          : _buildBottomBar(),
    );
  }
}