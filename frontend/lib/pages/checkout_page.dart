
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CheckoutPage extends StatefulWidget {
  final Map<String, dynamic> product;
  final int quantity;

  const CheckoutPage({
    super.key,
    required this.product,
    required this.quantity,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color cream = Color(0xFFFFF9F1);
  static const Color terracotta = Color(0xFFB96848);
  static const Color darkBrown = Color(0xFF382D27);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  final _addressController = TextEditingController();

  String _selectedPayment = 'Transfer Bank BCA';
  bool _isLoading = false;

  final List<String> _paymentMethods = [
    'Transfer Bank BCA',
    'Transfer Bank Mandiri',
    'COD (Bayar di Tempat)',
    'E-Wallet (GoPay/OVO)',
  ];

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  String _formatPrice(dynamic price) {
    final numPrice = double.tryParse(price.toString()) ?? 0;
    final priceStr = numPrice.toStringAsFixed(0);

    return priceStr.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  void _konfirmasiPesanan() {
    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alamat pengiriman wajib diisi!'),
          backgroundColor: darkBrown,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Konfirmasi Pesanan',
            style: TextStyle(
              color: darkBrown,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'CormorantGaramond',
            ),
          ),
          content: const Text(
            'Apakah kamu yakin ingin memproses pesanan ini?',
            style: TextStyle(
              color: mutedBrown,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: mutedBrown,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _prosesPesanan();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: terracotta,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Ya, Pesan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _prosesPesanan() async {
    setState(() => _isLoading = true);

    final List<Map<String, dynamic>> itemsToOrder = [
      {
        'product_id': widget.product['id'],
        'quantity': widget.quantity,
      }
    ];

    try {
      final result = await ApiService.createOrder(
        itemsToOrder,
        _addressController.text,
        _selectedPayment,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['status']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: terracotta,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: darkBrown,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan. Silakan coba lagi.'),
          backgroundColor: darkBrown,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final numPrice =
        double.tryParse(widget.product['price'].toString()) ?? 0;

    final totalPrice = numPrice * widget.quantity;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: darkBrown,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: darkBrown,
            fontSize: 23,
            fontWeight: FontWeight.bold,
            fontFamily: 'CormorantGaramond',
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth > 600 ? 32 : 20,
              vertical: 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your order, your little joy.',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'CormorantGaramond',
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Periksa pesananmu sebelum menyelesaikan pembelian.',
                  style: TextStyle(
                    color: mutedBrown,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 30),

                _buildSectionTitle(
                  Icons.shopping_bag_outlined,
                  'Detail Pesanan',
                ),
                const SizedBox(height: 13),

                _buildCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: screenWidth > 600 ? 120 : 100,
                          height: screenWidth > 600 ? 120 : 100,
                          color: beige,
                          child: widget.product['image_url'] != null &&
                                  widget.product['image_url']
                                      .toString()
                                      .isNotEmpty
                              ? Image.network(
                                  widget.product['image_url'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.image_outlined,
                                      color: terracotta,
                                      size: 35,
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.image_outlined,
                                  color: terracotta,
                                  size: 35,
                                ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product['name'] ?? 'Produk',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: darkBrown,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rp ${_formatPrice(widget.product['price'])}',
                              style: const TextStyle(
                                color: terracotta,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: cream,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Jumlah: ${widget.quantity}',
                                style: const TextStyle(
                                  color: darkBrown,
                                  fontSize: 12,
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

                const SizedBox(height: 28),

                _buildSectionTitle(
                  Icons.location_on_outlined,
                  'Alamat Pengiriman',
                ),
                const SizedBox(height: 13),

                _buildCard(
                  child: TextField(
                    controller: _addressController,
                    maxLines: 4,
                    style: const TextStyle(
                      color: darkBrown,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Tulis alamat lengkap...',
                      hintStyle: const TextStyle(
                        color: Color(0xFFB5A89C),
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(right: 10, bottom: 55),
                        child: Icon(
                          Icons.home_outlined,
                          color: terracotta,
                          size: 20,
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 30,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                _buildSectionTitle(
                  Icons.account_balance_wallet_outlined,
                  'Metode Pembayaran',
                ),
                const SizedBox(height: 13),

                _buildCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: DropdownButtonFormField<String>(
                    value: _selectedPayment,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                    dropdownColor: Colors.white,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: terracotta,
                    ),
                    style: const TextStyle(
                      color: darkBrown,
                      fontSize: 14,
                    ),
                    items: _paymentMethods.map((method) {
                      return DropdownMenuItem<String>(
                        value: method,
                        child: Text(method),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedPayment = value;
                        });
                      }
                    },
                  ),
                ),

                const SizedBox(height: 28),

                _buildSectionTitle(
                  Icons.receipt_long_outlined,
                  'Ringkasan Pembayaran',
                ),
                const SizedBox(height: 13),

                _buildCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildSummaryRow(
                        'Harga Produk',
                        'Rp ${_formatPrice(numPrice)}',
                      ),
                      const SizedBox(height: 15),
                      _buildSummaryRow(
                        'Jumlah Produk',
                        '${widget.quantity} item',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Divider(color: beige, height: 1),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                color: darkBrown,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            'Rp ${_formatPrice(totalPrice)}',
                            style: const TextStyle(
                              color: terracotta,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: beige.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: terracotta,
                        size: 20,
                      ),
                      SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Terima kasih sudah memilih produk handmade KNOT & CO. Setiap pesanan dibuat dengan penuh perhatian.',
                          style: TextStyle(
                            color: darkBrown,
                            fontSize: 12,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed:
                        _isLoading ? null : _konfirmasiPesanan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: terracotta,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          terracotta.withOpacity(0.5),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 23,
                            height: 23,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_bag_outlined,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'KONFIRMASI PESANAN',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(
          icon,
          color: terracotta,
          size: 21,
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: darkBrown,
            fontSize: 17,
            fontWeight: FontWeight.bold,
            fontFamily: 'CormorantGaramond',
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(17),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: beige),
      ),
      child: child,
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: mutedBrown,
            fontSize: 13,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: darkBrown,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
