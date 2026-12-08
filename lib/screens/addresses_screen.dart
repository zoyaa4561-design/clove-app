import 'package:flutter/material.dart';
import '../models/clove_models.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  void _openAddressForm(BuildContext context, CloveStore store, {AddressModel? editing}) {
    final labelCtrl = TextEditingController(text: editing?.label ?? 'Rumah');
    final recCtrl = TextEditingController(text: editing?.recipientName ?? (store.currentUser?.name ?? ''));
    final phoneCtrl = TextEditingController(text: editing?.phone ?? (store.currentUser?.phone ?? ''));
    final streetCtrl = TextEditingController(text: editing?.street ?? '');
    final cityCtrl = TextEditingController(text: editing?.city ?? '');
    final provCtrl = TextEditingController(text: editing?.province ?? '');
    final postCtrl = TextEditingController(text: editing?.postalCode ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(editing != null ? 'Edit Alamat' : 'Tambah Alamat Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Label Alamat')),
              const SizedBox(height: 8),
              TextField(controller: recCtrl, decoration: const InputDecoration(labelText: 'Nama Penerima')),
              const SizedBox(height: 8),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'No. HP')),
              const SizedBox(height: 8),
              TextField(controller: streetCtrl, decoration: const InputDecoration(labelText: 'Alamat Lengkap')),
              const SizedBox(height: 8),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'Kota / Kabupaten')),
              const SizedBox(height: 8),
              TextField(controller: provCtrl, decoration: const InputDecoration(labelText: 'Provinsi')),
              const SizedBox(height: 8),
              TextField(controller: postCtrl, decoration: const InputDecoration(labelText: 'Kode Pos')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (streetCtrl.text.trim().isEmpty || cityCtrl.text.trim().isEmpty) return;
              if (editing != null) {
                store.updateAddress(
                  editing.id,
                  label: labelCtrl.text.trim(),
                  recipientName: recCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  street: streetCtrl.text.trim(),
                  city: cityCtrl.text.trim(),
                  province: provCtrl.text.trim(),
                  postalCode: postCtrl.text.trim(),
                );
              } else {
                store.addAddress(
                  AddressModel(
                    id: 'a-${DateTime.now().millisecondsSinceEpoch}',
                    label: labelCtrl.text.trim().isEmpty ? 'Rumah' : labelCtrl.text.trim(),
                    recipientName: recCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    street: streetCtrl.text.trim(),
                    city: cityCtrl.text.trim(),
                    province: provCtrl.text.trim(),
                    postalCode: postCtrl.text.trim(),
                    isDefault: store.addresses.isEmpty,
                  ),
                );
              }
              Navigator.pop(context);
            },
            child: Text(editing != null ? 'Simpan Perubahan' : 'Simpan Alamat'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, CloveStore store, AddressModel addr) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Hapus "${addr.label}"?'),
        content: const Text('Alamat ini akan dihapus dari daftar alamat Anda.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () {
              store.deleteAddress(addr.id);
              Navigator.pop(context);
            },
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Alamat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openAddressForm(context, store),
          ),
        ],
      ),
      body: store.addresses.isEmpty
          ? Center(
              child: ElevatedButton(
                onPressed: () => _openAddressForm(context, store),
                child: const Text('+ Tambah Alamat Pertama'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: store.addresses.length,
              itemBuilder: (ctx, idx) {
                final a = store.addresses[idx];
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
                            Text(a.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            if (a.isDefault)
                              const Text('Utama',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${a.recipientName} · ${a.phone}', style: const TextStyle(fontSize: 13)),
                        Text('${a.street}, ${a.city}, ${a.province} ${a.postalCode}',
                            style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (!a.isDefault)
                              OutlinedButton(
                                onPressed: () => store.setDefaultAddress(a.id),
                                child: const Text('Jadikan Utama'),
                              ),
                            OutlinedButton(
                              onPressed: () => _openAddressForm(context, store, editing: a),
                              child: const Text('Edit'),
                            ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                              onPressed: () => _confirmDelete(context, store, a),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
