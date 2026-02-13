import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  final _quantityController = TextEditingController(text: '1');
  List<Product> _searchResults = [];
  Product? _selectedProduct;
  bool _isSearching = false;
  bool _isAdding = false;

  @override
  void dispose() {
    _searchController.dispose();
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
      }),
    );
  }

  Future<void> _addItem() async {
    if (_selectedProduct == null) return;

    final quantity = double.tryParse(_quantityController.text) ?? 1;

    setState(() => _isAdding = true);

    final success = await ref
        .read(shoppingListDetailProvider(widget.listId).notifier)
        .addItem(productId: _selectedProduct!.id, quantity: quantity);

    setState(() => _isAdding = false);

    if (success && mounted) {
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao adicionar item')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar Item'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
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
              onChanged: _searchProducts,
            ),
            const SizedBox(height: 8),

            if (_selectedProduct != null) ...[
              Card(
                color: AppTheme.primaryColor.withOpacity(0.1),
                child: ListTile(
                  leading: const Icon(Icons.check_circle,
                      color: AppTheme.primaryColor),
                  title: Text(_selectedProduct!.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: _selectedProduct!.brand != null
                      ? Text(_selectedProduct!.brand!)
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () =>
                        setState(() => _selectedProduct = null),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isAdding ? null : _addItem,
                child: _isAdding
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Adicionar'),
              ),
            ] else ...[
              if (_isSearching)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final product = _searchResults[index];
                      return ListTile(
                        leading: const Icon(Icons.inventory_2),
                        title: Text(product.name),
                        subtitle: product.brand != null
                            ? Text(product.brand!)
                            : null,
                        onTap: () {
                          setState(() {
                            _selectedProduct = product;
                            _searchController.text = product.name;
                          });
                        },
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
