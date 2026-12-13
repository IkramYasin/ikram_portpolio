import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/portfolio_data.dart';
import '../services/portfolio_store.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onNav});

  final void Function(int index) onNav;

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    return SectionWrap(
      child: Consumer<PortfolioStore>(
        builder: (context, store, child) {
          final data = store.portfolioData;
          return Column(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: mobile ? 0 : 520),
                child: mobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 40),
                          _HeroCopy(
                            onNav: onNav,
                            about: data.about,
                            contactInfo: data.contactInfo,
                          ),
                          const SizedBox(height: 50),
                          Center(child: _HeroVisual(skills: data.skills)),
                          const SizedBox(height: 60),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 10,
                            child: _HeroCopy(
                              onNav: onNav,
                              about: data.about,
                              contactInfo: data.contactInfo,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 9,
                            child: Center(
                              child: _HeroVisual(skills: data.skills),
                            ),
                          ),
                        ],
                      ),
              ),
              if (data.projects.isNotEmpty) ...[
                const SizedBox(height: 24),
                _FeaturedProjects(
                  projects: data.projects,
                  onViewAll: () => onNav(3),
                ),
              ],
              const SizedBox(height: 64),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.onNav,
    required this.about,
    required this.contactInfo,
  });

  final void Function(int index) onNav;
  final About about;
  final ContactInfo contactInfo;

  @override
  Widget build(BuildContext context) {
    final w = R.width(context);
    final small = R.isSmall(context);
    final mobile = R.isMobile(context);

    final double h1Size = small
        ? 44
        : mobile
        ? 54
        : (R.isTablet(context) ? 58 : (w * 0.055).clamp(48.0, 68.0).toDouble());
    final h2Size = small ? 16.0 : (w * 0.017).clamp(15.0, 21.0).toDouble();

    final h1Style = AppText.display(
      size: h1Size,
      weight: FontWeight.w700,
      height: 1.1,
      letterSpacing: -h1Size * 0.045,
    );

    final displayName = about.name.trim();
    final profession = about.profession.trim();
    final summary = about.summary.trim();
    final availability = (contactInfo.availability ?? '').trim();
    final hasCv = (contactInfo.cvUrl ?? '').trim().isNotEmpty;

    final socialItems = <Widget>[
      if (contactInfo.linkedinUrl.trim().isNotEmpty)
        HoverLink(
          label: 'LinkedIn',
          onTap: () => openUrl(contactInfo.linkedinUrl),
        ),
      if (contactInfo.githubUrl.trim().isNotEmpty)
        HoverLink(label: 'GitHub', onTap: () => openUrl(contactInfo.githubUrl)),
    ];

    final spacedSocials = <Widget>[];
    for (var i = 0; i < socialItems.length; i++) {
      if (i > 0) spacedSocials.add(const _Dot());
      spacedSocials.add(socialItems[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (availability.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cyan.o(.06),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.cyan.o(.24)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const StatusDot(),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    availability.toUpperCase(),
                    style: AppText.body(
                      size: small ? 9 : 10,
                      weight: FontWeight.w700,
                      color: AppColors.cyan,
                      letterSpacing: small ? 1.1 : 1.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
        ],
        if (displayName.isNotEmpty) ...[
          Text(
            "Hello, I'm $displayName",
            style: AppText.body(size: 16, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
        ],
        Text('Building Digital Experiences That Matter.', style: h1Style),
        if (profession.isNotEmpty || summary.isNotEmpty) ...[
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 530),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (profession.isNotEmpty)
                  Text(
                    profession,
                    style: AppText.display(
                      size: h2Size,
                      weight: FontWeight.w500,
                      height: 1.45,
                      letterSpacing: -0.3,
                      color: AppColors.cyan,
                    ),
                  ),
                if (summary.isNotEmpty) ...[
                  if (profession.isNotEmpty) const SizedBox(height: 8),
                  Text(
                    summary,
                    style: AppText.body(
                      size: 14,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            AppButton(label: 'Explore My Work', onTap: () => onNav(3)),
            if (hasCv)
              AppButton(
                label: 'Download CV',
                primary: false,
                onTap: () => openUrl(contactInfo.cvUrl!),
              )
            else
              AppButton(
                label: 'Get in Touch',
                primary: false,
                onTap: () => onNav(6),
              ),
          ],
        ),
        if (spacedSocials.isNotEmpty) ...[
          const SizedBox(height: 36),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 15,
            runSpacing: 8,
            children: spacedSocials,
          ),
        ],
      ],
    );
  }
}

class _FeaturedProjects extends StatelessWidget {
  const _FeaturedProjects({required this.projects, required this.onViewAll});

  final List<Project> projects;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final featured = projects.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Featured Projects',
                style: AppText.display(size: 20, weight: FontWeight.w700),
              ),
            ),
            HoverLink(
              label: 'View all',
              onTap: onViewAll,
              color: AppColors.cyan,
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 760
                ? 3
                : constraints.maxWidth > 500
                ? 2
                : 1;
            const spacing = 14.0;
            final width =
                (constraints.maxWidth - (columns - 1) * spacing) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final project in featured)
                  SizedBox(
                    width: width,
                    child: Panel(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.name,
                            style: AppText.display(
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            cleanProjectDescription(project),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                              size: 12,
                              color: AppColors.muted,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      decoration: const BoxDecoration(
        color: AppColors.muted,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({required this.skills});

  final List<Skill> skills;

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    final small = R.isSmall(context);
    final size = small
        ? 260.0
        : mobile
        ? 300.0
        : 390.0;
    final skillNames = skills
        .map((skill) => skill.name.trim())
        .where((name) => name.isNotEmpty)
        .take(3)
        .toList();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _Ring(size: size),
          const _Avatar(),
          if (skillNames.isNotEmpty)
            Positioned(
              top: 18,
              right: 0,
              child: _FloatingChip(icon: Icons.code, label: skillNames[0]),
            ),
          if (skillNames.length > 1)
            Positioned(
              top: 115,
              left: -12,
              child: _FloatingChip(icon: Icons.code, label: skillNames[1]),
            ),
          if (skillNames.length > 2)
            Positioned(
              bottom: 4,
              child: _FloatingChip(
                icon: Icons.auto_awesome,
                label: skillNames[2],
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    final small = R.isSmall(context);
    final size = small
        ? 170.0
        : mobile
        ? 200.0
        : 260.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.cyan.o(.75), width: 3),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.o(.16),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/avatar.png', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.58, 0.84, 1],
                  colors: [
                    Colors.transparent,
                    Color(0x3307111F),
                    Color(0x5538BDF8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.line, width: 1),
      ),
      child: CustomPaint(painter: _RingPainter()),
    );
  }
}

class _RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()
      ..color = AppColors.cyan.o(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius * 0.8, paint);
    canvas.drawCircle(center, radius * 0.6, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final small = R.isSmall(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 12,
        vertical: small ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: small ? 12 : 14, color: AppColors.cyan),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.body(size: small ? 10.5 : 12, color: AppColors.text),
          ),
        ],
      ),
    );
  }
}
