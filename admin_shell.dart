import 'package:flutter/material.dart';
import '../models/clove_models.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'auth_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _section = 0; // 0: Dashboard, 1: Produk, 2: Pesanan, 3: Pelanggan, 4: Promo & Kurir, 5: Chat, 6: Laporan, 7: Pengaturan
  String? _selectedChatCustomerId;
  final _adminReplyCtrl = TextEditingController();

  static const List<String> _titles = [
    'Dashboard',
    'Kelola Produk',
    'Kelola Pesanan',
    'Kelola Pelanggan',
    'Promo & Kurir',
    'Chat Pelanggan',
    'Laporan Penjualan',
    'Notifikasi & Pengaturan',
  ];

  void _openProductDialog(BuildContext context, CloveStore store, {CloveProduct? editing}) {
    final nameCtrl = TextEditingController(text: editing?.name ?? '');
    final priceCtrl = TextEditingController(text: (editing?.price ?? 149000).toString());
    final origCtrl = TextEditingController(text: (editing?.originalPrice ?? 179000).toString());
    final stockCtrl = TextEditingController(text: (editing?.stock ?? 20).toString());
    final descCtrl = TextEditingController(text: editing?.description ?? 'Koleksi terbaru CLOVE.');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(editing != null ? 'Edit Produk' : 'Tambah Produk Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Produk')),
              const SizedBox(height: 8),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Jual (Rp)')),
              const SizedBox(height: 8),
              TextField(controller: origCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Asli (Rp)')),
              const SizedBox(height: 8),
              TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok Total')),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Deskripsi')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final int p = int.tryParse(priceCtrl.text) ?? 149000;
              final int orig = int.tryParse(origCtrl.text) ?? p;
              final int disc = orig > p ? (((orig - p) * 100) ~/ orig) : 0;
              store.saveProduct(
                CloveProduct(
                  id: editing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameCtrl.text.trim().isEmpty ? 'Produk CLOVE Baru' : nameCtrl.text.trim(),
                  categoryId: editing?.categoryId ?? 'cat-m-kaos',
                  categoryName: editing?.categoryName ?? 'Kaos',
                  genderGroup: editing?.genderGroup ?? 'men',
                  price: p,
                  originalPrice: orig,
                  discountPercent: disc,
                  description: descCtrl.text.trim(),
                  material: editing?.material ?? '100% Organic Cotton',
                  sizes: editing?.sizes ?? ['S', 'M', 'L', 'XL'],
                  colors: editing?.colors ?? const [ProductColor('Forest Green', CloveColors.forestGreen)],
                  stock: int.tryParse(stockCtrl.text) ?? 20,
                  rating: editing?.rating ?? 4.9,
                  reviewCount: editing?.reviewCount ?? 0,
                  soldCount: editing?.soldCount ?? 0,
                ),
                isEdit: editing != null,
              );
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _openAddVoucherDialog(BuildContext context, CloveStore store) {
    final codeCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final valCtrl = TextEditingController(text: '15');
    final minCtrl = TextEditingController(text: '100000');
    String type = 'percent';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Buat Voucher Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Kode Voucher (Misal: CLOVE15)')),
                const SizedBox(height: 8),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Judul Promo')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Tipe Diskon'),
                  items: const [
                    DropdownMenuItem(value: 'percent', child: Text('Persentase (%)')),
                    DropdownMenuItem(value: 'fixed', child: Text('Potongan Nominal (Rp)')),
                    DropdownMenuItem(value: 'shipping', child: Text('Potongan Ongkir (Rp)')),
                  ],
                  onChanged: (v) => setModalState(() => type = v ?? 'percent'),
                ),
                const SizedBox(height: 8),
                TextField(controller: valCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nilai Diskon')),
                const SizedBox(height: 8),
                TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Minimal Belanja (Rp)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (codeCtrl.text.trim().isEmpty || titleCtrl.text.trim().isEmpty) return;
                final val = int.tryParse(valCtrl.text) ?? 10;
                store.addVoucher(
                  code: codeCtrl.text,
                  title: titleCtrl.text,
                  description: 'Promo spesial CLOVE',
                  type: type,
                  value: val,
                  maxDiscount: type == 'percent' ? 50000 : val,
                  minSpend: int.tryParse(minCtrl.text) ?? 0,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Simpan Voucher'),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditCourierDialog(BuildContext context, CloveStore store, CourierModel c) {
    final svcCtrl = TextEditingController(text: c.service);
    final etaCtrl = TextEditingController(text: c.eta);
    final feeCtrl = TextEditingController(text: c.fee.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit Kurir: ${c.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: svcCtrl, decoration: const InputDecoration(labelText: 'Nama Layanan')),
            const SizedBox(height: 8),
            TextField(controller: etaCtrl, decoration: const InputDecoration(labelText: 'Estimasi Pengiriman')),
            const SizedBox(height: 8),
            TextField(controller: feeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tarif Ongkir (Rp)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              store.updateCourier(
                c.id,
                service: svcCtrl.text.trim(),
                eta: etaCtrl.text.trim(),
                fee: int.tryParse(feeCtrl.text) ?? c.fee,
              );
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final validOrders = store.orders.where((o) => o.status != 'Dibatalkan').toList();
    final totalSales = validOrders.fold<int>(0, (s, o) => s + o.totalAmount);
    final customers = store.users.where((u) => u.role == 'customer').toList();
    final topProducts = [...store.products]..sort((a, b) => b.soldCount.compareTo(a.soldCount));
    final activeChatCid = _selectedChatCustomerId ?? (customers.isNotEmpty ? customers.first.id : '1');
    final activeChatUser = customers.where((c) => c.id == activeChatCid).isNotEmpty
        ? customers.firstWhere((c) => c.id == activeChatCid)
        : null;
    final threadMsgs = store.chatMessages.where((m) => m.customerId == activeChatCid).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: CloveColors.forestGreen,
        foregroundColor: const Color(0xFFFAF9F6),
        title: Text('Admin · ${_titles[_section]}'),
        actions: [
          IconButton(
            tooltip: 'Keluar Admin',
            icon: const Icon(Icons.logout),
            onPressed: () {
              store.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: CloveColors.forestGreen,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              const Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CLOVE.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFAF9F6))),
                    Text('Panel Pengelola Toko', style: TextStyle(fontSize: 12, color: CloveColors.softBeige)),
                  ],
                ),
              ),
              const Divider(color: Colors.white24),
              for (int i = 0; i < _titles.length; i++)
                ListTile(
                  selected: _section == i,
                  selectedTileColor: CloveColors.cardCream,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  leading: Icon(
                    [
                      Icons.dashboard_outlined,
                      Icons.shopping_bag_outlined,
                      Icons.local_shipping_outlined,
                      Icons.people_outline,
                      Icons.local_offer_outlined,
                      Icons.chat_bubble_outline,
                      Icons.bar_chart_outlined,
                      Icons.settings_outlined,
                    ][i],
                    color: _section == i ? CloveColors.forestGreen : CloveColors.softBeige,
                  ),
                  title: Text(
                    _titles[i],
                    style: TextStyle(
                      color: _section == i ? CloveColors.forestGreen : const Color(0xFFFAF9F6),
                      fontWeight: _section == i ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  onTap: () {
                    setState(() => _section = i);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: _section == 1
          ? FloatingActionButton(
              backgroundColor: CloveColors.forestGreen,
              foregroundColor: const Color(0xFFFAF9F6),
              onPressed: () => _openProductDialog(context, store),
              child: const Icon(Icons.add),
            )
          : _section == 4
              ? FloatingActionButton(
                  backgroundColor: CloveColors.forestGreen,
                  foregroundColor: const Color(0xFFFAF9F6),
                  onPressed: () => _openAddVoucherDialog(context, store),
                  child: const Icon(Icons.add),
                )
              : null,
      body: Builder(
        builder: (_) {
          if (_section == 0) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.7,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    _KpiBox('Total Penjualan', formatRupiah(totalSales)),
                    _KpiBox('Total Pesanan', '${store.orders.length}'),
                    _KpiBox('Total Produk', '${store.products.length}'),
                    _KpiBox('Total Pelanggan', '${customers.length}'),
                  ],
                ),
                const SizedBox(height: 18),
                const Text('Pesanan Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final o in store.orders)
                  Card(
                    color: CloveColors.cardCream,
                    child: ListTile(
                      title: Text('${o.orderNumber} · ${o.customerName}'),
                      subtitle: Text('${o.status} · ${formatRupiah(o.totalAmount)}'),
                    ),
                  ),
              ],
            );
          }
          if (_section == 1) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: store.products.length,
              itemBuilder: (context, idx) {
                final p = store.products[idx];
                return Card(
                  color: CloveColors.cardCream,
                  child: ListTile(
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${formatRupiah(p.price)} · Stok: ${p.stock}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: CloveColors.forestGreen),
                          onPressed: () => _openProductDialog(context, store, editing: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => store.deleteProduct(p.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          if (_section == 2) {
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: store.orders.length,
              itemBuilder: (context, idx) {
                final o = store.orders[idx];
                return Card(
                  color: CloveColors.cardCream,
                  child: ListTile(
                    title: Text('${o.orderNumber} · ${o.customerName}'),
                    subtitle: Text('${formatRupiah(o.totalAmount)} · ${o.paymentMethod}'),
                    trailing: DropdownButton<String>(
                      value: o.status,
                      items: const [
                        'Menunggu pembayaran',
                        'Diproses',
                        'Dikemas',
                        'Dikirim',
                        'Selesai',
                        'Dibatalkan',
                      ].map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                      onChanged: (v) {
                        if (v != null) store.updateOrderStatus(o.id, v);
                      },
                    ),
                  ),
                );
              },
            );
          }
          if (_section == 3) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Daftar Pelanggan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final c in customers)
                  Card(
                    color: CloveColors.cardCream,
                    child: ListTile(
                      title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${c.email} · ${c.phone}'),
                      trailing: Text('${store.orders.where((o) => o.userId == c.id).length} pesanan',
                          style: const TextStyle(fontSize: 12, color: CloveColors.forestGreen)),
                    ),
                  ),
              ],
            );
          }
          if (_section == 4) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Voucher Promo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final v in store.vouchers)
                  Card(
                    color: CloveColors.cardCream,
                    child: ListTile(
                      title: Text('${v.code} — ${v.title}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(v.description),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: v.active,
                            activeColor: CloveColors.forestGreen,
                            onChanged: (val) => store.toggleVoucher(v.id, val),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => store.deleteVoucher(v.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                const Text('Tarif & Layanan Kurir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final c in store.couriers)
                  Card(
                    color: CloveColors.cardCream,
                    child: ListTile(
                      title: Text('${c.name} · ${c.service}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('Estimasi ${c.eta} · ${formatRupiah(c.fee)}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit_outlined, color: CloveColors.forestGreen),
                        onPressed: () => _openEditCourierDialog(context, store, c),
                      ),
                    ),
                  ),
              ],
            );
          }
          if (_section == 5) {
            return Column(
              children: [
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    children: customers
                        .map((c) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(c.name),
                                selected: activeChatCid == c.id,
                                onSelected: (_) => setState(() => _selectedChatCustomerId = c.id),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: threadMsgs.length,
                    itemBuilder: (ctx, idx) {
                      final m = threadMsgs[idx];
                      final isAdmin = m.senderRole == 'admin';
                      return Align(
                        alignment: isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: isAdmin ? CloveColors.forestGreen : CloveColors.cardCream,
                            borderRadius: BorderRadius.circular(14),
                            border: isAdmin ? null : Border.all(color: CloveColors.borderCream),
                          ),
                          child: Text(m.message,
                              style: TextStyle(color: isAdmin ? const Color(0xFFFAF9F6) : CloveColors.charcoal)),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _adminReplyCtrl,
                            decoration: const InputDecoration(hintText: 'Balas pesan pelanggan...'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(backgroundColor: CloveColors.forestGreen),
                          icon: const Icon(Icons.send, color: Color(0xFFFAF9F6)),
                          onPressed: () {
                            if (_adminReplyCtrl.text.trim().isEmpty || activeChatUser == null) return;
                            store.sendChatMessage(
                              customerId: activeChatUser.id,
                              customerName: activeChatUser.name,
                              senderRole: 'admin',
                              senderName: 'Admin CLOVE',
                              message: _adminReplyCtrl.text.trim(),
                            );
                            _adminReplyCtrl.clear();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          if (_section == 6) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _KpiBox('Total Omzet (Non-Dibatalkan)', formatRupiah(totalSales)),
                const SizedBox(height: 14),
                const Text('Produk Terlaris', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final p in topProducts.take(5))
                  Card(
                    color: CloveColors.cardCream,
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text('Terjual ${p.soldCount} pcs · Stok sisa ${p.stock}'),
                      trailing: Text(formatRupiah(p.price * p.soldCount),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
                    ),
                  ),
              ],
            );
          }

          // 7: Notifikasi & Pengaturan Toko
          final nameCtrl = TextEditingController(text: store.storeName);
          final tagCtrl = TextEditingController(text: store.tagline);
          final bannerTitleCtrl = TextEditingController(text: store.bannerTitle);
          final bannerSubCtrl = TextEditingController(text: store.bannerSubtitle);
          final phoneCtrl = TextEditingController(text: store.contactPhone);
          final hoursCtrl = TextEditingController(text: store.operationalHours);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Notifikasi Admin', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              for (final n in store.notifications.where((e) => e.targetRole == 'admin'))
                Card(
                  color: CloveColors.cardCream,
                  child: ListTile(title: Text(n.title), subtitle: Text(n.message)),
                ),
              const SizedBox(height: 18),
              const Text('Pengaturan Toko', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Toko')),
              const SizedBox(height: 8),
              TextField(controller: tagCtrl, decoration: const InputDecoration(labelText: 'Tagline')),
              const SizedBox(height: 8),
              TextField(controller: bannerTitleCtrl, decoration: const InputDecoration(labelText: 'Judul Banner Promo')),
              const SizedBox(height: 8),
              TextField(controller: bannerSubCtrl, decoration: const InputDecoration(labelText: 'Subjudul Banner')),
              const SizedBox(height: 8),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Kontak Toko')),
              const SizedBox(height: 8),
              TextField(controller: hoursCtrl, decoration: const InputDecoration(labelText: 'Jam Operasional')),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  store.updateStoreSettings(
                    storeName: nameCtrl.text.trim(),
                    tagline: tagCtrl.text.trim(),
                    bannerTitle: bannerTitleCtrl.text.trim(),
                    bannerSubtitle: bannerSubCtrl.text.trim(),
                    contactPhone: phoneCtrl.text.trim(),
                    operationalHours: hoursCtrl.text.trim(),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pengaturan toko disimpan.')),
                  );
                },
                child: const Text('Simpan Pengaturan Toko'),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _section < 4 ? _section : 3,
        backgroundColor: CloveColors.cardCream,
        onDestinationSelected: (i) => setState(() => _section = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'Produk'),
          NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: 'Pesanan'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Pelanggan'),
        ],
      ),
    );
  }
}

class _KpiBox extends StatelessWidget {
  final String label;
  final String value;
  const _KpiBox(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CloveColors.cardCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CloveColors.borderCream),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
        ],
      ),
    );
  }
}
