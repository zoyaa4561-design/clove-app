import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';
import 'product_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String _group = 'all';
  String _catId = 'all';
  String _sort = 'popular';

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final subcats = _group == 'all'
        ? store.categories
        : store.categories.where((c) => c.group == _group).toList();

    final list = store.products.where((p) {
      if (_group != 'all' && p.genderGroup != _group) return false;
      if (_catId != 'all' && p.categoryId != _catId) return false;
      return true;
    }).toList();

    if (_sort == 'price_asc') list.sort((a, b) => a.price.compareTo(b.price));
    if (_sort == 'price_desc') list.sort((a, b) => b.price.compareTo(a.price));
    if (_sort == 'popular') list.sort((a, b) => b.soldCount.compareTo(a.soldCount));

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Produk')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final g in const [
                  ['all', 'Semua'],
                  ['women', 'Women'],
                  ['men', 'Men'],
                  ['accessories', 'Acc'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(g[1]),
                      selected: _group == g[0],
                      onSelected: (_) => setState(() {
                        _group = g[0];
                        _catId = 'all';
                      }),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('Semua Subkategori'),
                    selected: _catId == 'all',
                    onSelected: (_) => setState(() => _catId = 'all'),
                  ),
                ),
                for (final c in subcats)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(c.name),
                      selected: _catId == c.id,
                      onSelected: (_) => setState(() => _catId = c.id),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${list.length} produk', style: const TextStyle(fontSize: 12)),
                DropdownButton<String>(
                  value: _sort,
                  items: const [
                    DropdownMenuItem(value: 'popular', child: Text('Terlaris')),
                    DropdownMenuItem(value: 'price_asc', child: Text('Termurah')),
                    DropdownMenuItem(value: 'price_desc', child: Text('Termahal')),
                  ],
                  onChanged: (v) => setState(() => _sort = v ?? 'popular'),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.74,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, idx) {
                final p = list[idx];
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
                  ),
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
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: CloveColors.softBeige,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.checkroom, size: 48, color: p.colors.first.color),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(p.categoryName, style: const TextStyle(fontSize: 11, color: CloveColors.forestGreen)),
                        Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(formatRupiah(p.price), style: const TextStyle(fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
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
