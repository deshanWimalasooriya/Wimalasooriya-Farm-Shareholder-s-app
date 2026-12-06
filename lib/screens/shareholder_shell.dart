import 'package:flutter/material.dart';
import '../core/constants/app_assets.dart';
import '../core/theme/app_colors.dart';
import '../models/shareholder_models.dart';
import '../services/shareholder_service.dart';
import '../services/shareholder_update_checker_service.dart';
import 'dividends_tab.dart';
import 'portfolio_tab.dart';
import 'profile_tab.dart';
import 'requests_tab.dart';

class ShareholderShell extends StatefulWidget {
  final String uid;
  final String email;
  final bool isAdminPreview;
  final VoidCallback onSignOut;

  const ShareholderShell({
    super.key,
    required this.uid,
    required this.email,
    required this.isAdminPreview,
    required this.onSignOut,
  });

  @override
  State<ShareholderShell> createState() => _ShareholderShellState();
}

class _ShareholderShellState extends State<ShareholderShell> {
  final ShareholderService _service = ShareholderService();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShareholderUpdateCheckerService.checkForUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<EquityConfig>(
      stream: _service.streamEquityConfig(),
      builder: (context, eqSnap) {
        final equityConfig = eqSnap.data ?? const EquityConfig();

        return StreamBuilder<ShareholderProfile?>(
          stream: _service.streamMyProfile(widget.uid),
          builder: (context, profileSnap) {
            final profile = profileSnap.data;

            return StreamBuilder<FarmOperationalSummary>(
              stream: _service.streamOperationalSummary(),
              builder: (context, summarySnap) {
                final summary =
                    summarySnap.data ?? const FarmOperationalSummary();

                return StreamBuilder<int>(
                  stream: _service.streamTotalEggs(),
                  builder: (context, eggsSnap) {
                    final totalEggs = eggsSnap.data ?? 0;

                    return StreamBuilder<List<MonthlyProfitLog>>(
                      stream: _service.streamConfirmedMonthlyProfits(),
                      builder: (context, monthsSnap) {
                        final confirmedMonths = monthsSnap.data ?? [];

                        return StreamBuilder<List<ShareholderMonthlyDividend>>(
                          stream: _service.streamMyMonthlyDividends(widget.uid),
                          builder: (context, divSnap) {
                            final monthlyDividends = divSnap.data ?? [];

                            return StreamBuilder<List<DividendSettlement>>(
                              stream: _service.streamMySettlements(widget.uid),
                              builder: (context, settleSnap) {
                                final settlements = settleSnap.data ?? [];

                                return StreamBuilder<List<ShareTransaction>>(
                                  stream: _service
                                      .streamMyShareTransactions(widget.uid),
                                  builder: (context, txSnap) {
                                    final txs = txSnap.data ?? [];

                                    return StreamBuilder<List<ShareRequest>>(
                                      stream: _service
                                          .streamMyShareRequests(widget.uid),
                                      builder: (context, reqSnap) {
                                        final reqs = reqSnap.data ?? [];

                                        final tabs = [
                                          PortfolioTab(
                                            equityConfig: equityConfig,
                                            profile: profile,
                                            operationalSummary: summary,
                                            totalEggs: totalEggs,
                                            monthlyDividends: monthlyDividends,
                                            settlements: settlements,
                                            isAdminPreview:
                                                widget.isAdminPreview,
                                            onGoToProfile: () => setState(
                                                () => _currentIndex = 3),
                                          ),
                                          DividendsTab(
                                            equityConfig: equityConfig,
                                            profile: profile,
                                            monthlyDividends: monthlyDividends,
                                            settlements: settlements,
                                            confirmedMonths: confirmedMonths,
                                            onGoToProfile: () => setState(
                                                () => _currentIndex = 3),
                                          ),
                                          RequestsTab(
                                            uid: widget.uid,
                                            profile: profile,
                                            equityConfig: equityConfig,
                                            myRequests: reqs,
                                            myTransactions: txs,
                                            service: _service,
                                          ),
                                          ProfileTab(
                                            uid: widget.uid,
                                            fallbackEmail: widget.email,
                                            profile: profile,
                                            service: _service,
                                            onSignOut: widget.onSignOut,
                                          ),
                                        ];

                                        const titles = [
                                          'Investor Portfolio',
                                          'Dividends & Profit',
                                          'Shares & Requests',
                                          'Profile & Bank',
                                        ];

                                        return Scaffold(
                                          backgroundColor:
                                              AppColors.darkBackground,
                                          appBar: AppBar(
                                            backgroundColor:
                                                const Color(0xFF0B1B3D),
                                            elevation: 0,
                                            leading: Padding(
                                              padding: const EdgeInsets.all(10),
                                              child: ClipOval(
                                                child: Image.asset(
                                                  AppAssets.logo,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      const Icon(
                                                    Icons.account_balance,
                                                    color: AppColors
                                                        .darkPrimaryGold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            title: Text(
                                              titles[_currentIndex],
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ),
                                          body: Container(
                                            decoration: const BoxDecoration(
                                              gradient: RadialGradient(
                                                center: Alignment(0.0, -0.4),
                                                radius: 1.4,
                                                colors: [
                                                  Color(0xFF0F2656),
                                                  Color(0xFF0B1B3D),
                                                  Color(0xFF071229),
                                                ],
                                              ),
                                            ),
                                            child: IndexedStack(
                                              index: _currentIndex,
                                              children: tabs,
                                            ),
                                          ),
                                          bottomNavigationBar:
                                              NavigationBarTheme(
                                            data: NavigationBarThemeData(
                                              backgroundColor:
                                                  const Color(0xFF0B1B3D),
                                              indicatorColor: AppColors
                                                  .darkPrimaryGold
                                                  .withValues(alpha: 0.22),
                                              labelTextStyle:
                                                  WidgetStateProperty
                                                      .resolveWith((states) {
                                                final selected = states
                                                    .contains(
                                                        WidgetState.selected);
                                                return TextStyle(
                                                  color: selected
                                                      ? AppColors
                                                          .darkPrimaryGold
                                                      : Colors.white60,
                                                  fontSize: 11,
                                                  fontWeight: selected
                                                      ? FontWeight.bold
                                                      : FontWeight.w500,
                                                );
                                              }),
                                            ),
                                            child: NavigationBar(
                                              selectedIndex: _currentIndex,
                                              onDestinationSelected: (idx) =>
                                                  setState(
                                                      () => _currentIndex = idx),
                                              destinations: const [
                                                NavigationDestination(
                                                  icon: Icon(
                                                      Icons.pie_chart_outline,
                                                      color: Colors.white60),
                                                  selectedIcon: Icon(
                                                      Icons.pie_chart_rounded,
                                                      color: AppColors
                                                          .darkPrimaryGold),
                                                  label: 'Portfolio',
                                                ),
                                                NavigationDestination(
                                                  icon: Icon(
                                                      Icons.savings_outlined,
                                                      color: Colors.white60),
                                                  selectedIcon: Icon(
                                                      Icons.savings_rounded,
                                                      color: AppColors
                                                          .darkPrimaryGold),
                                                  label: 'Dividends',
                                                ),
                                                NavigationDestination(
                                                  icon: Icon(
                                                      Icons.swap_horiz_rounded,
                                                      color: Colors.white60),
                                                  selectedIcon: Icon(
                                                      Icons.swap_horiz_rounded,
                                                      color: AppColors
                                                          .darkPrimaryGold),
                                                  label: 'Shares',
                                                ),
                                                NavigationDestination(
                                                  icon: Icon(
                                                      Icons.person_outline,
                                                      color: Colors.white60),
                                                  selectedIcon: Icon(
                                                      Icons.person,
                                                      color: AppColors
                                                          .darkPrimaryGold),
                                                  label: 'Profile',
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
