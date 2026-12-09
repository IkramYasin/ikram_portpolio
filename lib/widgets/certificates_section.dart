import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ikram_portpolio/models/portfolio_data.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class CertificatesSection extends StatelessWidget {
  const CertificatesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionBlock(
      child: Consumer<PortfolioStore>(
        builder: (context, store, child) {
          final certificates = store.portfolioData.certificates;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                label: '05 / CREDENTIALS',
                title: 'Certifications &',
                accent: 'Training.',
                subtitle:
                    'Verified professional certificates and technical courses — click any credential to verify.',
              ),
              const SizedBox(height: 32),
              if (certificates.isEmpty)
                const EmptyStateCard(
                  icon: Icons.verified_outlined,
                  title: 'No certificates listed yet',
                  subtitle:
                      'Verified credentials added in the Admin dashboard will appear here.',
                )
              else
                ResponsiveGrid(
                  columns: R.gridColumns(context),
                  gap: 18,
                  children: [
                    for (final cert in certificates)
                      _CertificateCard(certificate: cert),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  final Certificate certificate;

  const _CertificateCard({required this.certificate});

  @override
  Widget build(BuildContext context) {
    final hasUrl = certificate.url.trim().isNotEmpty;
    final hasYear = (certificate.year ?? '').trim().isNotEmpty;

    return HoverCard(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.o(.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cyan.o(.25)),
                  ),
                  child: const Icon(
                    Icons.workspace_premium_outlined,
                    size: 20,
                    color: AppColors.cyan,
                  ),
                ),
                if (hasYear)
                  TagChip(certificate.year!.trim())
                else
                  const TagChip('Verified'),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              certificate.name,
              style: AppText.display(size: 15.5, weight: FontWeight.w600),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              certificate.institution,
              style: AppText.body(size: 12.5, color: AppColors.muted),
            ),
            const Spacer(),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: hasUrl ? () => openUrl(certificate.url) : null,
                icon: const Icon(Icons.open_in_new, size: 14),
                label: Text(
                  hasUrl ? 'Verify Credential' : 'Verification Unavailable',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
