import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/health_record_provider.dart';
import 'record_list_screen.dart';
import 'add_edit_record_screen.dart';
import '../../../auth/presentation/screens/login_screen.dart'; // back to login

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final summary = context.watch<HealthRecordProvider>().todaySummary();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HealthMate Dashboard',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          },
        ),
        backgroundColor: Colors.blue,
        elevation: 6,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSummaryCard(
              title: 'Steps Today',
              value: summary.steps.toString(),
              icon: Icons.directions_walk,
              color: Colors.blue.withValues(alpha: 0.15), // FIXED opacity
            ),
            const SizedBox(height: 12),

            _buildSummaryCard(
              title: 'Calories Today',
              value: summary.calories.toString(),
              icon: Icons.local_fire_department,
              color: Colors.red.withValues(alpha: 0.15), // FIXED opacity
            ),
            const SizedBox(height: 12),

            _buildSummaryCard(
              title: 'Water Today (ml)',
              value: summary.water.toString(),
              icon: Icons.water_drop,
              color: Colors.teal.withValues(alpha: 0.15), // FIXED opacity
            ),
            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RecordListScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'View Records',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddEditRecordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Add New Record',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: ListTile(
        leading: Icon(icon, size: 30, color: Colors.black87),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}
