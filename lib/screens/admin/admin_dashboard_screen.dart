import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/colors.dart';
import '../../services/firestore_service.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../../providers/auth_provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final authProvider = Provider.of<AuthProvider>(context);
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'FurniHome Admin',
          style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppColors.textPrimary),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FutureBuilder<UserModel?>(
              future: authProvider.currentUser != null ? firestoreService.getUserProfile(authProvider.currentUser!.uid) : Future.value(null),
              builder: (context, snapshot) {
                final userProfile = snapshot.data;
                return CircleAvatar(
                  radius: 16,
                  backgroundImage: userProfile?.photoBase64 != null && userProfile!.photoBase64!.isNotEmpty
                      ? MemoryImage(base64Decode(userProfile.photoBase64!))
                      : const AssetImage('assets/images/placeholder_profile.png') as ImageProvider,
                  backgroundColor: AppColors.greyBorder,
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Halo, Admin 👋',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Selamat datang di Dashboard\nFurniHome',
                    style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStatCard(
                  title: 'TOTAL PRODUK',
                  icon: Icons.chair_alt,
                  color: AppColors.primary,
                  stream: firestoreService.getTotalProducts(),
                  isCurrency: false,
                ),
                _buildStatCard(
                  title: 'TOTAL PESANAN',
                  icon: Icons.shopping_bag_outlined,
                  color: AppColors.statusPending,
                  stream: firestoreService.getTotalOrders(),
                  isCurrency: false,
                ),
                _buildStatCard(
                  title: 'PENDAPATAN',
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.statusCompleted,
                  stream: firestoreService.getTotalRevenue(),
                  isCurrency: true,
                ),
                _buildStatCard(
                  title: 'PENGGUNA',
                  icon: Icons.people_outline,
                  color: AppColors.statusProcessing,
                  stream: firestoreService.getTotalUsers(),
                  isCurrency: false,
                ),
              ],
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pesanan Terbaru',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to orders tab (index 2) is handled by BottomNavigationBar
                    // Since we are in the dashboard, we might need a way to change index. 
                    // For now, it's just a visual button as requested in UI.
                  },
                  child: const Text('Lihat Semua', style: TextStyle(color: AppColors.primaryDark)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<OrderModel>>(
              stream: firestoreService.getAllOrders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Text('Terjadi kesalahan');
                }
                final orders = snapshot.data ?? [];
                if (orders.isEmpty) {
                  return const Text('Belum ada pesanan.', style: TextStyle(color: AppColors.textSecondary));
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orders.length > 5 ? 5 : orders.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '#${order.id.substring(0, 8).toUpperCase()}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.address['receiverName'] ?? 'Pelanggan',
                                  style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt),
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(order.status).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  order.status,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusColor(order.status),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                formatCurrency.format(order.total),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required IconData icon,
    required Color color,
    required Stream stream,
    required bool isCurrency,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: StreamBuilder(
        stream: stream,
        builder: (context, snapshot) {
          String value = '0';
          if (snapshot.hasData) {
            if (isCurrency) {
              final val = snapshot.data as double;
              if (val >= 1000000) {
                value = '${(val / 1000000).toStringAsFixed(1)}M';
              } else if (val >= 1000) {
                value = '${(val / 1000).toStringAsFixed(0)}K';
              } else {
                value = val.toStringAsFixed(0);
              }
            } else {
              value = snapshot.data.toString();
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Menunggu Verifikasi':
        return AppColors.statusPending;
      case 'Diproses':
        return AppColors.statusProcessing;
      case 'Dikirim':
        return AppColors.statusShipped;
      case 'Selesai':
        return AppColors.statusCompleted;
      case 'Dibatalkan':
      case 'Ditolak':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}
