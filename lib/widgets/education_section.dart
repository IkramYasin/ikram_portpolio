import 'package:ikram_portpolio/widgets/add_certificate_dialog.dart';
import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/widgets/add_training_dialog.dart';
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
          const SizedBox(height: 35),
          ResponsiveGrid(
            columns: R.gridColumns(context),
            gap: 16,
            children: [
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
        final records = expanded ? store.portfolioData.training : store.portfolioData.training.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Certifications', style: AppText.display(size: 18, weight: FontWeight.w700)),
                AppButton(
                  label: 'Add',
                  onTap: () async {
                    if (!context.mounted) return;
                    final newCertificate = await showDialog<Certificate>(
                      context: context,
                      builder: (context) => const AddCertificateDialog(),
                    );
                    if (newCertificate != null) {
                      if (!context.mounted) return;
                      final store = context.read<PortfolioStore>();
                      store.addCertificate(newCertificate);
                    }
                  },
                  primary: false,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Training', style: AppText.display(size: 18, weight: FontWeight.w700)),
                AppButton(
                  label: 'Add',
                  onTap: () async {
                    if (!context.mounted) return;
                    final newTraining = await showDialog<Training>(
                      context: context,
                      builder: (context) => const AddTrainingDialog(),
                    );
                    if (newTraining != null) {
                      if (!context.mounted) return;
                      final store = context.read<PortfolioStore>();
                      store.addTraining(newTraining);
                    }
                  },
                  primary: false,
                ),
              ],
            ),
            const SizedBox(height: 20),
            for (final record in records)
              HoverCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${record.institution} · ${record.name}',
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: const Color(0xFFC4D6E5),
                        ),
                      ),
                    ],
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
        final records = expanded ? store.portfolioData.certificates : store.portfolioData.certificates.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final record in records)
              HoverCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${record.name} · ${record.institution}',
                        style: AppText.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: const Color(0xFFC4D6E5),
                        ),
                      ),
                      const SizedBox(height: 5),
                      AppButton(
                        label: 'Verify',
                        onTap: () => openUrl(record.url),
                        primary: false,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}