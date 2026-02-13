import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/shopping_list_providers.dart';

class ShoppingListDetailPage extends ConsumerWidget {
  final String listId;

  const ShoppingListDetailPage({super.key, required this.listId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(shoppingListDetailProvider(listId));

    return Scaffold(
      appBar: AppBar(
        title: listAsync.whenOrNull(data: (list) => Text(list.name)) ??
            const Text('Lista'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            ref.invalidate(shoppingListsProvider);
            context.pop();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/shopping-lists/$listId/add-item'),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: listAsync.when(
        data: (list) {
          if (list.items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Lista vazia',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text('Toque no + para adicionar itens'),
                ],
              ),
            );
          }

          final total = list.items
              .where((i) => i.price != null)
              .fold<double>(0, (sum, i) => sum + (i.price! * i.quantity));

          return Column(
            children: [
              if (total > 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total estimado:',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        'R\$ ${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref
                      .read(shoppingListDetailProvider(listId).notifier)
                      .loadList(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: list.items.length,
                    itemBuilder: (context, index) {
                      final item = list.items[index];
                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          color: Colors.red,
                          child:
                              const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          ref
                              .read(shoppingListDetailProvider(listId).notifier)
                              .deleteItem(item.id);
                        },
                        child: Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: item.isChecked,
                              activeColor: AppTheme.primaryColor,
                              onChanged: (_) {
                                ref
                                    .read(shoppingListDetailProvider(listId)
                                        .notifier)
                                    .toggleItem(item.id);
                              },
                            ),
                            title: Text(
                              item.productName,
                              style: TextStyle(
                                decoration: item.isChecked
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.isChecked ? Colors.grey : null,
                              ),
                            ),
                            subtitle: Text(
                                'Qtd: ${item.quantity.toStringAsFixed(item.quantity == item.quantity.roundToDouble() ? 0 : 1)}'),
                            trailing: item.price != null
                                ? Text(
                                    'R\$ ${item.price!.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: item.isChecked
                                          ? Colors.grey
                                          : AppTheme.primaryColor,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro: $error')),
      ),
    );
  }
}
