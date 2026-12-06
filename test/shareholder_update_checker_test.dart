import 'package:flutter_test/flutter_test.dart';
import 'package:wimalasooriya_shareholder/services/shareholder_update_checker_service.dart';

void main() {
  group('ShareholderUpdateCheckerService.sanitizeVersion', () {
    test('strips build metadata, pre-release suffix, and v prefix', () {
      expect(ShareholderUpdateCheckerService.sanitizeVersion('1.0.0+1'), '1.0.0');
      expect(ShareholderUpdateCheckerService.sanitizeVersion('v1.2.3+4'), '1.2.3');
      expect(ShareholderUpdateCheckerService.sanitizeVersion('V2.0.1-beta.1+5'), '2.0.1');
      expect(ShareholderUpdateCheckerService.sanitizeVersion(''), '0.0.0');
    });
  });

  group('ShareholderUpdateCheckerService.isVersionGreater', () {
    test('compares semantic versions accurately', () {
      expect(ShareholderUpdateCheckerService.isVersionGreater('1.0.1', '1.0.0'), isTrue);
      expect(ShareholderUpdateCheckerService.isVersionGreater('v1.1.0', '1.0.9+3'), isTrue);
      expect(ShareholderUpdateCheckerService.isVersionGreater('2.0.0', '1.9.9'), isTrue);
      expect(ShareholderUpdateCheckerService.isVersionGreater('1.0.0', '1.0.0+1'), isFalse);
      expect(ShareholderUpdateCheckerService.isVersionGreater('1.0.0', '1.0.1'), isFalse);
      expect(ShareholderUpdateCheckerService.isVersionGreater('1.2', '1.2.0'), isFalse);
    });

    test('fails safely to false for empty or malformed versions', () {
      expect(ShareholderUpdateCheckerService.isVersionGreater('', '1.0.0'), isFalse);
      expect(ShareholderUpdateCheckerService.isVersionGreater('invalid', '1.0.0'), isFalse);
      expect(ShareholderUpdateCheckerService.isVersionGreater('1.0.0', 'bad-ver'), isFalse);
    });
  });

  group('ShareholderUpdateCheckerService.parseValidHttpsUri', () {
    test('accepts valid https URLs and rejects empty or non-https URLs', () {
      final valid = ShareholderUpdateCheckerService.parseValidHttpsUri(
        'https://github.com/org/repo/releases/download/v1.0.1/app-release.apk',
      );
      expect(valid, isNotNull);
      expect(valid!.scheme, 'https');

      expect(ShareholderUpdateCheckerService.parseValidHttpsUri(''), isNull);
      expect(ShareholderUpdateCheckerService.parseValidHttpsUri('http://example.com/app.apk'), isNull);
      expect(ShareholderUpdateCheckerService.parseValidHttpsUri('https://'), isNull);
      expect(ShareholderUpdateCheckerService.parseValidHttpsUri('not a url'), isNull);
    });
  });
}
