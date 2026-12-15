import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/video_lecture.dart';
import '../../utils/constants.dart';
import '../../utils/sample_data.dart';

class VideoLecturesScreen extends StatefulWidget {
  const VideoLecturesScreen({super.key});

  @override
  State<VideoLecturesScreen> createState() => _VideoLecturesScreenState();
}

class _VideoLecturesScreenState extends State<VideoLecturesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedSubject = 'All';
  bool _favoritesOnly = false;
  final Set<String> _favoriteVideoIds = {'vid_1', 'vid_6'};

  List<VideoLecture> get _filteredVideos {
    final query = _searchController.text.trim().toLowerCase();
    return CampusSampleData.videoLectures.where((video) {
      final matchesSubject =
          _selectedSubject == 'All' || video.subject == _selectedSubject;
      final matchesFav =
          !_favoritesOnly || _favoriteVideoIds.contains(video.id);
      final matchesQuery = query.isEmpty ||
          video.title.toLowerCase().contains(query) ||
          video.subject.toLowerCase().contains(query) ||
          video.unit.toLowerCase().contains(query);
      return matchesSubject && matchesFav && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openVideo(VideoLecture video) async {
    final uri = Uri.tryParse(video.youtubeUrl);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open ${video.title}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final videos = _filteredVideos;
    final subjects = ['All', ...AppConstants.subjects];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Lectures'),
        actions: [
          IconButton(
            tooltip: _favoritesOnly ? 'Show All Videos' : 'Show Favorites',
            onPressed: () {
              setState(() => _favoritesOnly = !_favoritesOnly);
            },
            icon: Icon(
              _favoritesOnly
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _favoritesOnly ? Colors.redAccent : null,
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
                hintText: 'Search video lectures...',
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
          Expanded(
            child: videos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.video_library_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No video lectures found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: videos.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final video = videos[index];
                      final color = AppConstants.subjectColor(video.subject);
                      final isFavorite = _favoriteVideoIds.contains(video.id);

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 72,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          color,
                                          color.withValues(alpha: 0.7),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.play_circle_fill_rounded,
                                      color: Colors.white,
                                      size: 34,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              '${video.subject} • ${video.unit}',
                                              style: TextStyle(
                                                color: color,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              video.durationLabel,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelSmall,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          video.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          video.description,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Text(
                                    'By ${video.uploadedByName}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .outline,
                                        ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: isFavorite
                                        ? 'Remove from Favorites'
                                        : 'Save to Favorites',
                                    onPressed: () {
                                      setState(() {
                                        if (isFavorite) {
                                          _favoriteVideoIds.remove(video.id);
                                        } else {
                                          _favoriteVideoIds.add(video.id);
                                        }
                                      });
                                    },
                                    icon: Icon(
                                      isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: isFavorite ? Colors.redAccent : null,
                                    ),
                                  ),
                                  FilledButton.icon(
                                    onPressed: () => _openVideo(video),
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: const Text('Watch'),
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
