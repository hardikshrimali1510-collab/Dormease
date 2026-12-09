import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'student_shell.dart';

class RoomDetailsScreen extends StatefulWidget {
  final RoomModel room;

  const RoomDetailsScreen({super.key, required this.room});

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen> {
  BookingPackage _selectedPackage = BookingPackage.monthly;
  DateTime _checkInDate = DateTime.now().add(const Duration(days: 1));
  final TimeOfDay _checkInTime = const TimeOfDay(hour: 10, minute: 0);
  bool _isSubmitting = false;

  DateTime get _calculatedCheckOutDate {
    switch (_selectedPackage) {
      case BookingPackage.weekly:
        return _checkInDate.add(const Duration(days: 7));
      case BookingPackage.monthly:
        return DateTime(_checkInDate.year, _checkInDate.month + 1, _checkInDate.day);
      case BookingPackage.threeMonths:
        return DateTime(_checkInDate.year, _checkInDate.month + 3, _checkInDate.day);
      case BookingPackage.sixMonths:
        return DateTime(_checkInDate.year, _checkInDate.month + 6, _checkInDate.day);
      case BookingPackage.yearly:
        return DateTime(_checkInDate.year + 1, _checkInDate.month, _checkInDate.day);
    }
  }

  double get _currentPackagePrice => widget.room.getPackagePrice(_selectedPackage);

  String _formatDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _onPressRequestBooking() {
    if (_isSubmitting) return;

    final room = widget.room;
    final checkOut = _calculatedCheckOutDate;
    final price = _currentPackagePrice;
    final pkgName = _getPackageName(_selectedPackage);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.assignment_outlined, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Confirm Booking', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Room: Room ${room.roomNumber} (${room.block})', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Category: ${room.categoryName}'),
            Text('Duration: $pkgName'),
            Text('Check-in Date: ${_formatDate(_checkInDate)}'),
            Text('Expected Checkout: ${_formatDate(checkOut)}'),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Payable Amount:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('₹${price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Are you sure you want to submit this booking request?',
              style: TextStyle(fontSize: 13, color: AppTheme.slateText),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext), // Cancel - no Firestore write
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Dismiss confirmation dialog
              _executeConfirmAndSubmitBooking();
            },
            child: const Text('Confirm Booking'),
          ),
        ],
      ),
    );
  }

  Future<void> _executeConfirmAndSubmitBooking() async {
    setState(() {
      _isSubmitting = true;
    });

    final service = DormService();
    final timeString = '${_checkInTime.hourOfPeriod}:${_checkInTime.minute.toString().padLeft(2, '0')} ${_checkInTime.period == DayPeriod.am ? 'AM' : 'PM'}';

    final newBooking = service.createBooking(
      room: widget.room,
      package: _selectedPackage,
      checkInDate: _checkInDate,
      checkInTime: timeString,
      totalAmount: _currentPackagePrice,
    );

    setState(() {
      _isSubmitting = false;
    });

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Booking Submitted'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking Ref ID: ${newBooking.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Your booking request has been submitted successfully and is awaiting admin approval.',
              style: TextStyle(color: AppTheme.slateText),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const StudentShell(initialTabIndex: 3),
                ),
                (route) => false,
              );
            },
            child: const Text('View My Bookings'),
          ),
        ],
      ),
    );
  }

  String _getPackageName(BookingPackage pkg) {
    switch (pkg) {
      case BookingPackage.weekly:
        return '1 Week';
      case BookingPackage.monthly:
        return '1 Month';
      case BookingPackage.threeMonths:
        return '3 Months';
      case BookingPackage.sixMonths:
        return '6 Months';
      case BookingPackage.yearly:
        return '12 Months';
    }
  }

  IconData _getFacilityIcon(String facility) {
    final f = facility.toLowerCase();
    if (f.contains('ac') || f.contains('conditioner')) return Icons.ac_unit;
    if (f.contains('wifi') || f.contains('internet')) return Icons.wifi;
    if (f.contains('bath') || f.contains('washroom')) return Icons.bathtub_outlined;
    if (f.contains('bed')) return Icons.single_bed_outlined;
    if (f.contains('desk') || f.contains('table') || f.contains('chair')) return Icons.desk_outlined;
    if (f.contains('food') || f.contains('mess')) return Icons.restaurant;
    if (f.contains('cleaning') || f.contains('housekeeping')) return Icons.cleaning_services_outlined;
    if (f.contains('locker') || f.contains('wardrobe')) return Icons.lock_outlined;
    if (f.contains('laundry')) return Icons.local_laundry_service_outlined;
    return Icons.check_circle_outline;
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${room.roomNumber} Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Large Image Banner with Rounded Corners
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  room.imageUrl,
                  height: isDesktop ? 300 : 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: isDesktop ? 300 : 220,
                    color: Colors.blue.shade50,
                    child: const Center(
                      child: Icon(Icons.apartment, size: 70, color: AppTheme.primaryBlue),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Status Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Room ${room.roomNumber}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkNavyText,
                            ),
                          ),
                          Text(
                            '${room.block} • Floor ${room.floor}',
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppTheme.slateText,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          StatusBadge.forStatus(room.categoryName.toUpperCase()),
                          const SizedBox(width: 8),
                          StatusBadge.forStatus(
                            room.availableBeds > 0
                                ? '${room.availableBeds}/${room.totalBeds} BEDS FREE'
                                : 'FULL',
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 2. Room Overview Info Cards
                  const Text('Room Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _overviewTile(Icons.people_outline, 'Capacity', '${room.totalBeds} Beds (${room.totalBeds == 1 ? "Single Suite" : "Shared"})')),
                      const SizedBox(width: 10),
                      Expanded(child: _overviewTile(Icons.bed_outlined, 'Available', '${room.availableBeds} Free')),
                      const SizedBox(width: 10),
                      Expanded(child: _overviewTile(Icons.cleaning_services_outlined, 'Housekeeping', 'Daily Service')),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Description
                  const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                  const SizedBox(height: 6),
                  Text(
                    room.description,
                    style: const TextStyle(color: AppTheme.slateText, height: 1.5, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  // 3. Facilities & Amenities Chips
                  const Text('Facilities & Amenities', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: room.facilities.map((f) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.cardBorderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_getFacilityIcon(f), size: 16, color: AppTheme.primaryBlue),
                            const SizedBox(width: 6),
                            Text(f, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.darkNavyText)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // 4. Compact Booking Duration Package Selection (Height 75-90px)
                  const Text('Select Duration Package', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                  const SizedBox(height: 12),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      int crossAxisCount = width >= 900 ? 5 : (width >= 600 ? 3 : 2);

                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 80,
                        children: [
                          _compactPackageCard('1 Week', room.priceWeekly, BookingPackage.weekly),
                          _compactPackageCard('1 Month', room.priceMonthly, BookingPackage.monthly),
                          _compactPackageCard('3 Months', room.price3Months, BookingPackage.threeMonths),
                          _compactPackageCard('6 Months', room.price6Months > 0 ? room.price6Months : room.priceMonthly * 5.5, BookingPackage.sixMonths),
                          _compactPackageCard('12 Months', room.priceYearly > 0 ? room.priceYearly : room.priceMonthly * 10.5, BookingPackage.yearly),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // 5. Booking Dates Selector & Calculated Checkout Date
                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Booking Schedule', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _checkInDate,
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime.now().add(const Duration(days: 90)),
                                    );
                                    if (picked != null) setState(() => _checkInDate = picked);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.backgroundColor,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: AppTheme.cardBorderColor),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Check-in Date', style: TextStyle(fontSize: 11, color: AppTheme.slateText)),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_month, size: 16, color: AppTheme.primaryBlue),
                                            const SizedBox(width: 6),
                                            Text(_formatDate(_checkInDate), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.blue.shade100),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Expected Checkout', style: TextStyle(fontSize: 11, color: AppTheme.primaryBlue)),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(Icons.event_available, size: 16, color: AppTheme.primaryBlue),
                                          const SizedBox(width: 6),
                                          Text(_formatDate(_calculatedCheckOutDate), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryBlue)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 6. Payment Summary Card
                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Payment Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Package (${_getPackageName(_selectedPackage)}):', style: const TextStyle(color: AppTheme.slateText)),
                              Text('₹${_currentPackagePrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Maintenance & Utilities:', style: TextStyle(color: AppTheme.slateText)),
                              Text('Included (₹0)', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total Payable:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkNavyText)),
                              Text('₹${_currentPackagePrice.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.primaryBlue)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 7. Room Rules
                  const Text('Room Guidelines & Rules', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Text(
                      room.rules,
                      style: TextStyle(color: Colors.amber.shade900, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 8. Request Room Booking Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: (room.availableBeds > 0 && !_isSubmitting) ? _onPressRequestBooking : null,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : Text(
                              room.availableBeds > 0
                                  ? 'Request Room Booking (₹${_currentPackagePrice.toStringAsFixed(0)})'
                                  : 'Room Currently Full',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryBlue),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.slateText)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
        ],
      ),
    );
  }

  Widget _compactPackageCard(String title, double price, BookingPackage package) {
    final isSelected = _selectedPackage == package;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPackage = package;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.cardBorderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isSelected ? AppTheme.primaryBlue : AppTheme.darkNavyText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${price.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: isSelected ? AppTheme.primaryBlue : Colors.black87,
                  ),
                ),
              ],
            ),
            if (isSelected)
              const Icon(Icons.check_circle, size: 16, color: AppTheme.primaryBlue)
            else
              Icon(Icons.circle_outlined, size: 16, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}
