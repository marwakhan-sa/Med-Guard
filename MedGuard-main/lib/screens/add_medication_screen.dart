import 'package:flutter/material.dart';
import '../data.dart';

// Add (or Edit) form. Returns the Medication with Navigator.pop(context, value).
class AddMedicationScreen extends StatefulWidget {
  final Medication? existing; // null = Add, not null = Edit

  const AddMedicationScreen({super.key, this.existing});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController dosageController;
  late final TextEditingController frequencyController;
  late final TextEditingController rxcuiController;

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final m = widget.existing;
    nameController = TextEditingController(text: m?.name ?? '');
    dosageController = TextEditingController(text: m?.dosage ?? '');
    frequencyController = TextEditingController(text: m?.frequency ?? '');
    rxcuiController = TextEditingController(
      text: (m == null || m.rxcui == 'N/A') ? '' : m.rxcui,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    frequencyController.dispose();
    rxcuiController.dispose();
    super.dispose();
  }

  // Required + only letters, digits, spaces or hyphens.
  String? validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Medicine name is required';
    if (v.length < 2) return 'Name must be at least 2 characters';
    if (!RegExp(r'^[A-Za-z][A-Za-z0-9 \-]*$').hasMatch(v)) {
      return 'Use letters, numbers, spaces or hyphens only';
    }
    return null;
  }

  // Required + format like "5 mg", "0.5 mg", "10 ml".
  String? validateDosage(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Dosage is required';
    final ok = RegExp(r'^\d+(\.\d+)?\s?(mg|mcg|g|ml|iu)$', caseSensitive: false)
        .hasMatch(v);
    if (!ok) return 'Use a format like 5 mg, 0.5 mg or 10 ml';
    return null;
  }

  String? validateFrequency(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Frequency is required';
    if (v.length < 3) return 'Enter something like "Once daily"';
    return null;
  }

  // Optional, but if given it must be a number between 1 and 99999999.
  String? validateRxcui(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final n = int.tryParse(v);
    if (n == null) return 'RxCUI must be a number';
    if (n < 1 || n > 99999999) return 'RxCUI must be between 1 and 99999999';
    return null;
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;

    final rx = rxcuiController.text.trim();
    final med = Medication(
      name: nameController.text.trim(),
      dosage: dosageController.text.trim(),
      frequency: frequencyController.text.trim(),
      rxcui: rx.isEmpty ? 'N/A' : rx,
    );
    // Send the new object back to the previous screen.
    Navigator.pop(context, med);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Medication' : 'Add Medication')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                validator: validateName,
                decoration: const InputDecoration(
                  labelText: 'Medicine name *',
                  hintText: 'e.g. Warfarin',
                  prefixIcon: Icon(Icons.medication),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: dosageController,
                validator: validateDosage,
                decoration: const InputDecoration(
                  labelText: 'Dosage *',
                  hintText: 'e.g. 5 mg',
                  prefixIcon: Icon(Icons.scale),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: frequencyController,
                validator: validateFrequency,
                decoration: const InputDecoration(
                  labelText: 'Frequency *',
                  hintText: 'e.g. Once daily',
                  prefixIcon: Icon(Icons.schedule),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: rxcuiController,
                keyboardType: TextInputType.number,
                validator: validateRxcui,
                decoration: const InputDecoration(
                  labelText: 'RxCUI (optional)',
                  hintText: 'e.g. 11289',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: save,
                icon: const Icon(Icons.check),
                label: Text(isEdit ? 'Save Changes' : 'Add Medication'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
