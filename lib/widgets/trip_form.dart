import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';

/// Ouvre le formulaire de voyage dans une feuille en bas de l'écran.
Future<void> showTripForm(BuildContext context, Country country) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => TripForm(country: country),
  );
}

class TripForm extends StatefulWidget {
  final Country country;
  const TripForm({super.key, required this.country});

  @override
  State<TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<TripForm> {
  late final TextEditingController _destination;
  final _notes = TextEditingController();
  DateTimeRange? _range;
  String? _error;

  @override
  void initState() {
    super.initState();
    _destination = TextEditingController(text: widget.country.name);
  }

  @override
  void dispose() {
    _destination.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  void _save() {
    final destination = _destination.text.trim();
    if (destination.isEmpty || _range == null) {
      setState(() => _error = 'Enter a destination and choose dates.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    context.read<TripsProvider>().add(
          Trip(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            countryName: widget.country.name,
            destination: destination,
            startDate: _range!.start,
            endDate: _range!.end,
            notes: _notes.text.trim(),
          ),
        );
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Trip saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Plan a trip', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: _destination,
              decoration: const InputDecoration(
                labelText: 'Destination',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDates,
              icon: const Icon(Icons.date_range),
              label: Text(
                _range == null
                    ? 'Choose dates'
                    : '${Trip.formatDate(_range!.start)} → '
                        '${Trip.formatDate(_range!.end)}',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save trip')),
          ],
        ),
      ),
    );
  }
}
