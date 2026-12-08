enum BookingStatus {
  pending,
  approved,
  rejected,
  paymentRequired,
  paymentVerification,
  confirmed,
  cancelled,
  completed,
}

enum BookingPackage {
  hourly6,
  hourly12,
  hourly24,
  monthly,
  sixMonths,
  yearly,
}

class BookingModel {
  final String id;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String roomId;
  final String roomNumber;
  final String block;
  final String categoryName;
  final BookingPackage package;
  final DateTime checkInDate;
  final String checkInTime;
  final DateTime checkOutDate;
  final double totalAmount;
  BookingStatus status;
  String? rejectionReason;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.roomId,
    required this.roomNumber,
    required this.block,
    required this.categoryName,
    required this.package,
    required this.checkInDate,
    required this.checkInTime,
    required this.checkOutDate,
    required this.totalAmount,
    this.status = BookingStatus.pending,
    this.rejectionReason,
    required this.createdAt,
  });

  String get packageName {
    switch (package) {
      case BookingPackage.hourly6:
        return '6 Hours';
      case BookingPackage.hourly12:
        return '12 Hours';
      case BookingPackage.hourly24:
        return '24 Hours';
      case BookingPackage.monthly:
        return '1 Month';
      case BookingPackage.sixMonths:
        return '6 Months';
      case BookingPackage.yearly:
        return '1 Year';
    }
  }

  String get statusText {
    switch (status) {
      case BookingStatus.pending:
        return 'PENDING ADMIN APPROVAL';
      case BookingStatus.approved:
        return 'APPROVED – PAYMENT REQUIRED';
      case BookingStatus.paymentRequired:
        return 'PAYMENT REQUIRED';
      case BookingStatus.paymentVerification:
        return 'PAYMENT VERIFICATION';
      case BookingStatus.confirmed:
        return 'CONFIRMED';
      case BookingStatus.rejected:
        return 'REJECTED';
      case BookingStatus.cancelled:
        return 'CANCELLED';
      case BookingStatus.completed:
        return 'COMPLETED';
    }
  }
}
