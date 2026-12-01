
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'checkout_page.dart';
import 'edit_product_page.dart';
import 'custom_request_page.dart';
import '../services/cart_manager.dart';
import '../services/api_service.dart';

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailPage> createState() =>
      _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _quantity = 1;
  String _role = 'customer';

  static const Color cream = Color(0xFFFFF9F1);
  static const Color brown = Color(0xFF382D27);
  static const Color terracotta = Color(0xFFB96848);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  // LOAD USER ROLE
  void _loadRole() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _role = prefs.getString('role') ?? 'customer';
    });
  }

  // FORMAT PRICE
  String _formatPrice(dynamic price) {
    final numPrice =
        double.tryParse(price.toString()) ?? 0;

    return numPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  // DELETE PRODUCT
  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Hapus Produk',
          style: TextStyle(
            fontFamily: 'DMSans',
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin menghapus produk ini secara permanen?',
          style: TextStyle(
            fontFamily: 'DMSans',
            color: mutedBrown,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: mutedBrown),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final result = await ApiService.deleteProduct(
                widget.product['id'],
              );

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result['message']),
                ),
              );

              if (result['status']) {
                Navigator.pop(context, true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // BUY NOW
  void _beliSekarang() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutPage(
          product: widget.product,
          quantity: _quantity,
        ),
      ),
    );

    if (result == true) {
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  // ADD TO CART
  void _addToCart() {
    CartManager.addToCart(
      widget.product,
      _quantity,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Berhasil dimasukkan ke keranjang!'),
      ),
    );
  }

  // PRODUCT IMAGE
  Widget _buildProductImage() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 280,
        maxHeight: 520,
      ),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: widget.product['image_url'] != null
          ? Image.network(
              widget.product['image_url'],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.image_outlined,
                    size: 65,
                    color: mutedBrown,
                  ),
                );
              },
            )
          : const Center(
              child: Icon(
                Icons.image_outlined,
                size: 65,
                color: mutedBrown,
              ),
            ),
    );
  }

  // QUANTITY SELECTOR
  Widget _buildQuantity(int stock) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: beige),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: (_quantity > 1 && stock > 0)
                ? () => setState(() => _quantity--)
                : null,
            icon: const Icon(Icons.remove, size: 18),
            color: terracotta,
          ),
          Text(
            '$_quantity',
            style: const TextStyle(
              fontFamily: 'DMSans',
              color: brown,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: (_quantity < stock)
                ? () => setState(() => _quantity++)
                : null,
            icon: const Icon(Icons.add, size: 18),
            color: terracotta,
          ),
        ],
      ),
    );
  }

  // CUSTOMER BUTTONS
  Widget _buildCustomerButtons(int stock) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: beige.withOpacity(0.8),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: brown.withOpacity(0.05),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _buildQuantity(stock),
                const SizedBox(width: 10),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomRequestPage(
                            initialTitle: widget.product['name'],
                            ownerId: widget.product['owner_id'].toString(),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.tune_rounded,
                      size: 17,
                    ),
                    label: const Text('Custom'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: terracotta,
                      side: const BorderSide(
                        color: terracotta,
                      ),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: stock > 0 ? _addToCart : null,
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 18,
                    ),
                    label: const Text('Keranjang'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: brown,
                      side: const BorderSide(color: brown),
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'DMSans',
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: stock > 0 ? _beliSekarang : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: terracotta,
                  disabledBackgroundColor: beige,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  stock > 0 ? 'Beli Sekarang' : 'Stok Habis',
                  style: const TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // OWNER BUTTONS
  Widget _buildOwnerButtons() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: beige),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final res = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProductPage(
                        product: widget.product,
                      ),
                    ),
                  );

                  if (res == true) {
                    if (!mounted) return;
                    Navigator.pop(context, true);
                  }
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('EDIT PRODUK'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showDeleteDialog,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('HAPUS'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF8E7E2),
                  foregroundColor: Colors.red.shade700,
                  elevation: 0,
                  minimumSize: const Size(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PRODUCT INFORMATION
  Widget _buildInformation(int stock) {
    final product = widget.product;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // CATEGORY
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: beige,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            product['category_name'] ?? 'Handmade',
            style: const TextStyle(
              fontFamily: 'DMSans',
              color: terracotta,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // PRODUCT NAME
        Text(
          product['name'] ?? 'Produk Rajutan',
          style: const TextStyle(
            fontFamily: 'CormorantGaramond',
            color: brown,
            fontSize: 36,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),

        const SizedBox(height: 14),

        // PRICE
        Text(
          'Rp ${_formatPrice(product['price'])}',
          style: const TextStyle(
            fontFamily: 'DMSans',
            color: terracotta,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        // STOCK STATUS
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: stock > 0
                ? const Color(0xFFF0F5ED)
                : const Color(0xFFF8E7E2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                stock > 0
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                size: 19,
                color: stock > 0
                    ? Colors.green.shade700
                    : Colors.red.shade700,
              ),
              const SizedBox(width: 9),
              Text(
                stock > 0
                    ? 'Tersedia · $stock stok'
                    : 'Stok sedang habis',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  color: stock > 0
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Divider(color: beige, thickness: 1),

        const SizedBox(height: 20),

        // DESCRIPTION
        const Text(
          'About this piece',
          style: TextStyle(
            fontFamily: 'CormorantGaramond',
            color: brown,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          product['description'] ?? 'Tidak ada deskripsi.',
          style: const TextStyle(
            fontFamily: 'DMSans',
            color: mutedBrown,
            fontSize: 14,
            height: 1.8,
          ),
        ),

        const SizedBox(height: 28),

        // HANDMADE INFORMATION
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: beige.withOpacity(0.65),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THE HANDMADE TOUCH',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  color: terracotta,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              SizedBox(height: 9),
              Text(
                'Setiap rajutan memiliki sentuhan kreativitas '
                'dan dibuat dengan penuh perhatian.',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  color: brown,
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final int stock =
        int.tryParse(product['stock'].toString()) ?? 0;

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
          'PRODUCT DETAILS',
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 750;

          final image = _buildProductImage();
          final information = _buildInformation(stock);

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 35 : 20,
              vertical: isWide ? 28 : 12,
            ),
            child: isWide
                ? Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 1100,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: image,
                          ),
                          const SizedBox(width: 45),
                          Expanded(
                            flex: 4,
                            child: information,
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      image,
                      const SizedBox(height: 28),
                      information,
                    ],
                  ),
          );
        },
      ),

      // BOTTOM ACTIONS
      bottomNavigationBar: _role == 'owner'
          ? _buildOwnerButtons()
          : _buildCustomerButtons(stock),
    );
  }
}
