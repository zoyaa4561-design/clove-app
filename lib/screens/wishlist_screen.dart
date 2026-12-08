import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final items = store.products.where((p) => store.wishlistIds.contains(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: items.isEmpty
          ? const Center(child: Text('Belum ada produk favorit di Wishlist.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, idx) {
                final p = items[idx];
                return Card(
                  color: CloveColors.cardCream,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: CloveColors.softBeige,
                      child: Icon(Icons.checkroom, color: p.colors.first.color),
                    ),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(formatRupiah(p.price)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => store.toggleWishlist(p.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
