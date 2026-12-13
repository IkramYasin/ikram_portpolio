import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);

    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final about = store.portfolioData.about;
        final certCount = store.portfolioData.certificates.length;
        final projectCount = store.portfolioData.projects.length;
        final training = store.portfolioData.training;
        final skills = store.portfolioData.skills;
        final education = training.isEmpty
            ? ''
            : training.first.institution.trim();
        final primaryStack = skills
            .take(2)
            .map((skill) => skill.name.trim())
            .where((name) => name.isNotEmpty)
            .join(' & ');

        final leftColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              label: '01 / ABOUT ME',
              title: 'A little about',
              accent: 'my journey.',
            ),
            const SizedBox(height: 24),
            if (about.summary.trim().isNotEmpty) ...[
              Text(
                about.summary,
                style: AppText.body(
                  size: 14,
                  color: AppColors.muted,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 28),
            ],
            ResponsiveGrid(
              columns: R.isSmall(context) ? 1 : 2,
              gap: 14,
              children: [
                _StatCard(
                  label: 'Education',
                  value: education.isEmpty ? 'Not listed' : education,
                  icon: Icons.school_outlined,
                ),
                _StatCard(
                  label: 'Primary Stack',
                  value: primaryStack.isEmpty ? 'Not listed' : primaryStack,
                  icon: Icons.smartphone_outlined,
                ),
                _StatCard(
                  label: 'Featured Projects',
                  value: '$projectCount Featured Projects',
                  icon: Icons.folder_open_outlined,
                ),
                _StatCard(
                  label: 'Certificates',
                  value: '$certCount Certificates',
                  icon: Icons.verified_outlined,
                ),
              ],
            ),
          ],
        );

        final rightColumn = Panel(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileAvatar(),
              const SizedBox(height: 20),
              Text(
                about.name,
                style: AppText.display(size: 22, weight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                about.profession,
                style: AppText.body(size: 14, color: AppColors.cyan),
              ),
              if ((store.portfolioData.contactInfo.location ?? '')
                  .trim()
                  .isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        store.portfolioData.contactInfo.location!,
                        style: AppText.body(size: 12.5, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );

        return SectionBlock(
          child: mobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    rightColumn,
                    const SizedBox(height: 24),
                    leftColumn,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 38, child: rightColumn),
                    const SizedBox(width: 28),
                    Expanded(flex: 62, child: leftColumn),
                  ],
                ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.cyan.o(.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.cyan),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.body(size: 11, color: AppColors.muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final size = R.isSmall(context) ? 92.0 : 112.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cyan.o(.45), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.o(.18),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/avatar.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
