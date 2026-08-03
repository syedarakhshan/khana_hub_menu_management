import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String name;
  final String category;
  final double price;
  final int quantity;
  final String? imageUrl;

  OrderItem({
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category,
    'price': price,
    'quantity': quantity,
    'imageUrl': imageUrl ?? '',
  };

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    name: map['name'] ?? '',
    category: map['category'] ?? '',
    price: (map['price'] as num).toDouble(),
    quantity: (map['quantity'] as num).toInt(),
    imageUrl: map['imageUrl'],
  );
}

// status: 'pending' | 'confirmed' | 'delivered' | 'declined'
class MenuOrder {
  final String id;
  final String userId;
  final String userEmail;
  final String userName;
  final List<OrderItem> items;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final String? note;

  MenuOrder({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.note,
  });

  factory MenuOrder.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuOrder(
      id: doc.id,
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
      userName: data['userName'] ?? 'Customer',
      items: (data['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt:
      (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: data['note'],
    );
  }
}