import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/price.dart';
import '../../providers/price_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/repository_providers.dart';

class PriceHistoryPage extends ConsumerStatefulWidget {
  final String? productId;

  const PriceHistoryPage({super.key, this.productId});

  @override
  ConsumerState<PriceHistoryPage> createState() => _PriceHistoryPageState();
}

class _PriceHistoryPageState extends ConsumerState<PriceHistoryPage> {
  final _searchController = TextEditingController();
  Product? _selectedProduct;
  List<Product> _searchResults = [];
  int _selectedDays = 30;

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
        title: const Text('Historico de Precos'),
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
            // Search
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
              // Period filter
              Row(
                children: [
                  const Text('Periodo: '),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('7 dias'),
                    selected: _selectedDays == 7,
                    onSelected: (_) => setState(() => _selectedDays = 7),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('30 dias'),
                    selected: _selectedDays == 30,
                    onSelected: (_) => setState(() => _selectedDays = 30),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('90 dias'),
                    selected: _selectedDays == 90,
                    onSelected: (_) => setState(() => _selectedDays = 90),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Chart and stats
              _PriceHistoryChart(
                productId: _selectedProduct!.id,
                city: city,
                days: _selectedDays,
              ),
            ],

            if (_selectedProduct != null && city.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Configure sua cidade no perfil para ver o historico.'),
              ),
          ],
        ),
      ),
    );
  }
}

class _PriceHistoryChart extends ConsumerWidget {
  final String productId;
  final String city;
  final int days;

  const _PriceHistoryChart({
    required this.productId,
    required this.city,
    required this.days,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final params = PriceHistoryParams(
      productId: productId,
      city: city,
      days: days,
    );
    final historyAsync = ref.watch(priceHistoryProvider(params));

    return historyAsync.when(
      data: (prices) {
        if (prices.isEmpty) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Nenhum preco encontrado')),
            ),
          );
        }

        final sortedPrices = List<Price>.from(prices)
          ..sort((a, b) => a.date.compareTo(b.date));

        final priceValues = sortedPrices.map((p) => p.price).toList();
        final minPrice = priceValues.reduce((a, b) => a < b ? a : b);
        final maxPrice = priceValues.reduce((a, b) => a > b ? a : b);
        final avgPrice = priceValues.reduce((a, b) => a + b) / priceValues.length;

        final firstPrice = priceValues.first;
        final lastPrice = priceValues.last;
        final trend = lastPrice - firstPrice;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 50,
                            getTitlesWidget: (value, meta) => Text(
                              'R\$${value.toStringAsFixed(0)}',
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: sortedPrices.length > 7
                                ? (sortedPrices.length / 5).ceilToDouble()
                                : 1,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= sortedPrices.length) {
                                return const SizedBox();
                              }
                              return Text(
                                DateFormat('dd/MM')
                                    .format(sortedPrices[idx].date),
                                style: const TextStyle(fontSize: 9),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: sortedPrices.asMap().entries.map((e) {
                            return FlSpot(
                                e.key.toDouble(), e.value.price);
                          }).toList(),
                          isCurved: true,
                          color: AppTheme.primaryColor,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppTheme.primaryColor.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Estatisticas',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    _StatTile(
                      label: 'Menor preco',
                      value: 'R\$ ${minPrice.toStringAsFixed(2)}',
                      color: Colors.green,
                    ),
                    _StatTile(
                      label: 'Maior preco',
                      value: 'R\$ ${maxPrice.toStringAsFixed(2)}',
                      color: Colors.red,
                    ),
                    _StatTile(
                      label: 'Preco medio',
                      value: 'R\$ ${avgPrice.toStringAsFixed(2)}',
                      color: Colors.blue,
                    ),
                    _StatTile(
                      label: 'Tendencia',
                      value:
                          '${trend >= 0 ? '+' : ''}R\$ ${trend.toStringAsFixed(2)}',
                      color: trend <= 0 ? Colors.green : Colors.red,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Price list
            Text('Precos registrados',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...sortedPrices.reversed.map(
              (price) => Card(
                child: ListTile(
                  leading: const Icon(Icons.attach_money,
                      color: AppTheme.primaryColor),
                  title: Text('R\$ ${price.price.toStringAsFixed(2)}'),
                  subtitle: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(price.date)),
                ),
              ),
            ),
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

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
