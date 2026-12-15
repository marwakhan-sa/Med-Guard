import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets.dart';
import 'add_medication_screen.dart';
import 'medication_detail_screen.dart';
import 'results_screen.dart';
import 'scan_screen.dart';

// Main list screen: ListView.builder of MedicationCard + add / edit / delete.
class CheckerScreen extends StatefulWidget {
  const CheckerScreen({super.key});

  @override
  State<CheckerScreen> createState() => _CheckerScreenState();
}

class _CheckerScreenState extends State<CheckerScreen> {
  List<Medication> meds = List.from(sampleMeds);

  String tagFor(int index) => 'med-$index-${meds[index].name}';

  void showMessage(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  // Open the Add form and wait for the new object it returns.
  Future<void> addMedicine() async {
    final result = await Navigator.push<Medication>(
      context,
      MaterialPageRoute(builder: (context) => const AddMedicationScreen()),
    );
    if (!mounted || result == null) return;
    setState(() {
      meds.add(result);
    });
    showMessage('${result.name} added');
  }

  Future<void> openScan() async {
    final result = await Navigator.push<List<Medication>>(
      context,
      MaterialPageRoute(builder: (context) => const ScanScreen()),
    );
    if (!mounted || result == null) return;
    setState(() {
      meds.addAll(result);
    });
    showMessage('${result.length} medicines added from scan');
  }

  // Send the selected object forward; the detail screen may send back
  // an edited Medication or the word 'delete'.
  Future<void> openDetail(int index) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(
        builder: (context) => MedicationDetailScreen(
          medication: meds[index],
          heroTag: tagFor(index),
        ),
      ),
    );
    if (!mounted || result == null) return;

    if (result is Medication) {
      setState(() {
        meds[index] = result;
      });
      showMessage('${result.name} updated');
    } else if (result == 'delete') {
      removeMedicine(index);
    }
  }

  void removeMedicine(int index) {
    final removed = meds[index];
    setState(() {
      meds.removeAt(index);
    });
    showMessage(
      '${removed.name} removed',
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () {
          setState(() {
            meds.insert(index.clamp(0, meds.length).toInt(), removed);
          });
        },
      ),
    );
  }

  void checkInteractions() {
    if (meds.length < 2) {
      showMessage('Add at least two medicines');
      return;
    }
    final record = analyze(meds);
    history.insert(0, record); // saved in memory for the History screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResultsScreen(record: record)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication Checker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_camera),
            tooltip: 'Scan label',
            onPressed: openScan,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: addMedicine,
        tooltip: 'Add medicine',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: checkInteractions,
            child: const Text('Check Interactions'),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text(
              'YOUR MEDICATIONS (${meds.length})',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: meds.isEmpty
                ? const Center(child: Text('No medicines yet. Tap + to add one.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                    itemCount: meds.length,
                    itemBuilder: (context, index) {
                      return MedicationCard(
                        medication: meds[index],
                        heroTag: tagFor(index),
                        onTap: () => openDetail(index),
                        onRemove: () => removeMedicine(index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
