import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/shareholder_models.dart';

class DividendsTab extends StatelessWidget {
  final EquityConfig equityConfig;
  final ShareholderProfile? profile;
  final List<ShareholderMonthlyDividend> monthlyDividends;
  final List<DividendSettlement> settlements;
  final List<MonthlyProfitLog> confirmedMonths;
  final VoidCallback? onGoToProfile;

  const DividendsTab({
    super.key,
    required this.equityConfig,
    required this.profile,
    required this.monthlyDividends,
    required this.settlements,
    required this.confirmedMonths,
    this.onGoToProfile,
  });

  @override
  Widget build(BuildContext context) {
    final lkrFmt = NumberFormat('#,##0.00');
    final lkrCompactFmt = NumberFormat('#,##0');
    final intFmt = NumberFormat('#,##0');
    final dateFmt = DateFormat('MMM dd, yyyy');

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
    final progress = (unpaidBalance / minPayout).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // 3-Figure Dividend Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF16264C), Color(0xFF0F2656)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: AppColors.darkPrimaryGold.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _metricCol(
                      'Accumulated Unpaid',
                      'LKR ${lkrFmt.format(unpaidBalance)}',
                      AppColors.darkPrimaryGold,
                    ),
                  ),
                  Container(width: 1, height: 34, color: Colors.white12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _metricCol(
                      'Total Paid Dividends',
                      'LKR ${lkrFmt.format(paidTotal)}',
                      const Color(0xFF22C55E),
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
              const Divider(color: Colors.white12, height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lifetime Dividends Earned',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  Text(
                    'LKR ${lkrFmt.format(earnedTotal)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Year-End Payout Eligibility Progress Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkCardSurface,
            borderRadius: BorderRadius.circular(16),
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
                        ? Icons.check_circle_rounded
                        : Icons.lock_outline_rounded,
                    color: eligible
                        ? const Color(0xFF22C55E)
                        : AppColors.darkPrimaryGold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      eligible
                          ? 'Eligible for Year-End Bank Payout'
                          : 'Year-End Payout Threshold (LKR ${lkrCompactFmt.format(minPayout)})',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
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
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
              if (eligible && onGoToProfile != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onGoToProfile,
                    icon: const Icon(Icons.account_balance,
                        size: 15, color: Color(0xFF22C55E)),
                    label: const Text(
                      'Verify Bank Details →',
                      style: TextStyle(
                          color: Color(0xFF22C55E),
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Section 1: Monthly Profit Share Logs
        const Text(
          'Monthly Profit Share Logs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Confirmed monthly farm profit & your proportional dividend credit.',
          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
        ),
        const SizedBox(height: 10),

        if (monthlyDividends.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.darkCardSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.darkCardBorder),
            ),
            child: const Column(
              children: [
                Icon(Icons.calendar_month_outlined,
                    color: AppColors.darkPrimaryGold, size: 36),
                SizedBox(height: 8),
                Text(
                  'No Monthly Profit Logs Yet',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  'Once Admin confirms monthly farm profits, each month\'s calculation will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.darkTextSecondary, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...monthlyDividends.map((log) {
            final badgeColor = log.isPaid
                ? const Color(0xFF22C55E)
                : AppColors.darkPrimaryGold;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkCardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.darkCardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          log.periodLabel,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: badgeColor),
                        ),
                        child: Text(
                          log.payoutStatus.toUpperCase(),
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Farm Profit: LKR ${lkrCompactFmt.format(log.confirmedMonthlyProfitSnapshot)}  •  ${intFmt.format(log.sharesSnapshot)} sh',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Text(
                        'LKR ${lkrFmt.format(log.dividendAmountLkr)}',
                        style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

        const SizedBox(height: 20),

        // Section 2: Bank Payment History (Settlements)
        const Text(
          'Bank Payment History',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Completed year-end bank transfers settled by Farm Management.',
          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
        ),
        const SizedBox(height: 10),

        if (settlements.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No bank settlements paid out yet.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          )
        else
          ...settlements.map((s) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.darkCardSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.payments_rounded,
                            color: Color(0xFF22C55E), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.paidAt != null
                                ? dateFmt.format(s.paidAt!)
                                : 'Fiscal Year ${s.fiscalYear}',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          'LKR ${lkrFmt.format(s.amountPaidLkr)}',
                          style: const TextStyle(
                            color: Color(0xFF22C55E),
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Transfer Ref: ${s.paymentReference}',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: AppColors.darkPrimaryGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bank: ${s.bankName.isNotEmpty ? "${s.bankName} (${s.accountNumber})" : "Registered Bank"}',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(color: Colors.white60, fontSize: 11),
                    ),
                    if (s.includedMonthKeys.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Months Settled: ${s.includedMonthKeys.join(", ")}',
                        style: const TextStyle(color: Colors.white54, fontSize: 10),
                      ),
                    ],
                  ],
                ),
              )),
      ],
    );
  }

  Widget _metricCol(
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
        const SizedBox(height: 4),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
