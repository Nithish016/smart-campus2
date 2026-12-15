import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/study_material.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class UploadPreviousPapersScreen extends StatefulWidget {
  const UploadPreviousPapersScreen({super.key});

  @override
  State<UploadPreviousPapersScreen> createState() =>
      _UploadPreviousPapersScreenState();
}

class _UploadPreviousPapersScreenState
    extends State<UploadPreviousPapersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _yearController = TextEditingController(text: '2025');
  final _service = FacultyService();

  String _selectedSubject = AppConstants.subjects.first;
  String? _selectedFileName;
  Uint8List? _selectedBytes;
  bool _isUploading = false;
  double _uploadProgress = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not read PDF bytes.')),
      );
      return;
    }

    setState(() {
      _selectedFileName = file.name;
      _selectedBytes = bytes;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBytes == null || _selectedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a PDF question paper.')),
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
        folder: 'previous_papers/$_selectedSubject',
        fileName: _selectedFileName!,
        extension: 'pdf',
        onProgress: (progress) {
          if (mounted) setState(() => _uploadProgress = progress);
        },
      );

      final paper = StudyMaterial(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        subject: _selectedSubject,
        unit: 'Previous Paper',
        fileUrl: downloadUrl,
        fileName: _selectedFileName!,
        fileType: 'pdf',
        examYear: _yearController.text.trim(),
        isPreviousPaper: true,
        uploadedByUid: 'faculty_portal',
        uploadedByName: 'Examination Cell',
      );

      await _service.addPreviousPaper(paper);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Previous paper uploaded successfully!')),
      );
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedFileName = null;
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
      appBar: AppBar(title: const Text('Upload Previous Papers')),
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
                        'Upload Question Paper (PDF)',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Question papers are uploaded to Firebase Storage and saved in the previous_papers collection.',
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
                      TextFormField(
                        controller: _yearController,
                        enabled: !_isUploading,
                        keyboardType: TextInputType.number,
                        validator: (v) => Validators.requiredField(
                          v,
                          fieldName: 'Exam Year',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Exam Year',
                          hintText: 'e.g., 2025',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _titleController,
                        enabled: !_isUploading,
                        validator: (v) =>
                            Validators.requiredField(v, fieldName: 'Paper Title'),
                        decoration: const InputDecoration(
                          labelText: 'Paper Title',
                          hintText: 'e.g., DBMS End-Sem Question Paper (Nov 2025)',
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
                          labelText: 'Paper Details',
                          hintText: 'Semester, set code, or key topics',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: _isUploading ? null : _pickPdf,
                        icon: const Icon(Icons.picture_as_pdf_rounded),
                        label: Text(
                          _selectedFileName ?? 'Select Question Paper PDF',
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
                          'Uploading PDF... ${(_uploadProgress * 100).toStringAsFixed(0)}%',
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _isUploading ? null : _submit,
                        icon: const Icon(Icons.cloud_upload_rounded),
                        label: Text(
                          _isUploading ? 'Uploading...' : 'Publish Paper',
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
