import 'package:flutter/material.dart';
import '../models/clove_models.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _tab = 'Semua';

  bool _isCancellable(String status) =>
      status == 'Menunggu pembayaran' || status == 'Diproses' || status == 'Dikemas';

  void _confirmCancel(BuildContext context, CloveStore store, OrderModel order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Batalkan ${order.orderNumber}?'),
        content: const Text('Pesanan yang belum dikirim akan dibatalkan dan stok produk dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tidak')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              store.updateOrderStatus(order.id, 'Dibatalkan');
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Pesanan ${order.orderNumber} dibatalkan.')),
              );
            },
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
  }

  void _showOrderDetail(BuildContext context, CloveStore store, OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: CloveColors.cardCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(order.orderNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Chip(label: Text(order.status, style: const TextStyle(fontSize: 12))),
              ],
            ),
            const SizedBox(height: 8),
            Text('Tanggal: ${order.createdAtLabel}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const Divider(height: 20),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text('${item.productName} (${item.colorName} · ${item.size}) x${item.quantity}',
                          style: const TextStyle(fontSize: 13)),
                    ),
                    Text(formatRupiah(item.unitPrice * item.quantity),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
              ),
            const Divider(height: 20),
            Text('Kurir: ${order.courierName}', style: const TextStyle(fontSize: 12)),
            Text('Resi: ${order.trackingNumber}', style: const TextStyle(fontSize: 12)),
            Text('Alamat: ${order.addressText}', style: const TextStyle(fontSize: 12)),
            Text('Pembayaran: ${order.paymentMethod} (${order.paymentStatus})',
                style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(formatRupiah(order.totalAmount),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: CloveColors.forestGreen)),
              ],
            ),
            const SizedBox(height: 16),
            if (_isCancellable(order.status))
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                onPressed: () {
                  Navigator.pop(ctx);
                  _confirmCancel(context, store, order);
                },
                child: const Text('Batalkan Pesanan'),
              )
            else
              Text(
                order.status == 'Dibatalkan'
                    ? 'Pesanan ini sudah dibatalkan.'
                    : 'Pesanan dengan status ${order.status} tidak dapat dibatalkan.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final statuses = const [
      'Semua',
      'Menunggu pembayaran',
      'Diproses',
      'Dikemas',
      'Dikirim',
      'Selesai',
      'Dibatalkan',
    ];

    final filtered = store.orders.where((o) {
      if (_tab != 'Semua' && o.status != _tab) return false;
      return o.userId == (store.currentUser?.id ?? '1');
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: statuses
                  .map((s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s),
                          selected: _tab == s,
                          onSelected: (_) => setState(() => _tab = s),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Belum ada pesanan pada status ini.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final o = filtered[idx];
                      return Card(
                        color: CloveColors.cardCream,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    o.status,
                                    style: TextStyle(
                                      color: o.status == 'Dibatalkan' ? Colors.red.shade700 : CloveColors.forestGreen,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('${o.items.length} item · ${o.createdAtLabel}', style: const TextStyle(fontSize: 12)),
                              Text('Kurir: ${o.courierName} (${o.trackingNumber})', style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(formatRupiah(o.totalAmount),
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
                                  TextButton(
                                    onPressed: () => _showOrderDetail(context, store, o),
                                    child: Text(o.status == 'Dikirim' ? 'Lacak Pesanan' : 'Lihat Detail'),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (o.status == 'Menunggu pembayaran')
                                    ElevatedButton(
                                      onPressed: () => store.updateOrderStatus(o.id, 'Diproses'),
                                      child: const Text('Konfirmasi Pembayaran'),
                                    ),
                                  if (_isCancellable(o.status))
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                                      onPressed: () => _confirmCancel(context, store, o),
                                      child: const Text('Batalkan Pesanan'),
                                    ),
                                  if (o.status == 'Dikirim')
                                    ElevatedButton(
                                      onPressed: () => store.updateOrderStatus(o.id, 'Selesai'),
                                      child: const Text('Konfirmasi Diterima'),
                                    ),
                                  if (o.status == 'Selesai' || o.status == 'Dibatalkan')
                                    OutlinedButton(
                                      onPressed: () {
                                        store.reorder(o);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Produk ditambahkan kembali ke keranjang.')),
                                        );
                                      },
                                      child: const Text('Beli Lagi'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
