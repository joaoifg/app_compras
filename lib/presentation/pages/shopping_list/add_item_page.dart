import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/product.dart';
import '../../providers/repository_providers.dart';
import '../../providers/shopping_list_providers.dart';

class AddItemPage extends ConsumerStatefulWidget {
  final String listId;

  const AddItemPage({super.key, required this.listId});

  @override
  ConsumerState<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends ConsumerState<AddItemPage> {
  final _searchController = TextEditingController();
  final _nameManualController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  List<Product> _searchResults = [];
  Product? _selectedProduct;
  bool _isSearching = false;
  bool _isAdding = false;
  bool _showManualSection = false;

  @override
  void dispose() {
    _searchController.dispose();
    _nameManualController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _searchProducts(String query) async {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _isSearching = true);
    final result =
        await ref.read(productRepositoryProvider).searchProducts(query);
    result.fold(
      (failure) => setState(() {
        _searchResults = [];
        _isSearching = false;
      }),
      (products) => setState(() {
        _searchResults = products;
        _isSearching = false;
        if (products.isEmpty && query.trim().isNotEmpty) {
          _nameManualController.text = query.trim();
        }
      }),
    );
  }

  Future<void> _addProductToRecent(String name) async {
    try {
      final ds = await ref.read(recentProductsDataSourceProvider.future);
      await ds.addRecentName(name);
      ref.invalidate(recentProductNamesProvider);
    } catch (_) {}
  }

  Future<void> _addItemFromSearch() async {
    if (_selectedProduct == null) return;
    final quantity = double.tryParse(_quantityController.text) ?? 1;
    setState(() => _isAdding = true);
    final success = await ref
        .read(shoppingListDetailProvider(widget.listId).notifier)
        .addItem(productId: _selectedProduct!.id, quantity: quantity);
    setState(() => _isAdding = false);
    if (success && mounted) {
      await _addProductToRecent(_selectedProduct!.name);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item adicionado à lista')),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao adicionar item')),
      );
    }
  }

  Future<void> _addItemByName(String name, double quantity) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do item')),
      );
      return;
    }
    setState(() => _isAdding = true);
    final barcode = 'manual-${const Uuid().v4()}';
    final createResult = await ref.read(productRepositoryProvider).createProduct(
          name: trimmed,
          barcode: barcode,
        );
    await createResult.fold(
      (failure) async {
        setState(() => _isAdding = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        }
      },
      (product) async {
        final success = await ref
            .read(shoppingListDetailProvider(widget.listId).notifier)
            .addItem(productId: product.id, quantity: quantity);
        setState(() => _isAdding = false);
        if (success && mounted) {
          await _addProductToRecent(trimmed);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item adicionado à lista')),
          );
          context.pop();
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erro ao adicionar item')),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recentNamesAsync = ref.watch(recentProductNamesProvider);
    final hasSearchQuery = _searchController.text.trim().length >= 2;
    final showNotFoundCta = hasSearchQuery && !_isSearching && _searchResults.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar item'),
        leading: Semantics(
          label: 'Voltar',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Buscar produto',
                hintText: 'Digite o nome do produto',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _searchProducts,
              textInputAction: TextInputAction.search,
            ),
            const SizedBox(height: 16),

            if (_selectedProduct != null) ...[
              Card(
                color: AppTheme.primaryColor.withOpacity(0.1),
                child: ListTile(
                  leading: const Icon(Icons.check_circle, color: AppTheme.primaryColor),
                  title: Text(
                    _selectedProduct!.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: _selectedProduct!.brand != null
                      ? Text(_selectedProduct!.brand!)
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _selectedProduct = null),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isAdding
                    ? null
                    : () => _addItemFromSearch(),
                icon: _isAdding
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(_isAdding ? 'Adicionando...' : 'Adicionar à lista'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ] else ...[
              if (_isSearching)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (showNotFoundCta)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Não encontrou? Adicione pelo nome',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nameManualController,
                          decoration: InputDecoration(
                            hintText: 'Nome do item',
                            prefixIcon: const Icon(Icons.edit),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.add_circle),
                              onPressed: () {
                                final qty = double.tryParse(_quantityController.text) ?? 1;
                                _addItemByName(_nameManualController.text, qty);
                              },
                            ),
                          ),
                          onSubmitted: (v) {
                            final qty = double.tryParse(_quantityController.text) ?? 1;
                            _addItemByName(v, qty);
                          },
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _quantityController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Quantidade',
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _isAdding ? null : () => _addItemByName(
                                _nameManualController.text,
                                double.tryParse(_quantityController.text) ?? 1,
                              ),
                          icon: _isAdding
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.add),
                          label: const Text('Adicionar pelo nome'),
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_searchResults.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final product = _searchResults[index];
                    return ListTile(
                      leading: const Icon(Icons.inventory_2),
                      title: Text(product.name),
                      subtitle: product.brand != null ? Text(product.brand!) : null,
                      onTap: () {
                        setState(() {
                          _selectedProduct = product;
                          _quantityController.text = '1';
                        });
                      },
                    );
                  },
                ),
            ],

            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => setState(() => _showManualSection = !_showManualSection),
              icon: Icon(_showManualSection ? Icons.expand_less : Icons.expand_more),
              label: Text(_showManualSection ? 'Ocultar' : 'Adicionar pelo nome (sem busca)'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
            if (_showManualSection) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _nameManualController,
                decoration: const InputDecoration(
                  labelText: 'Nome do item',
                  hintText: 'Ex: Leite, Arroz',
                  prefixIcon: Icon(Icons.edit),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Quantidade'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _isAdding ? null : () => _addItemByName(
                      _nameManualController.text,
                      double.tryParse(_quantityController.text) ?? 1,
                    ),
                icon: _isAdding
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: const Text('Adicionar à lista'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ],

            const SizedBox(height: 16),
            recentNamesAsync.when(
              data: (names) {
                if (names.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Usados recentemente',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: names.take(10).map((name) {
                        return FilterChip(
                          label: Text(name),
                          onSelected: (_) {
                            _nameManualController.text = name;
                            setState(() => _showManualSection = true);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
