import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';

class UserOrdersScreen extends StatelessWidget {
  final String userId;
  const UserOrdersScreen({super.key, required this.userId});

  static const Color kOrange = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      appBar: AppBar(
        backgroundColor: kOrange,
        foregroundColor: Colors.white,
        title: Text('My Orders',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.bold, color: Colors.white)),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getUserOrdersStream(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: kOrange));
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style: GoogleFonts.poppins(color: Colors.red)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long,
                      size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text('No orders yet',
                      style: GoogleFonts.poppins(
                          color: Colors.grey[400], fontSize: 15)),
                  Text('Browse the menu and place your first order!',
                      style: GoogleFonts.poppins(
                          color: Colors.grey[400], fontSize: 12)),
                ],
              ),
            );
          }

          final orders = snapshot.data!.docs
              .map((doc) => MenuOrder.fromDoc(doc))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (ctx, i) => _UserOrderCard(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _UserOrderCard extends StatelessWidget {
  final MenuOrder order;
  const _UserOrderCard({required this.order});

  // Status display for customer
  Color get _statusColor {
    switch (order.status) {
      case 'confirmed': return const Color(0xFF185FA5);
      case 'delivered': return const Color(0xFF3B6D11);
      case 'declined': return const Color(0xFFA32D2D);
      default: return const Color(0xFF993C1D);
    }
  }

  Color get _statusBg {
    switch (order.status) {
      case 'confirmed': return const Color(0xFFE6F1FB);
      case 'delivered': return const Color(0xFFEAF3DE);
      case 'declined': return const Color(0xFFFCEBEB);
      default: return const Color(0xFFFFF0EA);
    }
  }

  IconData get _statusIcon {
    switch (order.status) {
      case 'confirmed': return Icons.check_circle_outline;
      case 'delivered': return Icons.delivery_dining_rounded;
      case 'declined': return Icons.cancel_outlined;
      default: return Icons.hourglass_empty;
    }
  }

  String get _statusLabel {
    switch (order.status) {
      case 'confirmed': return 'Confirmed by manager';
      case 'delivered': return 'Delivered!';
      case 'declined': return 'Declined';
      default: return 'Waiting for confirmation...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _statusColor.withValues(alpha: 0.15),
            width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [

          // ── Status banner ─────────────────────────────────────────
          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: _statusBg,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                Icon(_statusIcon, size: 16, color: _statusColor),
                const SizedBox(width: 8),
                Text(_statusLabel,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _statusColor)),
                const Spacer(),
                Text(
                  '#${order.id.substring(0, 6).toUpperCase()}',
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: _statusColor),
                ),
              ],
            ),
          ),

          // ── Items ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              children: order.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(item.name,
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: const Color(0xFF444444))),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5EDE8),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('×${item.quantity}',
                                  style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF993C1D))),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Rs. ${(item.price * item.quantity).toInt()}',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          // ── Note ──────────────────────────────────────────────────
          if (order.note != null && order.note!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
              child: Row(
                children: [
                  Icon(Icons.notes_outlined,
                      size: 13, color: Colors.grey[400]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(order.note!,
                        style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic)),
                  ),
                ],
              ),
            ),

          // ── Total ─────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: const BoxDecoration(
              border: Border(
                  top: BorderSide(color: Color(0xFFF5EDE8))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: Colors.grey[500])),
                Text('Rs. ${order.totalAmount.toInt()}',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFF6B35))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}