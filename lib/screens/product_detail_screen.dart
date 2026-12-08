import 'package:flutter/material.dart';
import '../models/clove_models.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'chat_screen.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final CloveProduct product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _selectedSize;
  late ProductColor _selectedColor;
  final _reviewCtrl = TextEditingController();
  int _reviewStars = 5;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.product.sizes.contains('M') ? 'M' : widget.product.sizes.first;
    _selectedColor = widget.product.colors.first;
  }

  void _showSizeGuide(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Panduan Ukuran CLOVE'),
        content: const Text(
          'S: Lebar Dada 50 cm · Panjang 68 cm\n'
          'M: Lebar Dada 52 cm · Panjang 70 cm\n'
          'L: Lebar Dada 54 cm · Panjang 72 cm\n'
          'XL: Lebar Dada 57 cm · Panjang 74 cm',
          style: TextStyle(height: 1.6, fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final p = widget.product;
    final wished = store.wishlistIds.contains(p.id);
    final prodReviews = store.reviews.where((r) => r.productId == p.id).toList();
    final pairings = store.products.where((o) => o.id != p.id).take(2).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          IconButton(
            tooltip: 'Tanya Admin',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChatScreen(initialProductName: p.name)),
            ),
          ),
          IconButton(
            icon: Icon(wished ? Icons.favorite : Icons.favorite_border, color: CloveColors.champagneGold),
            onPressed: () => store.toggleWishlist(p.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: CloveColors.softBeige,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Icon(Icons.checkroom_rounded, size: 112, color: _selectedColor.color),
            ),
          ),
          const SizedBox(height: 16),
          Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(formatRupiah(p.price),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
              const SizedBox(width: 10),
              if (p.originalPrice > p.price)
                Text(formatRupiah(p.originalPrice),
                    style: const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.black45)),
            ],
          ),
          const SizedBox(height: 6),
          Text('Rating ${p.rating} · ${p.reviewCount} ulasan · Stok: ${p.stock}',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pilih Ukuran', style: TextStyle(fontWeight: FontWeight.w600)),
              TextButton.icon(
                onPressed: () => _showSizeGuide(context),
                icon: const Icon(Icons.straighten, size: 16),
                label: const Text('Panduan Ukuran', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: p.sizes
                .map((s) => ChoiceChip(
                      label: Text(s),
                      selected: _selectedSize == s,
                      onSelected: (_) => setState(() => _selectedSize = s),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text('Pilih Warna', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: p.colors
                .map((c) => ChoiceChip(
                      avatar: CircleAvatar(backgroundColor: c.color, radius: 8),
                      label: Text(c.name),
                      selected: _selectedColor.name == c.name,
                      onSelected: (_) => setState(() => _selectedColor = c),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          const Text('Deskripsi & Material', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('${p.description}\nMaterial: ${p.material}', style: const TextStyle(height: 1.5)),
          if (pairings.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Rekomendasi Padu Padan (Styling Look)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Row(
              children: pairings
                  .map((pair) => Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: pair)),
                          ),
                          child: Card(
                            color: CloveColors.cardCream,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(pair.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  Text(formatRupiah(pair.price), style: const TextStyle(fontSize: 12, color: CloveColors.forestGreen, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(),
          const Text('Ulasan Pelanggan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          for (final r in prodReviews)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${r.userName} · ${r.rating}/5'),
              subtitle: Text(r.comment),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Beri Rating: '),
              DropdownButton<int>(
                value: _reviewStars,
                items: [5, 4, 3, 2, 1].map((e) => DropdownMenuItem(value: e, child: Text('$e Bintang'))).toList(),
                onChanged: (v) => setState(() => _reviewStars = v ?? 5),
              ),
            ],
          ),
          TextField(
            controller: _reviewCtrl,
            decoration: const InputDecoration(hintText: 'Tulis ulasan Anda...'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () {
              if (_reviewCtrl.text.trim().isEmpty) return;
              store.addReview(p.id, _reviewStars, _reviewCtrl.text.trim());
              _reviewCtrl.clear();
            },
            child: const Text('Kirim Ulasan'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: p.stock <= 0
                      ? null
                      : () {
                          store.addToCart(p.id, _selectedSize, _selectedColor.name);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Ditambahkan ke keranjang')),
                          );
                        },
                  child: const Text('+ Keranjang'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: p.stock <= 0
                      ? null
                      : () {
                          store.addToCart(p.id, _selectedSize, _selectedColor.name);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                          );
                        },
                  child: const Text('Beli Sekarang'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
