import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/portfolio_store.dart';
import '../services/seo_service.dart';
import '../theme/app_theme.dart';
import '../widgets/about_section.dart';
import '../widgets/certificates_section.dart';
import '../widgets/chat_widget.dart';
import '../widgets/common.dart';
import '../widgets/contact_section.dart';
import '../widgets/experience_section.dart';
import '../widgets/hero_section.dart';
import '../widgets/projects_section.dart';
import '../widgets/site_footer.dart';
import '../widgets/site_header.dart';
import '../widgets/skills_section.dart';

/// Main portfolio shell. Each navigation section is a separate page view.
/// Section index order:
/// 0 Home, 1 About, 2 Skills, 3 Projects, 4 Experience, 5 Certificates, 6 Contact.
class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  late final ValueNotifier<int> _active;
  PortfolioStore? _store;
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _active = ValueNotifier<int>(widget.initialIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PortfolioStore>().load();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.read<PortfolioStore>();
    if (identical(_store, store)) return;
    _store?.removeListener(_refreshSeoMetadata);
    _store = store;
    store.addListener(_refreshSeoMetadata);
    _refreshSeoMetadata();
  }

  void _refreshSeoMetadata() {
    final store = _store;
    if (store == null || store.isLoading) return;
    updatePortfolioSeo(store.portfolioData);
  }

  @override
  void dispose() {
    _store?.removeListener(_refreshSeoMetadata);
    _active.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= kNavLabels.length) return;
    if (_menuOpen) setState(() => _menuOpen = false);
    if (_active.value == index) return;
    Navigator.of(context).pushNamed(_routeForIndex(index));
  }

  String _routeForIndex(int index) => kNavRoutes[index];

  Widget _buildPage(int index) {
    return switch (index) {
      0 => HeroSection(onNav: _goTo),
      1 => const AboutSection(),
      2 => const SkillsSection(),
      3 => const ProjectsSection(),
      4 => const ExperienceSection(),
      5 => const CertificatesSection(),
      6 => const ContactSection(),
      _ => HeroSection(onNav: _goTo),
    };
  }

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    final headerHeight = R.headerHeight(context);

    return Consumer<PortfolioStore>(
      builder: (context, store, child) {
        if (store.isLoading) {
          return Scaffold(
            body: Stack(
              children: [
                Positioned.fill(
                  top: headerHeight,
                  child: const _PortfolioLoadingSkeleton(),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SiteHeader(
                    active: _active,
                    onNav: _goTo,
                    menuOpen: _menuOpen,
                    onToggleMenu: () => setState(() => _menuOpen = !_menuOpen),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                top: headerHeight,
                child: ValueListenableBuilder<int>(
                  valueListenable: _active,
                  builder: (context, activeIndex, _) {
                    return IndexedStack(
                      index: activeIndex,
                      children: [
                        for (var i = 0; i < kNavLabels.length; i++)
                          SingleChildScrollView(
                            key: PageStorageKey<String>('portfolio-$i'),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 96),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (store.errorMessage != null)
                                    SectionWrap(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 16),
                                        child: ErrorBanner(
                                          message: store.errorMessage!,
                                          onRetry: () =>
                                              store.load(force: true),
                                          onDismiss: store.clearError,
                                        ),
                                      ),
                                    ),
                                  _buildPage(i),
                                  SiteFooter(onHome: () => _goTo(0)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SiteHeader(
                  active: _active,
                  onNav: _goTo,
                  menuOpen: _menuOpen,
                  onToggleMenu: () => setState(() => _menuOpen = !_menuOpen),
                ),
              ),
              if (mobile && _menuOpen)
                Positioned(
                  top: headerHeight,
                  left: 0,
                  right: 0,
                  child: MobileMenu(active: _active, onNav: _goTo),
                ),
              const Positioned.fill(child: ChatOverlay()),
            ],
          ),
        );
      },
    );
  }
}

class _PortfolioLoadingSkeleton extends StatelessWidget {
  const _PortfolioLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    final cols = R.gridColumns(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 96),
      child: SectionBlock(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 200, height: 28, radius: 20),
            const SizedBox(height: 24),
            const SkeletonBox(width: 480, height: 52, radius: 10),
            const SizedBox(height: 16),
            const SkeletonBox(width: 560, height: 68, radius: 10),
            const SizedBox(height: 28),
            Row(
              children: const [
                SkeletonBox(width: 160, height: 44, radius: 9),
                SizedBox(width: 12),
                SkeletonBox(width: 140, height: 44, radius: 9),
              ],
            ),
            const SizedBox(height: 48),
            ResponsiveGrid(
              columns: cols,
              gap: 18,
              children: const [
                SkeletonBox(height: 180, radius: 12),
                SkeletonBox(height: 180, radius: 12),
                SkeletonBox(height: 180, radius: 12),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Loading portfolio...',
              style: AppText.body(size: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
