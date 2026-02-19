import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/product.dart';
import '../../providers/repository_providers.dart';

/// Página para adicionar preço de produto em um supermercado específico.
class AddPriceToStorePage extends ConsumerStatefulWidget {
  const AddPriceToStorePage({
    super.key,
    required this.supermarketId,
    required this.supermarketName,
  });

  final String supermarketId;
  final String supermarketName;

  @override
  ConsumerState<AddPriceToStorePage> createState() =>
      _AddPriceToStorePageState();
}

class _AddPriceToStorePageState extends ConsumerState<AddPriceToStorePage> {
  final _searchController = TextEditingController();
  final _priceController = TextEditingController();

  List<Product> _searchResults = [];
  Product? _selectedProduct;
  bool _isSearching = false;
  bool _isSubmitting = false;
  bool _showScanner = false;
  bool _scanProcessed = false;

  @override
  void dispose() {
    _searchController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _searchProducts(String query) async {
    if (query.length < 2) {
      setState(() {
        _searchResults = [];
        _selectedProduct = null;
      });
      return;
    }
    setState(() => _isSearching = true);
    final result =
        await ref.read(productRepositoryProvider).searchProducts(query);
    result.fold(
      (_) => setState(() {
        _searchResults = [];
        _isSearching = false;
      }),
      (products) => setState(() {
        _searchResults = products;
        _isSearching = false;
      }),
    );
  }

  void _selectProduct(Product product) {
    setState(() {
      _selectedProduct = product;
      _searchController.text = product.name;
      _priceController.clear();
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedProduct = null;
      _searchController.clear();
      _priceController.clear();
    });
  }

  void _openScanner() {
    _scanProcessed = false;
    setState(() => _showScanner = true);
  }

  Future<void> _onBarcodeDetected(String barcode) async {
    if (_showScanner && !_scanProcessed) {
      _scanProcessed = true;
      setState(() => _showScanner = false);
      final result =
          await ref.read(productRepositoryProvider).getProductByBarcode(barcode);
      result.fold(
        (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Produto com código $barcode não encontrado. Cadastre-o primeiro.'),
              ),
            );
          }
        },
        (product) {
          if (mounted) _selectProduct(product);
        },
      );
    }
  }

  Future<void> _submitPrice() async {
    final product = _selectedProduct;
    final priceStr = _priceController.text.replaceAll(',', '.').trim();
    final price = double.tryParse(priceStr);

    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Busque e selecione um produto')),
      );
      return;
    }
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite um preço válido')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final result = await ref.read(priceRepositoryProvider).createPrice(
          productId: product.id,
          supermarketId: widget.supermarketId,
          price: price,
        );

    setState(() => _isSubmitting = false);

    if (!mounted) return;
    result.fold(
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao registrar preço')),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preço registrado com sucesso!')),
        );
        context.pop(true); // retorna true para indicar que deve recarregar
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Adicionar preço',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
            Text(
              widget.supermarketName,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _showScanner
          ? _buildScanner()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Busca de produto
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Buscar produto',
                      hintText: 'Digite o nome ou código',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _openScanner,
                        tooltip: 'Escanear código de barras',
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                    ),
                    onChanged: (q) {
                      if (q.isEmpty) {
                        _clearSelection();
                        return;
                      }
                      _searchProducts(q);
                    },
                  ),

                  if (_isSearching)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_searchResults.isNotEmpty && _selectedProduct == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Resultados',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._searchResults.take(8).map(
                                (p) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppTheme.economyLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                  title: Text(
                                    p.name,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: p.brand != null
                                      ? Text(
                                          p.brand!,
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: AppTheme.textSecondary,
                                          ),
                                        )
                                      : null,
                                  onTap: () => _selectProduct(p),
                                ),
                              ),
                        ],
                      ),
                    ),

                  if (_selectedProduct != null) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.economyLight.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        border: Border.all(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedProduct!.name,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                if (_selectedProduct!.brand != null)
                                  Text(
                                    _selectedProduct!.brand!,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _clearSelection,
                            tooltip: 'Trocar produto',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _priceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Preço (R\$)',
                        prefixText: 'R\$ ',
                        hintText: '0,00',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusM),
                        ),
                      ),
                      autofocus: true,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submitPrice,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(_isSubmitting ? 'Salvando...' : 'Registrar preço'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 52),
                      ),
                    ),
                  ],

                  if (!_isSearching &&
                      _searchResults.isEmpty &&
                      _selectedProduct == null &&
                      _searchController.text.length >= 2)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.search_off,
                                size: 48, color: AppTheme.muted),
                            const SizedBox(height: 8),
                            Text(
                              'Nenhum produto encontrado',
                              style: GoogleFonts.inter(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Cadastre o produto pelo scanner primeiro',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppTheme.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildScanner() {
    return Column(
      children: [
        Expanded(
          child: MobileScanner(
            onDetect: (capture) {
              final barcode = capture.barcodes.first;
              if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
                _onBarcodeDetected(barcode.rawValue!);
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: () => setState(() => _showScanner = false),
            icon: const Icon(Icons.close),
            label: const Text('Cancelar'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ),
      ],
    );
  }
}
