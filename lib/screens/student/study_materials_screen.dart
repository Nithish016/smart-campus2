import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/study_material.dart';
import '../../utils/constants.dart';
import '../../utils/sample_data.dart';

class StudyMaterialsScreen extends StatefulWidget {
  const StudyMaterialsScreen({super.key});

  @override
  State<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends State<StudyMaterialsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedSubject = 'All';
  String _selectedUnit = 'All';
  bool _bookmarkedOnly = false;
  final Set<String> _bookmarkedIds = {'mat_1'};

  List<StudyMaterial> get _filteredMaterials {
    final query = _searchController.text.trim().toLowerCase();
    return CampusSampleData.studyMaterials.where((material) {
      final matchesSubject =
          _selectedSubject == 'All' || material.subject == _selectedSubject;
      final matchesUnit =
          _selectedUnit == 'All' || material.unit == _selectedUnit;
      final matchesBookmark =
          !_bookmarkedOnly || _bookmarkedIds.contains(material.id);
      final matchesQuery = query.isEmpty ||
          material.title.toLowerCase().contains(query) ||
          material.description.toLowerCase().contains(query) ||
          material.subject.toLowerCase().contains(query) ||
          material.unit.toLowerCase().contains(query);
      return matchesSubject && matchesUnit && matchesBookmark && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openMaterialUrl(StudyMaterial material) async {
    final uri = Uri.tryParse(material.fileUrl);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${material.fileName}')),
      );
    }
  }

  void _showMaterialDetails(StudyMaterial material) {
    final subjectColor = AppConstants.subjectColor(material.subject);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: subjectColor.withValues(alpha: 0.14),
                    child: Icon(
                      AppConstants.subjectIcon(material.subject),
                      color: subjectColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${material.subject} • ${material.unit}',
                          style: TextStyle(
                            color: subjectColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          material.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                material.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                    label: Text(material.fileName),
                  ),
                  Chip(
                    avatar: const Icon(Icons.person_outline_rounded, size: 18),
                    label: Text(material.uploadedByName),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        setState(() {
                          if (_bookmarkedIds.contains(material.id)) {
                            _bookmarkedIds.remove(material.id);
                          } else {
                            _bookmarkedIds.add(material.id);
                          }
                        });
                      },
                      icon: Icon(
                        _bookmarkedIds.contains(material.id)
                            ? Icons.bookmark_remove_rounded
                            : Icons.bookmark_add_outlined,
                      ),
                      label: Text(
                        _bookmarkedIds.contains(material.id)
                            ? 'Remove Bookmark'
                            : 'Bookmark',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openMaterialUrl(material);
                      },
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('Open PDF'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final materials = _filteredMaterials;
    final subjects = ['All', ...AppConstants.subjects];
    final units = ['All', ...AppConstants.units];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Materials'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/previous-papers');
            },
            icon: const Icon(Icons.description_outlined),
            label: const Text('Past Papers'),
          ),
          IconButton(
            tooltip: _bookmarkedOnly ? 'Show All' : 'Show Bookmarked',
            onPressed: () {
              setState(() => _bookmarkedOnly = !_bookmarkedOnly);
            },
            icon: Icon(
              _bookmarkedOnly ? Icons.bookmark : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search notes by subject, unit, or topic...',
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
              itemCount: units.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final unit = units[index];
                return ChoiceChip(
                  selected: _selectedUnit == unit,
                  label: Text(unit),
                  onSelected: (_) {
                    setState(() => _selectedUnit = unit);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: materials.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No study materials found',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Try clearing filters or searching another unit.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: materials.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final material = materials[index];
                      final color = AppConstants.subjectColor(material.subject);
                      final isBookmarked = _bookmarkedIds.contains(material.id);

                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _showMaterialDetails(material),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    AppConstants.subjectIcon(material.subject),
                                    color: color,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: color.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              material.subject,
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .surfaceContainerHighest,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              material.unit,
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        material.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        material.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'By ${material.uploadedByName} • ${material.fileType.toUpperCase()}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .outline,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      tooltip: 'Bookmark',
                                      onPressed: () {
                                        setState(() {
                                          if (isBookmarked) {
                                            _bookmarkedIds.remove(material.id);
                                          } else {
                                            _bookmarkedIds.add(material.id);
                                          }
                                        });
                                      },
                                      icon: Icon(
                                        isBookmarked
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                        color: isBookmarked ? color : null,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Open PDF',
                                      onPressed: () => _openMaterialUrl(material),
                                      icon: const Icon(Icons.download_rounded),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
