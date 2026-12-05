import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/data/models/portfolio/project.model.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/widgets/portfolio/project_card.dart';

enum ProjectCategoryFilter {
  all('All'),
  mobile('Mobile Apps'),
  packages('Packages & Tools'),
  web('Web & Platforms');

  final String label;
  const ProjectCategoryFilter(this.label);
}

/// Renders a responsive, content-driven grid of portfolio project cards with
/// filter tabs using width-based fluid Wrap layout.
/// Cache-optimized with AutomaticKeepAliveClientMixin.
class ProjectsSection extends StatefulWidget {
  final List<ProjectModel> projects;

  const ProjectsSection({super.key, required this.projects});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection>
    with AutomaticKeepAliveClientMixin {
  ProjectCategoryFilter _selectedFilter = ProjectCategoryFilter.all;

  @override
  bool get wantKeepAlive => true;

  bool _matchesFilter(ProjectModel project, ProjectCategoryFilter filter) {
    switch (filter) {
      case ProjectCategoryFilter.all:
        return true;
      case ProjectCategoryFilter.mobile:
        return project.id == '1' ||
            project.id == '2' ||
            project.id == '4' ||
            project.tags.any(
              (t) =>
                  t.toLowerCase().contains('mobile') ||
                  t.toLowerCase().contains('android') ||
                  t.toLowerCase().contains('ios') ||
                  t.toLowerCase().contains('playstore') ||
                  t.toLowerCase().contains('appstore'),
            );
      case ProjectCategoryFilter.packages:
        return project.id == '6' ||
            (project.liveUrl != null && project.liveUrl!.contains('pub.dev')) ||
            project.tags.any(
              (t) =>
                  t.toLowerCase().contains('package') ||
                  t.toLowerCase().contains('sdk') ||
                  t.toLowerCase().contains('toolkit') ||
                  t.toLowerCase().contains('open source') ||
                  t.toLowerCase().contains('library') ||
                  t.toLowerCase().contains('pub.dev'),
            );
      case ProjectCategoryFilter.web:
        return project.id == '3' ||
            project.id == '5' ||
            project.id == '7' ||
            project.id == '8' ||
            project.tags.any(
              (t) =>
                  t.toLowerCase().contains('web') ||
                  t.toLowerCase().contains('portal') ||
                  t.toLowerCase().contains('portfolio') ||
                  t.toLowerCase().contains('admin') ||
                  t.toLowerCase().contains('cms'),
            );
    }
  }

  int _countForFilter(ProjectCategoryFilter filter) {
    return widget.projects.where((p) => _matchesFilter(p, filter)).length;
  }

  void _handleProjectTap(ProjectModel project, HomeController controller) {
    if (project.id == '6' ||
        (project.liveUrl != null && project.liveUrl!.contains('pub.dev'))) {
      controller.openExternalLink(project.liveUrl);
    } else if (project.scrollToTopOnClick ||
        project.title.toLowerCase() == 'my portfolio' ||
        project.id == '5') {
      controller.scrollToTop();
    } else {
      controller.openProject(project);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = Get.find<HomeController>();
    final isMobile = AppScale.isMobile;

    final filteredProjects = widget.projects
        .where((p) => _matchesFilter(p, _selectedFilter))
        .toList();

    // Hide categories with no projects (except "All") so empty tabs never show.
    final visibleFilters = ProjectCategoryFilter.values
        .where(
          (f) =>
              f == ProjectCategoryFilter.all ||
              f == _selectedFilter ||
              _countForFilter(f) > 0,
        )
        .toList();

    return HomeSectionShell(
      animatedBackground: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionHeader(eyebrow: 'Projects', title: 'My Work'),
          SizedBox(height: isMobile ? 20 : 28),
          Wrap(
            spacing: isMobile ? 6 : 8,
            runSpacing: isMobile ? 6 : 8,
            children: visibleFilters.map((filter) {
              return HomeFilterChip(
                label: filter.label,
                count: _countForFilter(filter),
                selected: _selectedFilter == filter,
                onTap: () {
                  if (_selectedFilter != filter) {
                    setState(() => _selectedFilter = filter);
                  }
                },
              );
            }).toList(),
          ),
          SizedBox(height: isMobile ? 20 : 28),
          if (filteredProjects.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'No projects found in this category.',
                  style: AppTextStyles.r14,
                ),
              ),
            )
          else
            LayoutBuilder(
              key: ValueKey(_selectedFilter),
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;
                final int columns = isMobile ? 1 : 2;
                final double gap = isMobile ? 14 : 20;
                final double itemWidth =
                    (availableWidth - (gap * (columns - 1))) / columns;

                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: filteredProjects.asMap().entries.map((entry) {
                    final project = entry.value;
                    return SizedBox(
                      width: itemWidth,
                      child: _AnimatedProjectCard(
                        key: ValueKey(project.id),
                        index: entry.key,
                        child: ProjectCard(
                          project: project,
                          onTap: () => _handleProjectTap(project, controller),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _AnimatedProjectCard extends StatelessWidget {
  final Widget child;
  final int index;

  const _AnimatedProjectCard({
    super.key,
    required this.child,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 80)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        // Settled once the curve reaches 1 (easeOutBack overshoots past it):
        // full opacity, no scale, no offset, exactly as before.
        final settled = value >= 1.0;
        final opacity = settled ? 1.0 : value.clamp(0.0, 1.0);
        // Keep the same widget tree for the whole animation. Returning the
        // bare child once settled used to unmount and re-inflate the entire
        // ProjectCard (state, hover, image) at the end of every entrance. At
        // rest these wrappers cost nothing: opacity 1 paints the child
        // directly with no layer, and identity transforms take the
        // translation fast path.
        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: settled ? 1.0 : 0.95 + (value * 0.05),
            child: Transform.translate(
              offset: Offset(0, 24 * (1.0 - opacity)),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
