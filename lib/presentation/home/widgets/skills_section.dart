import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';

enum SkillCategory {
  all('All'),
  mobile('Mobile & State'),
  architecture('Architecture & APIs'),
  backend('Backend & Cloud'),
  webDesign('Web & Design');

  final String label;
  const SkillCategory(this.label);
}

class _SkillItem {
  final String name;
  final double level;
  final String subtitle;
  final SkillCategory category;

  const _SkillItem({
    required this.name,
    required this.level,
    required this.subtitle,
    required this.category,
  });
}

/// Renders the skills/technical stack section of the portfolio with category
/// filtering and responsive compact mobile optimization.
/// Cache-optimized with AutomaticKeepAliveClientMixin.
class SkillsSection extends StatefulWidget {
  final List<String> skills;

  const SkillsSection({super.key, required this.skills});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection>
    with AutomaticKeepAliveClientMixin {
  SkillCategory? _selectedCategory;

  SkillCategory get _activeCategory => _selectedCategory ?? SkillCategory.all;

  @override
  void initState() {
    super.initState();
    _selectedCategory = SkillCategory.all;
  }

  @override
  bool get wantKeepAlive => true;

  static const List<_SkillItem> _allSkills = [
    _SkillItem(
      name: 'Flutter',
      level: 0.95,
      subtitle: 'Expert',
      category: SkillCategory.mobile,
    ),
    _SkillItem(
      name: 'Dart',
      level: 0.90,
      subtitle: 'Expert',
      category: SkillCategory.mobile,
    ),
    _SkillItem(
      name: 'GetX',
      level: 0.90,
      subtitle: 'Expert',
      category: SkillCategory.mobile,
    ),
    _SkillItem(
      name: 'BLoC',
      level: 0.70,
      subtitle: 'Intermediate',
      category: SkillCategory.mobile,
    ),
    _SkillItem(
      name: 'Clean Architecture',
      level: 0.85,
      subtitle: 'Advanced',
      category: SkillCategory.architecture,
    ),
    _SkillItem(
      name: 'REST APIs',
      level: 0.90,
      subtitle: 'Advanced',
      category: SkillCategory.architecture,
    ),
    _SkillItem(
      name: 'System Design',
      level: 0.80,
      subtitle: 'Advanced',
      category: SkillCategory.architecture,
    ),
    _SkillItem(
      name: 'Firebase',
      level: 0.85,
      subtitle: 'Advanced',
      category: SkillCategory.backend,
    ),
    _SkillItem(
      name: 'Supabase',
      level: 0.80,
      subtitle: 'Advanced',
      category: SkillCategory.backend,
    ),
    _SkillItem(
      name: 'FastAPI',
      level: 0.50,
      subtitle: 'Learning',
      category: SkillCategory.backend,
    ),
    _SkillItem(
      name: 'Render',
      level: 0.70,
      subtitle: 'Intermediate',
      category: SkillCategory.backend,
    ),
    _SkillItem(
      name: 'Web (HTML/JS)',
      level: 0.80,
      subtitle: 'Advanced',
      category: SkillCategory.webDesign,
    ),
    _SkillItem(
      name: 'React.js',
      level: 0.75,
      subtitle: 'Intermediate',
      category: SkillCategory.webDesign,
    ),
    _SkillItem(
      name: 'UI/UX',
      level: 0.70,
      subtitle: 'Intermediate',
      category: SkillCategory.webDesign,
    ),
    _SkillItem(
      name: 'Figma',
      level: 0.70,
      subtitle: 'Intermediate',
      category: SkillCategory.webDesign,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isMobile = AppScale.isMobile;
    final activeCategory = _activeCategory;

    final filteredSkills = activeCategory == SkillCategory.all
        ? _allSkills
        : _allSkills.where((s) => s.category == activeCategory).toList();

    return HomeSectionShell(
      tinted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionHeader(eyebrow: 'Skills', title: 'Technical Stack'),
          SizedBox(height: isMobile ? 20 : 28),
          Wrap(
            spacing: isMobile ? 6 : 8,
            runSpacing: isMobile ? 6 : 8,
            children: SkillCategory.values.map((category) {
              final count = category == SkillCategory.all
                  ? _allSkills.length
                  : _allSkills.where((s) => s.category == category).length;
              return HomeFilterChip(
                label: category.label,
                count: count,
                selected: activeCategory == category,
                onTap: () {
                  if (_selectedCategory != category) {
                    setState(() => _selectedCategory = category);
                  }
                },
              );
            }).toList(),
          ),
          SizedBox(height: isMobile ? 16 : 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;

              // Mobile: content-sized chips that flow several per row, so the
              // list stays short instead of one full-width tile per skill.
              if (isMobile) {
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Wrap(
                    key: ValueKey(activeCategory),
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final skill in filteredSkills)
                        _SkillTile(skill: skill, compact: true),
                    ],
                  ),
                );
              }

              final columns = AppScale.isDesktop ? 3 : 2;
              const gap = 12.0;
              final itemWidth = (width - gap * (columns - 1)) / columns;

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Wrap(
                  key: ValueKey(activeCategory),
                  spacing: gap,
                  runSpacing: gap,
                  children: filteredSkills
                      .map(
                        (skill) => SizedBox(
                          width: itemWidth,
                          child: _SkillTile(skill: skill),
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SkillTile extends StatefulWidget {
  final _SkillItem skill;

  /// Content-sized chip (mobile) instead of a full-width grid tile.
  final bool compact;

  const _SkillTile({required this.skill, this.compact = false});

  @override
  State<_SkillTile> createState() => _SkillTileState();
}

class _SkillTileState extends State<_SkillTile> {
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    // Fetch + decode the clip now so the first hover isn't delayed.
    UiSound.cardHover.preload();
  }

  void _onEnter(PointerEnterEvent event) {
    setState(() => _isHovered = true);
    // Real mouse hovers only: touch taps on phones also emit enter events.
    if (event.kind == PointerDeviceKind.mouse) UiSound.cardHover.play();
  }

  @override
  Widget build(BuildContext context) {
    final skill = widget.skill;
    final isLearning = skill.subtitle.toLowerCase() == 'learning';
    final badgeColor = isLearning ? AppColors.accent : AppColors.textSecondary;
    final compact = widget.compact;

    final name = Text(
      skill.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.r14.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: AppScale.font(compact ? 12 : 12.5),
      ),
    );

    return MouseRegion(
      onEnter: _onEnter,
      onExit: (_) => setState(() => _isHovered = false),
      child: HomeCard(
        highlighted: _isHovered,
        padding: compact
            ? const EdgeInsets.fromLTRB(11, 8, 8, 8)
            : EdgeInsets.symmetric(
                horizontal: AppScale.isMobile ? 14 : 16,
                vertical: AppScale.isMobile ? 12 : 14,
              ),
        child: Row(
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            compact ? Flexible(child: name) : Expanded(child: name),
            SizedBox(width: compact ? 7 : 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: isLearning ? 0.14 : 0.1),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: badgeColor.withValues(alpha: isLearning ? 0.45 : 0.2),
                  width: 0.8,
                ),
              ),
              child: Text(
                skill.subtitle.toUpperCase(),
                style: AppTextStyles.mono12.copyWith(
                  color: isLearning
                      ? AppColors.accent
                      : AppColors.textSecondary.withValues(alpha: 0.85),
                  fontSize: AppScale.font(8),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
