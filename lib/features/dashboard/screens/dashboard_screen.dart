import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/assignment_model.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/schedule_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/attendance_progress_tile.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../assignments/data/assignments_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/data/courses_repository.dart';
import '../../profile/data/profile_repository.dart';
import '../../schedule/data/schedule_repository.dart';
import '../../updates/data/updates_repository.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profileAsync = ref.watch(profileProvider);
    final coursesAsync = ref.watch(coursesProvider);
    final scheduleAsync = ref.watch(scheduleProvider);
    final updatesAsync = ref.watch(teacherUpdatesProvider);
    final assignmentsAsync = ref.watch(assignmentsProvider);

    final profile = profileAsync.maybeWhen(
      data: (p) => p,
      orElse: () => authState.user,
    );

    if (profile == null) {
      return const LoadingView(message: 'Loading your dashboard...');
    }

    final courses = coursesAsync.maybeWhen(
      data: (c) => c,
      orElse: () => <Course>[],
    );
    final updates = updatesAsync.maybeWhen(
      data: (u) => u,
      orElse: () => <TeacherUpdate>[],
    );
    final assignments = assignmentsAsync.maybeWhen(
      data: (a) => a,
      orElse: () => <Assignment>[],
    );
    final today = DateTime.now().weekday;
    final todayClasses = scheduleAsync.maybeWhen(
      data: (slots) => slots.where((s) => s.dayOfWeek == today).toList(),
      orElse: () => <ScheduleSlot>[],
    );
    final avgAttendance = courses.isEmpty
        ? 0.0
        : courses.map((c) => c.attendancePercentage).reduce((a, b) => a + b) /
            courses.length;
    final pendingTasks = assignments
        .where((a) =>
            a.status == AssignmentStatus.pending ||
            a.status == AssignmentStatus.overdue)
        .length;

    final isLoadingData = coursesAsync.isLoading ||
        scheduleAsync.isLoading ||
        updatesAsync.isLoading ||
        assignmentsAsync.isLoading;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(profileProvider);
        ref.invalidate(coursesProvider);
        ref.invalidate(scheduleProvider);
        ref.invalidate(teacherUpdatesProvider);
        ref.invalidate(assignmentsProvider);
      },
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          _WelcomeHeader(profile: profile, avgAttendance: avgAttendance),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.menu_book_outlined,
                  label: 'Courses',
                  value: '${courses.length}',
                  color: AppColors.primary,
                  onTap: () => context.go('/courses'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatCard(
                  icon: Icons.assignment_outlined,
                  label: 'Tasks',
                  value: '$pendingTasks',
                  color: AppColors.accent,
                  onTap: () => context.go('/assignments'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatCard(
                  icon: Icons.event_outlined,
                  label: 'Today',
                  value: '${todayClasses.length}',
                  color: AppColors.secondary,
                  onTap: () => context.go('/schedule'),
                ),
              ),
            ],
          ),
          if (isLoadingData) ...[
            const SizedBox(height: 18),
            const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          _AttendanceCard(courses: courses),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Important Updates',
            subtitle: 'Announcements from your teachers',
            icon: Icons.campaign_outlined,
            iconColor: AppColors.accent,
            actionLabel: updates.length > 4 ? 'See all' : null,
            onAction: updates.length > 4 ? () {} : null,
          ),
          const SizedBox(height: 12),
          if (updatesAsync.hasError)
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: AppColors.error.withOpacity(0.8), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    'Could not load updates',
                    style: TextStyle(color: AppColors.error.withOpacity(0.9)),
                  ),
                ],
              ),
            )
          else if (updates.isEmpty)
            AppCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_none_outlined,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'No new announcements',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            ...updates.take(4).map(
                  (update) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _UpdateTile(update: update),
                  ),
                ),
          const SizedBox(height: 24),
          SectionHeader(
            title: "Today's Schedule",
            subtitle: DateFormat('EEEE, MMMM d').format(DateTime.now()),
            icon: Icons.schedule_outlined,
            actionLabel: 'Full schedule',
            onAction: () => context.go('/schedule'),
          ),
          const SizedBox(height: 12),
          if (todayClasses.isEmpty)
            AppCard(
              accentColor: AppColors.secondary,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.wb_sunny_outlined,
                      color: AppColors.secondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No classes today',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Enjoy your free time!',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            ...todayClasses.map(
              (slot) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ScheduleTile(slot: slot),
              ),
            ),
        ],
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({
    required this.profile,
    required this.avgAttendance,
  });

  final StudentProfile profile;
  final double avgAttendance;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
            ),
            child: CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white.withOpacity(0.15),
              child: Text(
                profile.name.isNotEmpty ? profile.name[0].toUpperCase() : 'S',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${profile.semester} · ${profile.department}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.18)),
            ),
            child: Column(
              children: [
                Text(
                  '${avgAttendance.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Attendance',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.courses});

  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.cardShadow(),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Subject Attendance',
            subtitle: 'Tap a subject for full details',
            icon: Icons.fact_check_outlined,
            actionLabel: 'All courses',
            onAction: () => context.go('/courses'),
          ),
          const SizedBox(height: 14),
          if (courses.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: Text(
                'No subjects enrolled',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...courses.asMap().entries.map((entry) {
              final i = entry.key;
              final course = entry.value;
              return AttendanceProgressTile(
                course: course,
                isLast: i == courses.length - 1,
                onTap: () => context.push('/courses/${course.id}'),
              );
            }),
        ],
      ),
    );
  }
}

class _UpdateTile extends StatelessWidget {
  const _UpdateTile({required this.update});

  final TeacherUpdate update;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      accentColor: AppColors.accent,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.accent.withOpacity(0.15)),
                ),
                child: Text(
                  update.courseCode,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('MMM d').format(update.postedAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            update.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            update.message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 13,
                color: AppColors.primary.withOpacity(0.7),
              ),
              const SizedBox(width: 4),
              Text(
                update.teacherName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({required this.slot});

  final ScheduleSlot slot;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push('/courses/${slot.courseId}'),
      accentColor: AppColors.primary,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slot.startTime,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Container(width: 14, height: 1, color: AppColors.divider),
                ),
                Text(
                  slot.endTime,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  slot.courseCode,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  slot.courseName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      slot.room,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
