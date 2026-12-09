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
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: mobile ? 0 : 520),
        child: Consumer<PortfolioStore>(
          builder: (context, store, child) {
            final data = store.portfolioData;
            return mobile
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
                      const Center(child: _HeroVisual()),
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
                      const Expanded(flex: 9, child: Center(child: _HeroVisual())),
                    ],
                  );
          },
        ),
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
            : (R.isTablet(context)
                ? 58
                : (w * 0.055).clamp(48.0, 68.0).toDouble());
    final h2Size = small ? 16.0 : (w * 0.017).clamp(15.0, 21.0).toDouble();

    final h1Style = AppText.display(
      size: h1Size,
      weight: FontWeight.w700,
      height: 1.1,
      letterSpacing: -h1Size * 0.045,
    );

    final displayName = about.name.trim().isNotEmpty
        ? about.name.trim()
        : 'Ikram Yasin';
    final hasCv = (contactInfo.cvUrl ?? '').trim().isNotEmpty;

    final socialItems = <Widget>[
      if (contactInfo.linkedinUrl.trim().isNotEmpty)
        HoverLink(
          label: 'LinkedIn',
          onTap: () => openUrl(contactInfo.linkedinUrl),
        ),
      if (contactInfo.githubUrl.trim().isNotEmpty)
        HoverLink(
          label: 'GitHub',
          onTap: () => openUrl(contactInfo.githubUrl),
        ),
      if (contactInfo.email.trim().isNotEmpty)
        HoverLink(
          label: 'Contact',
          onTap: () => onNav(6),
        ),
    ];

    final spacedSocials = <Widget>[];
    for (var i = 0; i < socialItems.length; i++) {
      if (i > 0) spacedSocials.add(const _Dot());
      spacedSocials.add(socialItems[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                  'AVAILABLE FOR OPPORTUNITIES',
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
        Text(
          "Hello, I'm $displayName",
          style: AppText.body(size: 16, color: AppColors.muted),
        ),
        const SizedBox(height: 6),
        Text('Building Digital Experiences That Matter.', style: h1Style),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 530),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'A '),
                const TextSpan(
                  text: 'Computer Science Student',
                  style: TextStyle(color: AppColors.cyan),
                ),
                const TextSpan(
                  text:
                      ' and Flutter & Dart Developer passionate about creating clean, functional, and user-friendly applications. I also explore Python, Data Analysis, and Artificial Intelligence.',
                ),
              ],
            ),
            style: AppText.display(
              size: h2Size,
              weight: FontWeight.w500,
              height: 1.45,
              letterSpacing: -0.3,
            ),
          ),
        ),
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
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    final mobile = R.isMobile(context);
    final small = R.isSmall(context);
    final size = small
        ? 260.0
        : mobile
            ? 300.0
            : 390.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _Ring(size: size),
          const _Avatar(),
          const Positioned(
            top: 18,
            right: 0,
            child: _FloatingChip(
              icon: Icons.flutter_dash,
              label: 'Flutter',
            ),
          ),
          const Positioned(
            top: 115,
            left: -12,
            child: _FloatingChip(
              icon: Icons.code,
              label: 'Dart & Python',
            ),
          ),
          const Positioned(
            bottom: 4,
            child: _FloatingChip(
              icon: Icons.auto_awesome,
              label: 'AI / ML',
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
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cyan.o(.75), width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.cyan.o(.16),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/avatar.png'),
          fit: BoxFit.cover,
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
