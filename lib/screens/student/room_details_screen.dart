import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'booking_flow_screen.dart';

class RoomDetailsScreen extends StatefulWidget {
  final RoomModel room;

  const RoomDetailsScreen({super.key, required this.room});

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen> {
  BookingPackage _selectedPackage = BookingPackage.monthly;

  double get _currentPackagePrice {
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

  @override
  Widget build(BuildContext context) {
    final room = widget.room;

    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${room.roomNumber} Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Image Banner
            Image.network(
              room.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 220,
                color: Colors.blue.shade100,
                child: const Icon(Icons.apartment, size: 80, color: AppTheme.primaryBlue),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                              fontSize: 16,
                              color: AppTheme.slateText,
                            ),
                          ),
                        ],
                      ),
                      StatusBadge.forStatus(
                        room.availableBeds > 0
                            ? '${room.availableBeds}/${room.totalBeds} BEDS FREE'
                            : 'FULL',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Category & Description
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star, color: AppTheme.primaryBlue),
                        const SizedBox(width: 8),
                        Text(
                          'Category: ${room.categoryName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    room.description,
                    style: const TextStyle(color: AppTheme.slateText, height: 1.4),
                  ),
                  const SizedBox(height: 20),

                  // Facilities List
                  const Text(
                    'Facilities & Amenities',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: room.facilities.map((f) {
                      return Chip(
                        avatar: const Icon(Icons.check_circle, size: 16, color: Colors.green),
                        label: Text(f),
                        backgroundColor: Colors.white,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Pricing Packages Grid (Compact 2-Column Layout)
                  const Text(
                    'Select Duration Package',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: 125,
                    children: [
                      _packageCard('6 Hours', room.priceHourly6, BookingPackage.hourly6, Icons.access_time_rounded),
                      _packageCard('12 Hours', room.priceHourly12, BookingPackage.hourly12, Icons.access_time_rounded),
                      _packageCard('24 Hours', room.priceHourly24, BookingPackage.hourly24, Icons.access_time_rounded),
                      _packageCard('1 Month', room.priceMonthly, BookingPackage.monthly, Icons.calendar_today_rounded),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Rules & Guidelines
                  const Text(
                    'Room Rules',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Text(
                      room.rules,
                      style: TextStyle(color: Colors.amber.shade900),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: room.availableBeds > 0
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookingFlowScreen(
                                    room: room,
                                    initialPackage: _selectedPackage,
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: Text(
                        room.availableBeds > 0
                            ? 'Book This Room (₹${_currentPackagePrice.toStringAsFixed(0)})'
                            : 'Room Currently Full',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _packageCard(String title, double price, BookingPackage package, IconData icon) {
    final isSelected = _selectedPackage == package;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPackage = package;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.cardBorderColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.06 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppTheme.primaryBlue : AppTheme.slateText,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isSelected ? AppTheme.primaryBlue : AppTheme.darkNavyText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '₹${price.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: isSelected ? AppTheme.primaryBlue : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
