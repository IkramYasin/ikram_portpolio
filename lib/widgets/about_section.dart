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

        final leftColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              label: '01 / ABOUT ME',
              title: 'A little about',
              accent: 'my journey.',
            ),
            const SizedBox(height: 30),
            Text(
              about.summary,
              style: AppText.body(size: 14, color: AppColors.muted, height: 1.7),
            ),
            const SizedBox(height: 30),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatCard(
                  label: 'BS Computer Science',
                  value: 'University of Turbat',
                  icon: Icons.school,
                ),
                _StatCard(
                  label: 'Flutter & Dart',
                  value: 'Mobile Development',
                  icon: Icons.smartphone,
                ),
                _StatCard(
                  label: 'Python',
                  value: 'Data Analysis & AI',
                  icon: Icons.code,
                ),
                _StatCard(
                  label: '19+ Certificates',
                  value: 'IBM · Google · Coursera',
                  icon: Icons.verified,
                ),
              ],
            ),
            const SizedBox(height: 30),
            HoverLink(
              label: "Let's connect",
              size: 13,
              color: AppColors.cyan,
              hoverColor: AppColors.text,
              onTap: () => onNav(6),
            ),
          ],
        );

        final rightColumn = Column(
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
              style: AppText.body(size: 14, color: AppColors.muted),
            ),
          ],
        );

        return SectionBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mobile) ...[
                rightColumn,
                const SizedBox(height: 30),
                leftColumn,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 45, child: rightColumn),
                    const SizedBox(width: 30),
                    Expanded(flex: 55, child: leftColumn),
                  ],
                ),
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

  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: R.isSmall(context) ? double.infinity : 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.cardGradientStart, AppColors.cardGradientEnd],
        ),
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cyan.o(.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.cyan),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: AppText.body(
                    size: 12,
                    weight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.body(
                    size: 10,
                    color: AppColors.muted,
                  ),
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
    final size = R.isSmall(context) ? 100.0 : 120.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cyan.o(.35), width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.o(.25),
            blurRadius: 30,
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