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
      size: small ? 10.5 : 11.5,
      color: AppColors.muted,
    );

    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        final contactInfo = store.portfolioData.contactInfo;
        final ownerName = store.portfolioData.about.name.trim();
        final brand = Brand(
          name: ownerName,
          onTap: onHome,
          size: 17,
          markSize: 29,
        );
        final tagline = Text(
          'Designed & built with curiosity.',
          style: textStyle,
        );
        final copyright = Text(
          '© ${DateTime.now().year}${ownerName.isEmpty ? '' : ' $ownerName'}',
          style: textStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );

        final socialLinks = <Widget>[
          if (contactInfo.githubUrl.trim().isNotEmpty)
            _SocialLink(
              icon: Icons.code,
              label: 'GitHub',
              onTap: () => openUrl(contactInfo.githubUrl),
            ),
          if (contactInfo.linkedinUrl.trim().isNotEmpty)
            _SocialLink(
              icon: Icons.link,
              label: 'LinkedIn',
              onTap: () => openUrl(contactInfo.linkedinUrl),
            ),
          if (contactInfo.email.trim().isNotEmpty)
            _SocialLink(
              icon: Icons.email_outlined,
              label: 'Email',
              onTap: () => openUrl('mailto:${contactInfo.email.trim()}'),
            ),
        ];

        return SectionWrap(
          child: Container(
            padding: const EdgeInsets.fromLTRB(0, 26, 0, 32),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: mobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: brand),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: copyright,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      tagline,
                      const SizedBox(height: 18),
                      Wrap(spacing: 12, runSpacing: 10, children: socialLinks),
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
                            spacing: 12,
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
  final VoidCallback onTap;

  const _SocialLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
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
              const SizedBox(width: 7),
              Text(
                label,
                style: AppText.body(size: 11.5, color: AppColors.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
