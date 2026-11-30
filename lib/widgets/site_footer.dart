import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/portfolio_store.dart';

import '../theme/app_theme.dart';
import 'common.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    final small = R.isSmall(context);
    final textStyle = AppText.body(
      size: small ? 10 : 11,
      color: AppColors.muted,
    );

    final brand = Brand(onTap: onHome, size: 17, markSize: 29);
    final tagline = Text(
      'Designed & built with curiosity by Ikram Yasin.',
      style: textStyle,
    );
    final copyright = Text(
      '© ${DateTime.now().year} Ikram Yasin',
      style: textStyle,
    );

    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final contactInfo = store.portfolioData.contactInfo;

        final socialLinks = <Widget>[];
        if (contactInfo.githubUrl.isNotEmpty) {
          socialLinks.add(_SocialLink(icon: Icons.code, label: 'GitHub', url: contactInfo.githubUrl));
        }
        if (contactInfo.linkedinUrl.isNotEmpty) {
          socialLinks.add(_SocialLink(icon: Icons.link, label: 'LinkedIn', url: contactInfo.linkedinUrl));
        }
        if (contactInfo.email.isNotEmpty) {
          socialLinks.add(_SocialLink(icon: Icons.email, label: 'Email', url: 'mailto:${contactInfo.email}'));
        }

    return SectionWrap(
      child: Container(
        padding: const EdgeInsets.fromLTRB(0, 25, 0, 32),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: mobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [brand, copyright],
                  ),
                  const SizedBox(height: 20),
                  tagline,
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 20,
                    runSpacing: 12,
                    children: socialLinks,
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  brand,
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: tagline,
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      copyright,
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 20,
                        runSpacing: 8,
                        children: socialLinks,
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
      },
    );
  }
}

class _SocialLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;

  const _SocialLink({required this.icon, required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => openUrl(url),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: AppColors.cyan),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppText.body(size: 11, color: AppColors.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}