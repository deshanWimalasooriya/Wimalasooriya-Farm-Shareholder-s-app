import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';

class ShareholderUpdateCheckerService {
  ShareholderUpdateCheckerService._();

  static const Duration _firestoreTimeout = Duration(seconds: 8);
  static bool _isDialogShowing = false;

  static String sanitizeVersion(String rawVersion) {
    if (rawVersion.isEmpty) return '0.0.0';
    var cleaned = rawVersion.trim();
    cleaned = cleaned.split('+').first.split('-').first.trim();
    if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
      cleaned = cleaned.substring(1).trim();
    }
    return cleaned;
  }

  static bool isValidSemver(String rawVersion) {
    final cleaned = sanitizeVersion(rawVersion);
    return RegExp(r'^\d+(\.\d+)*$').hasMatch(cleaned);
  }

  static List<int> parseVersionParts(String rawVersion) {
    final cleaned = sanitizeVersion(rawVersion);
    final parts = cleaned
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return parts;
  }

  /// Strict semantic comparison: returns true ONLY if [remoteVersion] > [localVersion].
  static bool isVersionGreater(String remoteVersion, String localVersion) {
    try {
      if (!isValidSemver(remoteVersion) || !isValidSemver(localVersion)) {
        return false;
      }

      final remoteParts = parseVersionParts(remoteVersion);
      final localParts = parseVersionParts(localVersion);

      final maxLength = remoteParts.length > localParts.length
          ? remoteParts.length
          : localParts.length;

      for (int i = 0; i < maxLength; i++) {
        final r = i < remoteParts.length ? remoteParts[i] : 0;
        final l = i < localParts.length ? localParts[i] : 0;
        if (r > l) return true;
        if (r < l) return false;
      }
      return false;
    } catch (e) {
      debugPrint('[ShareholderUpdateChecker] Version parse error: $e');
      return false;
    }
  }

  /// Validates that [rawUrl] is a non-empty HTTPS URI with a host.
  static Uri? parseValidHttpsUri(String rawUrl) {
    try {
      final trimmed = rawUrl.trim();
      if (trimmed.isEmpty) return null;
      final uri = Uri.tryParse(trimmed);
      if (uri == null ||
          uri.scheme.toLowerCase() != 'https' ||
          uri.host.isEmpty) {
        return null;
      }
      return uri;
    } catch (e) {
      debugPrint('[ShareholderUpdateChecker] URL parse error: $e');
      return null;
    }
  }

  static Future<void> checkForUpdate(BuildContext context) async {
    // Gracefully skip APK update prompts on Web/PWA
    if (kIsWeb || _isDialogShowing) return;

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentRaw = packageInfo.version;
      final currentClean = sanitizeVersion(currentRaw);

      final firestore = FirebaseFirestore.instance;
      final doc = await firestore
          .collection('farm_settings')
          .doc('main_settings')
          .get()
          .timeout(_firestoreTimeout);

      if (!doc.exists || doc.data() == null) return;

      final data = doc.data()!;
      final latestRaw =
          (data['latestShareholderVersion'] as String?)?.trim() ??
              (data['latestShareholderVersion']?.toString().trim() ?? '');
      final updateUrl =
          (data['shareholderUpdateUrl'] as String?)?.trim() ??
              (data['shareholderUpdateUrl']?.toString().trim() ?? '');
      final forceUpdate = data['forceShareholderUpdate'] == true;
      final releaseNotes =
          (data['shareholderUpdateNotes'] as String?)?.trim() ??
              (data['shareholderUpdateNotes']?.toString().trim() ?? '');

      if (latestRaw.isEmpty) return;

      final validUri = parseValidHttpsUri(updateUrl);
      if (validUri == null) return;

      if (!isVersionGreater(latestRaw, currentRaw)) {
        return;
      }

      final displayTargetVersion = sanitizeVersion(latestRaw);

      if (!context.mounted) return;
      _isDialogShowing = true;

      await showDialog<void>(
        context: context,
        barrierDismissible: !forceUpdate,
        builder: (dialogCtx) {
          return PopScope(
            canPop: !forceUpdate,
            child: AlertDialog(
              backgroundColor: const Color(0xFF0B1B3D),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: AppColors.darkPrimaryGold.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.darkPrimaryGold.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      color: AppColors.darkPrimaryGold,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      forceUpdate ? 'Mandatory Update' : 'New Update Available',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      forceUpdate
                          ? 'A required update is available for Wimalasooriya Investors.'
                          : 'A new version of the Wimalasooriya Investors app is ready to install.',
                      style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(
                        'Installed: v$currentClean  →  Available: v$displayTargetVersion',
                        style: const TextStyle(
                          color: AppColors.darkPrimaryGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (releaseNotes.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        "What's New:",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          releaseNotes.trim(),
                          style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                if (!forceUpdate)
                  TextButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: const Text('Later', style: TextStyle(color: Colors.white60)),
                  ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkPrimaryGold,
                    foregroundColor: const Color(0xFF0B1B3D),
                  ),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Update Now', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () async {
                    try {
                      final launched = await launchUrl(
                        validUri,
                        mode: LaunchMode.externalApplication,
                      );
                      if (!launched) {
                        debugPrint(
                          '[ShareholderUpdateChecker] Could not launch $validUri',
                        );
                      }
                    } catch (e) {
                      debugPrint(
                        '[ShareholderUpdateChecker] Error launching update URL: $e',
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('[ShareholderUpdateChecker] Error checking updates: $e');
    } finally {
      _isDialogShowing = false;
    }
  }
}
