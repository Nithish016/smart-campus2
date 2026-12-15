import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../../models/quiz_question.dart';
import '../../models/quiz_result.dart';
import '../../utils/constants.dart';
import '../../utils/sample_data.dart';

class QuizCenterScreen extends StatefulWidget {
  const QuizCenterScreen({super.key});

  @override
  State<QuizCenterScreen> createState() => _QuizCenterScreenState();
}

class _QuizCenterScreenState extends State<QuizCenterScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final List<QuizResult> _leaderboard =
      List<QuizResult>.from(CampusSampleData.initialLeaderboard);

  String _selectedSubject = 'All';
  bool _quizStarted = false;
  bool _quizFinished = false;
  List<QuizQuestion> _activeQuestions = [];
  int _currentIndex = 0;
  final Map<int, int> _selectedAnswers = {};
  Timer? _timer;
  int _remainingSeconds = 0;
  int _totalQuizSeconds = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _startQuiz(String subject) {
    final questions = CampusSampleData.quizQuestions
        .where((q) => subject == 'All' || q.subject == subject)
        .toList();
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No questions available for $subject yet.')),
      );
      return;
    }

    _timer?.cancel();
    final duration = questions.length * 30;
    setState(() {
      _selectedSubject = subject;
      _activeQuestions = questions;
      _currentIndex = 0;
      _selectedAnswers.clear();
      _quizStarted = true;
      _quizFinished = false;
      _totalQuizSeconds = duration;
      _remainingSeconds = duration;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        _submitQuiz();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _submitQuiz() {
    _timer?.cancel();
    int score = 0;
    for (int i = 0; i < _activeQuestions.length; i++) {
      if (_selectedAnswers[i] == _activeQuestions[i].correctOptionIndex) {
        score++;
      }
    }
    final timeTaken = (_totalQuizSeconds - _remainingSeconds).clamp(1, _totalQuizSeconds);
    final result = QuizResult(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}',
      studentUid: 'student_demo',
      studentName: 'You (Student)',
      subject: _selectedSubject,
      unit: 'All Units',
      score: score,
      totalQuestions: _activeQuestions.length,
      timeTakenSeconds: timeTaken,
    );

    setState(() {
      _quizFinished = true;
      _leaderboard.insert(0, result);
      _leaderboard.sort((a, b) => b.percentage.compareTo(a.percentage));
    });
  }

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Center'),
        bottom: _quizStarted
            ? null
            : TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(icon: Icon(Icons.quiz_rounded), text: 'Take Quiz'),
                  Tab(
                    icon: Icon(Icons.emoji_events_rounded),
                    text: 'Leaderboard',
                  ),
                ],
              ),
      ),
      body: _quizStarted
          ? (_quizFinished ? _buildResultView() : _buildQuizRunner())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildSubjectSelection(),
                _buildLeaderboardView(),
              ],
            ),
    );
  }

  Widget _buildSubjectSelection() {
    final subjects = ['All', ...AppConstants.subjects];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(
                  Icons.psychology_rounded,
                  size: 40,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Timed MCQ Practice',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Select a subject to start an auto-scored quiz with instant explanations.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...subjects.map((subject) {
          final count = CampusSampleData.quizQuestions
              .where((q) => subject == 'All' || q.subject == subject)
              .length;
          final color = subject == 'All'
              ? Theme.of(context).colorScheme.primary
              : AppConstants.subjectColor(subject);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(
                    subject == 'All'
                        ? Icons.all_inclusive_rounded
                        : AppConstants.subjectIcon(subject),
                    color: color,
                  ),
                ),
                title: Text(
                  subject == 'All' ? 'Full Campus Mock Quiz' : subject,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('$count questions • ${count * 30}s timer'),
                trailing: FilledButton(
                  onPressed: () => _startQuiz(subject),
                  child: const Text('Start'),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuizRunner() {
    final question = _activeQuestions[_currentIndex];
    final selected = _selectedAnswers[_currentIndex];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Chip(
                label: Text(
                  'Q ${_currentIndex + 1} / ${_activeQuestions.length}',
                ),
              ),
              const SizedBox(width: 8),
              Chip(label: Text(question.subject)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _remainingSeconds <= 15
                      ? Theme.of(context).colorScheme.errorContainer
                      : Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      _formatDuration(_remainingSeconds),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _activeQuestions.length,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                question.question,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: question.options.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final isSelected = selected == idx;
                return Card(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                  child: ListTile(
                    onTap: () {
                      setState(() => _selectedAnswers[_currentIndex] = idx);
                    },
                    leading: CircleAvatar(
                      radius: 15,
                      backgroundColor: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                      child: Text(
                        String.fromCharCode(65 + idx),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : null,
                        ),
                      ),
                    ),
                    title: Text(question.options[idx]),
                  ),
                );
              },
            ),
          ),
          Row(
            children: [
              if (_currentIndex > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _currentIndex--),
                    child: const Text('Previous'),
                  ),
                ),
              if (_currentIndex > 0) const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (_currentIndex < _activeQuestions.length - 1) {
                      setState(() => _currentIndex++);
                    } else {
                      _submitQuiz();
                    }
                  },
                  child: Text(
                    _currentIndex < _activeQuestions.length - 1
                        ? 'Next'
                        : 'Submit Quiz',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    int score = 0;
    for (int i = 0; i < _activeQuestions.length; i++) {
      if (_selectedAnswers[i] == _activeQuestions[i].correctOptionIndex) {
        score++;
      }
    }
    final percentage = _activeQuestions.isEmpty
        ? 0
        : ((score / _activeQuestions.length) * 100).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.emoji_events_rounded, size: 52),
                const SizedBox(height: 8),
                Text(
                  'Quiz Completed!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Score: $score / ${_activeQuestions.length} ($percentage%)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _quizStarted = false;
                      _quizFinished = false;
                    });
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Back to Quiz Center'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Answer Review',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ...List.generate(_activeQuestions.length, (i) {
          final q = _activeQuestions[i];
          final chosen = _selectedAnswers[i];
          final isCorrect = chosen == q.correctOptionIndex;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCorrect
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: isCorrect ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Q${i + 1}. ${q.question}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Correct Answer: ${q.options[q.correctOptionIndex]}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (q.explanation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        q.explanation,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLeaderboardView() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _leaderboard.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final entry = _leaderboard[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: index == 0
                  ? Colors.amber
                  : Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                '#${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            title: Text(
              entry.studentName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${entry.subject} • ${entry.timeTakenSeconds}s',
            ),
            trailing: Text(
              '${entry.score}/${entry.totalQuestions} (${entry.percentage.round()}%)',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        );
      },
    );
  }
}
