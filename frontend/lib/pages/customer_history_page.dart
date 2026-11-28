
import 'package:flutter/material.dart';
import 'order_page.dart';
import 'my_custom_requests_page.dart';

class CustomerHistoryPage extends StatelessWidget {
  const CustomerHistoryPage({super.key});

  // COLORS
  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _brown = Color(0xFF382D27);
  static const Color _beige = Color(0xFFF1E5D6);
  static const Color _mutedBrown = Color(0xFF968477);

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: 'DMSans',
        ),
      ),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: _cream,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final bool isDesktop =
                  constraints.maxWidth >= 850;

              final bool isTablet =
                  constraints.maxWidth >= 600;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1100,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop
                          ? 35
                          : isTablet
                              ? 25
                              : 16,
                      vertical: isDesktop ? 28 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        // HEADER
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _beige,
                                borderRadius:
                                    BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.receipt_long_outlined,
                                color: _terracotta,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'MY ACTIVITY',
                                    style: TextStyle(
                                      color: _terracotta,
                                      fontSize: 9,
                                      letterSpacing: 2,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  Text(
                                    'Riwayat Saya',
                                    style: TextStyle(
                                      fontFamily:
                                          'CormorantGaramond',
                                      color: _brown,
                                      fontSize:
                                          isDesktop ? 32 : 27,
                                      fontWeight:
                                          FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            if (isDesktop)
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: _beige,
                                  borderRadius:
                                      BorderRadius.circular(30),
                                ),
                                child: const Text(
                                  'KNOT & CO.',
                                  style: TextStyle(
                                    color: _terracotta,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Pantau pesanan dan permintaan rajutan '
                          'custom kamu di sini.',
                          style: TextStyle(
                            color: _mutedBrown,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),

                        SizedBox(
                          height: isDesktop ? 28 : 22,
                        ),

                        // MAIN CONTENT CARD
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(20),
                              border: Border.all(
                                color: _beige,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _brown.withOpacity(0.035),
                                  blurRadius: 18,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [

                                // TAB MENU
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    isDesktop ? 24 : 14,
                                    18,
                                    isDesktop ? 24 : 14,
                                    14,
                                  ),
                                  child: Container(
                                    height: 48,
                                    padding:
                                        const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: _cream,
                                      borderRadius:
                                          BorderRadius.circular(13),
                                    ),
                                    child: TabBar(
                                      indicatorSize:
                                          TabBarIndicatorSize.tab,
                                      dividerColor:
                                          Colors.transparent,

                                      indicator: BoxDecoration(
                                        color: _terracotta,
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _terracotta
                                                .withOpacity(0.18),
                                            blurRadius: 7,
                                            offset:
                                                const Offset(0, 3),
                                          ),
                                        ],
                                      ),

                                      labelColor: Colors.white,
                                      unselectedLabelColor: _brown,

                                      labelStyle:
                                          const TextStyle(
                                        fontFamily: 'DMSans',
                                        fontSize: 12,
                                        fontWeight:
                                            FontWeight.w700,
                                      ),

                                      unselectedLabelStyle:
                                          const TextStyle(
                                        fontFamily: 'DMSans',
                                        fontSize: 12,
                                        fontWeight:
                                            FontWeight.w500,
                                      ),

                                      tabs: const [
                                        Tab(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .center,
                                            children: [
                                              Icon(
                                                Icons
                                                    .shopping_bag_outlined,
                                                size: 17,
                                              ),
                                              SizedBox(width: 7),
                                              Text(
                                                'Pesanan Biasa',
                                              ),
                                            ],
                                          ),
                                        ),

                                        Tab(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .center,
                                            children: [
                                              Icon(
                                                Icons
                                                    .content_cut_rounded,
                                                size: 17,
                                              ),
                                              SizedBox(width: 7),
                                              Text(
                                                'Custom Rajut',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // DIVIDER
                                const Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: _cream,
                                ),

                                // TAB CONTENT
                                const Expanded(
                                  child: TabBarView(
                                    children: [
                                      OrderPage(
                                        isFromTab: true,
                                      ),

                                      MyCustomRequestsPage(
                                        isFromTab: true,
                                      ),
                                    ],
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
            },
          ),
        ),
      ),
    );
  }
}
