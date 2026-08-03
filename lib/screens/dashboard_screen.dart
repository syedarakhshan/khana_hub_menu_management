import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/add_dish_sheet.dart';

import 'customer_management_screen.dart';
import 'orders_management_screen.dart';
import 'analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  static const Color kOrange = Color(0xFFFF6B35);
  static const Color kCream = Color(0xFFFFF8F5);

  String _selectedCategory = "All";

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

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Logout',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to logout?',
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: GoogleFonts.poppins(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kOrange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await _authService.logout();
            },
            child: Text('Logout', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _openAddDishSheet() {
    final user = _authService.currentUser;
    if (user == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddDishSheet(
        firestoreService: _firestoreService,
        userId: user.uid,
        categoryColors: categoryColors,
        categoryIcons: categoryIcons,
      ),
    );
  }

  List<QueryDocumentSnapshot> _filterDocs(
      List<QueryDocumentSnapshot> docs) {
    if (_selectedCategory == "All") return docs;
    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['category'] == _selectedCategory;
    }).toList();
  }

  Widget _filterChips() {
    final categories = ["All", ...categoryColors.keys];

    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == cat;
          final color = cat == "All" ? kOrange : (categoryColors[cat] ?? kOrange);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey[300]!,
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected && cat == "All")
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(Icons.check,
                            size: 14, color: Colors.white),
                      ),
                    if (cat != "All")
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          categoryIcons[cat] ?? Icons.fastfood,
                          size: 14,
                          color: isSelected ? Colors.white : color,
                        ),
                      ),
                    Text(
                      cat,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    if (user == null) {
      return const Scaffold(
          body: Center(child: Text("User not logged in")));
    }

    final email = user.email ?? '';
    final displayName = user.displayName;

    return Scaffold(
      backgroundColor: kCream,
      body: SafeArea(
        child: Column(
          children: [

            // ── HEADER ───────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFE84545)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Row(
                children: [
                  _headerButton(
                    icon: Icons.people_alt_outlined,
                    label: 'Customers',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const CustomerManagementScreen()),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text('Khana Hub 🍽️',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.playfairDisplay(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text(
                          displayName ?? email,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _headerButton(
                        icon: Icons.receipt_long_outlined,
                        label: 'Orders',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                              const OrdersManagementScreen()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _headerButton(
                        icon: Icons.bar_chart_rounded,
                        label: 'Stats',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AnalyticsScreen()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _headerButton(
                        icon: Icons.logout_rounded,
                        label: 'Logout',
                        onTap: _showLogoutDialog,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── FILTER BAR ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _filterChips(),
            ),

            const SizedBox(height: 10),

            // ── MENU LIST ────────────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                // Uses shared stream — both managers see all items
                stream: _firestoreService.getMenuItemsStream(user.uid),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: kOrange));
                  }

                  final docs = _filterDocs(snapshot.data!.docs);

                  if (docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_menu,
                              size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text('No items yet',
                              style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey[400],
                                  fontWeight: FontWeight.w500)),
                          Text('Tap + to add your first dish',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey[400])),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 4),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final data =
                      docs[i].data() as Map<String, dynamic>;
                      final addedByMe =
                          data['userId'] == user.uid;

                      return MenuItemCard(
                        docId: docs[i].id,
                        name: data['name'] ?? '',
                        category: data['category'] ?? '',
                        price: (data['price'] ?? 0).toDouble(),
                        imageUrl: data['imageUrl'],
                        categoryColor:
                        categoryColors[data['category']] ??
                            kOrange,
                        categoryIcon:
                        categoryIcons[data['category']] ??
                            Icons.fastfood,
                        addedByMe: addedByMe,  // ← shows badge
                        onDelete: addedByMe
                            ? () => _firestoreService
                            .deleteMenuItem(docs[i].id)
                            : null, // ← can only delete own dishes
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kOrange,
        onPressed: _openAddDishSheet,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: Colors.white.withValues(alpha: 0.6), width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}