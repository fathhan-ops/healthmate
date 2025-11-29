import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/health_record_model.dart';
import '../../state/health_record_provider.dart';

class AddEditRecordScreen extends StatefulWidget {
  final HealthRecord? record;

  const AddEditRecordScreen({super.key, this.record});

  @override
  State<AddEditRecordScreen> createState() => _AddEditRecordScreenState();
}

class _AddEditRecordScreenState extends State<AddEditRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _dateController;
  late TextEditingController _stepsController;
  late TextEditingController _caloriesController;
  late TextEditingController _waterController;

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(
      text:
          widget.record?.date ??
          DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    _stepsController = TextEditingController(
      text: widget.record?.steps.toString() ?? '',
    );
    _caloriesController = TextEditingController(
      text: widget.record?.calories.toString() ?? '',
    );
    _waterController = TextEditingController(
      text: widget.record?.water.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.record != null;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Record' : 'Add Record',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size.width > 500 ? 450 : double.infinity,
            ),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isEditing
                            ? 'Update your health entry'
                            : 'New health entry',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Fill in your daily stats to keep your HealthMate dashboard up to date.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Date
                      TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_month),
                          suffixIcon: Icon(Icons.date_range),
                        ),
                        onTap: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: now,
                            firstDate: DateTime(now.year - 1),
                            lastDate: DateTime(now.year + 1),
                          );
                          if (picked != null) {
                            _dateController.text = DateFormat(
                              'yyyy-MM-dd',
                            ).format(picked);
                          }
                        },
                      ),
                      const SizedBox(height: 12),

                      // Steps
                      TextFormField(
                        controller: _stepsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Steps',
                          prefixIcon: Icon(Icons.directions_walk),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter steps';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Steps must be a number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Calories
                      TextFormField(
                        controller: _caloriesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Calories',
                          prefixIcon: Icon(Icons.local_fire_department),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter calories';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Calories must be a number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Water
                      TextFormField(
                        controller: _waterController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Water (ml)',
                          prefixIcon: Icon(Icons.water_drop),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter water amount';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Water must be a number';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _save(isEditing),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isEditing ? 'Update Record' : 'Save Record',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save(bool isEditing) async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<HealthRecordProvider>();

    final record = HealthRecord(
      id: widget.record?.id,
      date: _dateController.text,
      steps: int.parse(_stepsController.text),
      calories: int.parse(_caloriesController.text),
      water: int.parse(_waterController.text),
    );

    if (isEditing) {
      await provider.updateRecord(record);
    } else {
      await provider.addRecord(record);
    }

    if (!mounted) return;

    Navigator.pop(context);
  }
}
