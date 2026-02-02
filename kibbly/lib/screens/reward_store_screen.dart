import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/theme.dart';

/// Quest Shop 🎁 — game-styled reward store with wallet & redemption history.
class RewardStoreScreen extends ConsumerStatefulWidget {
  const RewardStoreScreen({super.key});

  @override
  ConsumerState<RewardStoreScreen> createState() => _RewardStoreScreenState();
}

class _RewardStoreScreenState extends ConsumerState<RewardStoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final memberAsync = ref.watch(currentMemberProvider);
    final rewardsAsync = ref.watch(familyRewardsProvider);
    final redemptionsAsync = ref.watch(pendingRedemptionsProvider);

    return Scaffold(
      backgroundColor: KibblyTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ─── Header ──────────────────────────────────────
          _buildHeader(memberAsync),

          // ─── Tab Bar ─────────────────────────────────────
          SliverToBoxAdapter(child: _buildTabBar()),

          // ─── Content ─────────────────────────────────────
          if (_tabController.index == 0)
            ..._buildShopTab(rewardsAsync, memberAsync, redemptionsAsync)
          else
            ..._buildHistoryTab(redemptionsAsync, rewardsAsync),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HEADER
  // ═══════════════════════════════════════════════════════════

  Widget _buildHeader(AsyncValue<Member?> memberAsync) {
    final member = memberAsync.valueOrNull;
    final balance = member?.walletBalance ?? 0;

    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2D1B69),
              Color(0xFF4A42DB),
              Color(0xFF6C63FF),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Row(
              children: [
                Text(
                  AppStrings.of(context).questShop,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                // Wallet balance
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: KibblyTheme.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(
                      KibblyTheme.radiusFull,
                    ),
                    border: Border.all(
                      color: KibblyTheme.accent.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🪙', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Text(
                        '$balance',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: KibblyTheme.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // TAB BAR
  // ═══════════════════════════════════════════════════════════

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: KibblyTheme.primary,
          borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: KibblyTheme.textSecondary,
        labelStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        dividerHeight: 0,
        tabs: [
          Tab(text: AppStrings.of(context).shop),
          Tab(text: AppStrings.of(context).history),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // SHOP TAB
  // ═══════════════════════════════════════════════════════════

  List<Widget> _buildShopTab(
    AsyncValue<List<Reward>> rewardsAsync,
    AsyncValue<Member?> memberAsync,
    AsyncValue<List<Redemption>> redemptionsAsync,
  ) {
    return rewardsAsync.when(
      loading: () => [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(60),
            child: Center(
              child: CircularProgressIndicator(color: KibblyTheme.primary),
            ),
          ),
        ),
      ],
      error: (e, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Center(child: Text('${AppStrings.of(context).errorLoadingRewards}: $e')),
          ),
        ),
      ],
      data: (rewards) {
        if (rewards.isEmpty) {
          return [SliverToBoxAdapter(child: _buildEmptyState())];
        }

        final member = memberAsync.valueOrNull;
        final balance = member?.walletBalance ?? 0;
        final isAdmin = member?.role == MemberRole.admin;

        return [
          // Reward grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildRewardCard(
                  rewards[index],
                  balance,
                  member,
                ),
                childCount: rewards.length,
              ),
            ),
          ),

          // Admin: Add Reward button
          if (isAdmin)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: _buildAddRewardButton(),
              ),
            ),
        ];
      },
    );
  }

  Widget _buildRewardCard(Reward reward, int balance, Member? member) {
    final canAfford = balance >= reward.cost;
    final icon = reward.icon ?? '🎁';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: canAfford
            ? Border.all(
                color: KibblyTheme.accentGreen.withOpacity(0.3),
                width: 1.5,
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Center(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: KibblyTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
                ),
                child: Center(
                  child: Text(icon, style: const TextStyle(fontSize: 28)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              reward.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: KibblyTheme.textPrimary,
              ),
            ),
            if (reward.description != null &&
                reward.description!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                reward.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 11,
                  color: KibblyTheme.textSecondary,
                ),
              ),
            ],

            const Spacer(),

            // Cost + Buy button
            Row(
              children: [
                const Text('🪙', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  '${reward.cost}',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: canAfford
                        ? KibblyTheme.accentGreen
                        : KibblyTheme.textLight,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: canAfford
                      ? () => _purchaseReward(reward, member!)
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: canAfford
                          ? KibblyTheme.accentGreen
                          : KibblyTheme.textLight.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusFull,
                      ),
                    ),
                    child: Text(
                      AppStrings.of(context).buy,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: canAfford
                            ? Colors.white
                            : KibblyTheme.textLight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddRewardButton() {
    return GestureDetector(
      onTap: () => _showCreateRewardDialog(),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: KibblyTheme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
          border: Border.all(
            color: KibblyTheme.primary.withOpacity(0.2),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_circle_outline_rounded,
              color: KibblyTheme.primary,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              AppStrings.of(context).addNewReward,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: KibblyTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final member = ref.watch(currentMemberProvider).valueOrNull;
    final isAdmin = member?.role == MemberRole.admin;

    return Container(
      margin: const EdgeInsets.all(KibblyTheme.spacingLg),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: KibblyTheme.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
      ),
      child: Column(
        children: [
          const Text('🏪', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            AppStrings.of(context).noRewardsYet,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: KibblyTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isAdmin
                ? AppStrings.of(context).stockTheShop
                : AppStrings.of(context).askParentToStock,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: KibblyTheme.textSecondary,
            ),
          ),
          if (isAdmin) ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _showCreateRewardDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: Text(AppStrings.of(context).addFirstReward),
            ),
          ],
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HISTORY TAB
  // ═══════════════════════════════════════════════════════════

  List<Widget> _buildHistoryTab(
    AsyncValue<List<Redemption>> redemptionsAsync,
    AsyncValue<List<Reward>> rewardsAsync,
  ) {
    return redemptionsAsync.when(
      loading: () => [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(60),
            child: Center(
              child: CircularProgressIndicator(color: KibblyTheme.primary),
            ),
          ),
        ),
      ],
      error: (e, _) => [
        SliverToBoxAdapter(
          child: Center(child: Text('${AppStrings.of(context).error}: $e')),
        ),
      ],
      data: (redemptions) {
        if (redemptions.isEmpty) {
          final s = AppStrings.of(context);
          return [
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(KibblyTheme.spacingLg),
                padding: const EdgeInsets.symmetric(
                  vertical: 48,
                  horizontal: 24,
                ),
                decoration: BoxDecoration(
                  color: KibblyTheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusXl),
                ),
                child: Column(
                  children: [
                    const Text('📜', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 16),
                    Text(
                      s.noPurchasesYet,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: KibblyTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.noPurchasesSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        color: KibblyTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        }

        final rewards = rewardsAsync.valueOrNull ?? [];

        return [
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final redemption = redemptions[index];
                final reward = rewards
                    .where((r) => r.id == redemption.rewardId)
                    .firstOrNull;
                return _buildRedemptionItem(redemption, reward);
              },
              childCount: redemptions.length,
            ),
          ),
        ];
      },
    );
  }

  Widget _buildRedemptionItem(Redemption redemption, Reward? reward) {
    final s = AppStrings.of(context);
    final statusColor = {
      RedemptionStatus.pending: KibblyTheme.accent,
      RedemptionStatus.approved: KibblyTheme.accentGreen,
      RedemptionStatus.rejected: KibblyTheme.error,
    }[redemption.status]!;

    final statusLabel = {
      RedemptionStatus.pending: s.pending,
      RedemptionStatus.approved: s.approved,
      RedemptionStatus.rejected: s.rejected,
    }[redemption.status]!;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        boxShadow: [
          BoxShadow(
            color: KibblyTheme.primary.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(KibblyTheme.radiusSm),
            ),
            child: Center(
              child: Text(
                reward?.icon ?? '🎁',
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward?.title ?? s.unknownReward,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: KibblyTheme.textPrimary,
                  ),
                ),
                Text(
                  _formatDate(redemption.requestedAt),
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    color: KibblyTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 3),
                  Text(
                    '${redemption.pointsSpent}',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: KibblyTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                statusLabel,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ACTIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> _purchaseReward(Reward reward, Member member) async {
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
        ),
        title: Text(
          '${reward.icon ?? "🎁"} ${s.buyConfirm(reward.title)}',
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reward.description != null && reward.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  reward.description!,
                  style: const TextStyle(fontFamily: 'Nunito'),
                ),
              ),
            Row(
              children: [
                Text('${s.cost} ', style: const TextStyle(fontFamily: 'Nunito')),
                const Text('🪙', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  '${reward.cost}',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              s.balanceAfter(member.walletBalance - reward.cost),
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                color: KibblyTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: KibblyTheme.accentGreen,
            ),
            child: Text(s.buyEmoji),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final firestoreService = ref.read(firestoreServiceProvider);
        final redemption = Redemption(
          id: '',
          rewardId: reward.id,
          memberId: member.id,
          familyId: reward.familyId,
          pointsSpent: reward.cost,
          requestedAt: DateTime.now(),
        );
        await firestoreService.createRedemption(redemption);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Text('${reward.icon ?? "🎁"} '),
                  Text(
                    AppStrings.of(context).purchasedReward(reward.title),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              backgroundColor: KibblyTheme.accentGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${AppStrings.of(context).purchaseFailed}: $e'),
              backgroundColor: KibblyTheme.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _showCreateRewardDialog() async {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final costController = TextEditingController();
    String selectedIcon = '🎁';

    final icons = ['🎁', '📱', '🍕', '🎬', '🎮', '💰', '🎢', '🎫', '🍦', '🧸', '🎨', '⭐'];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
          ),
          title: Text(
            '🎁 ${AppStrings.of(context).addNewReward}',
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon picker
                Text(
                  AppStrings.of(context).icon,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: icons.map((icon) {
                    final isSelected = icon == selectedIcon;
                    return GestureDetector(
                      onTap: () =>
                          setDialogState(() => selectedIcon = icon),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? KibblyTheme.primary.withOpacity(0.15)
                              : KibblyTheme.divider.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                          border: isSelected
                              ? Border.all(
                                  color: KibblyTheme.primary,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            icon,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Name
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: AppStrings.of(context).rewardName,
                    hintText: AppStrings.of(context).rewardNameHint,
                  ),
                ),
                const SizedBox(height: 10),

                // Description
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: AppStrings.of(context).rewardDescOptional,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 10),

                // Cost
                TextField(
                  controller: costController,
                  decoration: InputDecoration(
                    labelText: AppStrings.of(context).costCoins,
                    prefixText: '🪙 ',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppStrings.of(context).cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final cost = int.tryParse(costController.text.trim()) ?? 0;
                if (name.isEmpty || cost <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.of(context).pleaseEnterNameAndCost),
                    ),
                  );
                  return;
                }

                Navigator.pop(ctx);

                final member = ref.read(currentMemberProvider).valueOrNull;
                final family = ref.read(currentFamilyProvider).valueOrNull;
                if (member == null || family == null) return;

                final reward = Reward(
                  id: '',
                  familyId: family.id,
                  title: name,
                  description: descController.text.trim().isNotEmpty
                      ? descController.text.trim()
                      : null,
                  icon: selectedIcon,
                  cost: cost,
                  createdById: member.userId,
                  createdAt: DateTime.now(),
                );

                try {
                  final firestoreService =
                      ref.read(firestoreServiceProvider);
                  await firestoreService.createReward(reward);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$selectedIcon ${AppStrings.of(context).rewardAdded(name)}'),
                        backgroundColor: KibblyTheme.accentGreen,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            KibblyTheme.radiusMd,
                          ),
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${AppStrings.of(context).failedToAddReward}: $e'),
                        backgroundColor: KibblyTheme.error,
                      ),
                    );
                  }
                }
              },
              child: Text(AppStrings.of(context).addReward),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
