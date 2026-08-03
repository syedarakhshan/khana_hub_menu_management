import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';

class OrdersManagementScreen extends StatelessWidget {
  const OrdersManagementScreen({super.key});

  static const Color kOrange = Color(0xFFFF6B35);
  static const Color kDeep = Color(0xFFE84545);

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed': return const Color(0xFF185FA5);
      case 'delivered': return const Color(0xFF3B6D11);
      case 'declined': return const Color(0xFFA32D2D);
      default: return const Color(0xFF993C1D);
    }
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'confirmed': return const Color(0xFFE6F1FB);
      case 'delivered': return const Color(0xFFEAF3DE);
      case 'declined': return const Color(0xFFFCEBEB);
      default: return const Color(0xFFFFF0EA);
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'confirmed': return 'Confirmed';
      case 'delivered': return 'Delivered';
      case 'declined': return 'Declined';
      default: return 'Pending';
    }
  }

  String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F5),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getAllOrdersStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: kOrange));
          }

          final allOrders = snapshot.data!.docs
              .map((doc) => MenuOrder.fromDoc(doc))
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          final pending =
              allOrders.where((o) => o.status == 'pending').length;
          return Column(
            children: [

              // ── HEADER ─────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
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
                child: Column(
                  children: [
                    Row(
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
                            Text('Orders',
                                style: GoogleFonts.playfairDisplay(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            Text('Live updates',
                                style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.white70)),
                          ],
                        ),
                        const Spacer(),
                        if (pending > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color:
                                  Colors.white.withValues(alpha: 0.4)),
                            ),
                            child: Text('$pending pending',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500)),
                          ),
                      ],
                    ),


                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ── ORDER LIST ─────────────────────────────────────────
              Expanded(
                child: allOrders.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 56, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('No orders yet',
                          style: GoogleFonts.poppins(
                              color: Colors.grey[400],
                              fontSize: 15)),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding:
                  const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: allOrders.length,
                  itemBuilder: (ctx, i) => _OrderCard(
                    order: allOrders[i],
                    statusColor: _statusColor(allOrders[i].status),
                    statusBg: _statusBg(allOrders[i].status),
                    statusLabel: _statusLabel(allOrders[i].status),
                    firestoreService: firestoreService,
                    timeAgo: _timeAgo(allOrders[i].createdAt),
                    initials: _initials(allOrders[i].userName),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

}

// ── Order Card ──────────────────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final MenuOrder order;
  final Color statusColor;
  final Color statusBg;
  final String statusLabel;
  final FirestoreService firestoreService;
  final String timeAgo;
  final String initials;

  const _OrderCard({
    required this.order,
    required this.statusColor,
    required this.statusBg,
    required this.statusLabel,
    required this.firestoreService,
    required this.timeAgo,
    required this.initials,
  });

  bool get _isActionable =>
      order.status != 'delivered' && order.status != 'declined';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E8E4)),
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

          // ── Top row ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: statusBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(initials,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: statusColor)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.userName,
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A))),
                      Text(
                        '#${order.id.substring(0, 6).toUpperCase()} · $timeAgo',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(statusLabel,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor)),
                ),
              ],
            ),
          ),

          // ── Items ─────────────────────────────────────────────────
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(
                  top: BorderSide(color: Color(0xFFF5EDE8))),
            ),
            child: Column(
              children: order.items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Text(item.name,
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: Colors.grey[700])),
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
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A1A1A)),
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
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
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

          // ── Footer: total + 3 buttons ──────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: const BoxDecoration(
              border: Border(
                  top: BorderSide(color: Color(0xFFF5EDE8))),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: Colors.grey[500])),
                    Text('Rs. ${order.totalAmount.toInt()}',
                        style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFF6B35))),
                  ],
                ),
                const Spacer(),

                // ── 3 Action Buttons ─────────────────────────────
                if (_isActionable) ...[
                  _actionBtn(
                    label: 'Decline',
                    icon: Icons.close_rounded,
                    bg: const Color(0xFFFCEBEB),
                    fg: const Color(0xFFA32D2D),
                    onTap: () => _confirm(
                      context,
                      title: 'Decline Order?',
                      message: 'This order will be marked as declined.',
                      confirmLabel: 'Decline',
                      confirmColor: const Color(0xFFA32D2D),
                      onConfirm: () => firestoreService
                          .updateOrderStatus(order.id, 'declined'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _actionBtn(
                    label: 'Confirm',
                    icon: Icons.check_rounded,
                    bg: const Color(0xFFE6F1FB),
                    fg: const Color(0xFF185FA5),
                    onTap: () => firestoreService
                        .updateOrderStatus(order.id, 'confirmed'),
                  ),
                  const SizedBox(width: 6),
                  _actionBtn(
                    label: 'Deliver',
                    icon: Icons.delivery_dining_rounded,
                    bg: const Color(0xFFEAF3DE),
                    fg: const Color(0xFF3B6D11),
                    onTap: () => firestoreService
                        .updateOrderStatus(order.id, 'delivered'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: fg)),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(
      BuildContext context, {
        required String title,
        required String message,
        required String confirmLabel,
        required Color confirmColor,
        required VoidCallback onConfirm,
      }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.bold)),
        content: Text(message,
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style:
                GoogleFonts.poppins(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel,
                style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }
}