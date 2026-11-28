import 'package:flutter/material.dart';
import '../services/api_service.dart';

class OwnerCustomPage extends StatefulWidget {
  final bool isFromTab;

  const OwnerCustomPage({
    super.key,
    this.isFromTab = false,
  });

  @override
  State<OwnerCustomPage> createState() => _OwnerCustomPageState();
}

class _OwnerCustomPageState extends State<OwnerCustomPage> {
  List<dynamic> _requests = [];
  bool _isLoading = true;

  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _brown = Color(0xFF382D27);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _beige = Color(0xFFF1E5D6);
  static const Color _mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    if (!mounted) return;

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
    }
  }

  void _showUpdateStatusDialog(int id, String currentStatus) {
    String selectedStatus = currentStatus;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: _cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Update Status Custom',
                style: TextStyle(
                  color: _brown,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              content: DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Status Permintaan',
                  labelStyle: const TextStyle(
                    color: _mutedBrown,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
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
                  if (value != null) {
                    setDialogState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: _mutedBrown),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(dialogContext);

                    final result =
                        await ApiService.updateCustomRequestStatus(
                      id,
                      selectedStatus,
                    );

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result['message']),
                      ),
                    );

                    if (result['status']) {
                      _fetchRequests();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _terracotta,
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

  String _formatPrice(dynamic price) {
    final numPrice = double.tryParse(price.toString()) ?? 0;

    return numPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'processed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'processed':
        return 'DIPROSES';
      case 'completed':
        return 'SELESAI';
      case 'cancelled':
        return 'DIBATALKAN';
      default:
        return 'PENDING';
    }
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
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
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: _beige,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.dry_cleaning_outlined,
                size: 42,
                color: _terracotta,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum Ada Permintaan Custom',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _brown,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Permintaan rajutan dari pelanggan akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mutedBrown,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(dynamic req) {
    final String status = req['status'];

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _beige),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _beige.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.person_outline,
                    color: _terracotta,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERMINTAAN DARI',
                        style: TextStyle(
                          color: _mutedBrown,
                          fontSize: 9,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${req['customer_name']}',
                        style: const TextStyle(
                          color: _brown,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(status),
              ],
            ),
          ),

          if (req['reference_image'] != null)
            Image.network(
              req['reference_image'],
              height: 190,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150,
                  color: _beige,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: _mutedBrown,
                      size: 35,
                    ),
                  ),
                );
              },
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DETAIL PERMINTAAN',
                  style: TextStyle(
                    color: _terracotta,
                    fontSize: 10,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  '${req['title']}',
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${req['description']}',
                  style: const TextStyle(
                    color: _mutedBrown,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _cream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _beige.withOpacity(0.8),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _beige,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.payments_outlined,
                          color: _terracotta,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Expanded(
                        child: Text(
                          'Budget Pelanggan',
                          style: TextStyle(
                            color: _brown,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        'Rp ${_formatPrice(req['budget'])}',
                        style: const TextStyle(
                          color: _terracotta,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 17),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () => _showUpdateStatusDialog(
                      req['id'],
                      req['status'],
                    ),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'Ubah Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _terracotta,
                      side: const BorderSide(
                        color: _terracotta,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'KNOT & CO.',
                  style: TextStyle(
                    color: _terracotta,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Permintaan Custom',
                  style: TextStyle(
                    color: _brown,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Kelola permintaan rajutan pelanggan',
                  style: TextStyle(
                    color: _mutedBrown,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: _beige,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: _fetchRequests,
              icon: const Icon(
                Icons.refresh_rounded,
                color: _terracotta,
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
          color: _terracotta,
        ),
      );
    } else if (_requests.isEmpty) {
      content = _buildEmptyState();
    } else {
      content = RefreshIndicator(
        color: _terracotta,
        onRefresh: _fetchRequests,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
          itemCount: _requests.length,
          itemBuilder: (context, index) {
            final req = _requests[index];
            return _buildRequestCard(req);
          },
        ),
      );
    }

    if (widget.isFromTab) {
      return content;
    }

    return Scaffold(
      backgroundColor: _cream,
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