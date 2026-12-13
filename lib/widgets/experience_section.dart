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
          final experienceItems = trainingItems.where((item) {
            final searchable = '${item.name} ${item.institution}'.toLowerCase();
            return searchable.contains('intern') ||
                searchable.contains('employment') ||
                searchable.contains('professional experience');
          }).toList();
          final educationItems = trainingItems
              .where((item) => !experienceItems.contains(item))
              .toList();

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
                if (educationItems.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.school_outlined,
                    title: 'No education or training entries',
                    subtitle: 'Education and training records will appear here when available.',
                  )
                else
                  for (var i = 0; i < educationItems.length; i++)
                    _TimelineItem(
                      item: educationItems[i],
                      isLast: i == educationItems.length - 1,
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
                  'PROFESSIONAL EXPERIENCE',
                  style: AppText.mono(size: 11, color: AppColors.cyan),
                ),
                const SizedBox(height: 20),
                if (experienceItems.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.work_outline,
                    title: 'No experience entries',
                    subtitle: 'Professional experience records will appear here when available.',
                  )
                else
                  for (var i = 0; i < experienceItems.length; i++)
                    _TimelineItem(
                      item: experienceItems[i],
                      isLast: i == experienceItems.length - 1,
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
                accent: 'experience.',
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

  const _TimelineItem({required this.item, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final yearText = (item.year ?? '').trim().isNotEmpty
        ? item.year!.trim()
        : 'Date not provided';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 10,
            child: Stack(
              children: [
                if (!isLast)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(width: 2, color: AppColors.cyan.o(.35)),
                    ),
                  ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: const BoxDecoration(
                      color: AppColors.cyan,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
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
                if (!isLast) const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
