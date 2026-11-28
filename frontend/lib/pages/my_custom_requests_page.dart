import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MyCustomRequestsPage extends StatefulWidget {
  final bool isFromTab;

  const MyCustomRequestsPage({
    super.key,
    this.isFromTab = false,
  });

  @override
  State<MyCustomRequestsPage> createState() =>
      _MyCustomRequestsPageState();
}

class _MyCustomRequestsPageState extends State<MyCustomRequestsPage> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);

    final result = await ApiService.getCustomRequests();

    if (!mounted) return;

    if (result['status']) {
      setState(() {
        _requests = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Gagal mengambil data'),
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
    if (status == 'processed') return Colors.blue;
    if (status == 'completed') return Colors.green;
    if (status == 'cancelled') return Colors.red;
    return Colors.orange;
  }

  String _getStatusText(String status) {
    if (status == 'processed') return 'DIPROSES';
    if (status == 'completed') return 'SELESAI';
    if (status == 'cancelled') return 'DIBATALKAN';
    return 'PENDING';
  }

  @override
  Widget build(BuildContext context) {
    const cream = Color(0xFFFFF9F1);
    const terracotta = Color(0xFFB96848);
    const darkBrown = Color(0xFF382D27);
    const softBeige = Color(0xFFF1E5D6);

    Widget content;

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(
          color: terracotta,
        ),
      );
    } else if (_requests.isEmpty) {
      content = RefreshIndicator(
        color: terracotta,
        onRefresh: _fetchRequests,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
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
                      Icons.inbox_outlined,
                      size: 55,
                      color: terracotta,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Belum Ada Permintaan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkBrown,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Permintaan custom kamu akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.brown,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      content = RefreshIndicator(
        color: terracotta,
        onRefresh: _fetchRequests,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _requests.length,
          itemBuilder: (context, index) {
            final req = _requests[index];
            final status = req['status'] ?? 'pending';

            return Container(
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: softBeige,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: softBeige,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.design_services_outlined,
                            color: terracotta,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Permintaan Custom',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: darkBrown,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(status).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getStatusText(status),
                            style: TextStyle(
                              color: _getStatusColor(status),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    if (req['reference_image'] != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.network(
                          req['reference_image'],
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    const Text(
                      'Produk yang Diminta',
                      style: TextStyle(
                        color: Colors.brown,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),

                    Text(
                      req['title'] ?? '-',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Deskripsi',
                      style: TextStyle(
                        color: Colors.brown,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),

                    Text(
                      req['description'] ?? '',
                      style: const TextStyle(
                        fontSize: 13,
                        color: darkBrown,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(color: softBeige),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Budget',
                          style: TextStyle(
                            color: Colors.brown,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Rp ${_formatPrice(req['budget'])}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: terracotta,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    // Kalau dipanggil dari dalam Tab, jangan tampilkan AppBar dobel.
    if (widget.isFromTab) return content;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: darkBrown,
        elevation: 0,
        title: const Text(
          'Riwayat Custom',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchRequests,
          ),
        ],
      ),
      body: content,
    );
  }
}