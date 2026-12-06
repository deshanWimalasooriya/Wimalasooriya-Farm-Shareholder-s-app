import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/shareholder_models.dart';

class PortfolioTab extends StatelessWidget {
  final EquityConfig equityConfig;
  final ShareholderProfile? profile;
  final FarmOperationalSummary operationalSummary;
  final int totalEggs;
  final List<ShareholderMonthlyDividend> monthlyDividends;
  final List<DividendSettlement> settlements;
  final bool isAdminPreview;
  final VoidCallback? onGoToProfile;

  const PortfolioTab({
    super.key,
    required this.equityConfig,
    required this.profile,
    required this.operationalSummary,
    required this.totalEggs,
    required this.monthlyDividends,
    required this.settlements,
    this.isAdminPreview = false,
    this.onGoToProfile,
  });

  @override
  Widget build(BuildContext context) {
    final intFmt = NumberFormat('#,##0');
    final lkrFmt = NumberFormat('#,##0.00');
    final lkrCompactFmt = NumberFormat('#,##0');

    final sharesOwned = profile?.sharesOwned ?? 0;
    final ownershipPct =
        profile?.ownershipPercentage(equityConfig.totalShares) ?? 0.0;
    final investedLkr = profile?.totalInvestedLkr ?? 0.0;
    final certNo = (profile?.certificateNo.isNotEmpty == true)
        ? profile!.certificateNo
        : (isAdminPreview ? 'FOUNDER' : 'Pending');

    // Compute live balances (preferring profile fields, falling back to log sums if uninitialized)
    final logsEarned =
        monthlyDividends.fold<double>(0.0, (s, d) => s + d.dividendAmountLkr);
    final logsUnpaid = monthlyDividends
        .where((d) => !d.isPaid)
        .fold<double>(0.0, (s, d) => s + d.dividendAmountLkr);
    final settlementsPaid =
        settlements.fold<double>(0.0, (s, st) => s + st.amountPaidLkr);

    final unpaidBalance = profile != null && profile!.unpaidDividendBalanceLkr > 0
        ? profile!.unpaidDividendBalanceLkr
        : logsUnpaid;
    final paidTotal = profile != null && profile!.totalDividendsPaidLkr > 0
        ? profile!.totalDividendsPaidLkr
        : settlementsPaid;
    final earnedTotal = profile != null && profile!.totalDividendsEarnedLkr > 0
        ? profile!.totalDividendsEarnedLkr
        : logsEarned;

    final minPayout = equityConfig.minDividendPayoutLkr > 0
        ? equityConfig.minDividendPayoutLkr
        : 5000.0;
    final eligible = unpaidBalance >= minPayout;
    final remainingNeeded = math.max(0.0, minPayout - unpaidBalance);
    final thresholdProgress = (unpaidBalance / minPayout).clamp(0.0, 1.0);

    final effectiveEggs =
        totalEggs > 0 ? totalEggs : operationalSummary.totalEggs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (isAdminPreview && profile == null) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.darkPrimaryGold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.darkPrimaryGold),
            ),
            child: const Row(
              children: [
                Icon(Icons.visibility_rounded,
                    color: AppColors.darkPrimaryGold, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Director Preview Mode: Showing dynamic equity structure & live operational snapshot.',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Hero Equity Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF16264C), Color(0xFF0B1B3D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
                color: AppColors.darkPrimaryGold.withValues(alpha: 0.65),
                width: 1.3),
            boxShadow: [
              BoxShadow(
                color: AppColors.darkPrimaryGold.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      color: AppColors.darkPrimaryGold, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      profile?.name.isNotEmpty == true
                          ? profile!.name
                          : 'Shareholder Portfolio',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.darkPrimaryGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.darkPrimaryGold),
                    ),
                    child: Text(
                      certNo,
                      style: const TextStyle(
                        color: AppColors.darkPrimaryGold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shares Owned',
                          style: TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          intFmt.format(sharesOwned),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            color: AppColors.darkPrimaryGold,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Company Equity',
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${ownershipPct.toStringAsFixed(2)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _heroSubMetric(
                      'Capital Invested',
                      'LKR ${lkrCompactFmt.format(investedLkr)}',
                      Colors.white,
                    ),
                  ),
                  Expanded(
                    child: _heroSubMetric(
                      'Unpaid Balance',
                      'LKR ${lkrFmt.format(unpaidBalance)}',
                      AppColors.darkPrimaryGold,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _heroSubMetric(
                      'Total Paid Dividends',
                      'LKR ${lkrFmt.format(paidTotal)}',
                      const Color(0xFF22C55E),
                    ),
                  ),
                  Expanded(
                    child: _heroSubMetric(
                      'Lifetime Earned',
                      'LKR ${lkrFmt.format(earnedTotal)}',
                      Colors.white,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Year-End Payout Eligibility Card (LKR 5,000 Rule)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCardSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: eligible
                  ? const Color(0xFF22C55E)
                  : AppColors.darkPrimaryGold.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    eligible
                        ? Icons.verified_rounded
                        : Icons.lock_clock_rounded,
                    color: eligible
                        ? const Color(0xFF22C55E)
                        : AppColors.darkPrimaryGold,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Year-End Payout Eligibility (Min LKR ${lkrCompactFmt.format(minPayout)})',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: thresholdProgress,
                  minHeight: 9,
                  backgroundColor: const Color(0xFF0B1B3D),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    eligible
                        ? const Color(0xFF22C55E)
                        : AppColors.darkPrimaryGold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                eligible
                    ? 'Eligible for Year-End Bank Payout — Admin will manually transfer LKR ${lkrFmt.format(unpaidBalance)} to your registered bank account at year-end.'
                    : 'Withdrawal / Payout Locked — Minimum LKR ${lkrCompactFmt.format(minPayout)} required for year-end bank payout (LKR ${lkrFmt.format(remainingNeeded)} more needed). Balances under LKR ${lkrCompactFmt.format(minPayout)} automatically roll over.',
                style: TextStyle(
                  color: eligible ? const Color(0xFF86EFAC) : Colors.white70,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: eligible
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF22C55E),
                          side: const BorderSide(color: Color(0xFF22C55E)),
                        ),
                        onPressed: onGoToProfile,
                        icon: const Icon(Icons.account_balance_rounded, size: 17),
                        label: const Text(
                          'Verify Saved Bank Account Details',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    : ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E293B),
                          disabledBackgroundColor: const Color(0xFF1E293B),
                          disabledForegroundColor: Colors.white38,
                        ),
                        onPressed: null,
                        icon: const Icon(Icons.lock_outline_rounded, size: 17),
                        label: const Text(
                          'Year-End Bank Payout Locked (< LKR 5,000)',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Dynamic Company Equity Structure Breakdown
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCardSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.darkCardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.pie_chart_rounded,
                      color: AppColors.darkPrimaryGold, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Company Valuation & Equity Split',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    'LKR ${lkrCompactFmt.format(equityConfig.companyValuationLkr)}',
                    style: const TextStyle(
                      color: AppColors.darkPrimaryGold,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: math.max(1, equityConfig.founderPercent.round()),
                    child: Container(
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1D4ED8),
                        borderRadius:
                            BorderRadius.horizontal(left: Radius.circular(6)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: math.max(1, equityConfig.investorPoolPercent.round()),
                    child: Container(
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.darkPrimaryGold,
                        borderRadius:
                            BorderRadius.horizontal(right: Radius.circular(6)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${equityConfig.founderPercent.toStringAsFixed(1)}% Founder (${intFmt.format(equityConfig.founderShares)})',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '${equityConfig.investorPoolPercent.toStringAsFixed(1)}% Pool (${intFmt.format(equityConfig.allocatedInvestorShares)}/${intFmt.format(equityConfig.investorPoolLimit)})',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                          color: AppColors.darkPrimaryGold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Live Farm Operations Snapshot
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkCardSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.darkCardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.agriculture_rounded,
                      color: AppColors.darkPrimaryGold, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Live Farm Operations Snapshot',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Estimated / Unaudited — Pending Admin Monthly Profit Confirmation',
                style: TextStyle(
                  color: AppColors.warningYellow,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _opTile(
                      icon: Icons.egg_alt_rounded,
                      label: 'Active Hens',
                      value: intFmt.format(operationalSummary.activeHens),
                      color: const Color(0xFF38BDF8),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _opTile(
                      icon: Icons.inventory_2_outlined,
                      label: 'Available Egg Stock',
                      value: intFmt.format(effectiveEggs),
                      color: AppColors.darkPrimaryGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _opTile(
                      icon: Icons.trending_up_rounded,
                      label: 'Month Est. Revenue',
                      value:
                          'LKR ${lkrCompactFmt.format(operationalSummary.currentMonthRevenue)}',
                      color: const Color(0xFF22C55E),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _opTile(
                      icon: Icons.trending_down_rounded,
                      label: 'Month Est. Expenses',
                      value:
                          'LKR ${lkrCompactFmt.format(operationalSummary.currentMonthExpenses)}',
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroSubMetric(
    String label,
    String value,
    Color color, {
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _opTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1B3D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
