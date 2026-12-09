import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.onNav});

  final void Function(int index) onNav;

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);

    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final about = store.portfolioData.about;
        final certCount = store.portfolioData.certificates.length;
        final projectCount = store.portfolioData.projects.length;

        final leftColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              label: '01 / ABOUT ME',
              title: 'A little about',
              accent: 'my journey.',
            ),
            const SizedBox(height: 24),
            Text(
              about.summary,
              style: AppText.body(size: 14, color: AppColors.muted, height: 1.7),
            ),
            const SizedBox(height: 28),
            ResponsiveGrid(
              columns: R.isSmall(context) ? 1 : 2,
              gap: 14,
              children: [
                const _StatCard(
                  label: 'BS Computer Science',
                  value: 'University of Turbat',
                  icon: Icons.school_outlined,
                ),
                const _StatCard(
                  label: 'Flutter & Dart',
                  value: 'Mobile Development',
                  icon: Icons.smartphone_outlined,
                ),
                _StatCard(
                  label: '$projectCount Featured Projects',
                  value: 'Web · Mobile · AI',
                  icon: Icons.folder_open_outlined,
                ),
                _StatCard(
                  label: '$certCount+ Certificates',
                  value: 'IBM · Google · Coursera',
                  icon: Icons.verified_outlined,
                ),
              ],
            ),
            const SizedBox(height: 28),
            HoverLink(
              label: "Let's connect",
              size: 13,
              color: AppColors.cyan,
              hoverColor: AppColors.text,
              onTap: () => onNav(6),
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
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.body(size: 11.5, color: AppColors.muted),
                  maxLines: 2,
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
