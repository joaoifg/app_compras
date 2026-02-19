import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../../../core/widgets/fade_in_widget.dart';
import '../../../core/widgets/city_selector_dialog.dart';
import '../../providers/auth_providers.dart';
import '../../providers/shopping_list_providers.dart';
import '../../providers/repository_providers.dart';
import '../../../domain/entities/supermarket.dart';
import '../../../domain/entities/nearby_supermarket.dart';

/// Cidade selecionada pelo usuário na home. Se null, usa user.city.
final selectedCityProvider = StateProvider<String?>((ref) => null);

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final listsAsync = ref.watch(shoppingListsProvider);

    return Scaffold(
      body: userAsync.when(
        loading: () => _SkeletonHome(),
        error: (err, _) {
          final raw = err.toString().replaceFirst('Exception: ', '');
          final isConnectionError = raw.toLowerCase().contains('connection error') ||
              raw.toLowerCase().contains('connection errored') ||
              raw.toLowerCase().contains('xmlhttprequest');
          final detail = isConnectionError
              ? 'Nao foi possivel conectar ao servidor. No navegador, o backend deve estar em http://localhost:8000. Inicie o backend e toque em "Tentar novamente".'
              : raw;
          return _ErrorView(
            message: 'Nao foi possivel carregar seus dados.',
            detail: detail,
            onRetry: () => ref.invalidate(userProvider),
          );
        },
        data: (user) {
          if (user == null) {
            return _ErrorView(
              message: 'Nao foi possivel carregar seus dados.',
              detail: 'Verifique se o backend esta rodando e tente novamente.',
              onRetry: () => ref.invalidate(userProvider),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(userProvider);
              ref.invalidate(shoppingListsProvider);
              ref.invalidate(currentPositionProvider);
            },
            child: CustomScrollView(
              slivers: [
                // Hero Section + Quick Actions overlapping
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Hero with extra bottom padding for overlap space
                      Padding(
                        padding: const EdgeInsets.only(bottom: 56),
                        child: _HeroSection(userName: user.name),
                      ),
                      // Quick Actions positioned overlapping the hero bottom
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 0,
                        child: const _QuickActions(),
                      ),
                    ],
                  ),
                ),

                // Active List
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: listsAsync.when(
                      data: (lists) {
                        if (lists.isEmpty) {
                          return FadeInWidget(
                            delay: const Duration(milliseconds: 200),
                            child: _EmptyListState(),
                          );
                        }
                        final activeList = lists.first;
                        return FadeInWidget(
                          delay: const Duration(milliseconds: 200),
                          child: _ActiveListSection(
                            listName: activeList.name,
                            listId: activeList.id,
                            items: activeList.items,
                          ),
                        );
                      },
                      loading: () => const SkeletonListCard(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                  ),
                ),

                // Product Deals Carousel
                const SliverToBoxAdapter(
                  child: _ProductDealsSection(),
                ),

                // Store Comparison (supermercados da cidade do usuário)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: _StoreComparisonSection(userCity: user.city),
                  ),
                ),

                // Tip Card + bottom padding (above nav bar)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      32 + MediaQuery.of(context).padding.bottom,
                    ),
                    child: const _TipCard(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── HERO SECTION ───────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final String userName;
  const _HeroSection({required this.userName});

  @override
  Widget build(BuildContext context) {
    final firstName = userName.split(' ').first;
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        left: 20,
        right: 20,
        bottom: 72,
      ),
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ola, $firstName! \u{1F44B}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Organize suas compras e economize',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => context.go('/profile'),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.person_outline, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Savings card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.trending_down, color: AppTheme.successColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Este mes voce economizou',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'R\$ 47,90',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '+12%',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.successColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── QUICK ACTIONS ──────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.mediumShadow,
      ),
      child: Row(
          children: [
            _QuickActionItem(
              icon: Icons.add_circle_outline,
              label: 'Criar\nLista',
              color: AppTheme.primaryColor,
              bgColor: AppTheme.economyLight,
              onTap: () => context.push('/shopping-lists/create'),
            ),
            _QuickActionItem(
              icon: Icons.qr_code_scanner,
              label: 'Escanear\nPreco',
              color: AppTheme.accentColor,
              bgColor: const Color(0xFFFFF3E0),
              onTap: () => context.go('/scanner'),
            ),
            _QuickActionItem(
              icon: Icons.show_chart,
              label: 'Historico\n',
              color: AppTheme.primaryLight,
              bgColor: const Color(0xFFE0F2F1),
              onTap: () => context.push('/history'),
            ),
            _QuickActionItem(
              icon: Icons.compare_arrows,
              label: 'Comparar\n',
              color: AppTheme.economyGreen,
              bgColor: AppTheme.economyLight,
              onTap: () => context.push('/compare'),
            ),
          ],
        ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── EMPTY LIST STATE ───────────────────────────────────────────────────────

class _EmptyListState extends StatelessWidget {
  const _EmptyListState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.economyLight,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: const Icon(
              Icons.add_shopping_cart_outlined,
              color: AppTheme.primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'Nenhuma lista criada',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Adicione itens escaneando ou digitando o nome',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),
          FilledButton.icon(
            onPressed: () => context.push('/shopping-lists/create'),
            icon: const Icon(Icons.add),
            label: const Text('Criar primeira lista'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── ACTIVE LIST SECTION ────────────────────────────────────────────────────

class _ActiveListSection extends ConsumerWidget {
  final String listName;
  final String listId;
  final List items;

  const _ActiveListSection({
    required this.listName,
    required this.listId,
    required this.items,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkedCount = items.where((i) => i.isChecked).length;
    final totalCount = items.length;
    final progress = totalCount > 0 ? checkedCount / totalCount : 0.0;
    final total = items
        .where((i) => i.price != null)
        .fold<double>(0, (sum, i) => sum + (i.price! * i.quantity));

    return Column(
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sua lista ativa',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            GestureDetector(
              onTap: () => context.go('/shopping-lists'),
              child: Text(
                'Ver tudo',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // List card (clickable)
        Semantics(
          label: 'Lista: $listName. $checkedCount de $totalCount itens',
          button: true,
          child: InkWell(
            onTap: () => context.push('/shopping-lists/$listId'),
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(AppTheme.radiusL),
                boxShadow: AppTheme.softShadow,
              ),
              child: Column(
                children: [
                // List header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.economyLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.shopping_bag_outlined,
                            color: AppTheme.primaryColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              listName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                '$checkedCount de $totalCount itens',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              if (total > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppTheme.successColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '~R\$ ${total.toStringAsFixed(2)}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.successColor,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          ],
                        ),
                      ),
                      // Progress circle
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: progress,
                              backgroundColor: AppTheme.dividerColor,
                              color: AppTheme.primaryColor,
                              strokeWidth: 3,
                            ),
                            Text(
                              '${(progress * 100).toInt()}%',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Items preview (up to 4 para caber mais)
                if (items.isNotEmpty) ...[
                  const Divider(height: 1),
                  ...items.take(4).map((item) => _ActiveListItem(
                        name: item.productName,
                        isChecked: item.isChecked,
                        price: item.price,
                        onToggle: () {
                          ref
                              .read(shoppingListDetailProvider(listId).notifier)
                              .toggleItem(item.id);
                        },
                      )),
                  if (items.length > 4)
                    InkWell(
                      onTap: () => context.push('/shopping-lists/$listId'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: Text(
                            'Ver mais ${items.length - 4} itens',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveListItem extends StatelessWidget {
  final String name;
  final bool isChecked;
  final double? price;
  final VoidCallback onToggle;

  const _ActiveListItem({
    required this.name,
    required this.isChecked,
    this.price,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$name${price != null ? ', R\$ ${price!.toStringAsFixed(2)}' : ''}',
      button: true,
      checked: isChecked,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: isChecked ? AppTheme.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isChecked ? AppTheme.primaryColor : AppTheme.muted,
                  width: 1.5,
                ),
              ),
              child: isChecked
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  decoration: isChecked ? TextDecoration.lineThrough : null,
                  color: isChecked ? AppTheme.muted : AppTheme.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (price != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  'R\$ ${price!.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isChecked ? AppTheme.muted : AppTheme.primaryColor,
                  ),
                ),
              ),
          ],
        ),
        ),
      ),
    );
  }
}

// ─── PRODUCT DEALS CAROUSEL ─────────────────────────────────────────────────

class _ProductDealsSection extends StatelessWidget {
  const _ProductDealsSection();

  static const _deals = [
    _Deal('\u{1F95B}', 'Leite Integral', 'Extra', 4.99, 6.49, 23),
    _Deal('\u{1F35E}', 'Pao Frances', 'Padaria SP', 12.90, 15.90, 19),
    _Deal('\u{1F34E}', 'Maca Fuji', 'Atacadao', 6.99, 9.99, 30),
    _Deal('\u{1F9C0}', 'Queijo Mussarela', 'Carrefour', 29.90, 36.90, 19),
    _Deal('\u{1F355}', 'Molho Tomate', 'Dia', 3.49, 4.99, 30),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Ofertas do dia',
                  style: Theme.of(context).textTheme.titleLarge),
              GestureDetector(
                onTap: () => context.push('/compare'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Text(
                    'Ver todas',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _deals.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final deal = _deals[index];
              // Primeiras 2 ofertas são "novas"
              return FadeInWidget(
                delay: Duration(milliseconds: 300 + (index * 50)),
                child: _DealCard(deal: deal, isNew: index < 2),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Deal {
  final String emoji;
  final String name;
  final String store;
  final double price;
  final double oldPrice;
  final int discount;
  const _Deal(this.emoji, this.name, this.store, this.price, this.oldPrice, this.discount);
}

class _DealCard extends StatelessWidget {
  final _Deal deal;
  final bool isNew;
  const _DealCard({required this.deal, this.isNew = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // Navegar para detalhe do produto ou comparação
          // context.push('/products/${deal.productId}/compare');
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
      width: 130,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(deal.emoji, style: const TextStyle(fontSize: 28)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isNew)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'NOVO',
                        style: GoogleFonts.inter(
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.successColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '-${deal.discount}%',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            deal.name,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            deal.store,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppTheme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  'R\$ ${deal.price.toStringAsFixed(2)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 1),
                child: Text(
                  'R\$ ${deal.oldPrice.toStringAsFixed(2)}',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    color: AppTheme.muted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
        ),
      ),
    );
  }
}

// ─── STORE COMPARISON (próximos por GPS ou por cidade) ─────────────────────

/// Raio da busca "supermercados próximos" em metros. Padrão 20 km.
final nearbyRadiusMetersProvider = StateProvider<int>((ref) => 20000);

String? _formatUpdateStatus(String status, double? hoursAgo) {
  switch (status) {
    case 'very_recent':
      if (hoursAgo == null) return 'Atualizado agora';
      return hoursAgo < 1 ? 'Atualizado há ${(hoursAgo * 60).toInt()} min' : 'Atualizado há ${hoursAgo.toInt()}h';
    case 'today':
      return hoursAgo != null ? 'Atualizado há ${hoursAgo.toInt()}h' : 'Atualizado hoje';
    case 'recent':
      return 'Atualizado nos últimos dias';
    case 'old':
      return null;
    default:
      return null;
  }
}

const _radiusOptions = [
  (1000, '1 km'),
  (5000, '5 km'),
  (10000, '10 km'),
  (20000, '20 km'),
];

class _StoreComparisonSection extends ConsumerWidget {
  const _StoreComparisonSection({required this.userCity});
  final String userCity;

  static const _storeColors = [
    Color(0xFFE53935),
    Color(0xFF1565C0),
    Color(0xFFFF8F00),
    Color(0xFF2E7D32),
    Color(0xFF6A1B9A),
  ];

  Future<void> _onCityTap(BuildContext context, WidgetRef ref, String currentCity) async {
    final selected = await showCitySelectorDialog(context, currentCity: currentCity);
    if (selected != null && context.mounted) {
      ref.read(selectedCityProvider.notifier).state = selected;
      // Salva no backend em background
      ref.read(authRepositoryProvider).updateProfile(city: selected).then((result) {
        result.fold((_) {}, (_) => ref.invalidate(userProvider));
      });
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overrideCity = ref.watch(selectedCityProvider);
    final city = overrideCity ?? userCity;
    final positionAsync = ref.watch(currentPositionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Promoções perto de você',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        // City chip
        GestureDetector(
          onTap: () => _onCityTap(context, ref, city),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.economyLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.primaryColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    city.isNotEmpty ? city : 'Selecione sua cidade',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: city.isNotEmpty
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, size: 18, color: AppTheme.textSecondary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        positionAsync.when(
          data: (position) {
            if (city.isNotEmpty || position != null) {
              final radiusMeters = ref.watch(nearbyRadiusMetersProvider);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (position != null) ...[
                    _RadiusSelector(selectedMeters: radiusMeters),
                    const SizedBox(height: 12),
                  ],
                  _ListForMe(
                    city: city,
                    lat: position?.latitude,
                    lng: position?.longitude,
                    radiusMeters: radiusMeters,
                    storeColors: _storeColors,
                  ),
                ],
              );
            }
            return _NoCityCard(
              onSelectCity: () => _onCityTap(context, ref, city),
              onUseLocation: () => ref.invalidate(currentPositionProvider),
            );
          },
          loading: () => city.isNotEmpty
              ? _ListForMe(city: city, storeColors: _storeColors)
              : _NoCityCard(
                  onSelectCity: () => _onCityTap(context, ref, city),
                  onUseLocation: () => ref.invalidate(currentPositionProvider),
                ),
          error: (_, __) => city.isNotEmpty
              ? _ListForMe(city: city, storeColors: _storeColors)
              : _NoCityCard(
                  onSelectCity: () => _onCityTap(context, ref, city),
                  onUseLocation: () => ref.invalidate(currentPositionProvider),
                ),
        ),
      ],
    );
  }
}

/// Card mostrado quando o usuário não tem cidade definida.
class _NoCityCard extends StatelessWidget {
  const _NoCityCard({required this.onSelectCity, required this.onUseLocation});
  final VoidCallback onSelectCity;
  final VoidCallback onUseLocation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_off_outlined, color: AppTheme.muted, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Selecione sua cidade para ver promoções perto de você.',
                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onSelectCity,
                  icon: const Icon(Icons.location_city, size: 18),
                  label: const Text('Selecione sua cidade'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                  ),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: onUseLocation,
                  icon: const Icon(Icons.my_location, size: 18),
                  label: const Text('Usar localização'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seletor de raio: 1 km, 5 km, 10 km, 20 km.
class _RadiusSelector extends ConsumerWidget {
  const _RadiusSelector({required this.selectedMeters});
  final int selectedMeters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _radiusOptions.map((option) {
          final (meters, label) = option;
          final isSelected = selectedMeters == meters;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) {
                ref.read(nearbyRadiusMetersProvider.notifier).state = meters;
              },
              selectedColor: AppTheme.primaryColor.withOpacity(0.2),
              checkmarkColor: AppTheme.primaryColor,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _MessageCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.muted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(fontSize: 13, color: AppTheme.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lista de supermercados/promoções para o usuário (prioriza onde compra; fallback por cidade).
class _ListForMe extends ConsumerWidget {
  const _ListForMe({
    required this.city,
    required this.storeColors,
    this.lat,
    this.lng,
    this.radiusMeters = 5000,
  });
  final String city;
  final List<Color> storeColors;
  final double? lat;
  final double? lng;
  final int radiusMeters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(supermarketRepositoryProvider);
    return FutureBuilder<List<NearbySupermarket>>(
      key: ValueKey('for-me-$city-$lat-$lng-$radiusMeters'),
      future: repo
          .getSupermarketsForMe(
            city: city.isNotEmpty ? city : null,
            lat: lat,
            lng: lng,
            radiusMeters: radiusMeters.toDouble(),
            sort: 'score',
          )
          .then((r) => r.fold((_) => <NearbySupermarket>[], (list) => list)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty && city.isNotEmpty) {
          return _ListByCity(city: city, storeColors: storeColors);
        }
        if (list.isEmpty) {
          return _MessageCard(
            icon: Icons.store_outlined,
            message: 'Defina sua cidade no perfil para ver promoções perto de você.',
          );
        }
        return Column(
          children: List.generate(list.length, (index) {
            final store = list[index];
            final color = storeColors[index % storeColors.length];
            final initial = store.name.isNotEmpty
                ? store.name.substring(0, 1).toUpperCase()
                : '?';
            final distanceStr = store.distanceKm != null
                ? '${store.distanceKm!.toStringAsFixed(1)} km'
                : null;
            final parts = <String>[];
            if (distanceStr != null) parts.add(distanceStr);
            if (store.promoCount > 0) parts.add('${store.promoCount} promoções');
            final updateLabel = _formatUpdateStatus(store.updateStatus, store.lastUpdatedHoursAgo);
            if (updateLabel != null) parts.add(updateLabel);
            final subtitle = parts.join(' • ');
            final isWhereYouShop = (store.userPriceCount ?? 0) > 0;
            return Padding(
              padding: EdgeInsets.only(bottom: index < list.length - 1 ? 10 : 0),
              child: _StoreCard(
                name: store.name,
                city: store.city,
                initial: initial,
                color: color,
                subtitle: subtitle.isNotEmpty ? subtitle : null,
                isWhereYouShop: isWhereYouShop,
                promoCount: store.promoCount,
                updateStatus: store.updateStatus,
                onTap: () {
                  context.push(
                    '/supermarkets/${store.id}/activity?name=${Uri.encodeComponent(store.name)}&city=${Uri.encodeComponent(store.city)}',
                  );
                },
              ),
            );
          }),
        );
      },
    );
  }
}

/// Fallback: lista por cidade (endpoint público) quando for-me não retorna dados.
class _ListByCity extends ConsumerWidget {
  const _ListByCity({required this.city, required this.storeColors});
  final String city;
  final List<Color> storeColors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(supermarketRepositoryProvider);
    return FutureBuilder<List<Supermarket>>(
      future: repo
          .listSupermarkets(city: city, limit: 10)
          .then((r) => r.fold((_) => <Supermarket>[], (list) => list)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final list = snapshot.data ?? [];
        if (list.isEmpty) {
          return _MessageCard(
            icon: Icons.store_outlined,
            message: 'Nenhum supermercado cadastrado em $city',
          );
        }
        return Column(
          children: List.generate(list.length, (index) {
            final store = list[index];
            final color = storeColors[index % storeColors.length];
            final initial = store.name.isNotEmpty
                ? store.name.substring(0, 1).toUpperCase()
                : '?';
            return Padding(
              padding: EdgeInsets.only(bottom: index < list.length - 1 ? 10 : 0),
              child: _StoreCard(
                name: store.name,
                city: store.city,
                initial: initial,
                color: color,
                subtitle: 'Toque para ver preços e ofertas',
                onTap: () {
                  context.push(
                    '/supermarkets/${store.id}/activity?name=${Uri.encodeComponent(store.name)}&city=${Uri.encodeComponent(store.city)}',
                  );
                },
              ),
            );
          }),
        );
      },
    );
  }
}

class _StoreCard extends StatelessWidget {
  final String name;
  final String city;
  final String initial;
  final Color color;
  final String? subtitle;
  final bool isWhereYouShop;
  final int promoCount;
  final String updateStatus;
  final VoidCallback? onTap;

  const _StoreCard({
    required this.name,
    required this.city,
    required this.initial,
    required this.color,
    this.subtitle,
    this.isWhereYouShop = false,
    this.promoCount = 0,
    this.updateStatus = 'old',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
            boxShadow: AppTheme.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isWhereYouShop) ...[
                          const SizedBox(width: 6),
                          _Badge(label: 'Onde você compra', color: AppTheme.primaryColor),
                        ],
                        if (promoCount > 0) ...[
                          const SizedBox(width: 6),
                          _Badge(label: '$promoCount promoções', color: const Color(0xFFE53935)),
                        ],
                        if (updateStatus == 'very_recent' || updateStatus == 'today') ...[
                          const SizedBox(width: 6),
                          _Badge(
                            label: updateStatus == 'very_recent' ? 'Atualizado agora' : 'Atualizado hoje',
                            color: const Color(0xFF2E7D32),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle ?? city,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppTheme.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── TIP CARD ───────────────────────────────────────────────────────────────

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.economyLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lightbulb_outline,
                color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dica do dia',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Compare precos por kg/litro para encontrar o melhor custo-beneficio entre marcas diferentes.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.primaryDark,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── SKELETON HOME ─────────────────────────────────────────────────────────

class _SkeletonHome extends StatelessWidget {
  const _SkeletonHome();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 20,
              right: 20,
              bottom: 56,
            ),
            decoration: const BoxDecoration(
              gradient: AppTheme.heroGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 200, height: 28, borderRadius: BorderRadius.all(Radius.circular(4))),
                const SizedBox(height: 8),
                const SkeletonBox(width: 250, height: 16, borderRadius: BorderRadius.all(Radius.circular(4))),
                const SizedBox(height: 24),
                const SkeletonBox(width: double.infinity, height: 80, borderRadius: BorderRadius.all(Radius.circular(16))),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const SkeletonBox(width: double.infinity, height: 100, borderRadius: BorderRadius.all(Radius.circular(20))),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 150, height: 20, borderRadius: BorderRadius.all(Radius.circular(4))),
                const SizedBox(height: 12),
                const SkeletonListCard(),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 120, height: 20, borderRadius: BorderRadius.all(Radius.circular(4))),
                const SizedBox(height: 12),
                SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 3,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, __) => const SkeletonDealCard(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── ERROR VIEW ─────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final String detail;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.detail,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppTheme.muted),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.muted,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
