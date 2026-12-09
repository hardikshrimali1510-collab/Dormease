import 'package:flutter/material.dart';
import '../../models/mess_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class AdminMessScreen extends StatefulWidget {
  const AdminMessScreen({super.key});

  @override
  State<AdminMessScreen> createState() => _AdminMessScreenState();
}

class _AdminMessScreenState extends State<AdminMessScreen> {
  String _selectedDay = 'Monday';

  @override
  void initState() {
    super.initState();
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    _selectedDay = days[DateTime.now().weekday - 1];
  }

  void _showEditMealDialog(BuildContext context, String day, MealMenu currentMenu) {
    final bfController = TextEditingController(text: currentMenu.breakfast);
    final lunchController = TextEditingController(text: currentMenu.lunch);
    final dinnerController = TextEditingController(text: currentMenu.dinner);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.edit_outlined, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            Text('Edit Mess Menu: $day'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: bfController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Breakfast (7:00 AM - 9:15 AM)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: lunchController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Lunch (12:00 PM - 2:15 PM)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: dinnerController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Dinner (8:00 PM - 10:15 PM)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final updatedMenu = MealMenu(
                breakfast: bfController.text.trim(),
                lunch: lunchController.text.trim(),
                dinner: dinnerController.text.trim(),
              );

              final service = DormService();
              service.updateMessMenuForDay(day, updatedMenu);

              if (!context.mounted) return;
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Mess menu updated for $day!'), backgroundColor: Colors.green),
              );
            },
            child: const Text('Save Menu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final mess = service.messData;
        final selectedMenu = mess.getMenuForDay(_selectedDay);

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Mess Menu Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.edit, size: 18),
                      label: Text('Edit $_selectedDay Menu'),
                      onPressed: () => _showEditMealDialog(context, _selectedDay, selectedMenu),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Day Selector Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'].map((day) {
                      final isSelected = day == _selectedDay;
                      final isToday = day == ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][DateTime.now().weekday - 1];

                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(day + (isToday ? ' (Today)' : '')),
                          selected: isSelected,
                          selectedColor: AppTheme.primaryBlue,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppTheme.darkNavyText,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) => setState(() => _selectedDay = day),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Meal Cards for Selected Day
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Menu for $_selectedDay', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryBlue),
                              onPressed: () => _showEditMealDialog(context, _selectedDay, selectedMenu),
                            ),
                          ],
                        ),
                        const Divider(),
                        const SizedBox(height: 12),

                        _adminMealTile('Breakfast (07:00 AM - 09:15 AM)', selectedMenu.breakfast, Icons.wb_sunny_outlined, Colors.orange),
                        const Divider(height: 24),
                        _adminMealTile('Lunch (12:00 PM - 02:15 PM)', selectedMenu.lunch, Icons.wb_sunny, Colors.amber.shade800),
                        const Divider(height: 24),
                        _adminMealTile('Dinner (08:00 PM - 10:15 PM)', selectedMenu.dinner, Icons.nights_stay_outlined, Colors.indigo),
                      ],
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

  Widget _adminMealTile(String title, String items, IconData icon, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          radius: 20,
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
              const SizedBox(height: 4),
              Text(items, style: const TextStyle(fontSize: 14, color: AppTheme.darkNavyText, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
