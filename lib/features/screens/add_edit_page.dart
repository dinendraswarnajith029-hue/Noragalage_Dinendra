import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/health_record.dart';
import '../providers/health_provider.dart';

class AddEditPage extends StatefulWidget {
  final HealthRecord? editRecord;

  const AddEditPage({super.key, this.editRecord});

  @override
  State<AddEditPage> createState() => _AddEditPageState();
}

class _AddEditPageState extends State<AddEditPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _dateController;
  final _stepsController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _waterController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Pre-fill with either existing record or default (today)
    final nowString = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _dateController = TextEditingController(
      text: widget.editRecord?.date ?? nowString,
    );

    _stepsController.text = widget.editRecord?.steps.toString() ?? '';
    _caloriesController.text = widget.editRecord?.calories.toString() ?? '';
    _waterController.text = widget.editRecord?.water.toString() ?? '';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_dateController.text) ?? DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    final isEditing = widget.editRecord != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Record' : 'Add Record'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                // ---------------- Date Picker ----------------
                TextFormField(
                  controller: _dateController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _pickDate,
                    ),
                  ),
                  validator: (value) =>
                      (value == null || value.isEmpty) ? 'Select date' : null,
                ),

                const SizedBox(height: 16),

                // ---------------- Steps ----------------
                TextFormField(
                  controller: _stepsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Steps',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter steps';
                    if (int.tryParse(value) == null)
                      return 'Enter a valid number';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // ---------------- Calories ----------------
                TextFormField(
                  controller: _caloriesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Calories (kcal)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Enter calories';
                    if (int.tryParse(value) == null)
                      return 'Enter a valid number';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // ---------------- Water ----------------
                TextFormField(
                  controller: _waterController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Water (ml)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Enter water intake';
                    if (int.tryParse(value) == null)
                      return 'Enter a valid number';
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // ---------------- Submit Button ----------------
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      final record = HealthRecord(
                        id: widget.editRecord?.id,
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

                      if (mounted) Navigator.pop(context);
                    },
                    child: Text(isEditing ? 'Update' : 'Add'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
