import 'booking_model.dart';

enum RoomCategory { standard, deluxe, premium }

enum RoomStatus { available, partiallyOccupied, full, maintenance, reserved }

class RoomModel {
  final String id;
  final String roomNumber;
  final String block;
  final int floor;
  final RoomCategory category;
  final int totalBeds;
  int occupiedBeds;
  final double priceHourly6;
  final double priceHourly12;
  final double priceHourly24;
  final double priceMonthly;
  final double price6Months;
  final double priceYearly;
  final List<String> facilities;
  final String description;
  final String rules;
  final String imageUrl;
  RoomStatus status;

  RoomModel({
    required this.id,
    required this.roomNumber,
    required this.block,
    required this.floor,
    required this.category,
    required this.totalBeds,
    required this.occupiedBeds,
    required this.priceHourly6,
    required this.priceHourly12,
    required this.priceHourly24,
    required this.priceMonthly,
    required this.price6Months,
    required this.priceYearly,
    required this.facilities,
    required this.description,
    required this.rules,
    required this.imageUrl,
    this.status = RoomStatus.available,
  });

  int get availableBeds => totalBeds - occupiedBeds;

  String get categoryName {
    switch (category) {
      case RoomCategory.standard:
        return 'Standard';
      case RoomCategory.deluxe:
        return 'Deluxe';
      case RoomCategory.premium:
        return 'Premium / Executive';
    }
  }

  bool get hasAC => facilities.any((f) => f.toLowerCase().contains('ac'));
  bool get hasWiFi => facilities.any((f) => f.toLowerCase().contains('wifi'));
  bool get hasFood => facilities.any((f) => f.toLowerCase().contains('mess') || f.toLowerCase().contains('food'));
  bool get hasAttachedBathroom => facilities.any((f) => f.toLowerCase().contains('attached'));

  double get priceWeekly => priceMonthly > 0 ? (priceMonthly / 3.5).roundToDouble() : 1200.0;
  double get price3Months => priceMonthly > 0 ? (priceMonthly * 2.85).roundToDouble() : (priceMonthly * 3);

  double getPackagePrice(BookingPackage pkg) {
    switch (pkg) {
      case BookingPackage.weekly:
        return priceWeekly;
      case BookingPackage.monthly:
        return priceMonthly;
      case BookingPackage.threeMonths:
        return price3Months;
      case BookingPackage.sixMonths:
        return price6Months > 0 ? price6Months : (priceMonthly * 5.5);
      case BookingPackage.yearly:
        return priceYearly > 0 ? priceYearly : (priceMonthly * 10.5);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'roomNumber': roomNumber,
      'block': block,
      'floor': floor,
      'category': category.name,
      'totalBeds': totalBeds,
      'occupiedBeds': occupiedBeds,
      'priceHourly6': priceHourly6,
      'priceHourly12': priceHourly12,
      'priceHourly24': priceHourly24,
      'priceMonthly': priceMonthly,
      'price6Months': price6Months,
      'priceYearly': priceYearly,
      'facilities': facilities,
      'description': description,
      'rules': rules,
      'imageUrl': imageUrl,
      'status': status.name,
    };
  }

  factory RoomModel.fromJson(Map<String, dynamic> json, String documentId) {
    return RoomModel(
      id: documentId,
      roomNumber: json['roomNumber'] as String? ?? '',
      block: json['block'] as String? ?? '',
      floor: (json['floor'] as num?)?.toInt() ?? 1,
      category: RoomCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => RoomCategory.standard,
      ),
      totalBeds: (json['totalBeds'] as num?)?.toInt() ?? 1,
      occupiedBeds: (json['occupiedBeds'] as num?)?.toInt() ?? 0,
      priceHourly6: (json['priceHourly6'] as num?)?.toDouble() ?? 0.0,
      priceHourly12: (json['priceHourly12'] as num?)?.toDouble() ?? 0.0,
      priceHourly24: (json['priceHourly24'] as num?)?.toDouble() ?? 0.0,
      priceMonthly: (json['priceMonthly'] as num?)?.toDouble() ?? 0.0,
      price6Months: (json['price6Months'] as num?)?.toDouble() ?? 0.0,
      priceYearly: (json['priceYearly'] as num?)?.toDouble() ?? 0.0,
      facilities: List<String>.from(json['facilities'] ?? []),
      description: json['description'] as String? ?? '',
      rules: json['rules'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      status: RoomStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RoomStatus.available,
      ),
    );
  }

  RoomModel copyWith({
    String? roomNumber,
    String? block,
    int? floor,
    RoomCategory? category,
    int? totalBeds,
    int? occupiedBeds,
    double? priceHourly6,
    double? priceHourly12,
    double? priceHourly24,
    double? priceMonthly,
    double? price6Months,
    double? priceYearly,
    List<String>? facilities,
    String? description,
    String? rules,
    String? imageUrl,
    RoomStatus? status,
  }) {
    return RoomModel(
      id: id,
      roomNumber: roomNumber ?? this.roomNumber,
      block: block ?? this.block,
      floor: floor ?? this.floor,
      category: category ?? this.category,
      totalBeds: totalBeds ?? this.totalBeds,
      occupiedBeds: occupiedBeds ?? this.occupiedBeds,
      priceHourly6: priceHourly6 ?? this.priceHourly6,
      priceHourly12: priceHourly12 ?? this.priceHourly12,
      priceHourly24: priceHourly24 ?? this.priceHourly24,
      priceMonthly: priceMonthly ?? this.priceMonthly,
      price6Months: price6Months ?? this.price6Months,
      priceYearly: priceYearly ?? this.priceYearly,
      facilities: facilities ?? this.facilities,
      description: description ?? this.description,
      rules: rules ?? this.rules,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
    );
  }
}
