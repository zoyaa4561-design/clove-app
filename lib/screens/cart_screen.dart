import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    int subtotal = 0;
    for (final ci in store.cartItems.where((c) => c.selected)) {
      final p = store.findProduct(ci.productId);
      if (p != null) subtotal += p.price * ci.quantity;
    }
    final int shipping = subtotal > 0 ? 16000 : 0;
    final int total = subtotal + shipping;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        actions: [
          if (store.cartItems.isNotEmpty)
            TextButton(onPressed: store.clearCart, child: const Text('Hapus Semua')),
        ],
      ),
      body: store.cartItems.isEmpty
          ? const Center(child: Text('Keranjang belanja Anda masih kosong.'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: store.cartItems.length,
                    itemBuilder: (context, idx) {
                      final ci = store.cartItems[idx];
                      final prod = store.findProduct(ci.productId);
                      if (prod == null) return const SizedBox.shrink();
                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Checkbox(
                            value: ci.selected,
                            activeColor: CloveColors.forestGreen,
                            onChanged: (v) => store.toggleCartSelect(ci.id, v ?? true),
                          ),
                          title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${ci.colorName} · ${ci.size}\n${formatRupiah(prod.price)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => store.updateCartQty(ci.id, ci.quantity - 1),
                              ),
                              Text('${ci.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => store.updateCartQty(ci.id, ci.quantity + 1),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: CloveColors.softBeige)),
                  ),
                  child: Column(
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Subtotal'),
                        Text(formatRupiah(subtotal)),
                      ]),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Ongkir'),
                        Text(formatRupiah(shipping)),
                      ]),
                      const Divider(),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(formatRupiah(total),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
                      ]),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: subtotal == 0
                              ? null
                              : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                          child: const Text('Checkout ->'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
