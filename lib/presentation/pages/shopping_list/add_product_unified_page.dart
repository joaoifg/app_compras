import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/ocr_service.dart';
import '../../../core/services/image_recognition_service.dart';
import '../../../domain/entities/product.dart';
import '../../providers/repository_providers.dart';
import '../../providers/shopping_list_providers.dart';

/// Página unificada para adicionar produtos com múltiplas opções:
/// 1. Digitar nome manualmente
/// 2. Escanear código de barras
/// 3. Tirar foto para OCR (extrair texto)
/// 4. Tirar foto para reconhecimento de imagem
class AddProductUnifiedPage extends ConsumerStatefulWidget {
  final String listId;

  const AddProductUnifiedPage({super.key, required this.listId});

  @override
  ConsumerState<AddProductUnifiedPage> createState() =>
      _AddProductUnifiedPageState();
}

class _AddProductUnifiedPageState
    extends ConsumerState<AddProductUnifiedPage>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _ocrService = OCRService();
  final _imageRecognitionService = ImageRecognitionService();
  final _imagePicker = ImagePicker();

  late TabController _tabController;
  bool _isProcessing = false;
  Product? _selectedProduct;
  List<Product> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    _ocrService.dispose();
    _imageRecognitionService.dispose();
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

  Future<void> _addProductToRecent(String name) async {
    try {
      final ds = await ref.read(recentProductsDataSourceProvider.future);
      await ds.addRecentName(name);
      ref.invalidate(recentProductNamesProvider);
    } catch (_) {}
  }

  Future<void> _addItemToShoppingList(Product product, double quantity) async {
    setState(() => _isProcessing = true);
    final success = await ref
        .read(shoppingListDetailProvider(widget.listId).notifier)
        .addItem(productId: product.id, quantity: quantity);

    setState(() => _isProcessing = false);

    if (success && mounted) {
      await _addProductToRecent(product.name);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item adicionado à lista!')),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao adicionar item')),
      );
    }
  }

  Future<void> _createAndAddProduct(String name, {String? barcode}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do produto')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    final productBarcode = barcode ?? 'manual-${const Uuid().v4()}';
    
    final createResult = await ref.read(productRepositoryProvider).createProduct(
          name: trimmed,
          barcode: productBarcode,
        );

    await createResult.fold(
      (failure) async {
        setState(() => _isProcessing = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        }
      },
      (product) async {
        final quantity = double.tryParse(_quantityController.text) ?? 1;
        await _addItemToShoppingList(product, quantity);
      },
    );
  }

  // ========== TAB 1: DIGITAR ==========
  Widget _buildTypeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nome do produto',
              hintText: 'Ex: Leite, Arroz, Café',
              prefixIcon: Icon(Icons.edit),
            ),
            onChanged: _searchProducts,
            textInputAction: TextInputAction.search,
          ),
          const SizedBox(height: 16),
          
          if (_isSearching)
            const Center(child: CircularProgressIndicator())
          else if (_searchResults.isNotEmpty) ...[
            const Text(
              'Produtos encontrados:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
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
                    setState(() => _selectedProduct = product);
                    _showQuantityDialog(product);
                  },
                );
              },
            ),
            const SizedBox(height: 16),
          ],
          
          TextField(
            controller: _quantityController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Quantidade',
              prefixIcon: Icon(Icons.numbers),
            ),
          ),
          const SizedBox(height: 24),
          
          FilledButton.icon(
            onPressed: _isProcessing
                ? null
                : () => _createAndAddProduct(_nameController.text),
            icon: _isProcessing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add),
            label: const Text('Adicionar à lista'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 24),
          // Produtos recentes
          Consumer(
            builder: (context, ref, _) {
              final recentNamesAsync = ref.watch(recentProductNamesProvider);
              return recentNamesAsync.when(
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
                              _nameController.text = name;
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              );
            },
          ),
        ],
      ),
    );
  }

  // ========== TAB 2: ESCANEAR CÓDIGO DE BARRAS ==========
  Widget _buildScanTab() {
    return ScannerTab(
      onProductFound: (product) {
        _showQuantityDialog(product);
      },
      onProductNotFound: (barcode) {
        _showCreateProductDialog(barcode);
      },
    );
  }

  // ========== TAB 3: FOTO OCR ==========
  Widget _buildOCRTab() {
    return PhotoTab(
      title: 'Tirar foto para OCR',
      subtitle: 'Tire uma foto da embalagem para extrair o nome do produto',
      icon: Icons.text_fields,
      onPhotoTaken: (imageFile) async {
        setState(() => _isProcessing = true);
        
        final ocrText = await _ocrService.extractTextFromImage(imageFile);
        
        if (!mounted) return;
        setState(() => _isProcessing = false);

        if (ocrText == null || ocrText.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível extrair texto da imagem'),
            ),
          );
          return;
        }

        final productNames = _ocrService.extractPossibleProductNames(ocrText);
        
        if (productNames.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível identificar nomes de produtos'),
            ),
          );
          return;
        }

        _showOCRResultsDialog(ocrText, productNames);
      },
      isProcessing: _isProcessing,
    );
  }

  // ========== TAB 4: RECONHECIMENTO DE IMAGEM ==========
  Widget _buildImageRecognitionTab() {
    return PhotoTab(
      title: 'Reconhecer produto',
      subtitle: 'Tire uma foto do produto para identificá-lo automaticamente',
      icon: Icons.camera_alt,
      onPhotoTaken: (imageFile) async {
        setState(() => _isProcessing = true);
        
        final labels = await _imageRecognitionService.recognizeImage(imageFile);
        
        if (!mounted) return;
        setState(() => _isProcessing = false);

        if (labels.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível identificar o produto'),
            ),
          );
          return;
        }

        final productLabels = _imageRecognitionService.filterProductLabels(labels);
        
        if (productLabels.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nenhum produto identificado na imagem'),
            ),
          );
          return;
        }

        _showImageRecognitionResultsDialog(productLabels);
      },
      isProcessing: _isProcessing,
    );
  }

  void _showQuantityDialog(Product product) {
    final qtyController = TextEditingController(text: '1');
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(product.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (product.brand != null) Text('Marca: ${product.brand}'),
            const SizedBox(height: 16),
            TextField(
              controller: qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Quantidade',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final quantity = double.tryParse(qtyController.text) ?? 1;
              Navigator.of(ctx).pop();
              _addItemToShoppingList(product, quantity);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _showCreateProductDialog(String barcode) {
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Produto não encontrado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Código: $barcode'),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nome do produto *',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                Navigator.of(ctx).pop();
                _createAndAddProduct(nameController.text.trim(), barcode: barcode);
              }
            },
            child: const Text('Cadastrar e Adicionar'),
          ),
        ],
      ),
    );
  }

  void _showOCRResultsDialog(String fullText, List<String> productNames) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Texto extraído'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Possíveis nomes de produtos:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...productNames.map((name) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.check_circle_outline, size: 20),
                      title: Text(name),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _nameController.text = name;
                        _tabController.animateTo(0);
                      },
                    )),
                const SizedBox(height: 16),
                const Text(
                  'Texto completo:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  fullText,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  void _showImageRecognitionResultsDialog(List<String> labels) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Produtos identificados'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Produtos detectados na imagem:'),
                const SizedBox(height: 16),
                ...labels.map((label) => ListTile(
                      leading: const Icon(Icons.shopping_bag, size: 20),
                      title: Text(label),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _nameController.text = label;
                        _tabController.animateTo(0);
                      },
                    )),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adicionar Produto'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.edit), text: 'Digitar'),
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'Escanear'),
            Tab(icon: Icon(Icons.text_fields), text: 'OCR'),
            Tab(icon: Icon(Icons.camera_alt), text: 'Reconhecer'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTypeTab(),
          _buildScanTab(),
          _buildOCRTab(),
          _buildImageRecognitionTab(),
        ],
      ),
    );
  }
}

// ========== WIDGET: SCANNER TAB ==========
class ScannerTab extends ConsumerStatefulWidget {
  final Function(Product) onProductFound;
  final Function(String) onProductNotFound;

  const ScannerTab({
    super.key,
    required this.onProductFound,
    required this.onProductNotFound,
  });

  @override
  ConsumerState<ScannerTab> createState() => _ScannerTabState();
}

class _ScannerTabState extends ConsumerState<ScannerTab> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final barcode = capture.barcodes.first;
    if (barcode.rawValue == null) return;

    setState(() => _isProcessing = true);

    final result = await ref
        .read(productRepositoryProvider)
        .getProductByBarcode(barcode.rawValue!);

    if (!mounted) return;

    result.fold(
      (_) => widget.onProductNotFound(barcode.rawValue!),
      (product) => widget.onProductFound(product),
    );

    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onBarcodeDetected,
        ),
        if (_isProcessing)
          Container(
            color: Colors.black54,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Posicione o código de barras dentro da área destacada',
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

// ========== WIDGET: PHOTO TAB ==========
class PhotoTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Function(File) onPhotoTaken;
  final bool isProcessing;

  const PhotoTab({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onPhotoTaken,
    required this.isProcessing,
  });

  Future<void> _takePhoto(BuildContext context, ImagePicker picker) async {
    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image != null) {
      onPhotoTaken(File(image.path));
    }
  }

  Future<void> _pickFromGallery(BuildContext context, ImagePicker picker) async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null) {
      onPhotoTaken(File(image.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final picker = ImagePicker();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: AppTheme.primaryColor),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            if (isProcessing)
              const CircularProgressIndicator()
            else ...[
              FilledButton.icon(
                onPressed: () => _takePhoto(context, picker),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Tirar Foto'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _pickFromGallery(context, picker),
                icon: const Icon(Icons.photo_library),
                label: const Text('Escolher da Galeria'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
