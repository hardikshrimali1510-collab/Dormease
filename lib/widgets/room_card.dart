import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class RoomCard extends StatelessWidget {
  final RoomModel room;
  final VoidCallback onViewDetails;
  final VoidCallback onBookNow;

  const RoomCard({
    super.key,
    required this.room,
    required this.onViewDetails,
    required this.onBookNow,
  });

  Color _getCategoryColor(RoomCategory category) {
    switch (category) {
      case RoomCategory.standard:
        return Colors.teal;
      case RoomCategory.deluxe:
        return AppTheme.primaryBlue;
      case RoomCategory.premium:
        return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catColor = _getCategoryColor(room.category);

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Image preview header (Height 180px)
          Stack(
            children: [
              Image.network(
                room.imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 180,
                  color: Colors.blue.shade50,
                  child: const Center(
                    child: Icon(Icons.bed, size: 50, color: AppTheme.primaryBlue),
                  ),
                ),
              ),
              // Category Chip (Top-Left)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: catColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: Text(
                    room.categoryName.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              // Available Beds Badge (Top-Right)
              Positioned(
                top: 12,
                right: 12,
                child: StatusBadge.forStatus(
                  room.status == RoomStatus.full
                      ? 'FULL'
                      : '${room.availableBeds}/${room.totalBeds} BEDS FREE',
                ),
              ),
            ],
          ),

          // 2. Card Content Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Room Title & Block
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Room ${room.roomNumber}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkNavyText,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              room.block,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.slateText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Room Description
                      Text(
                        room.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.slateText,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Facilities Chips
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: room.facilities.take(4).map((f) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey.shade300, width: 0.5),
                            ),
                            child: Text(
                              f,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.slateText,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),

                  // Price & Action Buttons
                  Column(
                    children: [
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Starting From',
                                style: TextStyle(fontSize: 10, color: AppTheme.slateText),
                              ),
                              Text(
                                '₹${room.priceMonthly.toStringAsFixed(0)}/mo',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              OutlinedButton(
                                onPressed: onViewDetails,
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  minimumSize: const Size(60, 32),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text('Details', style: TextStyle(fontSize: 12)),
                              ),
                              const SizedBox(width: 6),
                              ElevatedButton(
                                onPressed: room.availableBeds > 0 ? onBookNow : null,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  minimumSize: const Size(65, 32),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  room.availableBeds > 0 ? 'Book' : 'Full',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
