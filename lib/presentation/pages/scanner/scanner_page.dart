import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/supermarket.dart';
import '../../providers/repository_providers.dart';
import '../../providers/auth_providers.dart';
import '../../providers/shopping_list_providers.dart';

class ScannerPage extends ConsumerStatefulWidget {
  const ScannerPage({super.key});

  @override
  ConsumerState<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends ConsumerState<ScannerPage> {
  MobileScannerController cameraController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetected(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final barcode = capture.barcodes.first;
    if (barcode.rawValue == null) return;

    setState(() => _isProcessing = true);

    final barcodeValue = barcode.rawValue!;
    final result =
        await ref.read(productRepositoryProvider).getProductByBarcode(barcodeValue);

    if (!mounted) return;

    result.fold(
      (_) => _showProductNotFoundDialog(barcodeValue),
      (product) => _showProductFoundDialog(product),
    );
  }

  void _showProductFoundDialog(Product product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Produto Encontrado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (product.brand != null) Text('Marca: ${product.brand}'),
            if (product.category != null)
              Text('Categoria: ${product.category}'),
            Text('Codigo: ${product.barcode}',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push('/products/${product.id}/history');
            },
            child: const Text('Historico'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showAddPriceDialog(product);
            },
            child: const Text('Adicionar Preco'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showAddToListDialog(product);
            },
            child: const Text('Adicionar a Lista'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _isProcessing = false);
            },
            child: const Text('Fechar'),
          ),
        ],
      ),
    ).then((_) {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  void _showProductNotFoundDialog(String barcodeValue) {
    final nameController = TextEditingController();
    final brandController = TextEditingController();
    final categoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Produto Nao Encontrado'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Codigo: $barcodeValue'),
              const SizedBox(height: 16),
              const Text('Cadastre o produto:'),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome *'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: brandController,
                decoration: const InputDecoration(labelText: 'Marca'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Categoria'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _isProcessing = false);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              final result =
                  await ref.read(productRepositoryProvider).createProduct(
                        name: nameController.text.trim(),
                        barcode: barcodeValue,
                        brand: brandController.text.trim().isEmpty
                            ? null
                            : brandController.text.trim(),
                        category: categoryController.text.trim().isEmpty
                            ? null
                            : categoryController.text.trim(),
                      );

              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();

              result.fold(
                (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erro ao criar produto')),
                  );
                  setState(() => _isProcessing = false);
                },
                (product) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Produto criado!')),
                  );
                  _showProductFoundDialog(product);
                },
              );
            },
            child: const Text('Cadastrar'),
          ),
        ],
      ),
    ).then((_) {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  void _showAddPriceDialog(Product product) {
    final priceController = TextEditingController();
    Supermarket? selectedSupermarket;
    List<Supermarket> supermarkets = [];

    final userCity = ref.read(userProvider).valueOrNull?.city ?? '';

    // Load supermarkets
    ref
        .read(supermarketRepositoryProvider)
        .listSupermarkets(city: userCity)
        .then((result) {
      result.fold(
        (_) {},
        (list) => supermarkets = list,
      );
    });

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Adicionar Preco'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(
                  controller: priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Preco (R\$)',
                    prefixText: 'R\$ ',
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder(
                  future: ref
                      .read(supermarketRepositoryProvider)
                      .listSupermarkets(city: userCity),
                  builder: (ctx, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final list = snapshot.data?.fold(
                      (_) => <Supermarket>[],
                      (s) => s,
                    ) ?? [];
                    supermarkets = list;

                    return DropdownButtonFormField<Supermarket>(
                      decoration:
                          const InputDecoration(labelText: 'Supermercado'),
                      items: supermarkets
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name),
                              ))
                          .toList(),
                      onChanged: (s) =>
                          setDialogState(() => selectedSupermarket = s),
                      value: selectedSupermarket,
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() => _isProcessing = false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final price = double.tryParse(
                    priceController.text.replaceAll(',', '.'));
                if (price == null || selectedSupermarket == null) return;

                final result =
                    await ref.read(priceRepositoryProvider).createPrice(
                          productId: product.id,
                          supermarketId: selectedSupermarket!.id,
                          price: price,
                        );

                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();

                result.fold(
                  (_) => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erro ao registrar preco')),
                  ),
                  (_) => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preco registrado!')),
                  ),
                );
                setState(() => _isProcessing = false);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    ).then((_) {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  void _showAddToListDialog(Product product) {
    final listsAsync = ref.read(shoppingListsProvider);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adicionar a Lista'),
        content: SizedBox(
          width: double.maxFinite,
          child: listsAsync.when(
            data: (lists) {
              if (lists.isEmpty) {
                return const Text('Nenhuma lista criada. Crie uma lista primeiro.');
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: lists.length,
                itemBuilder: (ctx, i) {
                  return ListTile(
                    leading: const Icon(Icons.list),
                    title: Text(lists[i].name),
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      final success = await ref
                          .read(shoppingListDetailProvider(lists[i].id).notifier)
                          .addItem(productId: product.id);

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success
                                ? 'Adicionado a ${lists[i].name}!'
                                : 'Erro ao adicionar'),
                          ),
                        );
                        setState(() => _isProcessing = false);
                      }
                    },
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Text('Erro ao carregar listas'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _isProcessing = false);
            },
            child: const Text('Cancelar'),
          ),
        ],
      ),
    ).then((_) {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Codigo de Barras'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(
              cameraController.torchEnabled
                  ? Icons.flash_on
                  : Icons.flash_off,
            ),
            onPressed: () => cameraController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: _onBarcodeDetected,
          ),
          CustomPaint(
            painter: ScannerOverlayPainter(),
            child: Container(),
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
              child: Text(
                'Posicione o codigo de barras dentro da area destacada',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.5);

    final scanArea = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.8,
      height: size.height * 0.3,
    );

    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addRRect(
            RRect.fromRectAndRadius(scanArea, const Radius.circular(12)))
        ..fillType = PathFillType.evenOdd,
      paint,
    );

    final borderPaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(
      RRect.fromRectAndRadius(scanArea, const Radius.circular(12)),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
