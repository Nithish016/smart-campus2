import 'package:material_ui/material_ui.dart';

import '../../routes/app_routes.dart';
import '../../utils/constants.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = [
      const _RoleCardData(
        title: 'Student',
        subtitle:
            'Access study notes, previous papers, video lectures, quizzes, events & smart canteen.',
        icon: Icons.school_rounded,
        color: Color(0xFF2563EB),
        roleKey: AppConstants.roleStudent,
        badge: 'Learning & Campus',
      ),
      const _RoleCardData(
        title: 'Faculty',
        subtitle:
            'Upload notes, question papers, video links, create quizzes & manage campus events.',
        icon: Icons.co_present_rounded,
        color: Color(0xFF7C3AED),
        roleKey: AppConstants.roleFaculty,
        badge: 'Academic Portal',
      ),
      const _RoleCardData(
        title: 'Canteen Management',
        subtitle:
            'Manage food menu items, track live orders, update order status & view sales.',
        icon: Icons.storefront_rounded,
        color: Color(0xFFEA580C),
        roleKey: AppConstants.roleCanteen,
        badge: 'Canteen Operations',
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF0D9488)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.apartment_rounded,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select your role to continue to your dashboard',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 28),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 760;
                      if (isWide) {
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (int i = 0; i < roles.length; i++) ...[
                                Expanded(child: _RoleCard(data: roles[i])),
                                if (i < roles.length - 1)
                                  const SizedBox(width: 16),
                              ],
                            ],
                          ),
                        );
                      }
                      return Column(
                        children: [
                          for (int i = 0; i < roles.length; i++) ...[
                            _RoleCard(data: roles[i]),
                            if (i < roles.length - 1)
                              const SizedBox(height: 14),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String roleKey;
  final String badge;

  const _RoleCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.roleKey,
    required this.badge,
  });
}

class _RoleCard extends StatelessWidget {
  final _RoleCardData data;

  const _RoleCard({required this.data});

  void _openLogin(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.login,
      arguments: data.roleKey,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openLogin(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: data.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(data.icon, color: data.color, size: 28),
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: data.color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        data.badge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: data.color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                data.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                data.subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () => _openLogin(context),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text('Continue as ${data.title}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
