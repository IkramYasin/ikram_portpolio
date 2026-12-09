import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            label: '04 / LEARNING PATH',
            title: 'Education &',
            accent: 'certifications.',
          ),
          const SizedBox(height: 32),
          ResponsiveGrid(
            columns: R.isMobile(context) ? 1 : 2,
            gap: 18,
            children: const [
              _TrainingList(expanded: true),
              _CertificateList(expanded: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrainingList extends StatelessWidget {
  const _TrainingList({required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final records = expanded
            ? store.portfolioData.training
            : store.portfolioData.training.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Training',
              style: AppText.display(size: 18, weight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            if (records.isEmpty)
              const EmptyStateCard(
                icon: Icons.school_outlined,
                title: 'No training records',
                subtitle: 'Training entries will appear here.',
              )
            else
              for (var i = 0; i < records.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i == records.length - 1 ? 0 : 12),
                  child: HoverCard(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        '${records[i].institution} · ${records[i].name}',
                        style: AppText.body(
                          size: 13,
                          weight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _CertificateList extends StatelessWidget {
  const _CertificateList({required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final records = expanded
            ? store.portfolioData.certificates
            : store.portfolioData.certificates.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Certifications',
              style: AppText.display(size: 18, weight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            if (records.isEmpty)
              const EmptyStateCard(
                icon: Icons.verified_outlined,
                title: 'No certificates',
                subtitle: 'Certificates will appear here.',
              )
            else
              for (var i = 0; i < records.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i == records.length - 1 ? 0 : 12),
                  child: HoverCard(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${records[i].name} · ${records[i].institution}',
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          if (records[i].url.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            AppButton(
                              label: 'Verify',
                              onTap: () => openUrl(records[i].url),
                              primary: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
