import 'package:flutter/material.dart';
import '../../models/room_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/room_card.dart';
import 'booking_flow_screen.dart';
import 'room_details_screen.dart';

class RoomListingScreen extends StatefulWidget {
  const RoomListingScreen({super.key});

  @override
  State<RoomListingScreen> createState() => _RoomListingScreenState();
}

class _RoomListingScreenState extends State<RoomListingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  RoomCategory? _selectedCategory;
  bool _filterAC = false;
  bool _filterWiFi = false;
  bool _filterAttachedBathroom = false;
  bool _filterOnlyAvailable = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        var filteredRooms = service.rooms.where((r) {
          if (_searchQuery.isNotEmpty) {
            final query = _searchQuery.toLowerCase();
            final matchesNumber = r.roomNumber.toLowerCase().contains(query);
            final matchesBlock = r.block.toLowerCase().contains(query);
            final matchesCategory = r.categoryName.toLowerCase().contains(query);
            final matchesFacilities = r.facilities.any((f) => f.toLowerCase().contains(query));
            if (!matchesNumber && !matchesBlock && !matchesCategory && !matchesFacilities) {
              return false;
            }
          }
          if (_selectedCategory != null && r.category != _selectedCategory) {
            return false;
          }
          if (_filterOnlyAvailable && r.availableBeds <= 0) return false;
          if (_filterAC && !r.hasAC) return false;
          if (_filterWiFi && !r.hasWiFi) return false;
          if (_filterAttachedBathroom && !r.hasAttachedBathroom) return false;
          return true;
        }).toList();

        return Scaffold(
          body: Column(
            children: [
              // Search & Filter Header Panel
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: [
                    // Search Field
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search room number, block, or facility...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val.trim();
                        });
                      },
                    ),
                    const SizedBox(height: 10),

                    // Category Filter Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('All Categories'),
                            selected: _selectedCategory == null,
                            onSelected: (_) => setState(() => _selectedCategory = null),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Standard'),
                            selected: _selectedCategory == RoomCategory.standard,
                            onSelected: (_) => setState(() => _selectedCategory = RoomCategory.standard),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Deluxe'),
                            selected: _selectedCategory == RoomCategory.deluxe,
                            onSelected: (_) => setState(() => _selectedCategory = RoomCategory.deluxe),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: const Text('Premium / Executive'),
                            selected: _selectedCategory == RoomCategory.premium,
                            onSelected: (_) => setState(() => _selectedCategory = RoomCategory.premium),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Toggle Facility Filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Only Free Beds'),
                            selected: _filterOnlyAvailable,
                            onSelected: (val) => setState(() => _filterOnlyAvailable = val),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('AC Rooms'),
                            selected: _filterAC,
                            onSelected: (val) => setState(() => _filterAC = val),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('WiFi Included'),
                            selected: _filterWiFi,
                            onSelected: (val) => setState(() => _filterWiFi = val),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Attached Bath'),
                            selected: _filterAttachedBathroom,
                            onSelected: (val) => setState(() => _filterAttachedBathroom = val),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Responsive 3-Column Grid View
              Expanded(
                child: filteredRooms.isEmpty
                    ? const Center(
                        child: Text(
                          'No rooms match your search filters.',
                          style: TextStyle(color: AppTheme.slateText),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          int crossAxisCount = 3;
                          double childAspectRatio = 0.82;

                          if (width < 680) {
                            crossAxisCount = 1;
                            childAspectRatio = 0.95;
                          } else if (width < 1050) {
                            crossAxisCount = 2;
                            childAspectRatio = 0.85;
                          } else {
                            crossAxisCount = 3;
                            childAspectRatio = 0.82;
                          }

                          return GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: childAspectRatio,
                            ),
                            itemCount: filteredRooms.length,
                            itemBuilder: (context, index) {
                              final room = filteredRooms[index];
                              return RoomCard(
                                room: room,
                                onViewDetails: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => RoomDetailsScreen(room: room),
                                    ),
                                  );
                                },
                                onBookNow: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BookingFlowScreen(room: room),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
