import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'order_detail_page.dart';

class OrderPage extends StatefulWidget {
  final bool isFromTab;

  const OrderPage({
    super.key,
    this.isFromTab = false,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  List<dynamic> _orders = [];
  bool _isLoading = true;
  String _role = '';

  static const cream = Color(0xFFFFF9F1);
  static const terracotta = Color(0xFFB96848);
  static const darkBrown = Color(0xFF382D27);
  static const softBeige = Color(0xFFF1E5D6);
  static const mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();
    _loadRoleAndOrders();
  }

  void _loadRoleAndOrders() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _role = prefs.getString('role') ?? 'customer';
    });

    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);

    final result = await ApiService.getOrders();

    if (!mounted) return;

    if (result['status']) {
      setState(() {
        _orders = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal ambil pesanan'),
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    if (status == 'completed') return Colors.green;
    if (status == 'processed') return Colors.blue;
    if (status == 'cancelled') return Colors.red;
    return Colors.orange;
  }

  String _getStatusText(String status) {
    if (status == 'completed') return 'SELESAI';
    if (status == 'processed') return 'DIPROSES';
    if (status == 'cancelled') return 'DIBATALKAN';
    return 'PENDING';
  }

  void _showUpdateStatusDialog(int orderId, String currentStatus) {
    String selectedStatus = currentStatus;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                "Update Status INV-${orderId.toString().padLeft(4, '0')}",
                style: const TextStyle(
                  color: darkBrown,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              content: DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Status Pesanan',
                  labelStyle: const TextStyle(color: mutedBrown),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'pending',
                    child: Text('Pending'),
                  ),
                  DropdownMenuItem(
                    value: 'processed',
                    child: Text('Processed (Diproses)'),
                  ),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text('Completed (Selesai)'),
                  ),
                  DropdownMenuItem(
                    value: 'cancelled',
                    child: Text('Cancelled (Batal)'),
                  ),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    selectedStatus = value!;
                  });
                },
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

                    final result = await ApiService.updateOrderStatus(
                      orderId,
                      selectedStatus,
                    );

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          result['status']
                              ? "Status berhasil diupdate!"
                              : result['message'],
                        ),
                      ),
                    );

                    if (result['status']) {
                      _fetchOrders();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: terracotta,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusText(status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 9,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: softBeige,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 42,
                color: terracotta,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum Ada Pesanan',
              style: TextStyle(
                color: darkBrown,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: mutedBrown,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(String filterStatus) {
    final filteredOrders = _orders
        .where((order) => order['status'] == filterStatus)
        .toList();

    if (filteredOrders.isEmpty) {
      return _buildEmptyState(
        'Tidak ada pesanan ${filterStatus.toUpperCase()}',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
      itemCount: filteredOrders.length,
      itemBuilder: (context, index) {
        final order = filteredOrders[index];
        final isOwnerView = order.containsKey('customer_name');

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: softBeige),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: softBeige.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: terracotta,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'INV-${order['id'].toString().padLeft(4, '0')}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: darkBrown,
                        fontSize: 13,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  _buildStatusBadge(order['status']),
                ],
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 17),
                child: Divider(
                  height: 1,
                  color: softBeige,
                ),
              ),

              if (isOwnerView) ...[
                Text(
                  'Pemesan: ${order['customer_name']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkBrown,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 13),
              ],

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: terracotta,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      order['address'] ?? '-',
                      style: const TextStyle(
                        fontSize: 12,
                        color: mutedBrown,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  const Icon(
                    Icons.payment_outlined,
                    color: terracotta,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      order['payment_method'] ?? '-',
                      style: const TextStyle(
                        fontSize: 12,
                        color: mutedBrown,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: terracotta,
                    size: 17,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    order['order_date'].toString().substring(0, 10),
                    style: const TextStyle(
                      fontSize: 12,
                      color: mutedBrown,
                    ),
                  ),
                ],
              ),

              if (_role == 'owner') ...[
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: OutlinedButton.icon(
                    onPressed: () => _showUpdateStatusDialog(
                      order['id'],
                      order['status'],
                    ),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 17,
                    ),
                    label: const Text(
                      'Update Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: terracotta,
                      side: const BorderSide(color: terracotta),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCustomerOrders() {
    if (_orders.isEmpty) {
      return RefreshIndicator(
        color: terracotta,
        onRefresh: _fetchOrders,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: _buildEmptyState('Belum ada riwayat pesanan.'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: terracotta,
      onRefresh: _fetchOrders,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          final dateStr =
              order['order_date'].toString().substring(0, 10);

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderDetailPage(
                    orderId: order['id'],
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: softBeige),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      width: 85,
                      height: 95,
                      color: softBeige,
                      child: order['product_image'] != null
                          ? Image.network(
                              order['product_image'],
                              fit: BoxFit.cover,
                            )
                          : const Icon(
                              Icons.image_outlined,
                              size: 30,
                              color: terracotta,
                            ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['product_name'] ?? 'Produk Rajutan',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: darkBrown,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Text(
                          'INV-${order['id'].toString().padLeft(4, '0')}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: mutedBrown,
                            letterSpacing: 0.3,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          dateStr,
                          style: const TextStyle(
                            fontSize: 10,
                            color: mutedBrown,
                          ),
                        ),

                        const SizedBox(height: 9),

                        _buildStatusBadge(order['status']),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: terracotta,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 17),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KNOT & CO.',
                  style: TextStyle(
                    color: terracotta,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Riwayat Pesanan',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _role == 'owner'
                      ? 'Kelola pesanan pelanggan'
                      : 'Lihat perkembangan pesananmu',
                  style: const TextStyle(
                    color: mutedBrown,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: softBeige,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: _fetchOrders,
              icon: const Icon(
                Icons.refresh_rounded,
                color: terracotta,
              ),
              tooltip: 'Refresh',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(
          color: terracotta,
        ),
      );
    } else if (_role == 'customer') {
      content = _buildCustomerOrders();
    } else {
      return DefaultTabController(
        length: 4,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: softBeige.withOpacity(0.65),
                borderRadius: BorderRadius.circular(13),
              ),
              child: TabBar(
                isScrollable: true,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: mutedBrown,
                indicator: BoxDecoration(
                  color: terracotta,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Pending'),
                  Tab(text: 'Diproses'),
                  Tab(text: 'Selesai'),
                  Tab(text: 'Dibatalkan'),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: terracotta,
                      ),
                    )
                  : TabBarView(
                      children: [
                        _buildOrderList('pending'),
                        _buildOrderList('processed'),
                        _buildOrderList('completed'),
                        _buildOrderList('cancelled'),
                      ],
                    ),
            ),
          ],
        ),
      );
    }

    if (widget.isFromTab) {
      return Column(
        children: [
          _buildHeader(),
          Expanded(child: content),
        ],
      );
    }

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}