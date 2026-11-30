import 'package:ikram_portpolio/widgets/add_skill_dialog.dart';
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

          // Group skills into categories
          final categories = _groupSkills(skills);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                label: '02 / TOOLKIT',
                title: 'Technologies I',
                accent: 'work with.',
                subtitle: 'A growing toolkit for designing, developing and improving digital products.',
              ),
              const SizedBox(height: 35),
              ...categories.map((cat) => _CategoryCard(
                title: cat.title,
                icon: cat.icon,
                skills: cat.skills,
              )),
              const SizedBox(height: 20),
              Text(
                'Skill list is editable. Add proficiency levels only when you can confidently support them with practical work.',
                style: AppText.body(size: 12, color: AppColors.muted),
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
    final database = <Skill>[];
    final other = <Skill>[];

    for (final s in skills) {
      final name = s.name.toLowerCase();
      if (name.contains('flutter') || name.contains('dart') || name.contains('android') || name.contains('ios')) {
        mobile.add(s);
      } else if (name.contains('python') || name.contains('java') || name.contains('c++') || name.contains('kotlin') || name.contains('swift')) {
        programming.add(s);
      } else if (name.contains('html') || name.contains('css') || name.contains('javascript') || name.contains('react') || name.contains('vue')) {
        web.add(s);
      } else if (name.contains('sql') || name.contains('postgres') || name.contains('supabase') || name.contains('mongodb') || name.contains('database')) {
        database.add(s);
      } else {
        other.add(s);
      }
    }

    return [
      _SkillCategory('Mobile Development', Icons.smartphone, mobile),
      _SkillCategory('Programming', Icons.code, programming),
      _SkillCategory('Web Development', Icons.language, web),
      _SkillCategory('Database Management', Icons.storage, database),
      _SkillCategory('Other Interests', Icons.stars, other),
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

  const _CategoryCard({required this.title, required this.icon, required this.skills});

  @override
  Widget build(BuildContext context) {
    final small = R.isSmall(context);
    return HoverCard(
      child: Padding(
        padding: EdgeInsets.all(small ? 18 : 24),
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
                    style: AppText.display(size: 18, weight: FontWeight.w700),
                  ),
                ),
                AppButton(
                  label: 'Add Skill',
                  onTap: () async {
                    if (!context.mounted) return;
                    final newSkill = await showDialog<Skill>(
                      context: context,
                      builder: (context) => const AddSkillDialog(),
                    );
                    if (newSkill != null) {
                      if (!context.mounted) return;
                      final store = context.read<PortfolioStore>();
                      store.addSkill(newSkill);
                    }
                  },
                  primary: false,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...skills.map((skill) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        skill.name,
                        style: AppText.body(size: 13, color: AppColors.text),
                      ),
                      Text(
                        '${(skill.level * 100).toInt()}%',
                        style: AppText.body(
                          size: 11,
                          color: AppColors.muted,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: skill.level,
                    backgroundColor: AppColors.cyan.o(.1),
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.cyan),
                    minHeight: 5,
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}