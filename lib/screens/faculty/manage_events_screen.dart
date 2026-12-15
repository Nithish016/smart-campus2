import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/campus_event.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class ManageEventsScreen extends StatefulWidget {
  const ManageEventsScreen({super.key});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _venueController = TextEditingController();
  final _organizerController = TextEditingController(text: 'Department of CSE');
  final _seatsController = TextEditingController(text: '150');
  final _service = FacultyService();

  String _selectedCategory = AppConstants.eventCategories.first;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 5));
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    _organizerController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Future<void> _pickEventDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (!mounted) return;

    setState(() {
      _selectedDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? 10,
        pickedTime?.minute ?? 0,
      );
    });
  }

  Future<void> _createEvent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final event = CampusEvent(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        venue: _venueController.text.trim(),
        eventDate: _selectedDate,
        organizer: _organizerController.text.trim(),
        maxSeats: int.tryParse(_seatsController.text.trim()) ?? 150,
        createdByUid: 'faculty_portal',
      );

      await _service.addCampusEvent(event);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campus event published to Firestore!')),
      );
      _titleController.clear();
      _descriptionController.clear();
      _venueController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create event: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Events')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final formCard = _buildEventForm();
          final listCard = _buildEventsList();

          if (isWide) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: SingleChildScrollView(child: formCard)),
                  const SizedBox(width: 16),
                  Expanded(child: listCard),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              formCard,
              const SizedBox(height: 20),
              Text(
                'Scheduled Events',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              SizedBox(height: 360, child: listCard),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEventForm() {
    final dateText = DateFormat('EEE, dd MMM yyyy • hh:mm a').format(_selectedDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Create Campus Event',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: AppConstants.eventCategories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: _isSaving
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                enabled: !_isSaving,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Event Title'),
                decoration: const InputDecoration(
                  labelText: 'Event Title',
                  prefixIcon: Icon(Icons.event_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _venueController,
                enabled: !_isSaving,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Venue'),
                decoration: const InputDecoration(
                  labelText: 'Venue',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _organizerController,
                      enabled: !_isSaving,
                      validator: (v) => Validators.requiredField(
                        v,
                        fieldName: 'Organizer',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Organizer',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _seatsController,
                      enabled: !_isSaving,
                      keyboardType: TextInputType.number,
                      validator: (v) => Validators.nonNegativeInt(
                        v,
                        fieldName: 'Max Seats',
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Max Seats',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _pickEventDate,
                icon: const Icon(Icons.calendar_month_rounded),
                label: Text(dateText),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                enabled: !_isSaving,
                maxLines: 3,
                validator: (v) => Validators.requiredField(
                  v,
                  fieldName: 'Description',
                ),
                decoration: const InputDecoration(
                  labelText: 'Event Description',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _isSaving ? null : _createEvent,
                icon: const Icon(Icons.publish_rounded),
                label: Text(_isSaving ? 'Publishing...' : 'Publish Event'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventsList() {
    return StreamBuilder<List<CampusEvent>>(
      stream: _service.streamEvents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final events = snapshot.data ?? const [];
        if (events.isEmpty) {
          return Card(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_busy_rounded,
                      size: 52,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 10),
                    const Text('No events scheduled in Firestore yet.'),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          itemCount: events.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final event = events[index];
            return Card(
              child: ListTile(
                title: Text(
                  event.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${event.category} • ${event.venue} • ${DateFormat('dd MMM, hh:mm a').format(event.eventDate)}',
                ),
                trailing: IconButton(
                  tooltip: 'Delete Event',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _service.deleteDocument(
                    AppConstants.eventsCollection,
                    event.id,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
