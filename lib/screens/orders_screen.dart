import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/base64_image_widget.dart';
import '../utils/colors.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../models/order_model.dart';
import 'home_screen.dart';
import 'order_detail_screen.dart';
import 'profile_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final dateFormatter = DateFormat('dd MMM yyyy');
  String _selectedTab = 'Semua';
  final List<String> _tabs = ['Semua', 'Menunggu', 'Diproses', 'Dikirim', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan', style: TextStyle(color: AppColors.primaryDark)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tabs.length,
              itemBuilder: (context, index) {
                final tab = _tabs[index];
                final isSelected = _selectedTab == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      tab,
                      style: TextStyle(
                        color: isSelected ? AppColors.white : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTab = tab;
                      });
                    },
                    selectedColor: AppColors.primaryDark,
                    backgroundColor: AppColors.white,
                    side: BorderSide(color: isSelected ? AppColors.primaryDark : AppColors.greyBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                if (authProvider.currentUser == null) {
                  return const Center(child: Text('Silakan login terlebih dahulu.'));
                }
                
                return StreamBuilder<List<OrderModel>>(
                  stream: FirestoreService().getUserOrders(authProvider.currentUser!.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      print('StreamBuilder Error: ${snapshot.error}');
                      print('Stacktrace: ${snapshot.stackTrace}');
                      return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('Belum ada pesanan.'));
                    }

                    List<OrderModel> filteredOrders = snapshot.data!;
                    if (_selectedTab != 'Semua') {
                      if (_selectedTab == 'Menunggu') {
                        filteredOrders = filteredOrders.where((o) => o.status.contains('Menunggu')).toList();
                      } else {
                        filteredOrders = filteredOrders.where((o) => o.status == _selectedTab).toList();
                      }
                    }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    final product = order.products.first;
                    final otherCount = order.products.length - 1;
                    
                    Color statusColor = AppColors.grey;
                    if (order.status.contains('Menunggu')) statusColor = AppColors.statusPending;
                    else if (order.status == 'Diproses') statusColor = AppColors.statusProcessing;
                    else if (order.status == 'Dikirim') statusColor = AppColors.statusShipped;
                    else if (order.status == 'Selesai') statusColor = AppColors.statusCompleted;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderDetailScreen(order: order),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(order.orderId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text(dateFormatter.format(order.createdAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Base64ImageWidget(
                                    base64String: product['imageBase64'] ?? '',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(product['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                      if (otherCount > 0)
                                        Text('+$otherCount produk lainnya', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                                      const SizedBox(height: 4),
                                      Text(
                                        currencyFormatter.format(order.total),
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(order.status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                                if (order.status == 'Menunggu Pembayaran')
                                  ElevatedButton(
                                    onPressed: () {
                                      // Action to pay
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text('Bayar Sekarang', style: TextStyle(fontSize: 12)),
                                  )
                                else
                                  Text('Detail', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1, // Orders tab selected
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
        },
        selectedItemColor: AppColors.primaryDark,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Setting',
          ),
        ],
      ),
    );
  }
}
