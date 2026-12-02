import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';
import '../services/cart_manager.dart';

import 'add_product_page.dart';
import 'profile_page.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';
import 'owner_history_page.dart';
import 'customer_history_page.dart';
import 'verification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<dynamic> _products = [];
  bool _isLoading = true;
  String _role = '';
  int _currentIndex = 0;
  bool _isVerified = false;

  static const Color cream = Color(0xFFFFF9F1);
  static const Color brown = Color(0xFF382D27);
  static const Color terracotta = Color(0xFFB96848);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _role = prefs.getString('role') ?? 'customer';
    });

    final profile = await ApiService.getProfile();

    if (profile['status']) {
      setState(() {
        _isVerified = profile['data']['is_verified'] == 1 ||
            profile['data']['is_verified'] == true;
      });
    }

    _fetchProducts();
  }

  void _fetchProducts() async {
    setState(() => _isLoading = true);

    final result = await ApiService.getProducts();

    if (result['status']) {
      setState(() {
        _products = result['data'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message'] ?? 'Gagal mengambil produk',
          ),
        ),
      );
    }
  }

  String _formatPrice(dynamic price) {
    final numPrice = double.tryParse(price.toString()) ?? 0;
    String priceStr = numPrice.toStringAsFixed(0);

    return priceStr.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Widget _buildProductCard(dynamic product) {
    final int stock =
        int.tryParse(product['stock'].toString()) ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailPage(
              product: product,
            ),
          ),
        );

        if (result == true) {
          _fetchProducts();
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: beige,
            width: 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  product['image_url'] != null
                      ? Image.network(
                          product['image_url'],
                          fit: BoxFit.cover,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return Container(
                              color: beige,
                              child: const Icon(
                                Icons.image_outlined,
                                size: 40,
                                color: brown,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: beige,
                          child: const Icon(
                            Icons.image_outlined,
                            size: 40,
                            color: brown,
                          ),
                        ),

                  if (stock <= 0)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: brown,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Sold Out',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['category_name'] ?? 'Handmade',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: terracotta,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    product['name'] ?? 'Produk Rajutan',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: brown,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ${_formatPrice(product['price'])}',
                    style: const TextStyle(
                      color: terracotta,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    stock > 0 ? 'Stock: $stock' : 'Out of stock',
                    style: TextStyle(
                      fontSize: 10,
                      color: stock > 0
                          ? Colors.grey[600]
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: terracotta,
        ),
      );
    }

    if (_products.isEmpty) {
      return const Center(
        child: Text('Belum ada produk rajutan.'),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int columns = 2;

        if (constraints.maxWidth >= 1100) {
          columns = 5;
        } else if (constraints.maxWidth >= 850) {
          columns = 4;
        } else if (constraints.maxWidth >= 600) {
          columns = 3;
        }

        final bool isWide = constraints.maxWidth >= 850;

        return RefreshIndicator(
          color: terracotta,
          onRefresh: () async {
            _fetchProducts();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              isWide ? 30 : 16,
              22,
              isWide ? 30 : 16,
              35,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1400,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(
                        isWide ? 34 : 22,
                      ),
                      decoration: BoxDecoration(
                        color: beige,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: LayoutBuilder(
                        builder: (context, bannerConstraints) {
                          final bool bannerWide =
                              bannerConstraints.maxWidth >= 650;

                          return Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'HANDMADE COLLECTION',
                                      style: TextStyle(
                                        color: terracotta,
                                        fontSize: 10,
                                        letterSpacing: 2,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Little things,\nmade with care.',
                                      style: TextStyle(
                                        fontFamily:
                                            'CormorantGaramond',
                                        color: brown,
                                        fontSize: isWide ? 39 : 31,
                                        fontWeight: FontWeight.w700,
                                        height: 1.12,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Temukan karya rajutan unik yang dibuat\n'
                                      'dengan penuh perhatian dan kreativitas.',
                                      style: TextStyle(
                                        color: mutedBrown,
                                        fontSize: 12,
                                        height: 1.7,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: terracotta,
                                        borderRadius:
                                            BorderRadius.circular(30),
                                      ),
                                      child: const Text(
                                        'EXPLORE COLLECTION',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (bannerWide) ...[
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 3,
                                  child: Container(
                                    height: 190,
                                    decoration: BoxDecoration(
                                      color: cream.withOpacity(0.65),
                                      borderRadius:
                                          BorderRadius.circular(16),
                                    ),
                                    child: Center(
                                      child: Image.asset(
                                        'assets/image.png',
                                        width: 145,
                                        height: 145,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 32),

                    const Text(
                      'Made for you.',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        color: brown,
                        fontSize: 29,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Temukan produk favoritmu.',
                      style: TextStyle(
                        color: mutedBrown,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 20),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _products.length,
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 18,
                        childAspectRatio:
                            constraints.maxWidth < 400 ? 0.62 : 0.72,
                      ),
                      itemBuilder: (context, index) {
                        return _buildProductCard(
                          _products[index],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_currentIndex == 0) {
      return _buildHomeContent();
    } else if (_currentIndex == 1) {
      if (_role == 'owner') {
        return const OwnerHistoryPage();
      } else {
        return const CustomerHistoryPage();
      }
    } else if (_currentIndex == 2) {
      return const ProfilePage();
    }

    return const SizedBox();
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final bool isSelected = _currentIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => _currentIndex = index);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: isSelected ? beige : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 21,
                color: isSelected ? terracotta : mutedBrown,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: isSelected ? brown : mutedBrown,
                    fontSize: 13,
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: terracotta,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      width: 245,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 90,
                  height: 90,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                const Text(
                  'KNOT & CO',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    color: brown,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'HANDMADE COLLECTION',
                  style: TextStyle(
                    color: mutedBrown,
                    fontSize: 8,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 35),

          const Padding(
            padding: EdgeInsets.only(left: 14, bottom: 12),
            child: Text(
              'MENU',
              style: TextStyle(
                color: mutedBrown,
                fontSize: 9,
                letterSpacing: 1.8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          _buildSidebarItem(
            icon: Icons.grid_view_rounded,
            title: 'Discover',
            index: 0,
          ),

          _buildSidebarItem(
            icon: Icons.receipt_long_outlined,
            title: _role == 'owner' ? 'Orders' : 'History',
            index: 1,
          ),

          _buildSidebarItem(
            icon: Icons.person_outline_rounded,
            title: 'Profile',
            index: 2,
          ),

          const Spacer(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String title = 'KNOT & CO';

    if (_currentIndex == 1) {
      title = _role == 'owner'
          ? 'Kelola Transaksi'
          : 'Riwayat Saya';
    } else if (_currentIndex == 2) {
      title = 'Profil Saya';
    }

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: 'DMSans',
        ),
        primaryTextTheme:
            Theme.of(context).primaryTextTheme.apply(
          fontFamily: 'DMSans',
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isDesktop = constraints.maxWidth >= 850;

          return Scaffold(
            backgroundColor: cream,

            appBar: AppBar(
              backgroundColor: cream,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              titleSpacing: isDesktop ? 28 : 20,
              title: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'CormorantGaramond',
                  color: brown,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              actions: [
                if (_currentIndex == 0)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: beige,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _role == 'owner' ? 'SELLER' : 'SHOP',
                          style: const TextStyle(
                            color: terracotta,
                            fontSize: 9,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                if (_role == 'customer' && _currentIndex == 0)
                  IconButton(
                    icon: Badge(
                      label: Text(
                        CartManager.cartItems.length.toString(),
                      ),
                      isLabelVisible:
                          CartManager.cartItems.isNotEmpty,
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: brown,
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartPage(),
                        ),
                      );

                      setState(() {});
                    },
                  ),

                const SizedBox(width: 8),
              ],
            ),

            body: SafeArea(
              child: isDesktop
                  ? Row(
                      children: [
                        _buildDesktopSidebar(),
                        Expanded(
                          child: Container(
                            color: cream,
                            child: _buildBody(),
                          ),
                        ),
                      ],
                    )
                  : _buildBody(),
            ),

            floatingActionButton:
                (_role == 'owner' && _currentIndex == 0)
                    ? FloatingActionButton(
                        onPressed: () {
                          if (!_isVerified) {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text(
                                  "Akun Belum Terverifikasi",
                                ),
                                content: const Text(
                                  "Kamu harus memverifikasi akun "
                                  "(Upload KTP) terlebih dahulu "
                                  "sebelum bisa menambahkan produk.",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text("Batal"),
                                  ),
                                                                    ElevatedButton(
                                    onPressed: () async { // UBAH JADI ASYNC
                                      Navigator.pop(context);

                                      // TUNGGU SAMPAI USER SELESAI DI HALAMAN VERIFIKASI
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const VerificationPage(),
                                        ),
                                      );
                                      
                                      // SETELAH BALIK, TARIK DATA ULANG DARI DATABASE
                                      _loadUserData(); 
                                    },
                                    child: const Text(
                                      "Verifikasi Sekarang",
                                    ),
                                  ),
                                ],
                              ),
                            );

                            return;
                          }

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AddProductPage(),
                            ),
                          ).then((result) {
                            if (result == true) {
                              _fetchProducts();
                            }
                          });
                        },
                        backgroundColor: Colors.brown,
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                        ),
                      )
                    : null,

            bottomNavigationBar: isDesktop
                ? null
                : Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.brown.withOpacity(0.08),
                          blurRadius: 15,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: BottomNavigationBar(
                      currentIndex: _currentIndex,
                      onTap: (index) {
                        setState(() => _currentIndex = index);
                      },
                      backgroundColor: Colors.white,
                      elevation: 0,
                      selectedItemColor: terracotta,
                      unselectedItemColor: Colors.grey[400],
                      selectedLabelStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 10,
                      ),
                      type: BottomNavigationBarType.fixed,
                      items: [
                        const BottomNavigationBarItem(
                          icon: Icon(Icons.home_outlined),
                          activeIcon: Icon(Icons.home_rounded),
                          label: 'Discover',
                        ),
                        BottomNavigationBarItem(
                          icon: const Icon(
                            Icons.receipt_long_outlined,
                          ),
                          activeIcon: const Icon(
                            Icons.receipt_long,
                          ),
                          label: _role == 'owner'
                              ? 'Orders'
                              : 'History',
                        ),
                        const BottomNavigationBarItem(
                          icon: Icon(Icons.person_outline),
                          activeIcon: Icon(Icons.person),
                          label: 'Profile',
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}