
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class OrderDetailPage extends StatefulWidget {
  final int orderId;

  const OrderDetailPage({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  static const Color cream = Color(0xFFFFF9F1);
  static const Color terracotta = Color(0xFFB96848);
  static const Color darkBrown = Color(0xFF382D27);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  Map<String, dynamic>? _order;
  List<dynamic> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    try {
      final result = await ApiService.getOrderDetail(widget.orderId);

      if (!mounted) return;

      if (result['status']) {
        setState(() {
          _order = result['data']['order'];
          _items = result['data']['items'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);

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
          content: Text('Gagal memuat detail pesanan.'),
          backgroundColor: darkBrown,
        ),
      );
    }
  }

  String _formatPrice(dynamic price) {
    final numPrice = double.tryParse(price.toString()) ?? 0;

    return numPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Color _getStatusColor(String status) {
    if (status == 'completed') {
      return const Color(0xFF64856A);
    } else if (status == 'cancelled') {
      return const Color(0xFFC45D52);
    } else if (status == 'processed') {
      return const Color(0xFF6485A0);
    } else {
      return const Color(0xFFC18A42);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'SELESAI';
      case 'cancelled':
        return 'DIBATALKAN';
      case 'processed':
        return 'DIPROSES';
      case 'pending':
        return 'MENUNGGU';
      default:
        return status.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final invoice =
        'INV-${widget.orderId.toString().padLeft(4, '0')}';

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: cream,
        body: Center(
          child: CircularProgressIndicator(
            color: terracotta,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (_order == null) {
      return Scaffold(
        backgroundColor: cream,
        appBar: AppBar(
          backgroundColor: cream,
          foregroundColor: darkBrown,
          elevation: 0,
          title: const Text(
            'Detail Pesanan',
            style: TextStyle(
              color: darkBrown,
              fontFamily: 'CormorantGaramond',
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: const Center(
          child: Text(
            'Data pesanan tidak ditemukan.',
            style: TextStyle(color: darkBrown),
          ),
        ),
      );
    }

    double total = 0;

    for (var item in _items) {
      final price =
          double.tryParse(item['price'].toString()) ?? 0;
      final quantity = (item['quantity'] as num).toInt();

      total += price * quantity;
    }

    final status = _order!['status']?.toString() ?? 'pending';
    final statusColor = _getStatusColor(status);

    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: darkBrown,
        elevation: 0,
        centerTitle: true,
        title: Text(
          invoice,
          style: const TextStyle(
            color: darkBrown,
            fontSize: 21,
            fontWeight: FontWeight.bold,
            fontFamily: 'CormorantGaramond',
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth > 600 ? 30 : 20,
                    vertical: 18,
                  ),
                  children: [
                    // HEADER PESANAN
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: beige.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                color: terracotta,
                                size: 21,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'ORDER DETAILS',
                                style: TextStyle(
                                  color: mutedBrown,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 17),
                          Text(
                            invoice,
                            style: const TextStyle(
                              color: darkBrown,
                              fontSize: 29,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'CormorantGaramond',
                            ),
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _getStatusLabel(status),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // INFORMASI PENGIRIMAN
                    _buildSectionTitle(
                      Icons.local_shipping_outlined,
                      'Informasi Pengiriman',
                    ),
                    const SizedBox(height: 13),

                    _buildCard(
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildIconBox(
                                Icons.location_on_outlined,
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Alamat Pengiriman',
                                      style: TextStyle(
                                        color: darkBrown,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      _order!['address'] ?? '-',
                                      style: const TextStyle(
                                        color: mutedBrown,
                                        fontSize: 13,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 17),
                            child: Divider(
                              color: beige,
                              height: 1,
                            ),
                          ),
                          Row(
                            children: [
                              _buildIconBox(
                                Icons.payment_outlined,
                              ),
                              const SizedBox(width: 13),
                              const Expanded(
                                child: Text(
                                  'Metode Pembayaran',
                                  style: TextStyle(
                                    color: darkBrown,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  _order!['payment_method'] ?? '-',
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    color: mutedBrown,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // DAFTAR PRODUK
                    _buildSectionTitle(
                      Icons.shopping_bag_outlined,
                      'Barang yang Dibeli',
                    ),
                    const SizedBox(height: 13),

                    ..._items.map((item) {
                      final price =
                          double.tryParse(item['price'].toString()) ?? 0;
                      final quantity =
                          (item['quantity'] as num).toInt();
                      final itemTotal = price * quantity;

                      final imageUrl = item['image_url'];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: beige),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Container(
                                width: 85,
                                height: 85,
                                color: beige,
                                child: imageUrl != null &&
                                        imageUrl.toString().isNotEmpty
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.image_outlined,
                                            color: terracotta,
                                            size: 32,
                                          );
                                        },
                                      )
                                    : const Icon(
                                        Icons.image_outlined,
                                        color: terracotta,
                                        size: 32,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'] ?? 'Produk',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: darkBrown,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    '$quantity x Rp ${_formatPrice(price)}',
                                    style: const TextStyle(
                                      color: mutedBrown,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    'Rp ${_formatPrice(itemTotal)}',
                                    style: const TextStyle(
                                      color: terracotta,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 15),
                  ],
                ),
              ),

              // TOTAL PEMBAYARAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border.all(color: beige),
                  boxShadow: [
                    BoxShadow(
                      color: darkBrown.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Belanja',
                            style: TextStyle(
                              color: mutedBrown,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              color: darkBrown,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Rp ${_formatPrice(total)}',
                        style: const TextStyle(
                          color: terracotta,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'CormorantGaramond',
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: beige),
      ),
      child: child,
    );
  }

  Widget _buildIconBox(IconData icon) {
    return Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: terracotta,
        size: 20,
      ),
    );
  }
}
