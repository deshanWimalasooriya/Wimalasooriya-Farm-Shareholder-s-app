import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../core/theme/app_colors.dart';
import '../models/shareholder_models.dart';
import '../services/shareholder_service.dart';
import '../utils/app_snackbar.dart';

class ProfileTab extends StatefulWidget {
  final String uid;
  final String fallbackEmail;
  final ShareholderProfile? profile;
  final ShareholderService service;
  final VoidCallback onSignOut;

  const ProfileTab({
    super.key,
    required this.uid,
    required this.fallbackEmail,
    required this.profile,
    required this.service,
    required this.onSignOut,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _bankNameCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();
  final _accNoCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  bool _savingBank = false;
  String? _syncedUid;

  @override
  void didUpdateWidget(covariant ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  void _syncControllers() {
    final p = widget.profile;
    if (p != null && _syncedUid != '${p.uid}_${p.updatedAt}') {
      _syncedUid = '${p.uid}_${p.updatedAt}';
      _bankNameCtrl.text = p.bankName;
      _branchCtrl.text = p.bankBranch;
      _accNoCtrl.text = p.accountNumber;
      _holderCtrl.text =
          p.accountHolderName.isNotEmpty ? p.accountHolderName : p.name;
    }
  }

  @override
  void dispose() {
    _bankNameCtrl.dispose();
    _branchCtrl.dispose();
    _accNoCtrl.dispose();
    _holderCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveBankDetails() async {
    setState(() => _savingBank = true);
    try {
      await widget.service.updateBankDetails(
        uid: widget.uid,
        bankName: _bankNameCtrl.text,
        bankBranch: _branchCtrl.text,
        accountNumber: _accNoCtrl.text,
        accountHolderName: _holderCtrl.text,
      );
      if (mounted) {
        AppSnackBar.showSuccess(context, 'Dividend bank details saved.');
      }
    } catch (e) {
      if (mounted) {
        AppSnackBar.showError(context, 'Error saving bank details: $e');
      }
    } finally {
      if (mounted) setState(() => _savingBank = false);
    }
  }

  Future<void> _showChangePasswordDialog() async {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool updating = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF16264C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text(
                'Change Password',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(hintText: 'New Password (min 6 chars)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: confirmCtrl,
                    obscureText: true,
                    style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(hintText: 'Confirm New Password'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkPrimaryGold,
                    foregroundColor: const Color(0xFF0B1B3D),
                  ),
                  onPressed: updating
                      ? null
                      : () async {
                          if (passCtrl.text.length < 6) {
                            AppSnackBar.showError(context, 'Minimum 6 characters required.');
                            return;
                          }
                          if (passCtrl.text != confirmCtrl.text) {
                            AppSnackBar.showError(context, 'Passwords do not match.');
                            return;
                          }
                          setDlgState(() => updating = true);
                          try {
                            await widget.service.changePassword(passCtrl.text);
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              AppSnackBar.showSuccess(
                                  context, 'Password updated successfully.');
                            }
                          } catch (e) {
                            if (mounted) {
                              AppSnackBar.showError(context,
                                  'Password change failed (re-login may be required): $e');
                            }
                          } finally {
                            if (ctx.mounted) setDlgState(() => updating = false);
                          }
                        },
                  child: const Text('Update Password'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      children: [
        // Identity Card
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
                  Icon(Icons.badge_outlined, color: AppColors.darkPrimaryGold, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Shareholder Identity & Certificate',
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
              const SizedBox(height: 12),
              _infoRow('Full Name', p?.name.isNotEmpty == true ? p!.name : '-'),
              _infoRow('Email', p?.email.isNotEmpty == true ? p!.email : widget.fallbackEmail),
              _infoRow('Phone', p?.phone.isNotEmpty == true ? p!.phone : '-'),
              _infoRow('NIC / Passport', p?.nic.isNotEmpty == true ? p!.nic : '-'),
              _infoRow(
                'Share Certificate No.',
                p?.certificateNo.isNotEmpty == true ? p!.certificateNo : '-',
                highlight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Editable Bank Account Card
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
                  Icon(Icons.account_balance_rounded,
                      color: AppColors.darkPrimaryGold, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Dividend Bank Account Details',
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
                'Dividends declared by Wimalasooriya Farms will be transferred directly to this account.',
                style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 11),
              ),
              const SizedBox(height: 12),
              _bankField(_bankNameCtrl, 'Bank Name (e.g., Sampath Bank)'),
              const SizedBox(height: 10),
              _bankField(_branchCtrl, 'Branch Name'),
              const SizedBox(height: 10),
              _bankField(_accNoCtrl, 'Account Number'),
              const SizedBox(height: 10),
              _bankField(_holderCtrl, 'Account Holder Name'),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkPrimaryGold,
                    foregroundColor: const Color(0xFF0B1B3D),
                  ),
                  onPressed: (p == null || _savingBank) ? null : _saveBankDetails,
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: Text(
                    _savingBank ? 'Saving...' : 'Save Bank Details',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Security & Sign Out
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.darkPrimaryGold,
              side: const BorderSide(color: AppColors.darkPrimaryGold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _showChangePasswordDialog,
            icon: const Icon(Icons.key_rounded, size: 18),
            label: const Text('Change Password',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
              side: const BorderSide(color: Color(0xFFEF4444)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 16),
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (ctx, snap) {
            final ver = snap.data?.version ?? '1.0.0';
            final build = snap.data?.buildNumber ?? '1';
            return Text(
              'Wimalasooriya Investors • v$ver (Build $build)',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            );
          },
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ),
          Flexible(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: highlight ? AppColors.darkPrimaryGold : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bankField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
        floatingLabelStyle: const TextStyle(
          color: AppColors.darkPrimaryGold,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
