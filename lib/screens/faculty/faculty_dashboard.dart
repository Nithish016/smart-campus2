import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../services/faculty_service.dart';
import '../../utils/constants.dart';

class FacultyDashboard extends StatelessWidget {
  const FacultyDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FacultyService();

    final cards = [
      const _FacultyCardItem(
        title: 'Upload Notes',
        subtitle: 'Upload unit-wise PDF, PPT, DOCX & image notes',
        icon: Icons.menu_book_rounded,
        color: Color(0xFF2563EB),
        route: AppRoutes.uploadNotes,
      ),
      const _FacultyCardItem(
        title: 'Upload Previous Papers',
        subtitle: 'Publish subject & year-wise exam question papers',
        icon: Icons.description_rounded,
        color: Color(0xFF7C3AED),
        route: AppRoutes.uploadPreviousPapers,
      ),
      const _FacultyCardItem(
        title: 'Upload Video Lectures',
        subtitle: 'Share YouTube lecture links organized by unit',
        icon: Icons.video_call_rounded,
        color: Color(0xFFDC2626),
        route: AppRoutes.uploadVideos,
      ),
      const _FacultyCardItem(
        title: 'Manage Quizzes',
        subtitle: 'Create MCQ questions & review subject banks',
        icon: Icons.psychology_rounded,
        color: Color(0xFF059669),
        route: AppRoutes.manageQuizzes,
      ),
      const _FacultyCardItem(
        title: 'Manage Events',
        subtitle: 'Schedule workshops, hackathons & placement drives',
        icon: Icons.event_note_rounded,
        color: Color(0xFF0891B2),
        route: AppRoutes.manageEvents,
      ),
      const _FacultyCardItem(
        title: 'Content Management',
        subtitle: 'View, audit & delete uploaded materials and notices',
        icon: Icons.analytics_rounded,
        color: Color(0xFFEA580C),
        route: AppRoutes.contentManagement,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName),
            Text(
              'Faculty Portal',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Content Management',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.contentManagement);
            },
            icon: const Icon(Icons.folder_copy_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final crossAxisCount = width >= 960
              ? 3
              : width >= 600
                  ? 2
                  : 2;
          final childAspectRatio = width >= 960
              ? 1.45
              : width >= 600
                  ? 1.35
                  : 1.02;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF312E81), Color(0xFF1E40AF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white24,
                          child: Icon(
                            Icons.co_present_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Faculty Academic Workspace',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Upload unit PDFs to Firebase Storage, publish question banks, schedule campus events, and manage student content.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _LiveCountChip(
                        label: 'Notes',
                        icon: Icons.menu_book_outlined,
                        stream: service.streamMaterials().map((e) => e.length),
                      ),
                      _LiveCountChip(
                        label: 'Papers',
                        icon: Icons.description_outlined,
                        stream: service
                            .streamPreviousPapers()
                            .map((e) => e.length),
                      ),
                      _LiveCountChip(
                        label: 'Videos',
                        icon: Icons.play_circle_outline_rounded,
                        stream: service.streamVideos().map((e) => e.length),
                      ),
                      _LiveCountChip(
                        label: 'Quizzes',
                        icon: Icons.quiz_outlined,
                        stream: service.streamQuizzes().map((e) => e.length),
                      ),
                      _LiveCountChip(
                        label: 'Events',
                        icon: Icons.event_outlined,
                        stream: service.streamEvents().map((e) => e.length),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: Text(
                    'Faculty Tools',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: childAspectRatio,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _FacultyModuleCard(item: cards[index]),
                    childCount: cards.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LiveCountChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Stream<int> stream;

  const _LiveCountChip({
    required this.label,
    required this.icon,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: stream,
      initialData: 0,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return Chip(
          avatar: Icon(icon, size: 17),
          label: Text('$label: $count'),
        );
      },
    );
  }
}

class _FacultyCardItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  const _FacultyCardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class _FacultyModuleCard extends StatelessWidget {
  final _FacultyCardItem item;

  const _FacultyModuleCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pushNamed(context, item.route),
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
                      color: item.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(item.icon, color: item.color, size: 26),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
