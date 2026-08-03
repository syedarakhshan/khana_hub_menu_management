import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/order_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'user_orders_screen.dart';

class UserHomeScreen extends StatefulWidget {
  final AppUser appUser;
  const UserHomeScreen({super.key, required this.appUser});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  // Cart: key = docId, value = {data + quantity}
  final Map<String, Map<String, dynamic>> _cart = {};
  String _selectedCategory = 'All';

  static const Color kOrange = Color(0xFFFF6B35);
  static const Color kCream = Color(0xFFFFF8F5);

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

  // ── Cart helpers ──────────────────────────────────────────────────────────
  int get _cartCount =>
      _cart.values.fold(0, (sum, item) => sum + (item['quantity'] as int));

  double get _cartTotal => _cart.values.fold(
      0,
          (sum, item) =>
      sum + ((item['price'] as double) * (item['quantity'] as int)));

  void _addToCart(String docId, Map<String, dynamic> data) {
    setState(() {
      if (_cart.containsKey(docId)) {
        _cart[docId]!['quantity']++;
      } else {
        _cart[docId] = {...data, 'quantity': 1};
      }
    });
  }

  void _removeFromCart(String docId) {
    setState(() {
      if (_cart.containsKey(docId)) {
        if (_cart[docId]!['quantity'] > 1) {
          _cart[docId]!['quantity']--;
        } else {
          _cart.remove(docId);
        }
      }
    });
  }

  // ── Place Order ───────────────────────────────────────────────────────────
  void _showCartSheet() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Your cart is empty!', style: GoogleFonts.poppins()),
          backgroundColor: Colors.grey[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text('Your Order',
                    style: GoogleFonts.playfairDisplay(
                        fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),

                // Cart items
                ..._cart.entries.map((entry) {
                  final item = entry.value;
                  final color =
                      categoryColors[item['category']] ?? kOrange;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            categoryIcons[item['category']] ??
                                Icons.fastfood,
                            color: color,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(item['name'],
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500)),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                _removeFromCart(entry.key);
                                setModalState(() {});
                                if (_cart.isEmpty) Navigator.pop(ctx);
                              },
                              child: Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.remove, size: 14),
                              ),
                            ),
                            Padding(
                              padding:
                              const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('${item['quantity']}',
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14)),
                            ),
                            GestureDetector(
                              onTap: () {
                                _addToCart(entry.key, item);
                                setModalState(() {});
                              },
                              child: Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: kOrange,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.add,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Rs. ${((item['price'] as double) * (item['quantity'] as int)).toInt()}',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: kOrange,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

                const Divider(height: 24),

                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600, fontSize: 16)),
                    Text('Rs. ${_cartTotal.toInt()}',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: kOrange)),
                  ],
                ),
                const SizedBox(height: 16),

                // Note field
                TextField(
                  controller: noteController,
                  decoration: InputDecoration(
                    hintText: 'Add a note (optional)...',
                    hintStyle: GoogleFonts.poppins(
                        color: Colors.grey[400], fontSize: 13),
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
                const SizedBox(height: 20),

                // Place Order button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await _placeOrder(noteController.text.trim());
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline, size: 20),
                        const SizedBox(width: 8),
                        Text('Place Order • Rs. ${_cartTotal.toInt()}',
                            style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _placeOrder(String note) async {
    final items = _cart.entries
        .map((e) => OrderItem(
      name: e.value['name'],
      category: e.value['category'],
      price: (e.value['price'] as double),
      quantity: e.value['quantity'],
      imageUrl: e.value['imageUrl'],
    ))
        .toList();

    await _firestoreService.placeOrder(
      userId: widget.appUser.uid,
      userEmail: widget.appUser.email,
      userName: widget.appUser.displayName ?? widget.appUser.email,
      items: items,
      totalAmount: _cartTotal,
      note: note,
    );

    setState(() => _cart.clear());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text('Order placed successfully! 🎉',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
            ],
          ),
          backgroundColor: const Color(0xFF2ECC71),
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: SafeArea(
        child: Column(
          children: [
            // ── HEADER ─────────────────────────────────────────────────────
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
                  // Avatar
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.3),
                    radius: 22,
                    child: Text(
                      (widget.appUser.displayName?.isNotEmpty == true
                          ? widget.appUser.displayName![0]
                          : widget.appUser.email[0])
                          .toUpperCase(),
                      style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ZaiQa 🍽️',
                          style: GoogleFonts.playfairDisplay(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        Text(
                          widget.appUser.displayName ?? widget.appUser.email,
                          style: GoogleFonts.poppins(
                              fontSize: 11, color: Colors.white70),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // My Orders button
                  _headerBtn(
                    icon: Icons.receipt_long_outlined,
                    label: 'My Orders',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => UserOrdersScreen(
                            userId: widget.appUser.uid),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Logout button
                  _headerBtn(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    onTap: _showLogoutDialog,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── CATEGORY FILTER ────────────────────────────────────────────
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: ['All', ...categoryColors.keys].map((cat) {
                  final isSelected = _selectedCategory == cat;
                  final color = categoryColors[cat] ?? kOrange;
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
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
                            color: color.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                            : [],
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.grey[700],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 8),

            // ── MENU GRID ──────────────────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestoreService.getAllMenuItemsStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child:
                        CircularProgressIndicator(color: kOrange));
                  }

                  var docs = snapshot.data!.docs;

                  // Filter by category
                  if (_selectedCategory != 'All') {
                    docs = docs.where((doc) {
                      final d = doc.data() as Map<String, dynamic>;
                      return d['category'] == _selectedCategory;
                    }).toList();
                  }

                  if (docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.restaurant_menu,
                              size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          Text('No items available',
                              style: GoogleFonts.poppins(
                                  color: Colors.grey[400], fontSize: 15)),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (ctx, i) {
                      final data =
                      docs[i].data() as Map<String, dynamic>;
                      final docId = docs[i].id;
                      final color =
                          categoryColors[data['category']] ?? kOrange;
                      final icon =
                          categoryIcons[data['category']] ?? Icons.fastfood;
                      final qty = _cart[docId]?['quantity'] as int? ?? 0;

                      return _MenuCard(
                        docId: docId,
                        data: data,
                        color: color,
                        icon: icon,
                        quantity: qty,
                        onAdd: () => _addToCart(docId, data),
                        onRemove: () => _removeFromCart(docId),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ── Cart FAB ─────────────────────────────────────────────────────────
      floatingActionButton: _cartCount > 0
          ? FloatingActionButton.extended(
        backgroundColor: kOrange,
        onPressed: _showCartSheet,
        icon: const Icon(Icons.shopping_cart, color: Colors.white),
        label: Text(
          '$_cartCount item${_cartCount > 1 ? 's' : ''} • Rs. ${_cartTotal.toInt()}',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
      )
          : null,
    );
  }

  Widget _headerBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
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

// ── Menu Item Card for Customer ───────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final Color color;
  final IconData icon;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _MenuCard({
    required this.docId,
    required this.data,
    required this.color,
    required this.icon,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = data['imageUrl'] as String?;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final price = (data['price'] ?? 0).toDouble();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image / Placeholder
          ClipRRect(
            borderRadius:
            const BorderRadius.vertical(top: Radius.circular(20)),
            child: hasImage
                ? Image.network(imageUrl,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(color, icon))
                : _placeholder(color, icon),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['name'] ?? '',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Rs. ${price.toInt()}',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color),
                ),
                const SizedBox(height: 8),
                // Add/Remove controls
                quantity == 0
                    ? SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onAdd,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding:
                      const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('Add',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                )
                    : Row(
                  children: [
                    GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child:
                        const Icon(Icons.remove, size: 14),
                      ),
                    ),
                    Expanded(
                      child: Text('$quantity',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                    ),
                    GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add,
                            size: 14, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder(Color color, IconData icon) {
    return Container(
      height: 110,
      width: double.infinity,
      color: color.withOpacity(0.1),
      child: Icon(icon, size: 40, color: color.withOpacity(0.4)),
    );
  }
}