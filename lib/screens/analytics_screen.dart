import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const Color kOrange = Color(0xFFFF6B35);
  static const Color kDeep = Color(0xFFE84545);

  static const Map<String, Color> categoryColors = {
    'Biryani': Color(0xFFFF6B35),
    'BBQ': Color(0xFFE84545),
    'Drinks': Color(0xFF4ECDC4),
    'Desserts': Color(0xFFFF69B4),
    'Halwa Puri': Color(0xFFFFBE0B),
  };

  static const Map<String, IconData> categoryIcons = {
    'Biryani': Icons.rice_bowl,
    'BBQ': Icons.outdoor_grill,
    'Drinks': Icons.local_drink,
    'Desserts': Icons.cake,
    'Halwa Puri': Icons.breakfast_dining,
  };

  Future<Map<String, dynamic>> _fetchAnalytics() async {
    // Fetch orders
    final ordersSnap = await FirebaseFirestore.instance
        .collection('orders')
        .get();

    // Fetch menu items
    final menuSnap = await FirebaseFirestore.instance
        .collection('menuItems')
        .get();

    // Count item order frequency
    final Map<String, int> itemOrderCount = {};
    final Map<String, double> itemRevenue = {};
    final Map<String, String> itemCategory = {};
    final Map<String, double> itemPrice = {};

    int totalOrders = 0;
    int deliveredOrders = 0;
    int declinedOrders = 0;
    double totalRevenue = 0;

    for (final doc in ordersSnap.docs) {
      final data = doc.data();
      final status = data['status'] ?? 'pending';
      final amount = (data['totalAmount'] as num?)?.toDouble() ?? 0;

      totalOrders++;
      if (status == 'delivered') {
        deliveredOrders++;
        totalRevenue += amount;
      }
      if (status == 'declined') declinedOrders++;

      final items = data['items'] as List<dynamic>? ?? [];
      for (final item in items) {
        final name = item['name'] as String? ?? '';
        final qty = (item['quantity'] as num?)?.toInt() ?? 1;
        final price = (item['price'] as num?)?.toDouble() ?? 0;
        final cat = item['category'] as String? ?? '';

        itemOrderCount[name] = (itemOrderCount[name] ?? 0) + qty;
        itemRevenue[name] =
            (itemRevenue[name] ?? 0) + (price * qty);
        itemCategory[name] = cat;
        itemPrice[name] = price;
      }
    }

    // Sort by order count
    final sortedItems = itemOrderCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Category revenue breakdown
    final Map<String, double> catRevenue = {};
    final Map<String, int> catOrderCount = {};
    itemRevenue.forEach((name, rev) {
      final cat = itemCategory[name] ?? 'Other';
      catRevenue[cat] = (catRevenue[cat] ?? 0) + rev;
      catOrderCount[cat] =
          (catOrderCount[cat] ?? 0) + (itemOrderCount[name] ?? 0);
    });

    return {
      'totalOrders': totalOrders,
      'deliveredOrders': deliveredOrders,
      'declinedOrders': declinedOrders,
      'totalRevenue': totalRevenue,
      'totalMenuItems': menuSnap.docs.length,
      'sortedItems': sortedItems,
      'itemCategory': itemCategory,
      'itemRevenue': itemRevenue,
      'catRevenue': catRevenue,
      'catOrderCount': catOrderCount,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _fetchAnalytics(),
        builder: (context, snapshot) {
          return Column(
            children: [

              // ── HEADER ───────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kOrange, kDeep],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Analytics',
                            style: GoogleFonts.playfairDisplay(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text('Real-time insights',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
              ),

              // ── BODY ─────────────────────────────────────────────
              Expanded(
                child: () {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: kOrange));
                  }

                  final d = snapshot.data!;
                  final totalOrders = d['totalOrders'] as int;
                  final deliveredOrders = d['deliveredOrders'] as int;
                  final declinedOrders = d['declinedOrders'] as int;
                  final totalRevenue = d['totalRevenue'] as double;
                  final totalMenuItems = d['totalMenuItems'] as int;
                  final sortedItems = d['sortedItems']
                  as List<MapEntry<String, int>>;
                  final itemCategory =
                  d['itemCategory'] as Map<String, String>;
                  final itemRevenue =
                  d['itemRevenue'] as Map<String, double>;
                  final catRevenue =
                  d['catRevenue'] as Map<String, double>;
                  final catOrderCount =
                  d['catOrderCount'] as Map<String, int>;

                  final topItem =
                  sortedItems.isNotEmpty ? sortedItems.first : null;
                  final maxCount =
                  sortedItems.isNotEmpty ? sortedItems.first.value : 1;

                  return RefreshIndicator(
                    color: kOrange,
                    onRefresh: () async {
                      (context as Element).markNeedsBuild();
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // ── STAT CARDS ──────────────────────────
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.5,
                            children: [
                              _statCard('Total Orders',
                                  '$totalOrders',
                                  Icons.receipt_long_outlined,
                                  const Color(0xFFE6F1FB),
                                  const Color(0xFF185FA5)),
                              _statCard('Revenue',
                                  'Rs.${totalRevenue.toInt()}',
                                  Icons.payments_outlined,
                                  const Color(0xFFEAF3DE),
                                  const Color(0xFF3B6D11)),
                              _statCard('Delivered',
                                  '$deliveredOrders',
                                  Icons.delivery_dining_outlined,
                                  const Color(0xFFFFF0EA),
                                  kOrange),
                              _statCard('Menu Items',
                                  '$totalMenuItems',
                                  Icons.restaurant_menu_outlined,
                                  const Color(0xFFFAEEDA),
                                  const Color(0xFF854F0B)),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // ── TOP ORDERED ITEM ────────────────────
                          if (topItem != null) ...[
                            _sectionTitle('Most Ordered Item'),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [kOrange, kDeep],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: Colors.white
                                          .withValues(alpha: 0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      categoryIcons[itemCategory[
                                      topItem.key]] ??
                                          Icons.fastfood,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(topItem.key,
                                            style: GoogleFonts.playfairDisplay(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white)),
                                        Text(
                                          '${topItem.value} times ordered · Rs.${itemRevenue[topItem.key]?.toInt() ?? 0} earned',
                                          style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: Colors.white70),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white
                                          .withValues(alpha: 0.25),
                                      borderRadius:
                                      BorderRadius.circular(20),
                                    ),
                                    child: Text('#1',
                                        style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // ── ALL ITEMS RANKING ───────────────────
                          if (sortedItems.isNotEmpty) ...[
                            _sectionTitle('Items by Orders'),
                            const SizedBox(height: 10),
                            ...sortedItems.take(8).toList().asMap().entries.map(
                                  (entry) {
                                final rank = entry.key + 1;
                                final item = entry.value;
                                final cat = itemCategory[item.key] ?? '';
                                final color =
                                    categoryColors[cat] ?? kOrange;
                                final icon =
                                    categoryIcons[cat] ?? Icons.fastfood;
                                final pct = maxCount > 0
                                    ? item.value / maxCount
                                    : 0.0;

                                return Container(
                                  margin:
                                  const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                    BorderRadius.circular(16),
                                    border: Border.all(
                                        color: const Color(0xFFF0E8E4)),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          // Rank
                                          Container(
                                            width: 28,
                                            height: 28,
                                            decoration: BoxDecoration(
                                              color: rank == 1
                                                  ? const Color(0xFFFFBE0B)
                                                  : rank == 2
                                                  ? Colors.grey[300]
                                                  : rank == 3
                                                  ? const Color(
                                                  0xFFCD7F32)
                                                  : Colors.grey[100],
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text('$rank',
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 11,
                                                      fontWeight:
                                                      FontWeight.w700,
                                                      color: rank <= 3
                                                          ? Colors.white
                                                          : Colors.grey[600])),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Icon
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: color.withValues(
                                                  alpha: 0.1),
                                              borderRadius:
                                              BorderRadius.circular(10),
                                            ),
                                            child: Icon(icon,
                                                color: color, size: 18),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Text(item.key,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 13,
                                                        fontWeight:
                                                        FontWeight.w600,
                                                        color: const Color(
                                                            0xFF1A1A1A))),
                                                Text(cat,
                                                    style: GoogleFonts.poppins(
                                                        fontSize: 11,
                                                        color:
                                                        Colors.grey[500])),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                '${item.value}x',
                                                style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                    color: color),
                                              ),
                                              Text(
                                                'Rs.${itemRevenue[item.key]?.toInt() ?? 0}',
                                                style: GoogleFonts.poppins(
                                                    fontSize: 11,
                                                    color: Colors.grey[500]),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      // Progress bar
                                      ClipRRect(
                                        borderRadius:
                                        BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: pct,
                                          backgroundColor:
                                          color.withValues(alpha: 0.1),
                                          valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                              color),
                                          minHeight: 6,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                          ],

                          // ── CATEGORY BREAKDOWN ──────────────────
                          if (catRevenue.isNotEmpty) ...[
                            _sectionTitle('Revenue by Category'),
                            const SizedBox(height: 10),
                            ...catRevenue.entries.map((e) {
                              final color =
                                  categoryColors[e.key] ?? kOrange;
                              final icon =
                                  categoryIcons[e.key] ?? Icons.fastfood;
                              final count = catOrderCount[e.key] ?? 0;
                              final maxRev = catRevenue.values
                                  .reduce((a, b) => a > b ? a : b);
                              final pct =
                              maxRev > 0 ? e.value / maxRev : 0.0;

                              return Container(
                                margin:
                                const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                  BorderRadius.circular(16),
                                  border: Border.all(
                                      color: const Color(0xFFF0E8E4)),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: color.withValues(
                                                alpha: 0.1),
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                          child: Icon(icon,
                                              color: color, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(e.key,
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 13,
                                                      fontWeight:
                                                      FontWeight.w600)),
                                              Text('$count orders',
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 11,
                                                      color:
                                                      Colors.grey[500])),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          'Rs.${e.value.toInt()}',
                                          style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: color),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ClipRRect(
                                      borderRadius:
                                      BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: pct,
                                        backgroundColor:
                                        color.withValues(alpha: 0.1),
                                        valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                            color),
                                        minHeight: 6,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],

                          // ── ORDER SUMMARY ───────────────────────
                          const SizedBox(height: 20),
                          _sectionTitle('Order Summary'),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _summaryTile(
                                  'Delivered',
                                  '$deliveredOrders',
                                  const Color(0xFFEAF3DE),
                                  const Color(0xFF3B6D11),
                                  Icons.check_circle_outline,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _summaryTile(
                                  'Declined',
                                  '$declinedOrders',
                                  const Color(0xFFFCEBEB),
                                  const Color(0xFFA32D2D),
                                  Icons.cancel_outlined,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _summaryTile(
                                  'Pending',
                                  '${totalOrders - deliveredOrders - declinedOrders}',
                                  const Color(0xFFFFF0EA),
                                  kOrange,
                                  Icons.hourglass_empty,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title,
        style: GoogleFonts.playfairDisplay(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1A1A1A)));
  }

  Widget _statCard(String label, String value, IconData icon, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: fg)),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: fg.withValues(alpha: 0.7))),
        ],
      ),
    );
  }

  Widget _summaryTile(String label, String value, Color bg, Color fg, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: fg)),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: fg.withValues(alpha: 0.8))),
        ],
      ),
    );
  }
}