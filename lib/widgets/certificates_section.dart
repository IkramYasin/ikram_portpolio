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
          final certificates =
              store.portfolioData.certificates.asMap().entries.toList()
                ..sort((a, b) {
                  final priority = _certificatePriority(a.value)
                      .compareTo(_certificatePriority(b.value));
                  return priority == 0 ? a.key.compareTo(b.key) : priority;
                });

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                label: '05 / CREDENTIALS',
                title: 'Certifications &',
                accent: 'Training.',
                subtitle: 'Verified professional certificates and technical courses — click any credential to verify.',
              ),
              const SizedBox(height: 32),
              if (certificates.isEmpty)
                const EmptyStateCard(
                  icon: Icons.verified_outlined,
                  title: 'No certificates listed yet',
                  subtitle: 'Verified credentials added in the Admin dashboard will appear here.',
                )
              else
                ResponsiveGrid(
                  columns: R.gridColumns(context),
                  gap: 18,
                  children: [
                    for (final cert in certificates)
                      _CertificateCard(certificate: cert.value),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

int _certificatePriority(Certificate certificate) {
  final name = '${certificate.name} ${certificate.institution}'.toLowerCase();
  if (name.contains('software engineering')) return 0;
  if (name.contains('python')) return 1;
  if (name.contains('mobile') ||
      name.contains('flutter') ||
      name.contains('dart') ||
      name.contains('android') ||
      name.contains('ios')) {
    return 2;
  }
  if (name.contains('cybersecurity') ||
      name.contains('cyber security') ||
      name.contains('ethical hacking') ||
      name.contains('security')) {
    return 3;
  }
  if (name.contains('wordpress')) return 4;
  return 5;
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
            _IssuerBadge(institution: certificate.institution),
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
            const SizedBox(height: 10),
            Text(
              hasYear
                  ? 'Issued ${certificate.year!.trim()}'
                  : 'Issue date not provided',
              style: AppText.mono(size: 10.5, color: AppColors.muted),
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

class _IssuerBadge extends StatelessWidget {
  const _IssuerBadge({required this.institution});

  final String institution;

  @override
  Widget build(BuildContext context) {
    final normalized = institution.toLowerCase();
    final issuer = normalized.contains('ibm')
        ? 'IBM'
        : normalized.contains('google')
        ? 'Google'
        : normalized.contains('ec-council') || normalized.contains('ec council')
        ? 'EC-Council'
        : normalized.contains('coursera')
        ? 'Coursera'
        : institution;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cyan.o(.1),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.cyan.o(.25)),
      ),
      child: Text(
        issuer,
        style: AppText.body(
          size: 11,
          weight: FontWeight.w700,
          color: AppColors.cyan,
        ),
      ),
    );
  }
}
