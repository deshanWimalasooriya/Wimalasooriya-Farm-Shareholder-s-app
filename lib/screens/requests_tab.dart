import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/shareholder_models.dart';
import '../services/shareholder_service.dart';
import '../utils/app_snackbar.dart';

class RequestsTab extends StatelessWidget {
  final String uid;
  final ShareholderProfile? profile;
  final EquityConfig equityConfig;
  final List<ShareRequest> myRequests;
  final List<ShareTransaction> myTransactions;
  final ShareholderService service;

  const RequestsTab({
    super.key,
    required this.uid,
    required this.profile,
    required this.equityConfig,
    required this.myRequests,
    required this.myTransactions,
    required this.service,
  });

  void _openRequestModal(BuildContext context, {required bool isBuyMore}) {
    final sharesCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    bool submitting = false;

    final intFmt = NumberFormat('#,##0');
    final lkrFmt = NumberFormat('#,##0.00');
    final currentOwned = profile?.sharesOwned ?? 0;
    final availablePool = equityConfig.availableInvestorShares;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0B1B3D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final qty = int.tryParse(sharesCtrl.text.trim()) ?? 0;
            final estVal = qty * equityConfig.sharePriceLkr;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isBuyMore
                              ? Icons.add_chart_rounded
                              : Icons.assignment_return_outlined,
                          color: isBuyMore
                              ? AppColors.darkPrimaryGold
                              : const Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isBuyMore
                                ? 'Request Additional Shares'
                                : 'Request Buy-Back / Exit',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close, color: Colors.white54),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.darkPrimaryGold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.darkPrimaryGold.withValues(alpha: 0.45)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.gavel_rounded,
                              color: AppColors.darkPrimaryGold, size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Share allocations and transfers require Board approval and ROC filing under Pvt Ltd regulations.',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isBuyMore
                          ? 'Remaining in 20% Pool: ${intFmt.format(availablePool)} shares @ LKR ${equityConfig.sharePriceLkr.toStringAsFixed(0)}/share'
                          : 'Your Current Holdings: ${intFmt.format(currentOwned)} shares',
                      style: const TextStyle(
                        color: AppColors.darkPrimaryGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: sharesCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setModalState(() {}),
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Requested Share Quantity',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      maxLines: 2,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Optional note for the Board',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Estimated Value: LKR ${lkrFmt.format(estVal)}',
                      style: const TextStyle(
                        color: AppColors.darkPrimaryGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isBuyMore
                              ? AppColors.darkPrimaryGold
                              : const Color(0xFFF59E0B),
                          foregroundColor: const Color(0xFF0B1B3D),
                        ),
                        onPressed: submitting
                            ? null
                            : () async {
                                final count =
                                    int.tryParse(sharesCtrl.text.trim()) ?? 0;
                                if (count <= 0) {
                                  AppSnackBar.showError(
                                      context, 'Enter a share quantity > 0.');
                                  return;
                                }
                                if (isBuyMore && count > availablePool) {
                                  AppSnackBar.showError(context,
                                      'Only $availablePool shares are available in the investor pool.');
                                  return;
                                }
                                if (!isBuyMore && count > currentOwned) {
                                  AppSnackBar.showError(context,
                                      'Cannot exceed your $currentOwned shares.');
                                  return;
                                }

                                setModalState(() => submitting = true);
                                try {
                                  await service.submitShareRequest(
                                    uid: uid,
                                    shareholderName:
                                        profile?.name ?? 'Shareholder',
                                    requestType:
                                        isBuyMore ? 'buy_more' : 'buyback_exit',
                                    requestedShares: count,
                                    sharePriceLkr: equityConfig.sharePriceLkr,
                                    note: noteCtrl.text,
                                  );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  if (context.mounted) {
                                    AppSnackBar.showSuccess(context,
                                        'Request submitted for Board review.');
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    AppSnackBar.showError(context, 'Error: $e');
                                  }
                                } finally {
                                  if (ctx.mounted) {
                                    setModalState(() => submitting = false);
                                  }
                                }
                              },
                        child: submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Color(0xFF0B1B3D),
                                ),
                              )
                            : const Text(
                                'Submit Request',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final intFmt = NumberFormat('#,##0');
    final lkrFmt = NumberFormat('#,##0');
    final dateFmt = DateFormat('MMM dd, yyyy');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // Action Card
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
                  const Icon(Icons.swap_horiz_rounded,
                      color: AppColors.darkPrimaryGold, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Share Subscriptions & Exits',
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
              const SizedBox(height: 6),
              Text(
                'Available Pool: ${intFmt.format(equityConfig.availableInvestorShares)} shares @ LKR ${equityConfig.sharePriceLkr.toStringAsFixed(0)}/share',
                style: const TextStyle(color: AppColors.darkPrimaryGold, fontSize: 12),
              ),
              const SizedBox(height: 6),
              const Text(
                'Share allocations and transfers require Board approval and ROC filing under Pvt Ltd regulations.',
                style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.35),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkPrimaryGold,
                        foregroundColor: const Color(0xFF0B1B3D),
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 8),
                      ),
                      onPressed: () =>
                          _openRequestModal(context, isBuyMore: true),
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 17),
                      label: const Text(
                        'Request Additional Shares',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF59E0B),
                        side: const BorderSide(color: Color(0xFFF59E0B)),
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: (profile?.sharesOwned ?? 0) > 0
                          ? () => _openRequestModal(context, isBuyMore: false)
                          : null,
                      icon: const Icon(Icons.logout_rounded, size: 17),
                      label: const Text(
                        'Request Buy-Back',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Submitted Requests
        const Text(
          'Your Submitted Requests',
          style: TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (myRequests.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No requests submitted yet.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          )
        else
          ...myRequests.map((req) {
            Color c;
            switch (req.status) {
              case 'approved':
                c = const Color(0xFF22C55E);
                break;
              case 'rejected':
                c = const Color(0xFFEF4444);
                break;
              default:
                c = AppColors.darkPrimaryGold;
            }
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
                          '${req.isBuyMore ? "Buy More" : "Buy-Back"} • ${intFmt.format(req.requestedShares)} shares',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c),
                        ),
                        child: Text(
                          req.status.toUpperCase(),
                          style: TextStyle(
                            color: c,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Est. LKR ${lkrFmt.format(req.estimatedValueLkr)}${req.createdAt != null ? " • ${dateFmt.format(req.createdAt!)}" : ""}',
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  if (req.adminResponseNote.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Board Note: ${req.adminResponseNote}',
                      style: const TextStyle(
                          color: AppColors.darkPrimaryGold, fontSize: 11),
                    ),
                  ],
                ],
              ),
            );
          }),

        const SizedBox(height: 18),
        const Text(
          'Personal Share Audit History',
          style: TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (myTransactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No share transactions recorded yet.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          )
        else
          ...myTransactions.map((tx) {
            final isIssue = tx.type == 'issue';
            final color =
                isIssue ? const Color(0xFF22C55E) : const Color(0xFFF59E0B);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.darkCardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.darkCardBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    isIssue ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                    color: color,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tx.type.toUpperCase()} • Cert: ${tx.certificateRef.isNotEmpty ? tx.certificateRef : "-"}',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        if (tx.notes.isNotEmpty)
                          Text(
                            tx.notes,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(color: Colors.white60, fontSize: 11),
                          ),
                        Text(
                          tx.timestamp != null ? dateFmt.format(tx.timestamp!) : 'Recorded',
                          style: const TextStyle(color: Colors.white38, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isIssue ? "+" : "-"}${intFmt.format(tx.shares)} sh',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'LKR ${lkrFmt.format(tx.totalValueLkr)}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
