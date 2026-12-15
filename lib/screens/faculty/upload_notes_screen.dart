import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/study_material.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class UploadNotesScreen extends StatefulWidget {
  const UploadNotesScreen({super.key});

  @override
  State<UploadNotesScreen> createState() => _UploadNotesScreenState();
}

class _UploadNotesScreenState extends State<UploadNotesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _facultyNameController = TextEditingController(text: 'Faculty Member');
  final _service = FacultyService();

  String _selectedSubject = AppConstants.subjects.first;
  String _selectedUnit = AppConstants.units.first;
  String? _selectedFileName;
  String? _selectedExtension;
  Uint8List? _selectedBytes;
  bool _isUploading = false;
  double _uploadProgress = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _facultyNameController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: AppConstants.materialFileExtensions,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not read file bytes. Try again.')),
      );
      return;
    }

    setState(() {
      _selectedFileName = file.name;
      _selectedExtension = file.extension ?? 'pdf';
      _selectedBytes = bytes;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBytes == null || _selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a PDF/PPT/DOCX/Image file.')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      final downloadUrl = await _service.uploadFileToStorage(
        bytes: _selectedBytes!,
        folder: 'materials/$_selectedSubject/$_selectedUnit',
        fileName: _selectedFileName!,
        extension: _selectedExtension ?? 'pdf',
        onProgress: (progress) {
          if (mounted) setState(() => _uploadProgress = progress);
        },
      );

      final material = StudyMaterial(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        subject: _selectedSubject,
        unit: _selectedUnit,
        fileUrl: downloadUrl,
        fileName: _selectedFileName!,
        fileType: (_selectedExtension ?? 'pdf').toLowerCase(),
        isPreviousPaper: false,
        uploadedByUid: 'faculty_portal',
        uploadedByName: _facultyNameController.text.trim(),
      );

      await _service.addStudyMaterial(material);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Study material uploaded successfully!')),
      );
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedFileName = null;
        _selectedExtension = null;
        _selectedBytes = null;
        _uploadProgress = 0;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Notes')),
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
                        'Upload Unit-Wise Study Material',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Files are stored in Firebase Storage and indexed in Cloud Firestore.',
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
                        onChanged: _isUploading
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
                        onChanged: _isUploading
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
                        enabled: !_isUploading,
                        validator: (v) =>
                            Validators.requiredField(v, fieldName: 'Title'),
                        decoration: const InputDecoration(
                          labelText: 'Material Title',
                          hintText: 'e.g., Normalization & Functional Dependencies',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        enabled: !_isUploading,
                        maxLines: 3,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Description',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Brief summary of topics covered',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _facultyNameController,
                        enabled: !_isUploading,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Faculty Name',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Uploaded By',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: _isUploading ? null : _pickFile,
                        icon: const Icon(Icons.attach_file_rounded),
                        label: Text(
                          _selectedFileName ??
                              'Select File (PDF, PPT, DOCX, PNG/JPG)',
                        ),
                      ),
                      if (_selectedBytes != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Selected: $_selectedFileName (${(_selectedBytes!.length / 1024).toStringAsFixed(1)} KB)',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                      if (_isUploading) ...[
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: _uploadProgress > 0 ? _uploadProgress : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Uploading... ${(_uploadProgress * 100).toStringAsFixed(0)}%',
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _isUploading ? null : _submit,
                        icon: const Icon(Icons.cloud_upload_rounded),
                        label: Text(
                          _isUploading ? 'Uploading...' : 'Upload Material',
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
