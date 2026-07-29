import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../widgets/base64_image_widget.dart';
import '../utils/colors.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../models/order_model.dart';
import '../models/address_model.dart';
import '../providers/address_provider.dart';
import 'payment_confirmation_screen.dart';
import 'orders_screen.dart';
import 'address_screen.dart';
import 'add_address_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  String _paymentMethod = 'Transfer Bank';
  String _shippingMethod = 'Store Pickup';
  AddressModel? _selectedAddress;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final addressProvider = Provider.of<AddressProvider>(context, listen: false);
      if (addressProvider.addresses.isNotEmpty) {
        setState(() {
          _selectedAddress = addressProvider.addresses.firstWhere((a) => a.isPrimary, orElse: () => addressProvider.addresses.first);
        });
      }
    });
  }

  void _placeOrder() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    final userId = authProvider.currentUser?.uid;
    if (userId == null) return;

    final selectedItems = cartProvider.cartItems.where((item) => item.isSelected).toList();
    if (selectedItems.isEmpty) return;

    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan pilih alamat pengiriman terlebih dahulu.')));
      return;
    }

    double subtotal = cartProvider.totalSelectedPrice;
    double serviceFee = 10000;
    double shippingFee = _shippingMethod == 'Home Delivery' ? 15000 : 0;
    double total = subtotal + serviceFee + shippingFee;

    String orderIdStr = 'FRN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final order = OrderModel(
      id: '', // Will be generated
      orderId: orderIdStr,
      userId: userId,
      products: selectedItems.map((e) => e.toMap()).toList(),
      address: _selectedAddress!.toMap(),
      paymentMethod: _paymentMethod,
      subtotal: subtotal,
      serviceFee: serviceFee,
      shippingFee: shippingFee,
      total: total,
      shippingMethod: _shippingMethod,
      transferProofBase64: '',
      status: _paymentMethod == 'Cash on Delivery' ? 'Diproses' : 'Menunggu Pembayaran',
      createdAt: DateTime.now(),
    );

    String? createdOrderId = await orderProvider.createOrder(order);
    
    if (createdOrderId != null) {
      await cartProvider.clearSelected();
      
      if (!mounted) return;
      if (_paymentMethod == 'Transfer Bank') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PaymentConfirmationScreen(orderId: createdOrderId, total: total, orderIdStr: orderIdStr)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dibuat.')),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const OrdersScreen()),
          (route) => route.isFirst,
        );
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat pesanan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final selectedItems = cartProvider.cartItems.where((item) => item.isSelected).toList();
    
    final addressProvider = Provider.of<AddressProvider>(context);
    if (_selectedAddress == null && addressProvider.addresses.isNotEmpty) {
      // Auto select primary or first address if available and currently null
      _selectedAddress = addressProvider.addresses.firstWhere((a) => a.isPrimary, orElse: () => addressProvider.addresses.first);
    }
    
    double subtotal = cartProvider.totalSelectedPrice;
    double serviceFee = 10000;
    double shippingFee = _shippingMethod == 'Home Delivery' ? 15000 : 0;
    double total = subtotal + serviceFee + shippingFee;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Checkout', style: TextStyle(color: AppColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INFORMASI PENGIRIMAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            if (_selectedAddress != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_selectedAddress!.receiverName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        GestureDetector(
                          onTap: () async {
                            final picked = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddressScreen(isSelecting: true)));
                            if (picked != null && picked is AddressModel) {
                              setState(() {
                                _selectedAddress = picked;
                              });
                            }
                          },
                          child: const Icon(Icons.edit, size: 20, color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(_selectedAddress!.phone, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(_selectedAddress!.fullAddress, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Text('Belum ada alamat pengiriman.', style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const AddAddressScreen()));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryDark),
                      child: const Text('Tambah Alamat', style: TextStyle(color: AppColors.white)),
                    ),
                  ],
                ),
              ),
            
            const SizedBox(height: 24),
            const Text('RINGKASAN PESANAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: selectedItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Base64ImageWidget(
                            base64String: item.imageBase64,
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
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text(item.variant, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text('Qty: ${item.quantity}', style: const TextStyle(fontSize: 10)),
                              ),
                            ],
                          ),
                        ),
                        Text(currencyFormatter.format(item.price * item.quantity), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            
            const SizedBox(height: 24),
            const Text('METODE PENGIRIMAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _shippingMethod = 'Store Pickup'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _shippingMethod == 'Store Pickup' ? AppColors.lightYellow : AppColors.white,
                        border: Border.all(color: _shippingMethod == 'Store Pickup' ? AppColors.primary : AppColors.greyBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.store, color: _shippingMethod == 'Store Pickup' ? AppColors.primaryDark : AppColors.textSecondary),
                          const SizedBox(height: 8),
                          const Text('Store Pickup', style: TextStyle(fontWeight: FontWeight.bold)),
                          const Text('Gratis • 20-30 mnt', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _shippingMethod = 'Home Delivery'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _shippingMethod == 'Home Delivery' ? AppColors.lightYellow : AppColors.white,
                        border: Border.all(color: _shippingMethod == 'Home Delivery' ? AppColors.primary : AppColors.greyBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.local_shipping_outlined, color: _shippingMethod == 'Home Delivery' ? AppColors.primaryDark : AppColors.textSecondary),
                          const SizedBox(height: 8),
                          const Text('Home Delivery', style: TextStyle(fontWeight: FontWeight.bold)),
                          const Text('Rp 15.000 • 1-2 hari', style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            const Text('METODE PEMBAYARAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  RadioListTile(
                    title: Row(
                      children: const [
                        Icon(Icons.account_balance),
                        SizedBox(width: 8),
                        Text('Bank Transfer'),
                      ],
                    ),
                    value: 'Transfer Bank',
                    groupValue: _paymentMethod,
                    activeColor: AppColors.primaryDark,
                    onChanged: (val) {
                      setState(() {
                        _paymentMethod = val.toString();
                      });
                    },
                  ),
                  const Divider(height: 0),
                  RadioListTile(
                    title: Row(
                      children: const [
                        Icon(Icons.money),
                        SizedBox(width: 8),
                        Text('Cash on Delivery'),
                      ],
                    ),
                    value: 'Cash on Delivery',
                    groupValue: _paymentMethod,
                    activeColor: AppColors.primaryDark,
                    onChanged: (val) {
                      setState(() {
                        _paymentMethod = val.toString();
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('CATATAN PESANAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Tambahkan catatan untuk pesanan...',
                hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.greyBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.greyBorder),
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text('DETAIL PEMBAYARAN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(color: AppColors.textSecondary)),
                      Text(currencyFormatter.format(subtotal), style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Biaya Layanan', style: TextStyle(color: AppColors.textSecondary)),
                      Text(currencyFormatter.format(serviceFee), style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Biaya Pengiriman', style: TextStyle(color: AppColors.textSecondary)),
                      Text(currencyFormatter.format(shippingFee), style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total\nPembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(
                        currencyFormatter.format(total),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryDark),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Pembayaran', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text(
                    currencyFormatter.format(total),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryDark),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Buat Pesanan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
