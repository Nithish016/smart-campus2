import 'package:material_ui/material_ui.dart';

import '../../models/video_lecture.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class UploadVideoScreen extends StatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _urlController = TextEditingController();
  final _durationController = TextEditingController(text: '25 mins');
  final _facultyController = TextEditingController(text: 'Faculty Member');
  final _service = FacultyService();

  String _selectedSubject = AppConstants.subjects.first;
  String _selectedUnit = AppConstants.units.first;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    _durationController.dispose();
    _facultyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final video = VideoLecture(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        subject: _selectedSubject,
        unit: _selectedUnit,
        youtubeUrl: _urlController.text.trim(),
        durationLabel: _durationController.text.trim(),
        uploadedByUid: 'faculty_portal',
        uploadedByName: _facultyController.text.trim(),
      );

      await _service.addVideoLecture(video);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video lecture published to Firestore!')),
      );
      _titleController.clear();
      _descriptionController.clear();
      _urlController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save video: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Video Lectures')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Publish YouTube Video Lecture',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Attach unit-wise YouTube links so students can stream and bookmark lectures.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 20),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedSubject,
                        decoration: const InputDecoration(
                          labelText: 'Subject',
                          prefixIcon: Icon(Icons.book_outlined),
                        ),
                        items: AppConstants.subjects
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: _isSaving
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _selectedSubject = val);
                                }
                              },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          prefixIcon: Icon(Icons.layers_outlined),
                        ),
                        items: AppConstants.units
                            .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                            .toList(),
                        onChanged: _isSaving
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _selectedUnit = val);
                                }
                              },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _titleController,
                        enabled: !_isSaving,
                        validator: (v) =>
                            Validators.requiredField(v, fieldName: 'Video Title'),
                        decoration: const InputDecoration(
                          labelText: 'Lecture Title',
                          hintText: 'e.g., B-Trees & Indexing Internals',
                          prefixIcon: Icon(Icons.video_library_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _urlController,
                        enabled: !_isSaving,
                        validator: Validators.url,
                        decoration: const InputDecoration(
                          labelText: 'YouTube URL',
                          hintText: 'https://www.youtube.com/watch?v=...',
                          prefixIcon: Icon(Icons.link_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _durationController,
                        enabled: !_isSaving,
                        validator: (v) =>
                            Validators.requiredField(v, fieldName: 'Duration'),
                        decoration: const InputDecoration(
                          labelText: 'Duration Label',
                          hintText: 'e.g., 25 mins',
                          prefixIcon: Icon(Icons.timer_outlined),
                        ),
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
                          labelText: 'Lecture Summary',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _facultyController,
                        enabled: !_isSaving,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Faculty Name',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Instructor Name',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _isSaving ? null : _submit,
                        icon: const Icon(Icons.publish_rounded),
                        label: Text(
                          _isSaving ? 'Publishing...' : 'Publish Video Link',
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
}
