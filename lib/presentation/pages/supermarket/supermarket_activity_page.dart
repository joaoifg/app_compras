import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/price_source_badge.dart';
import '../../widgets/price_vote_buttons.dart';

class SupermarketActivityPage extends ConsumerStatefulWidget {
  const SupermarketActivityPage({
    super.key,
    required this.supermarketId,
    required this.supermarketName,
    this.city = '',
  });

  final String supermarketId;
  final String supermarketName;
  final String city;

  @override
  ConsumerState<SupermarketActivityPage> createState() =>
      _SupermarketActivityPageState();
}

class _SupermarketActivityPageState extends ConsumerState<SupermarketActivityPage> {
  late Future<Map<String, dynamic>> _activityFuture;
  late Future<List<Map<String, dynamic>>> _promotionsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final repo = ref.read(supermarketRepositoryProvider);
    _activityFuture = repo
        .getSupermarketActivity(widget.supermarketId)
        .then((r) => r.fold((_) => <String, dynamic>{}, (data) => data));

    if (widget.city.isNotEmpty) {
      _promotionsFuture = repo
          .getStorePromotions(widget.supermarketId, widget.city)
          .then((r) => r.fold((_) => <Map<String, dynamic>>[], (data) => data));
    } else {
      _promotionsFuture = Future.value([]);
    }
  }

  Future<void> _openAddPrice() async {
    final added = await context.push<bool>(
      'add-price?name=${Uri.encodeComponent(widget.supermarketName)}',
    );
    if (added == true && mounted) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.supermarketName,
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPrice,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar preço'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait([_activityFuture, _promotionsFuture]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?[0] as Map<String, dynamic>? ?? {};
          final promotions =
              snapshot.data?[1] as List<Map<String, dynamic>>? ?? [];

          final store = data['store'] as Map<String, dynamic>? ?? {};
          final activity = data['activity'] as List<dynamic>? ?? [];
          final summary = data['summary'] as Map<String, dynamic>? ?? {};

          final hasContent = activity.isNotEmpty || promotions.isNotEmpty || summary.isNotEmpty;

          if (!hasContent && store.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.store_outlined, size: 64, color: AppTheme.muted),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma atividade recente',
                    style: GoogleFonts.inter(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              // Header: endereço + resumo
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (store['address'] != null &&
                          (store['address'] as String).isNotEmpty)
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined,
                                size: 18, color: AppTheme.muted),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                store['address'] as String,
                                style: GoogleFonts.inter(
                                    fontSize: 13, color: AppTheme.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      if (summary.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _SummaryChip(
                              icon: Icons.schedule,
                              label:
                                  '${summary['total_prices_24h'] ?? 0} preços (24h)',
                            ),
                            const SizedBox(width: 12),
                            _SummaryChip(
                              icon: Icons.today,
                              label:
                                  '${summary['total_prices_today'] ?? 0} hoje',
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Seção: Promoções
              if (promotions.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(Icons.local_offer, size: 20, color: AppTheme.primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Promoções (${promotions.length})',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final promo = promotions[index];
                        final productName =
                            promo['product_name'] as String? ?? '—';
                        final storePrice =
                            (promo['store_price'] as num?)?.toDouble() ?? 0.0;
                        final cityAvg =
                            (promo['city_average'] as num?)?.toDouble() ?? 0.0;
                        final discountPct =
                            (promo['discount_percent'] as num?)?.toDouble() ??
                                0.0;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusM),
                            border: Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                            ),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      productName,
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          'R\$ ${storePrice.toStringAsFixed(2).replaceFirst('.', ',')}',
                                          style: GoogleFonts.inter(
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryColor,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Média: R\$ ${cityAvg.toStringAsFixed(2).replaceFirst('.', ',')}',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: AppTheme.muted,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '-${discountPct.toStringAsFixed(0)}%',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: promotions.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],

              // Seção: Preços recentes
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Preços recentes',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              if (activity.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('Nenhum preço registrado nas últimas 24h'),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item =
                            activity[index] as Map<String, dynamic>;
                        final productName =
                            item['product_name'] as String? ?? '—';
                        final price =
                            (item['price'] as num?)?.toDouble() ?? 0.0;
                        final minutesAgo =
                            item['minutes_ago'] as int? ?? 0;
                        final hoursAgo =
                            (item['hours_ago'] as num?)?.toDouble() ?? 0.0;
                        final timeAgo = minutesAgo < 60
                            ? '$minutesAgo min'
                            : '${hoursAgo.toStringAsFixed(1)} h';
                        final source = item['source'] as String? ?? 'manual';
                        final freshness = item['freshness'] as String?;
                        final confirmedCount = item['confirmed_count'] as int? ?? 0;
                        final rejectedCount = item['rejected_count'] as int? ?? 0;
                        final priceId = item['price_id'] as String?;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusM),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          productName,
                                          style: GoogleFonts.inter(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Há $timeAgo',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            color: AppTheme.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'R\$ ${price.toStringAsFixed(2).replaceFirst('.', ',')}',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primaryColor,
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
                        );
                      },
                      childCount: activity.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.economyLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppTheme.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
