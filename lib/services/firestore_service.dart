import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String _menuCollection = 'menuItems';
  final String _ordersCollection = 'orders';

  // ════════════════════════════════════════════════════════════════
  //  MENU ITEMS
  // ════════════════════════════════════════════════════════════════

  Future<void> addMenuItem({
    required String name,
    required String category,
    required double price,
    required String userId,   // still saved so we know who added it
    String? imageUrl,
  }) async {
    await _db.collection(_menuCollection).add({
      'name': name,
      'category': category,
      'price': price,
      'userId': userId,
      'imageUrl': imageUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Both managers see ALL menu items (shared dashboard) ───────────
  Stream<QuerySnapshot> getMenuItemsStream(String userId) {
    return _db
        .collection(_menuCollection)
        .snapshots(); // ← no userId filter = shared menu
  }

  // Customers also see all items
  Stream<QuerySnapshot> getAllMenuItemsStream() {
    return _db.collection(_menuCollection).snapshots();
  }

  // ── Any manager can delete any dish ───────────────────────────────
  Future<void> deleteMenuItem(String docId) async {
    await _db.collection(_menuCollection).doc(docId).delete();
  }

  // ════════════════════════════════════════════════════════════════
  //  ORDERS
  // ════════════════════════════════════════════════════════════════

  Future<void> placeOrder({
    required String userId,
    required String userEmail,
    required String userName,
    required List<OrderItem> items,
    required double totalAmount,
    String? note,
  }) async {
    await _db.collection(_ordersCollection).add({
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'items': items.map((e) => e.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': 'pending',
      'note': note ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Both managers see ALL orders
  Stream<QuerySnapshot> getAllOrdersStream() {
    return _db.collection(_ordersCollection).snapshots();
  }

  // Customer sees only their own orders
  Stream<QuerySnapshot> getUserOrdersStream(String userId) {
    return _db
        .collection(_ordersCollection)
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db
        .collection(_ordersCollection)
        .doc(orderId)
        .update({'status': status});
  }

  Future<void> deleteOrder(String orderId) async {
    await _db.collection(_ordersCollection).doc(orderId).delete();
  }
}