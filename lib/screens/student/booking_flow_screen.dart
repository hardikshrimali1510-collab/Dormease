import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class BookingFlowScreen extends StatefulWidget {
  final RoomModel room;
  final BookingPackage initialPackage;

  const BookingFlowScreen({
    super.key,
    required this.room,
    this.initialPackage = BookingPackage.monthly,
  });

  @override
  State<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends State<BookingFlowScreen> {
  late BookingPackage _selectedPackage;
  DateTime _checkInDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _checkInTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void initState() {
    super.initState();
    _selectedPackage = widget.initialPackage;
  }

  double get _basePrice {
    switch (_selectedPackage) {
      case BookingPackage.hourly6:
        return widget.room.priceHourly6;
      case BookingPackage.hourly12:
        return widget.room.priceHourly12;
      case BookingPackage.hourly24:
        return widget.room.priceHourly24;
      case BookingPackage.monthly:
        return widget.room.priceMonthly;
      case BookingPackage.sixMonths:
        return widget.room.price6Months;
      case BookingPackage.yearly:
        return widget.room.priceYearly;
    }
  }

  String get _packageName {
    switch (_selectedPackage) {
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

  bool _isSubmitting = false;

  void _onPressSubmitBooking() {
    if (_isSubmitting) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Booking', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to submit this booking request?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Cancel - no Firestore write
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Dismiss confirmation dialog
              _executeConfirmAndSubmit(); // Proceed with Firestore write
            },
            child: const Text('Confirm & Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> _executeConfirmAndSubmit() async {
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
      totalAmount: _basePrice,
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
            Text('Booking Ref ID: ${newBooking.id}'),
            const SizedBox(height: 8),
            const Text(
              'Your booking request is now PENDING ADMIN APPROVAL. You will be notified once the Chief Warden approves your request.',
              style: TextStyle(color: AppTheme.slateText),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to listing
            },
            child: const Text('View My Bookings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = DormService().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Booking Request')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student & Room Summary Header Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Booking Overview',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Student Name:', style: TextStyle(color: AppTheme.slateText)),
                        Text(student?.name ?? 'Karan Sharma', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Room & Block:', style: TextStyle(color: AppTheme.slateText)),
                        Text('${widget.room.roomNumber} (${widget.room.block})', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Category:', style: TextStyle(color: AppTheme.slateText)),
                        Text(widget.room.categoryName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Select Duration Package dropdown
            const Text('Package Duration', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<BookingPackage>(
              initialValue: _selectedPackage,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.schedule)),
              items: [
                DropdownMenuItem(value: BookingPackage.hourly6, child: Text('6 Hours (₹${widget.room.priceHourly6})')),
                DropdownMenuItem(value: BookingPackage.hourly12, child: Text('12 Hours (₹${widget.room.priceHourly12})')),
                DropdownMenuItem(value: BookingPackage.hourly24, child: Text('24 Hours (₹${widget.room.priceHourly24})')),
                DropdownMenuItem(value: BookingPackage.monthly, child: Text('1 Month (₹${widget.room.priceMonthly})')),
                DropdownMenuItem(value: BookingPackage.sixMonths, child: Text('6 Months (₹${widget.room.price6Months})')),
                DropdownMenuItem(value: BookingPackage.yearly, child: Text('1 Year (₹${widget.room.priceYearly})')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedPackage = val);
              },
            ),
            const SizedBox(height: 20),

            // Date & Time Selector
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Check-in Date', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      InkWell(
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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.cardBorderColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_month, color: AppTheme.primaryBlue, size: 20),
                              const SizedBox(width: 8),
                              Text('${_checkInDate.day}/${_checkInDate.month}/${_checkInDate.year}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Check-in Time', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _checkInTime,
                          );
                          if (picked != null) setState(() => _checkInTime = picked);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.cardBorderColor),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time, color: AppTheme.primaryBlue, size: 20),
                              const SizedBox(width: 8),
                              Text(_checkInTime.format(context)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Price Breakdown Card
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Package ($_packageName):'),
                        Text('₹${_basePrice.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Maintenance & Amenities Charge:'),
                        Text('₹0.00 (Included)'),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Payable:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('₹${_basePrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.primaryBlue)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Submit Action Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _onPressSubmitBooking,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Text('Submit Booking Request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
