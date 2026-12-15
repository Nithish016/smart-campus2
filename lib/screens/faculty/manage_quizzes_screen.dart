import 'package:material_ui/material_ui.dart';

import '../../models/quiz_question.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class ManageQuizzesScreen extends StatefulWidget {
  const ManageQuizzesScreen({super.key});

  @override
  State<ManageQuizzesScreen> createState() => _ManageQuizzesScreenState();
}

class _ManageQuizzesScreenState extends State<ManageQuizzesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _optionAController = TextEditingController();
  final _optionBController = TextEditingController();
  final _optionCController = TextEditingController();
  final _optionDController = TextEditingController();
  final _explanationController = TextEditingController();
  final _service = FacultyService();

  String _selectedSubject = AppConstants.subjects.first;
  String _selectedUnit = AppConstants.units.first;
  int _correctIndex = 0;
  bool _isSaving = false;

  @override
  void dispose() {
    _questionController.dispose();
    _optionAController.dispose();
    _optionBController.dispose();
    _optionCController.dispose();
    _optionDController.dispose();
    _explanationController.dispose();
    super.dispose();
  }

  Future<void> _addQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final question = QuizQuestion(
        id: '',
        subject: _selectedSubject,
        unit: _selectedUnit,
        question: _questionController.text.trim(),
        options: [
          _optionAController.text.trim(),
          _optionBController.text.trim(),
          _optionCController.text.trim(),
          _optionDController.text.trim(),
        ],
        correctOptionIndex: _correctIndex,
        explanation: _explanationController.text.trim(),
        createdByUid: 'faculty_portal',
        createdByName: 'Faculty Member',
      );

      await _service.addQuizQuestion(question);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz question added to Firestore!')),
      );
      _questionController.clear();
      _optionAController.clear();
      _optionBController.clear();
      _optionCController.clear();
      _optionDController.clear();
      _explanationController.clear();
      setState(() => _correctIndex = 0);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save question: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Quizzes')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final formCard = _buildQuestionForm();
          final listCard = _buildQuestionsList();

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
                'Published Questions',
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

  Widget _buildQuestionForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Create MCQ Question',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedSubject,
                      decoration: const InputDecoration(labelText: 'Subject'),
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
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedUnit,
                      decoration: const InputDecoration(labelText: 'Unit'),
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
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _questionController,
                enabled: !_isSaving,
                maxLines: 2,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Question'),
                decoration: const InputDecoration(
                  labelText: 'Question Prompt',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _optionAController,
                enabled: !_isSaving,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Option A'),
                decoration: const InputDecoration(labelText: 'Option A'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _optionBController,
                enabled: !_isSaving,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Option B'),
                decoration: const InputDecoration(labelText: 'Option B'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _optionCController,
                enabled: !_isSaving,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Option C'),
                decoration: const InputDecoration(labelText: 'Option C'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _optionDController,
                enabled: !_isSaving,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Option D'),
                decoration: const InputDecoration(labelText: 'Option D'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _correctIndex,
                decoration: const InputDecoration(labelText: 'Correct Option'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Option A')),
                  DropdownMenuItem(value: 1, child: Text('Option B')),
                  DropdownMenuItem(value: 2, child: Text('Option C')),
                  DropdownMenuItem(value: 3, child: Text('Option D')),
                ],
                onChanged: _isSaving
                    ? null
                    : (val) {
                        if (val != null) setState(() => _correctIndex = val);
                      },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _explanationController,
                enabled: !_isSaving,
                decoration: const InputDecoration(
                  labelText: 'Explanation (Optional)',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _isSaving ? null : _addQuestion,
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: Text(_isSaving ? 'Saving...' : 'Add Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionsList() {
    return StreamBuilder<List<QuizQuestion>>(
      stream: _service.streamQuizzes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final questions = snapshot.data ?? const [];
        if (questions.isEmpty) {
          return Card(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.quiz_outlined,
                      size: 52,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 10),
                    const Text('No quiz questions in Firestore yet.'),
                  ],
                ),
              ),
            ),
          );
        }

        return ListView.separated(
          itemCount: questions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final q = questions[index];
            return Card(
              child: ListTile(
                title: Text(
                  q.question,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${q.subject} • ${q.unit} • Ans: ${q.options.isNotEmpty ? q.options[q.correctOptionIndex] : "-"}',
                ),
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _service.deleteDocument(
                    AppConstants.quizzesCollection,
                    q.id,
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
