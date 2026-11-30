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
                subtitle: 'Editable certificate gallery—click any certificate card to verify.',
              ),
              const SizedBox(height: 30),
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
    return HoverCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Certificate image placeholder
          Container(
            height: R.isSmall(context) ? 140 : 160,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.cardGradientStart, AppColors.cardGradientEnd],
              ),
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(13),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.network(
                'https://images.unsplash.com/photo-1636723889740-a100566e182e?w=400&h=200&fit=crop',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.surface,
                    child: const Icon(
                      Icons.verified_outlined,
                      size: 48,
                      color: AppColors.muted,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            certificate.name,
            style: AppText.body(
              size: 14,
              weight: FontWeight.w600,
              color: AppColors.text,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            certificate.institution,
            style: AppText.body(
              size: 11,
              color: AppColors.muted,
            ),
          ),
          if (certificate.year != null && certificate.year!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              certificate.year!,
              style: AppText.body(
                size: 10,
                color: AppColors.cyan,
                weight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: certificate.url.isNotEmpty
                  ? () => openUrl(certificate.url)
                  : null,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.cyan,
                side: BorderSide(color: AppColors.cyan.o(.3)),
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('View Certificate', style: TextStyle(fontSize: 11)),
                  SizedBox(width: 6),
                  Icon(Icons.open_in_new, size: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
