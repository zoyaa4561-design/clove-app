import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/clove_models.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'chat_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onGoCategories;
  const HomeScreen({super.key, required this.onGoCategories});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _search = '';
  String _groupFilter = 'all';
  String _sortBy = 'popular';
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final activeVouchers = store.vouchers.where((v) => v.active).toList();
    final filtered = store.products.where((p) {
      if (_groupFilter != 'all' && p.genderGroup != _groupFilter) return false;
      if (_search.trim().isNotEmpty &&
          !p.name.toLowerCase().contains(_search.toLowerCase()) &&
          !p.categoryName.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    if (_sortBy == 'price_asc') filtered.sort((a, b) => a.price.compareTo(b.price));
    if (_sortBy == 'price_desc') filtered.sort((a, b) => b.price.compareTo(a.price));
    if (_sortBy == 'popular') filtered.sort((a, b) => b.soldCount.compareTo(a.soldCount));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: CloveColors.forestGreen,
        foregroundColor: const Color(0xFFFAF9F6),
        title: Text(store.storeName, style: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1)),
        actions: [
          IconButton(
            tooltip: 'Chat Admin',
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen()));
            },
          ),
          IconButton(
            tooltip: 'Notifikasi',
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Notifikasi'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: store.notifications
                        .where((n) => n.targetRole == 'customer')
                        .map((n) => ListTile(title: Text(n.title), subtitle: Text(n.message)))
                        .toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari baju, celana, tas, topi...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () => setState(() => _showFilters = !_showFilters),
                style: IconButton.styleFrom(
                  backgroundColor: _showFilters ? CloveColors.forestGreen : CloveColors.cardCream,
                  foregroundColor: _showFilters ? const Color(0xFFFAF9F6) : CloveColors.charcoal,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.tune),
              ),
            ],
          ),
          if (_showFilters) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CloveColors.cardCream,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: CloveColors.borderCream),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Urutkan Produk', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final opt in const [
                        ['popular', 'Terlaris'],
                        ['price_asc', 'Termurah'],
                        ['price_desc', 'Termahal'],
                      ])
                        ChoiceChip(
                          label: Text(opt[1]),
                          selected: _sortBy == opt[0],
                          onSelected: (_) => setState(() => _sortBy = opt[0]),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (_search.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: CloveColors.forestGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(store.bannerTitle,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFAF9F6))),
                  const SizedBox(height: 6),
                  Text(store.bannerSubtitle, style: const TextStyle(color: CloveColors.softBeige, fontSize: 13)),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CloveColors.cardCream,
                      foregroundColor: CloveColors.forestGreen,
                    ),
                    onPressed: widget.onGoCategories,
                    child: const Text('Belanja Sekarang ->'),
                  ),
                ],
              ),
            ),
            if (activeVouchers.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: activeVouchers
                      .map((v) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              backgroundColor: CloveColors.cardCream,
                              side: const BorderSide(color: CloveColors.borderCream),
                              avatar: const Icon(Icons.local_offer_outlined, size: 15, color: CloveColors.forestGreen),
                              label: Text('${v.code} · Salin', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: v.code));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Kode ${v.code} disalin untuk checkout.')),
                                );
                              },
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final g in const [
                  ['women', 'Women', Icons.checkroom],
                  ['men', 'Men', Icons.dry_cleaning],
                  ['accessories', 'Accessories', Icons.work_outline],
                  ['all', 'Semua', Icons.grid_view],
                ])
                  GestureDetector(
                    onTap: () => setState(() => _groupFilter = g[0] as String),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: _groupFilter == g[0] ? CloveColors.forestGreen : CloveColors.cardCream,
                          foregroundColor: _groupFilter == g[0] ? const Color(0xFFFAF9F6) : CloveColors.forestGreen,
                          child: Icon(g[2] as IconData, size: 22),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          g[1] as String,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: _groupFilter == g[0] ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _search.isNotEmpty ? 'Hasil Pencarian' : 'Koleksi Pilihan',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: CloveColors.charcoal),
              ),
              TextButton(onPressed: widget.onGoCategories, child: const Text('Lihat Semua')),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.72,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, idx) => _ProductTile(product: filtered[idx]),
          ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final CloveProduct product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final wished = store.wishlistIds.contains(product.id);
    final primaryColor = product.colors.isNotEmpty ? product.colors.first.color : CloveColors.forestGreen;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: CloveColors.softBeige),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: CloveColors.softBeige.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(Icons.checkroom_rounded, size: 54, color: primaryColor),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => store.toggleWishlist(product.id),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.white,
                        child: Icon(
                          wished ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: CloveColors.forestGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(product.categoryName, style: const TextStyle(fontSize: 11, color: CloveColors.forestGreen)),
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              formatRupiah(product.price),
              style: const TextStyle(fontWeight: FontWeight.bold, color: CloveColors.forestGreen),
            ),
          ],
        ),
      ),
    );
  }
}
