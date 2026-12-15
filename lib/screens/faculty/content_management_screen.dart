import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/announcement.dart';
import '../../models/campus_event.dart';
import '../../models/quiz_question.dart';
import '../../models/study_material.dart';
import '../../models/video_lecture.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';

class ContentManagementScreen extends StatefulWidget {
  const ContentManagementScreen({super.key});

  @override
  State<ContentManagementScreen> createState() =>
      _ContentManagementScreenState();
}

class _ContentManagementScreenState extends State<ContentManagementScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _service = FacultyService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _showPostAnnouncementDialog() async {
    final titleController = TextEditingController();
    final msgController = TextEditingController();
    String selectedTag = 'Academic';

    final shouldPost = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Post Announcement'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedTag,
                decoration: const InputDecoration(labelText: 'Tag'),
                items: const ['Academic', 'Exam', 'Event', 'General']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedTag = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: msgController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Message'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );

    if (shouldPost == true &&
        titleController.text.trim().isNotEmpty &&
        msgController.text.trim().isNotEmpty) {
      try {
        await _service.addAnnouncement(
          Announcement(
            id: '',
            title: titleController.text.trim(),
            message: msgController.text.trim(),
            tag: selectedTag,
            authorUid: 'faculty_portal',
            authorName: 'Faculty Member',
          ),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Announcement posted!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed: $e')),
          );
        }
      }
    }

    titleController.dispose();
    msgController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Content Management'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Notes'),
            Tab(text: 'Past Papers'),
            Tab(text: 'Videos'),
            Tab(text: 'Quizzes'),
            Tab(text: 'Events'),
            Tab(text: 'Notices'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showPostAnnouncementDialog,
        icon: const Icon(Icons.campaign_rounded),
        label: const Text('New Notice'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMaterialsTab(
            stream: _service.streamMaterials(),
            collection: AppConstants.materialsCollection,
            emptyLabel: 'No notes uploaded yet.',
          ),
          _buildMaterialsTab(
            stream: _service.streamPreviousPapers(),
            collection: AppConstants.previousPapersCollection,
            emptyLabel: 'No previous papers uploaded yet.',
          ),
          _buildVideosTab(),
          _buildQuizzesTab(),
          _buildEventsTab(),
          _buildAnnouncementsTab(),
        ],
      ),
    );
  }

  Widget _buildMaterialsTab({
    required Stream<List<StudyMaterial>> stream,
    required String collection,
    required String emptyLabel,
  }) {
    return StreamBuilder<List<StudyMaterial>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return Center(child: Text(emptyLabel));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf_rounded),
                title: Text(item.title),
                subtitle: Text('${item.subject} • ${item.unit} • ${item.fileName}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _service.deleteDocument(collection, item.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildVideosTab() {
    return StreamBuilder<List<VideoLecture>>(
      stream: _service.streamVideos(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const Center(child: Text('No video lectures published yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final video = items[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.play_circle_fill_rounded),
                title: Text(video.title),
                subtitle: Text('${video.subject} • ${video.unit} • ${video.durationLabel}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _service.deleteDocument(
                    AppConstants.videosCollection,
                    video.id,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildQuizzesTab() {
    return StreamBuilder<List<QuizQuestion>>(
      stream: _service.streamQuizzes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const Center(child: Text('No quiz questions created yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final q = items[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.quiz_rounded),
                title: Text(q.question),
                subtitle: Text('${q.subject} • ${q.unit}'),
                trailing: IconButton(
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

  Widget _buildEventsTab() {
    return StreamBuilder<List<CampusEvent>>(
      stream: _service.streamEvents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const Center(child: Text('No events created yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final event = items[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.event_rounded),
                title: Text(event.title),
                subtitle: Text(
                  '${event.category} • ${DateFormat('dd MMM yyyy').format(event.eventDate)}',
                ),
                trailing: IconButton(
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

  Widget _buildAnnouncementsTab() {
    return StreamBuilder<List<Announcement>>(
      stream: _service.streamAnnouncements(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data ?? const [];
        if (items.isEmpty) {
          return const Center(
            child: Text('No announcements yet. Tap "New Notice" to post one.'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.campaign_rounded),
                title: Text(item.title),
                subtitle: Text('${item.tag} • ${item.message}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _service.deleteDocument(
                    AppConstants.announcementsCollection,
                    item.id,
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
