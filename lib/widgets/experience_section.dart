import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/portfolio_data.dart';
import '../services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);

    return SectionBlock(
      child: Consumer<PortfolioStore>(
        builder: (context, store, child) {
          final trainingItems = store.portfolioData.training;

          final leftColumn = Panel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EDUCATION & TRAINING',
                  style: AppText.mono(size: 11, color: AppColors.cyan),
                ),
                const SizedBox(height: 20),
                if (trainingItems.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.school_outlined,
                    title: 'No education or training entries',
                    subtitle:
                        'Add degree or course records from the Admin dashboard.',
                  )
                else
                  for (var i = 0; i < trainingItems.length; i++)
                    _TimelineItem(
                      item: trainingItems[i],
                      isLast: i == trainingItems.length - 1,
                    ),
              ],
            ),
          );

          final rightColumn = Panel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEVELOPMENT PRACTICE',
                  style: AppText.mono(size: 11, color: AppColors.cyan),
                ),
                const SizedBox(height: 20),
                const _PracticeItem(
                  date: '2024 - Present',
                  title: 'Mobile Application Development (Flutter & Dart)',
                  institution: 'Personal & Academic Projects',
                  description:
                      'Designing and building cross-platform mobile concepts such as Sehat Balochistan with structured state management and clean UI architecture.',
                ),
                const _PracticeItem(
                  date: '2024 - Present',
                  title: 'Web, Backend & AI Exploration',
                  institution: 'Self-directed Learning',
                  description:
                      'Building web interfaces, FastAPI services, and Python security/analysis concepts like Makran Cars and ThreatLens.',
                  isLast: true,
                ),
              ],
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                label: '04 / EXPERIENCE',
                title: 'Education &',
                accent: 'development practice.',
              ),
              const SizedBox(height: 32),
              if (mobile) ...[
                leftColumn,
                const SizedBox(height: 20),
                rightColumn,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: leftColumn),
                    const SizedBox(width: 24),
                    Expanded(child: rightColumn),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final Training item;
  final bool isLast;

  const _TimelineItem({
    required this.item,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final yearText =
        (item.year ?? '').trim().isNotEmpty ? item.year!.trim() : 'Ongoing';

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                  color: AppColors.cyan,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  yearText,
                  style: AppText.mono(size: 11, color: AppColors.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  item.name,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.institution,
                  style: AppText.body(
                    size: 12.5,
                    color: AppColors.cyan,
                    weight: FontWeight.w500,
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

class _PracticeItem extends StatelessWidget {
  final String date;
  final String title;
  final String institution;
  final String description;
  final bool isLast;

  const _PracticeItem({
    required this.date,
    required this.title,
    required this.institution,
    required this.description,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 4),
            decoration: const BoxDecoration(
              color: AppColors.cyan,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: AppText.mono(size: 11, color: AppColors.muted)),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  institution,
                  style: AppText.body(
                    size: 12.5,
                    color: AppColors.cyan,
                    weight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: AppText.body(
                    size: 12.5,
                    color: AppColors.muted,
                    height: 1.55,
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
