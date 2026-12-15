import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/study_material.dart';
import '../../utils/constants.dart';
import '../../utils/sample_data.dart';

class PreviousPapersScreen extends StatefulWidget {
  const PreviousPapersScreen({super.key});

  @override
  State<PreviousPapersScreen> createState() => _PreviousPapersScreenState();
}

class _PreviousPapersScreenState extends State<PreviousPapersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedSubject = 'All';
  String _selectedYear = 'All';

  List<StudyMaterial> get _filteredPapers {
    final query = _searchController.text.trim().toLowerCase();
    return CampusSampleData.previousPapers.where((paper) {
      final matchesSubject =
          _selectedSubject == 'All' || paper.subject == _selectedSubject;
      final matchesYear =
          _selectedYear == 'All' || paper.examYear == _selectedYear;
      final matchesQuery = query.isEmpty ||
          paper.title.toLowerCase().contains(query) ||
          paper.subject.toLowerCase().contains(query) ||
          (paper.examYear ?? '').toLowerCase().contains(query);
      return matchesSubject && matchesYear && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openPaper(StudyMaterial paper, {required bool isDownload}) async {
    final uri = Uri.tryParse(paper.fileUrl);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            launched
                ? '${isDownload ? "Downloading" : "Opening"} ${paper.fileName}'
                : 'Unable to open ${paper.fileName}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final papers = _filteredPapers;
    final subjects = ['All', ...AppConstants.subjects];
    final years = ['All', '2025', '2024', '2023'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Previous Year Papers'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search papers by subject or year...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: subjects.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return FilterChip(
                  selected: _selectedSubject == subject,
                  label: Text(subject),
                  onSelected: (_) {
                    setState(() => _selectedSubject = subject);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: years.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final year = years[index];
                return ChoiceChip(
                  selected: _selectedYear == year,
                  label: Text(year == 'All' ? 'All Years' : year),
                  onSelected: (_) {
                    setState(() => _selectedYear = year);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: papers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No question papers found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: papers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final paper = papers[index];
                      final color = AppConstants.subjectColor(paper.subject);

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.assignment_rounded,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              paper.subject,
                                              style: TextStyle(
                                                color: color,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12,
                                              ),
                                            ),
                                            if (paper.examYear != null) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primaryContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  paper.examYear!,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onPrimaryContainer,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          paper.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                paper.description,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _openPaper(paper, isDownload: false),
                                      icon: const Icon(Icons.visibility_rounded),
                                      label: const Text('View PDF'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          _openPaper(paper, isDownload: true),
                                      icon: const Icon(Icons.download_rounded),
                                      label: const Text('Download'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
