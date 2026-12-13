import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionBlock(
      child: Consumer<PortfolioStore>(
        builder: (context, store, child) {
          final skills = store.portfolioData.skills;
          final categories = _groupSkills(skills);
          final columns = R.isMobile(context) ? 1 : 2;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                label: '02 / TOOLKIT',
                title: 'Technologies I',
                accent: 'work with.',
                subtitle:
                    'A growing toolkit for designing, developing, and shipping practical digital products.',
              ),
              const SizedBox(height: 32),
              if (categories.isEmpty)
                const EmptyStateCard(
                  icon: Icons.build_circle_outlined,
                  title: 'No skills listed yet',
                  subtitle:
                      'Technical skills added in the portfolio admin will appear here.',
                )
              else
                ResponsiveGrid(
                  columns: columns,
                  gap: 18,
                  children: [
                    for (final cat in categories)
                      _CategoryCard(
                        title: cat.title,
                        icon: cat.icon,
                        skills: cat.skills,
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  List<_SkillCategory> _groupSkills(List<Skill> skills) {
    final mobile = <Skill>[];
    final programming = <Skill>[];
    final web = <Skill>[];
    final other = <Skill>[];

    final gitEntries = skills.where(
      (skill) =>
          skill.name.trim().toLowerCase() == 'git' ||
          skill.name.trim().toLowerCase() == 'github',
    );
    final normalizedSkills = skills
        .where(
          (skill) =>
              skill.name.trim().toLowerCase() != 'git' &&
              skill.name.trim().toLowerCase() != 'github',
        )
        .toList();
    if (gitEntries.isNotEmpty) {
      final level = gitEntries
          .map((skill) => skill.level)
          .reduce((a, b) => a > b ? a : b);
      normalizedSkills.add(Skill(name: 'Git & GitHub', level: level));
    }

    for (final s in normalizedSkills) {
      final name = s.name.toLowerCase();
      if (name.contains('flutter') ||
          name.contains('dart') ||
          name.contains('android') ||
          name.contains('ios')) {
        mobile.add(s);
      } else if (name.contains('python') ||
          name.contains('java') ||
          name.contains('c++') ||
          name.contains('kotlin') ||
          name.contains('swift')) {
        programming.add(s);
      } else if (name.contains('html') ||
          name.contains('css') ||
          name.contains('javascript') ||
          name.contains('typescript') ||
          name.contains('react') ||
          name.contains('vue') ||
          name.contains('sql') ||
          name.contains('postgres') ||
          name.contains('supabase') ||
          name.contains('firebase') ||
          name.contains('mongodb') ||
          name.contains('database')) {
        web.add(s);
      } else {
        other.add(s);
      }
    }

    return [
      _SkillCategory('Mobile Development', Icons.smartphone_outlined, mobile),
      _SkillCategory('Programming', Icons.code, programming),
      _SkillCategory('Web & Backend', Icons.language, web),
      _SkillCategory('Data Science, AI & Tools', Icons.auto_awesome_outlined, other),
    ].where((cat) => cat.skills.isNotEmpty).toList();
  }
}

class _SkillCategory {
  final String title;
  final IconData icon;
  final List<Skill> skills;

  _SkillCategory(this.title, this.icon, this.skills);
}

class _CategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Skill> skills;

  const _CategoryCard({
    required this.title,
    required this.icon,
    required this.skills,
  });

  @override
  Widget build(BuildContext context) {
    final small = R.isSmall(context);
    return HoverCard(
      child: Padding(
        padding: EdgeInsets.all(small ? 20 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.o(.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.cyan),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: AppText.display(size: 17, weight: FontWeight.w700),
                  ),
                ),
                Text(
                  '${skills.length}',
                  style: AppText.mono(size: 11, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 20),
            for (var i = 0; i < skills.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == skills.length - 1 ? 0 : 14,
                ),
                child: _SkillMeter(skill: skills[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _SkillMeter extends StatelessWidget {
  const _SkillMeter({required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final level = skill.level.clamp(0.0, 1.0);
    final tier = level >= .85
        ? 'Core Stack'
        : level >= .65
            ? 'Proficient'
            : 'Familiar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                skill.name,
                style: AppText.body(size: 13, color: AppColors.text),
              ),
            ),
            TagChip(tier, size: 10),
          ],
        ),
      ],
    );
  }
}
