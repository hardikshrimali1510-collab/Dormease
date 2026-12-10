import 'package:flutter/material.dart';
import '../../models/room_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/status_badge.dart';

class AdminRoomsScreen extends StatefulWidget {
  const AdminRoomsScreen({super.key});

  @override
  State<AdminRoomsScreen> createState() => _AdminRoomsScreenState();
}

class _AdminRoomsScreenState extends State<AdminRoomsScreen> {
  String _searchQuery = '';
  String? _selectedBlock;
  RoomCategory? _selectedCategory;

  void _showAddEditRoomModal(BuildContext context, [RoomModel? existingRoom]) {
    final roomNoController = TextEditingController(text: existingRoom?.roomNumber ?? '');
    final blockController = TextEditingController(text: existingRoom?.block ?? 'Block A');
    final floorController = TextEditingController(text: existingRoom?.floor.toString() ?? '1');
    final totalBedsController = TextEditingController(text: existingRoom?.totalBeds.toString() ?? '2');
    final monthlyPriceController = TextEditingController(text: existingRoom?.priceMonthly.toString() ?? '5000');
    RoomCategory category = existingRoom?.category ?? RoomCategory.standard;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(existingRoom == null ? 'Add New Room' : 'Edit Room ${existingRoom.roomNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                TextFormField(controller: roomNoController, decoration: const InputDecoration(labelText: 'Room Number *')),
                const SizedBox(height: 12),
                TextFormField(controller: blockController, decoration: const InputDecoration(labelText: 'Block Name *')),
                const SizedBox(height: 12),

                DropdownButtonFormField<RoomCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: RoomCategory.standard, child: Text('Standard')),
                    DropdownMenuItem(value: RoomCategory.deluxe, child: Text('Deluxe')),
                    DropdownMenuItem(value: RoomCategory.premium, child: Text('Premium / Executive')),
                  ],
                  onChanged: (val) { if (val != null) category = val; },
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(child: TextFormField(controller: totalBedsController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Beds'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextFormField(controller: monthlyPriceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly Price (₹)'))),
                  ],
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () async {
                    if (roomNoController.text.trim().isNotEmpty) {
                      final service = DormService();
                      final totalBeds = int.tryParse(totalBedsController.text) ?? 2;
                      final monthlyPrice = double.tryParse(monthlyPriceController.text) ?? 5000;

                      try {
                        if (existingRoom == null) {
                          await service.addRoom(
                            RoomModel(
                              id: 'rm_${DateTime.now().millisecondsSinceEpoch}',
                              roomNumber: roomNoController.text.trim(),
                              block: blockController.text.trim(),
                              floor: int.tryParse(floorController.text) ?? 1,
                              category: category,
                              totalBeds: totalBeds,
                              occupiedBeds: 0,
                              priceHourly6: monthlyPrice * 0.05,
                              priceHourly12: monthlyPrice * 0.08,
                              priceHourly24: monthlyPrice * 0.12,
                              priceMonthly: monthlyPrice,
                              price6Months: monthlyPrice * 5.5,
                              priceYearly: monthlyPrice * 10.5,
                              facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom'],
                              description: 'Newly added room with comfortable setup.',
                              rules: 'Standard hostel decorum.',
                              imageUrl: 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?q=80&w=800',
                            ),
                          );
                        } else {
                          await service.updateRoom(
                            existingRoom.copyWith(
                              roomNumber: roomNoController.text.trim(),
                              block: blockController.text.trim(),
                              category: category,
                              totalBeds: totalBeds,
                              priceMonthly: monthlyPrice,
                            ),
                          );
                        }

                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(existingRoom == null ? 'Room created successfully in Firestore!' : 'Room updated successfully!'), backgroundColor: Colors.green),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error saving room: $e'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  child: Text(existingRoom == null ? 'Create Room' : 'Save Changes'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final filteredRooms = service.rooms.where((r) {
          final query = _searchQuery.toLowerCase();
          final matchesSearch = query.isEmpty || r.roomNumber.toLowerCase().contains(query) || r.block.toLowerCase().contains(query);
          final matchesBlock = _selectedBlock == null || r.block == _selectedBlock;
          final matchesCategory = _selectedCategory == null || r.category == _selectedCategory;
          return matchesSearch && matchesBlock && matchesCategory;
        }).toList();

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row & + Add Room Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Room Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                          label: const Text('Seed Demo Data'),
                          onPressed: () async {
                            try {
                              await service.seedAllDemoData();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Successfully seeded 60 rooms, 20 students & data to Firestore!'), backgroundColor: Colors.green),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Seeding error: $e'), backgroundColor: Colors.red),
                              );
                            }
                          },
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text('Add Room'),
                          onPressed: () => _showAddEditRoomModal(context),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search & Filter Controls Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Search rooms...',
                              prefixIcon: Icon(Icons.search, size: 20),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            onChanged: (val) => setState(() => _searchQuery = val.trim()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<String?>(
                          value: _selectedBlock,
                          hint: const Text('Block'),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('All Blocks')),
                            DropdownMenuItem(value: 'Block A', child: Text('Block A')),
                            DropdownMenuItem(value: 'Block B', child: Text('Block B')),
                            DropdownMenuItem(value: 'Block C', child: Text('Block C')),
                          ],
                          onChanged: (val) => setState(() => _selectedBlock = val),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Rooms Data Table
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width >= 900 ? MediaQuery.of(context).size.width - 280 : 800,
                        child: DataTable(
                          columnSpacing: 16,
                          columns: const [
                            DataColumn(label: Text('Room', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Block', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Total Beds', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Occupied', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Available', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Monthly Price', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: filteredRooms.map((rm) {
                            return DataRow(
                              cells: [
                                DataCell(Text('Room ${rm.roomNumber}', style: const TextStyle(fontWeight: FontWeight.bold))),
                                DataCell(Text(rm.block)),
                                DataCell(Text(rm.categoryName)),
                                DataCell(Text('${rm.totalBeds}')),
                                DataCell(Text('${rm.occupiedBeds}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                                DataCell(Text('${rm.availableBeds}', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                                DataCell(Text('₹${rm.priceMonthly.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
                                DataCell(StatusBadge.forStatus(rm.availableBeds > 0 ? 'AVAILABLE' : 'FULL')),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: AppTheme.primaryBlue, size: 18),
                                        onPressed: () => _showAddEditRoomModal(context, rm),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                        onPressed: () async {
                                          final confirm = await ConfirmationDialog.show(
                                            context,
                                            title: 'Delete Room',
                                            message: 'Are you sure you want to delete Room ${rm.roomNumber}?',
                                          );
                                          if (confirm == true) {
                                            try {
                                              await service.deleteRoom(rm.id);
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Room deleted successfully.'), backgroundColor: Colors.green),
                                              );
                                            } catch (e) {
                                              if (!context.mounted) return;
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text('Error deleting room: $e'), backgroundColor: Colors.red),
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
