import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/announcement.dart';
import '../../routes/app_routes.dart';
import '../../utils/sample_data.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  void _showAnnouncementDetail(BuildContext context, Announcement item) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(item.tag)),
            const SizedBox(height: 10),
            Text(item.message),
            const SizedBox(height: 12),
            Text(
              'Posted by ${item.authorName} • ${DateFormat('dd MMM, hh:mm a').format(item.createdAt)}',
              style: Theme.of(ctx).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = [
      _DashboardCardItem(
        title: 'Study Materials',
        subtitle:
            '${CampusSampleData.studyMaterials.length} unit PDFs & ${CampusSampleData.previousPapers.length} past papers',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF2563EB),
        route: AppRoutes.studyMaterials,
      ),
      _DashboardCardItem(
        title: 'Video Lectures',
        subtitle:
            '${CampusSampleData.videoLectures.length} curated YouTube lectures',
        icon: Icons.play_circle_fill_rounded,
        color: const Color(0xFFDC2626),
        route: AppRoutes.videoLectures,
      ),
      _DashboardCardItem(
        title: 'Quiz Center',
        subtitle:
            '${CampusSampleData.quizQuestions.length} timed MCQs & leaderboard',
        icon: Icons.quiz_rounded,
        color: const Color(0xFF059669),
        route: AppRoutes.quizCenter,
      ),
      _DashboardCardItem(
        title: 'Campus Events',
        subtitle:
            '${CampusSampleData.events.length} workshops, hackathons & drives',
        icon: Icons.event_available_rounded,
        color: const Color(0xFF0891B2),
        route: AppRoutes.campusEvents,
      ),
      _DashboardCardItem(
        title: 'Announcements',
        subtitle:
            '${CampusSampleData.announcements.length} exam & campus notices',
        icon: Icons.campaign_rounded,
        color: const Color(0xFF7C3AED),
        route: AppRoutes.announcements,
      ),
      _DashboardCardItem(
        title: 'Smart Canteen',
        subtitle: 'Browse menu, add to cart & order food',
        icon: Icons.restaurant_menu_rounded,
        color: const Color(0xFFEA580C),
        route: AppRoutes.smartCanteen,
      ),
    ];

    final announcements = CampusSampleData.announcements;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Smart Campus'),
            Text(
              'Student Dashboard',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Smart Canteen',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.smartCanteen);
            },
            icon: const Icon(Icons.restaurant_rounded),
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
                  : 1.05;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF0D9488)],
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
                            Icons.school_rounded,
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
                                'Welcome to Smart Campus',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Access unit notes, past papers, video lectures, quizzes, campus events, and canteen ordering.',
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(
                    'Latest Announcements',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 124,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: announcements.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      return SizedBox(
                        width: 280,
                        child: Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _showAnnouncementDetail(context, item),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          item.tag,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSecondaryContainer,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item.authorName,
                                          textAlign: TextAlign.end,
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                  child: Text(
                    'Student Modules',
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
                    (context, index) {
                      final card = cards[index];
                      return _DashboardCard(card: card);
                    },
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

class _DashboardCardItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;

  const _DashboardCardItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
  });
}

class _DashboardCard extends StatelessWidget {
  final _DashboardCardItem card;

  const _DashboardCard({required this.card});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pushNamed(context, card.route),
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
                      color: card.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(card.icon, color: card.color, size: 26),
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
                card.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                card.subtitle,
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
