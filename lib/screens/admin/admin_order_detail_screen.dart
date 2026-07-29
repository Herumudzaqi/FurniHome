import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/colors.dart';
import '../../services/firestore_service.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/base64_image_widget.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  final OrderModel order;
  const AdminOrderDetailScreen({super.key, required this.order});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  late OrderModel _currentOrder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _isLoading = true);
    try {
      await FirestoreService().updateOrderStatus(_currentOrder.id, newStatus);
      setState(() {
        _currentOrder = OrderModel(
          id: _currentOrder.id,
          orderId: _currentOrder.orderId,
          userId: _currentOrder.userId,
          products: _currentOrder.products,
          address: _currentOrder.address,
          paymentMethod: _currentOrder.paymentMethod,
          subtotal: _currentOrder.subtotal,
          serviceFee: _currentOrder.serviceFee,
          shippingFee: _currentOrder.shippingFee,
          total: _currentOrder.total,
          shippingMethod: _currentOrder.shippingMethod,
          transferProofBase64: _currentOrder.transferProofBase64,
          status: newStatus,
          createdAt: _currentOrder.createdAt,
        );
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status pesanan diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showUpdateStatusModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Update Status Pesanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildStatusOption('Diproses'),
              _buildStatusOption('Dikirim'),
              _buildStatusOption('Selesai'),
              _buildStatusOption('Dibatalkan'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(String status) {
    return ListTile(
      title: Text(status),
      onTap: () {
        Navigator.pop(context);
        _updateStatus(status);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Order #${_currentOrder.orderId.isNotEmpty ? _currentOrder.orderId : _currentOrder.id.substring(0, 8).toUpperCase()}',
          style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.greyBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CURRENT STATUS', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getStatusColor(_currentOrder.status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _currentOrder.status,
                            style: TextStyle(color: _getStatusColor(_currentOrder.status), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Order Date', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, yyyy • HH:mm').format(_currentOrder.createdAt),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Customer Info
            FutureBuilder<UserModel?>(
              future: FirestoreService().getUserProfile(_currentOrder.userId),
              builder: (context, snapshot) {
                String name = _currentOrder.address['receiverName'] ?? 'Pelanggan';
                String email = '-';
                String phone = _currentOrder.address['phoneNumber'] ?? '-';

                if (snapshot.hasData && snapshot.data != null) {
                  email = snapshot.data!.email;
                }

                return _buildSectionBox(
                  title: 'Customer Info',
                  icon: Icons.person_outline,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Name', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      const Text('Email', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(email, style: const TextStyle(fontWeight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      const Text('Phone', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(phone, style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Shipping Address
            _buildSectionBox(
              title: 'Shipping Address',
              icon: Icons.local_shipping_outlined,
              child: Text(
                _currentOrder.address['fullAddress'] ?? '',
                style: const TextStyle(color: AppColors.textPrimary, height: 1.5),
              ),
            ),
            const SizedBox(height: 16),

            // Ordered Products
            _buildSectionBox(
              title: 'Ordered Products',
              icon: Icons.chair_alt_outlined,
              trailing: '${_currentOrder.products.length} Items',
              child: Column(
                children: _currentOrder.products.map((product) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: product['imageBase64'] != null && product['imageBase64'].toString().isNotEmpty
                              ? Base64ImageWidget(base64String: product['imageBase64'], width: 60, height: 60, fit: BoxFit.cover)
                              : Container(width: 60, height: 60, color: AppColors.grey),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (product['variant'] != null && product['variant'].toString().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Variant: ${product['variant']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text('Qty: ${product['quantity']}'),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatCurrency.format((product['price'] ?? 0) * (product['quantity'] ?? 1)),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Payment Summary
            _buildSectionBox(
              title: 'Payment Summary',
              icon: Icons.receipt_long_outlined,
              child: Column(
                children: [
                  _buildSummaryRow('Subtotal', formatCurrency.format(_currentOrder.subtotal)),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Shipping Cost', formatCurrency.format(_currentOrder.shippingFee)),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Tax/Service (PPN 11%)', formatCurrency.format(_currentOrder.serviceFee)),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Divider(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                      Text(
                        formatCurrency.format(_currentOrder.total),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Transfer Proof
            if (_currentOrder.paymentMethod == 'Transfer Bank' && _currentOrder.transferProofBase64.isNotEmpty) ...[
              _buildSectionBox(
                title: 'Transfer Proof',
                icon: Icons.account_balance_wallet_outlined,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Base64ImageWidget(base64String: _currentOrder.transferProofBase64, width: double.infinity, fit: BoxFit.fitWidth),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Action Buttons
            if (_currentOrder.status == 'Menunggu Verifikasi') ...[
              CustomButton(
                text: 'Verify Payment',
                isLoading: _isLoading,
                onPressed: () => _updateStatus('Diproses'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _isLoading ? null : () => _updateStatus('Ditolak'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Reject Payment'),
              ),
            ] else ...[
              CustomButton(
                text: 'Update Order Status',
                isLoading: _isLoading,
                onPressed: _showUpdateStatusModal,
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionBox({required String title, required IconData icon, String? trailing, required Widget child}) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ],
              ),
              if (trailing != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(trailing, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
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
