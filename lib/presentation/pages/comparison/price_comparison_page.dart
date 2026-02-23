import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../domain/entities/product.dart';
import '../../providers/price_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/price_source_badge.dart';
import '../../widgets/price_vote_buttons.dart';

class PriceComparisonPage extends ConsumerStatefulWidget {
  final String? productId;

  const PriceComparisonPage({super.key, this.productId});

  @override
  ConsumerState<PriceComparisonPage> createState() =>
      _PriceComparisonPageState();
}

class _PriceComparisonPageState extends ConsumerState<PriceComparisonPage> {
  final _searchController = TextEditingController();
  Product? _selectedProduct;
  List<Product> _searchResults = [];

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _loadProductById(widget.productId!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProductById(String id) async {
    final result = await ref.read(productRepositoryProvider).getProduct(id);
    result.fold(
      (_) {},
      (product) => setState(() {
        _selectedProduct = product;
        _searchController.text = product.name;
      }),
    );
  }

  Future<void> _searchProducts(String query) async {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    final result =
        await ref.read(productRepositoryProvider).searchProducts(query);
    result.fold(
      (_) => setState(() {
        _searchResults = [];
      }),
      (products) => setState(() {
        _searchResults = products;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    final city = userAsync.valueOrNull?.city ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comparar Precos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar produto',
                prefixIcon: Icon(Icons.search),
                hintText: 'Digite o nome do produto',
              ),
              onChanged: (q) {
                if (_selectedProduct != null) {
                  setState(() => _selectedProduct = null);
                }
                _searchProducts(q);
              },
            ),
            if (_selectedProduct == null && _searchResults.isNotEmpty)
              Card(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount:
                      _searchResults.length > 5 ? 5 : _searchResults.length,
                  itemBuilder: (ctx, i) {
                    final p = _searchResults[i];
                    return ListTile(
                      title: Text(p.name),
                      subtitle: p.brand != null ? Text(p.brand!) : null,
                      onTap: () => setState(() {
                        _selectedProduct = p;
                        _searchController.text = p.name;
                        _searchResults = [];
                      }),
                    );
                  },
                ),
              ),
            if (_selectedProduct != null && city.isNotEmpty) ...[
              const SizedBox(height: 16),
              _ComparisonResults(
                productId: _selectedProduct!.id,
                productName: _selectedProduct!.name,
                city: city,
              ),
            ],
            if (_selectedProduct != null && city.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                    'Configure sua cidade no perfil para comparar precos.'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonResults extends ConsumerWidget {
  final String productId;
  final String productName;
  final String city;

  const _ComparisonResults({
    required this.productId,
    required this.productName,
    required this.city,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params =
        PriceComparisonParams(productId: productId, city: city);
    final comparisonAsync = ref.watch(priceComparisonProvider(params));

    return comparisonAsync.when(
      data: (comparisons) {
        if (comparisons.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                  child: Text('Nenhum preco encontrado para este produto')),
            ),
          );
        }

        // Sort by price
        final sorted = List<Map<String, dynamic>>.from(comparisons)
          ..sort((a, b) =>
              (a['price'] as num).compareTo(b['price'] as num));

        final lowestPrice = (sorted.first['price'] as num).toDouble();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              productName,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${sorted.length} supermercado(s) em $city',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ...sorted.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final price = (item['price'] as num).toDouble();
              final supermarket =
                  item['supermarket'] as Map<String, dynamic>;
              final date = DateTime.parse(item['date'] as String);
              final isLowest = index == 0;
              final diffPercent = lowestPrice > 0
                  ? ((price - lowestPrice) / lowestPrice * 100)
                  : 0.0;
              final source = item['source'] as String? ?? 'manual';
              final freshness = item['freshness'] as String?;
              final confirmedCount = item['confirmed_count'] as int? ?? 0;
              final rejectedCount = item['rejected_count'] as int? ?? 0;
              final priceId = item['price_id'] as String?;

              return Card(
                color: isLowest
                    ? Colors.green.withOpacity(0.05)
                    : null,
                shape: isLowest
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(
                            color: Colors.green, width: 2),
                      )
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor:
                                isLowest ? Colors.green : Colors.grey[300],
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isLowest ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  supermarket['name'] as String,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  DateFormat('dd/MM/yyyy').format(date),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                if (!isLowest)
                                  Text(
                                    '+${diffPercent.toStringAsFixed(1)}% mais caro',
                                    style: const TextStyle(
                                        color: Colors.red, fontSize: 12),
                                  ),
                                if (isLowest)
                                  const Text(
                                    'Menor preco!',
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            'R\$ ${price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isLowest ? Colors.green : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          PriceSourceBadge(
                            source: source,
                            freshness: freshness,
                          ),
                          const Spacer(),
                          if (priceId != null)
                            PriceVoteButtons(
                              priceId: priceId,
                              confirmedCount: confirmedCount,
                              rejectedCount: rejectedCount,
                              onConfirm: (id) async {
                                final repo = ref.read(priceRepositoryProvider);
                                final result = await repo.confirmPrice(id);
                                result.fold(
                                  (f) => throw Exception(f.toString()),
                                  (_) {},
                                );
                              },
                              onReject: (id) async {
                                final repo = ref.read(priceRepositoryProvider);
                                final result = await repo.rejectPrice(id);
                                result.fold(
                                  (f) => throw Exception(f.toString()),
                                  (_) {},
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (err, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Erro: $err'),
        ),
      ),
    );
  }
}
