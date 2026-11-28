
import 'package:flutter/material.dart';
import 'order_page.dart';
import 'owner_custom_page.dart';

class OwnerHistoryPage extends StatelessWidget {
  const OwnerHistoryPage({super.key});

  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _brown = Color(0xFF382D27);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _beige = Color(0xFFF1E5D6);
  static const Color _muted = Color(0xFF968477);

  static const String _headingFont = 'CormorantGaramond';
  static const String _bodyFont = 'DMSans';

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: _bodyFont,
        ),
        primaryTextTheme:
            Theme.of(context).primaryTextTheme.apply(
          fontFamily: _bodyFont,
        ),
      ),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: _cream,

          appBar: AppBar(
            backgroundColor: _cream,
            foregroundColor: _brown,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 65,
            titleSpacing: 22,

            title: const Text(
              'Kelola Transaksi',
              style: TextStyle(
                fontFamily: _bodyFont,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _brown,
              ),
            ),

            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(0),
              child: Container(
                height: 1,
                color: _beige.withOpacity(0.65),
              ),
            ),
          ),

          body: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;

                final bool isDesktop = width >= 950;
                final bool isTablet = width >= 600 && width < 950;

                final double maxWidth =
                    isDesktop ? 1180 : isTablet ? 780 : 540;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth,
                    ),
                    child: Column(
                      children: [

                        // =================================
                        // HEADER
                        // =================================

                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            width < 400 ? 18 : 25,
                            isDesktop ? 28 : 22,
                            width < 400 ? 18 : 25,
                            20,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [

                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                children: [

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [

                                        const Text(
                                          'ORDER MANAGEMENT',
                                          style: TextStyle(
                                            fontFamily: _bodyFont,
                                            color: _terracotta,
                                            fontSize: 9,
                                            fontWeight:
                                                FontWeight.w700,
                                            letterSpacing: 2,
                                          ),
                                        ),

                                        const SizedBox(height: 7),

                                        Text(
                                          'Manage Your Orders.',
                                          style: TextStyle(
                                            fontFamily: _headingFont,
                                            fontSize: isDesktop
                                                ? 39
                                                : 33,
                                            fontWeight:
                                                FontWeight.w700,
                                            height: 1.05,
                                            color: _brown,
                                          ),
                                        ),

                                        const SizedBox(height: 7),

                                        const Text(
                                          'Pantau pesanan pelanggan dan '
                                          'kelola setiap permintaan custom '
                                          'dalam satu tempat.',
                                          style: TextStyle(
                                            fontFamily: _bodyFont,
                                            color: _muted,
                                            fontSize: 11,
                                            height: 1.7,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  if (isDesktop) ...[
                                    const SizedBox(width: 15),

                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 15,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _beige,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.receipt_long_outlined,
                                            color: _terracotta,
                                            size: 18,
                                          ),
                                          SizedBox(width: 9),
                                          Text(
                                            'TRANSACTION CENTER',
                                            style: TextStyle(
                                              fontFamily: _bodyFont,
                                              fontSize: 9,
                                              fontWeight:
                                                  FontWeight.w700,
                                              letterSpacing: 0.8,
                                              color: _brown,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),

                              const SizedBox(height: 23),

                              // =================================
                              // CUSTOM TAB NAVIGATION
                              // =================================

                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: _beige,
                                  borderRadius:
                                      BorderRadius.circular(14),
                                ),
                                child: TabBar(
                                  indicator: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _brown.withOpacity(0.05),
                                        blurRadius: 7,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),

                                  indicatorSize:
                                      TabBarIndicatorSize.tab,

                                  dividerColor: Colors.transparent,

                                  labelColor: _terracotta,
                                  unselectedLabelColor:
                                      _brown.withOpacity(0.60),

                                  labelStyle: const TextStyle(
                                    fontFamily: _bodyFont,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),

                                  unselectedLabelStyle:
                                      const TextStyle(
                                    fontFamily: _bodyFont,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),

                                  overlayColor:
                                      WidgetStateProperty.all(
                                    Colors.transparent,
                                  ),

                                  splashFactory:
                                      NoSplash.splashFactory,

                                  indicatorPadding:
                                      EdgeInsets.zero,

                                  tabs: const [

                                    Tab(
                                      height: 47,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.shopping_bag_outlined,
                                            size: 17,
                                          ),
                                          SizedBox(width: 8),
                                          Text('Pesanan Biasa'),
                                        ],
                                      ),
                                    ),

                                    Tab(
                                      height: 47,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.design_services_outlined,
                                            size: 17,
                                          ),
                                          SizedBox(width: 8),
                                          Text('Custom Rajut'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // =================================
                        // TAB CONTENT
                        // =================================

                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: _cream,
                              border: Border(
                                top: BorderSide(
                                  color: _beige.withOpacity(0.7),
                                  width: 1,
                                ),
                              ),
                            ),

                            child: const TabBarView(
                              physics: BouncingScrollPhysics(),
                              children: [

                                OrderPage(
                                  isFromTab: true,
                                ),

                                OwnerCustomPage(
                                  isFromTab: true,
                                ),

                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
