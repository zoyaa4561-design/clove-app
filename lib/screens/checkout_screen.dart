import 'package:flutter/material.dart';
import '../models/clove_models.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _paymentMethod = 'Transfer Bank';
  AddressModel? _selectedAddress;
  CourierModel? _selectedCourier;
  VoucherModel? _voucher;
  final _voucherCodeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final activeVouchers = store.vouchers.where((v) => v.active).toList();
    final addr = _selectedAddress ??
        (store.addresses.isNotEmpty
            ? store.addresses.first
            : AddressModel(
                id: 'tmp',
                label: 'Alamat',
                recipientName: store.currentUser?.name ?? 'Pelanggan',
                phone: store.currentUser?.phone ?? '-',
                street: 'Alamat belum diatur',
                city: '-',
                province: '-',
                postalCode: '-',
              ));
    final courier = _selectedCourier ?? (store.couriers.isNotEmpty ? store.couriers.first : null);

    int subtotal = 0;
    for (final ci in store.cartItems.where((c) => c.selected)) {
      final p = store.findProduct(ci.productId);
      if (p != null) subtotal += p.price * ci.quantity;
    }

    int shipping = courier?.fee ?? 16000;
    int discount = 0;
    if (_voucher != null && _voucher!.active && subtotal >= _voucher!.minSpend) {
      if (_voucher!.type == 'percent') {
        discount = ((subtotal * _voucher!.value) ~/ 100).clamp(0, _voucher!.maxDiscount);
      } else if (_voucher!.type == 'fixed') {
        discount = _voucher!.value;
      } else if (_voucher!.type == 'shipping') {
        shipping = (shipping - _voucher!.value).clamp(0, 999999);
      }
    }
    final int total = (subtotal + shipping - discount).clamp(0, 999999999);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout & Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<AddressModel>(
            value: store.addresses.contains(addr) ? addr : null,
            decoration: const InputDecoration(labelText: 'Alamat Pengiriman'),
            items: store.addresses
                .map((a) => DropdownMenuItem(value: a, child: Text('${a.label} · ${a.city}')))
                .toList(),
            onChanged: (v) => setState(() => _selectedAddress = v),
          ),
          const SizedBox(height: 8),
          Card(
            color: CloveColors.cardCream,
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined, color: CloveColors.forestGreen),
              title: Text('${addr.label} · ${addr.recipientName}'),
              subtitle: Text('${addr.street}, ${addr.city}, ${addr.province} ${addr.postalCode}'),
            ),
          ),
          const SizedBox(height: 12),
          if (store.couriers.isNotEmpty)
            DropdownButtonFormField<CourierModel>(
              value: courier,
              decoration: const InputDecoration(labelText: 'Kurir Pengiriman'),
              items: store.couriers
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c.name} (${c.eta}) · ${formatRupiah(c.fee)}'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCourier = v),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _voucherCodeCtrl,
                  decoration: const InputDecoration(labelText: 'Kode Voucher', hintText: 'Misal: CLOVE20'),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  final code = _voucherCodeCtrl.text.trim().toUpperCase();
                  final match = activeVouchers.where((v) => v.code == code).toList();
                  if (match.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kode voucher tidak ditemukan atau nonaktif.')),
                    );
                  } else {
                    setState(() => _voucher = match.first);
                  }
                },
                child: const Text('Pakai'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<VoucherModel?>(
            value: activeVouchers.contains(_voucher) ? _voucher : null,
            decoration: const InputDecoration(labelText: 'Atau Pilih Voucher Aktif'),
            items: [
              const DropdownMenuItem<VoucherModel?>(value: null, child: Text('Tanpa Voucher')),
              ...activeVouchers.map((v) => DropdownMenuItem(value: v, child: Text('${v.code} — ${v.title}'))),
            ],
            onChanged: (v) => setState(() => _voucher = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(labelText: 'Catatan untuk Penjual'),
          ),
          const SizedBox(height: 16),
          const Text('Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
          for (final m in const ['Transfer Bank', 'E-Wallet (OVO, DANA, GoPay)', 'COD (Bayar di Tempat)'])
            RadioListTile<String>(
              value: m,
              groupValue: _paymentMethod,
              activeColor: CloveColors.forestGreen,
              title: Text(m),
              onChanged: (v) => setState(() => _paymentMethod = v ?? m),
            ),
          const Divider(),
          ListTile(title: const Text('Subtotal'), trailing: Text(formatRupiah(subtotal))),
          ListTile(title: const Text('Ongkir'), trailing: Text(formatRupiah(shipping))),
          if (discount > 0)
            ListTile(title: const Text('Diskon Voucher'), trailing: Text('-${formatRupiah(discount)}')),
          ListTile(
            title: const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text(formatRupiah(total),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: CloveColors.forestGreen)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: subtotal == 0
                ? null
                : () {
                    final order = store.placeOrder(
                      address: addr,
                      paymentMethod: _paymentMethod,
                      noteToSeller: _noteCtrl.text,
                      courier: courier,
                      voucher: _voucher,
                    );
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text('Pesanan ${order.orderNumber}'),
                        content: Text('Pesanan berhasil dibuat dengan metode ${order.paymentMethod}.'),
                        actions: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const OrdersScreen()),
                              );
                            },
                            child: const Text('Lacak Pesanan'),
                          ),
                        ],
                      ),
                    );
                  },
            child: const Text('Bayar Sekarang'),
          ),
        ],
      ),
    );
  }
}
