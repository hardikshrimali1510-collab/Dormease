import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';

class AdminRulesScreen extends StatelessWidget {
  const AdminRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rules = DormService().rules;

    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rules.length,
        itemBuilder: (context, index) {
          final r = rules[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(r['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(r['desc']!),
              trailing: IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () {},
              ),
            ),
          );
        },
      ),
    );
  }
}
