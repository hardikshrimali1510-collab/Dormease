enum PaymentMethod { upi, cash, cheque, bankTransfer, card }

enum PaymentStatus { pending, submitted, verified, rejected, failed, refunded }

class PaymentModel {
  final String id;
  final String bookingId;
  final String studentId;
  final String studentName;
  final String roomNumber;
  final String packageName;
  final double amount;
  final PaymentMethod method;
  final String? transactionId;
  final String? chequeNumber;
  final String? bankName;
  final String? chequeDate;
  final String? bankRefNumber;
  final DateTime paymentDate;
  PaymentStatus status;
  String? adminNote;

  PaymentModel({
    required this.id,
    required this.bookingId,
    required this.studentId,
    required this.studentName,
    required this.roomNumber,
    required this.packageName,
    required this.amount,
    required this.method,
    this.transactionId,
    this.chequeNumber,
    this.bankName,
    this.chequeDate,
    this.bankRefNumber,
    required this.paymentDate,
    this.status = PaymentStatus.submitted,
    this.adminNote,
  });

  String get methodName {
    switch (method) {
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.cheque:
        return 'Cheque';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.card:
        return 'Debit / Credit Card';
    }
  }

  String get statusText {
    switch (status) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.submitted:
        return 'Submitted - Verification Pending';
      case PaymentStatus.verified:
        return 'Verified';
      case PaymentStatus.rejected:
        return 'Rejected';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }
}
