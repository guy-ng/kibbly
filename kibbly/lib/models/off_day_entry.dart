import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of an off day request
enum OffDayStatus {
  pending,
  approved,
  rejected,
}

/// Represents a range of off days for a family member.
/// Stored in the 'offDayEntries' Firestore collection.
class OffDayEntry {
  final String id;
  final String memberId;
  final String familyId;
  final DateTime startDate;
  final DateTime endDate;
  final String reason; // optional
  final OffDayStatus status;
  final String requestedBy; // userId who requested
  final String? approvedBy; // userId who approved/rejected
  final DateTime createdAt;

  OffDayEntry({
    required this.id,
    required this.memberId,
    required this.familyId,
    required this.startDate,
    required this.endDate,
    this.reason = '',
    this.status = OffDayStatus.pending,
    required this.requestedBy,
    this.approvedBy,
    required this.createdAt,
  });

  /// The display name of the member (looked up externally, not stored)
  String get memberDisplayName => '';

  /// Number of days in this range (inclusive)
  int get dayCount => endDate.difference(startDate).inDays + 1;

  /// Whether this entry covers a given date
  bool coversDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return !d.isBefore(startDate) && !d.isAfter(endDate);
  }

  /// All individual dates in this range
  List<DateTime> get allDates {
    final dates = <DateTime>[];
    var d = startDate;
    while (!d.isAfter(endDate)) {
      dates.add(d);
      d = d.add(const Duration(days: 1));
    }
    return dates;
  }

  factory OffDayEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final startTs = data['startDate'] as Timestamp;
    final endTs = data['endDate'] as Timestamp;
    final startDt = startTs.toDate();
    final endDt = endTs.toDate();

    return OffDayEntry(
      id: doc.id,
      memberId: data['memberId'] ?? '',
      familyId: data['familyId'] ?? '',
      startDate: DateTime(startDt.year, startDt.month, startDt.day),
      endDate: DateTime(endDt.year, endDt.month, endDt.day),
      reason: data['reason'] ?? '',
      status: OffDayStatus.values.firstWhere(
        (s) => s.name == data['status'],
        orElse: () => OffDayStatus.pending,
      ),
      requestedBy: data['requestedBy'] ?? '',
      approvedBy: data['approvedBy'],
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'memberId': memberId,
      'familyId': familyId,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'reason': reason,
      'status': status.name,
      'requestedBy': requestedBy,
      'approvedBy': approvedBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  OffDayEntry copyWith({
    OffDayStatus? status,
    String? approvedBy,
  }) {
    return OffDayEntry(
      id: id,
      memberId: memberId,
      familyId: familyId,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      status: status ?? this.status,
      requestedBy: requestedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      createdAt: createdAt,
    );
  }
}
