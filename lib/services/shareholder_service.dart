import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/shareholder_models.dart';

class ShareholderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<EquityConfig> streamEquityConfig() {
    return _firestore
        .collection('farm_settings')
        .doc('equity')
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return EquityConfig.fromMap(doc.data()!);
      }
      return const EquityConfig();
    });
  }

  Stream<ShareholderProfile?> streamMyProfile(String uid) {
    if (uid.isEmpty) return Stream.value(null);
    return _firestore
        .collection('shareholders')
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return ShareholderProfile.fromMap(doc.data()!, doc.id);
      }
      return null;
    });
  }

  Stream<FarmOperationalSummary> streamOperationalSummary() {
    return _firestore
        .collection('farm_metrics')
        .doc('shareholder_summary')
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return FarmOperationalSummary.fromMap(doc.data()!);
      }
      return const FarmOperationalSummary();
    });
  }

  Stream<int> streamTotalEggs() {
    return _firestore
        .collection('farm_metrics')
        .doc('inventory')
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        return (data['totalEggs'] as num?)?.toInt() ?? 0;
      }
      return 0;
    });
  }

  Stream<List<MonthlyProfitLog>> streamConfirmedMonthlyProfits() {
    return _firestore
        .collection('monthly_profit_logs')
        .where('status', isEqualTo: 'confirmed')
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => MonthlyProfitLog.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.monthKey.compareTo(a.monthKey));
      return list;
    });
  }

  Stream<List<ShareholderMonthlyDividend>> streamMyMonthlyDividends(
    String uid,
  ) {
    if (uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('shareholder_monthly_dividends')
        .where('shareholderUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ShareholderMonthlyDividend.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.monthKey.compareTo(a.monthKey));
      return list;
    });
  }

  Stream<List<DividendSettlement>> streamMySettlements(String uid) {
    if (uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('dividend_settlements')
        .where('shareholderUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => DividendSettlement.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) {
        final aT = a.paidAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bT = b.paidAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bT.compareTo(aT);
      });
      return list;
    });
  }

  Stream<List<DividendCycle>> streamDividendCycles() {
    return _firestore.collection('dividend_cycles').snapshots().map((snap) {
      final list = snap.docs
          .map((d) => DividendCycle.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) {
        final aT = a.declaredAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bT = b.declaredAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bT.compareTo(aT);
      });
      return list;
    });
  }

  Stream<List<DividendPayout>> streamMyDividendPayouts(String uid) {
    if (uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('dividend_payouts')
        .where('shareholderUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => DividendPayout.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) {
        final aT = a.paidAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bT = b.paidAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final cmp = bT.compareTo(aT);
        if (cmp != 0) return cmp;
        return b.cycleId.compareTo(a.cycleId);
      });
      return list;
    });
  }

  Stream<List<ShareTransaction>> streamMyShareTransactions(String uid) {
    if (uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('share_transactions')
        .where('shareholderUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ShareTransaction.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) {
        final aT = a.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bT = b.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bT.compareTo(aT);
      });
      return list;
    });
  }

  Stream<List<ShareRequest>> streamMyShareRequests(String uid) {
    if (uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('share_requests')
        .where('shareholderUid', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ShareRequest.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) {
        final aT = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bT = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bT.compareTo(aT);
      });
      return list;
    });
  }

  Future<void> submitShareRequest({
    required String uid,
    required String shareholderName,
    required String requestType, // 'buy_more' | 'buyback_exit'
    required int requestedShares,
    required double sharePriceLkr,
    required String note,
  }) async {
    if (requestedShares <= 0) {
      throw Exception('Requested shares must be greater than zero.');
    }

    await _firestore.collection('share_requests').add({
      'shareholderUid': uid,
      'shareholderName': shareholderName,
      'requestType': requestType,
      'requestedShares': requestedShares,
      'estimatedValueLkr': requestedShares * sharePriceLkr,
      'note': note.trim(),
      'status': 'pending',
      'adminResponseNote': '',
      'createdAt': FieldValue.serverTimestamp(),
      'resolvedAt': null,
    });
  }

  Future<void> updateBankDetails({
    required String uid,
    required String bankName,
    required String bankBranch,
    required String accountNumber,
    required String accountHolderName,
  }) async {
    await _firestore.collection('shareholders').doc(uid).set(
      {
        'bankName': bankName.trim(),
        'bankBranch': bankBranch.trim(),
        'accountNumber': accountNumber.trim(),
        'accountHolderName': accountHolderName.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> changePassword(String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Session expired. Please sign in again.');
    }
    await user.updatePassword(newPassword);
  }
}
