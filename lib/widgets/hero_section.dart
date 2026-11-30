import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../services/portfolio_store.dart';
import '../models/portfolio_data.dart';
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
            return mobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 40),
                      _HeroCopy(onNav: onNav, contactInfo: store.portfolioData.contactInfo),
                      const SizedBox(height: 50),
                      const _HeroVisual(),
                      const SizedBox(height: 60),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 10, child: _HeroCopy(onNav: onNav, contactInfo: store.portfolioData.contactInfo)),
                      const SizedBox(width: 20),
                      const Expanded(flex: 9, child: _HeroVisual()),
                    ],
                  );
          },
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onNav, required this.contactInfo});

  final void Function(int index) onNav;
  final ContactInfo contactInfo;

  @override
  Widget build(BuildContext context) {
    final w = R.width(context);
    final small = R.isSmall(context);
    final mobile = R.isMobile(context);

    final double h1Size = small
        ? 48
        : mobile
            ? 58
            : (R.isTablet(context) ? 62 : (w * 0.06).clamp(52.0, 74.0).toDouble());
    final h2Size = small ? 16.0 : (w * 0.018).clamp(15.0, 22.0).toDouble();

    final h1Style = AppText.display(
      size: h1Size,
      weight: FontWeight.w700,
      height: 1.1,
      letterSpacing: -h1Size * 0.05,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cyan.o(.055),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.cyan.o(.22)),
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
                    size: small ? 8 : 10,
                    weight: FontWeight.w700,
                    color: AppColors.cyan,
                    letterSpacing: small ? 1.2 : 2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          "Hello, I'm Ikram Yasin",
          style: AppText.body(size: 17, color: AppColors.muted),
        ),
        const SizedBox(height: 3),
        Text('Building Digital Experiences That Matter.', style: h1Style),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 530),
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'A '),
                TextSpan(
                  text: 'Computer Science Student',
                  style: TextStyle(color: AppColors.cyan),
                ),
                const TextSpan(
                    text:
                        ' and Flutter & Dart Developer passionate about creating beautiful, functional, and user-friendly applications. I also explore Python, Data Analysis, and Artificial Intelligence.'),
              ],
            ),
            style: AppText.display(
              size: h2Size,
              weight: FontWeight.w500,
              height: 1.4,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            AppButton(label: 'Explore My Work', onTap: () => onNav(3)),
            AppButton(
              label: 'Download CV',
              primary: false,
              onTap: () {
                if (contactInfo.cvUrl != null && contactInfo.cvUrl!.isNotEmpty) {
                  openUrl(contactInfo.cvUrl!);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 38),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 15,
          runSpacing: 8,
          children: [
            if (contactInfo.linkedinUrl.isNotEmpty)
              HoverLink(
                label: 'LinkedIn',
                onTap: () => openUrl(contactInfo.linkedinUrl),
              ),
            if (contactInfo.linkedinUrl.isNotEmpty || contactInfo.githubUrl.isNotEmpty)
              const _Dot(),
            if (contactInfo.githubUrl.isNotEmpty)
              HoverLink(
                label: 'GitHub',
                onTap: () => openUrl(contactInfo.githubUrl),
              ),
            if ((contactInfo.linkedinUrl.isNotEmpty || contactInfo.githubUrl.isNotEmpty) && contactInfo.email.isNotEmpty)
              const _Dot(),
            if (contactInfo.email.isNotEmpty)
              HoverLink(
                label: 'Email',
                onTap: () => openUrl('mailto:${contactInfo.email}'),
              ),
          ],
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
        color: Color(0xFF547086),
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
        ? 280.0
        : mobile
            ? 320.0
            : 420.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _Ring(size: size),
          const _Avatar(),
          Positioned(
            top: 20,
            right: 0,
            child: _FloatingChip(
              icon: Icons.flutter_dash,
              label: 'Flutter',
            ),
          ),
          Positioned(
            top: 120,
            left: -20,
            child: _FloatingChip(
              icon: Icons.code,
              label: 'Dart & Python',
            ),
          ),
          Positioned(
            bottom: 0,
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
        ? 180.0
        : mobile
            ? 220.0
            : 280.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.cyan, width: 4),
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
        border: Border.all(color: AppColors.cyan.o(0.1), width: 1),
      ),
      child: CustomPaint(
        painter: _RingPainter(),
      ),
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
        horizontal: small ? 8 : 12,
        vertical: small ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.panelA,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.cyan.o(0.2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: small ? 11 : 13, color: AppColors.cyan),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.body(
              size: small ? 10 : 12,
              color: const Color(0xFFD8E8F4),
            ),
          ),
        ],
      ),
    );
  }
}