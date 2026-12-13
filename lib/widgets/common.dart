import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/portfolio_data.dart';
import '../theme/app_theme.dart';

/// Responsive helpers (breakpoints: 900 / 700 / 480).
class R {
  R._();

  static double width(BuildContext c) => MediaQuery.sizeOf(c).width;
  static bool isMobile(BuildContext c) => width(c) <= 700;
  static bool isSmall(BuildContext c) => width(c) <= 480;
  static bool isTablet(BuildContext c) => width(c) <= 900;
  static int gridColumns(BuildContext c) =>
      isSmall(c) ? 1 : (isTablet(c) ? 2 : 3);
  static double pad(BuildContext c) => isSmall(c) ? 17 : 24;
  static double headerHeight(BuildContext c) => isMobile(c) ? 70 : 82;
}

Future<bool> openUrl(String rawUrl) async {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'https' && scheme != 'http' && scheme != 'mailto') {
    return false;
  }
  try {
    return await launchUrl(
      uri,
      webOnlyWindowName: scheme == 'mailto' ? '_self' : '_blank',
    );
  } catch (_) {
    return false;
  }
}

String cleanProjectDescription(Project project) {
  return project.description
      .replaceFirst(RegExp(r'\s*Technologies:\s*.*$', caseSensitive: false), '')
      .trim();
}

List<String> projectTechnologyTags(Project project) {
  final legacyTechnologies = RegExp(
    r'\bTechnologies:\s*([^.]+)',
    caseSensitive: false,
  ).firstMatch(project.description);
  if (legacyTechnologies != null) {
    return legacyTechnologies
        .group(1)!
        .split(RegExp(r',|\band\b', caseSensitive: false))
        .map((technology) => technology.trim())
        .where((technology) => technology.isNotEmpty)
        .toList();
  }
  return project.tags;
}

/// Centers content and limits its width.
class SectionWrap extends StatelessWidget {
  const SectionWrap({super.key, required this.child, this.maxWidth = 1120});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: R.pad(context)),
          child: child,
        ),
      ),
    );
  }
}

/// A wrapped section with consistent vertical spacing.
class SectionBlock extends StatelessWidget {
  const SectionBlock({super.key, required this.child, this.bottom = 24});

  final Widget child;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return SectionWrap(
      child: Padding(
        padding: EdgeInsets.only(
          top: R.isMobile(context) ? 56 : 80,
          bottom: bottom,
        ),
        child: child,
      ),
    );
  }
}

BoxDecoration panelDecoration({Color? border, Color? fill}) {
  return BoxDecoration(
    color: fill ?? AppColors.surface,
    border: Border.all(color: border ?? AppColors.line),
    borderRadius: BorderRadius.circular(12),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.border,
    this.fill,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? border;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: panelDecoration(border: border, fill: fill),
      child: child,
    );
  }
}

/// Card that lifts slightly and highlights its 1px border on hover.
class HoverCard extends StatefulWidget {
  const HoverCard({super.key, required this.child});

  final Widget child;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, _hover ? -3 : 0, 0),
        clipBehavior: Clip.antiAlias,
        decoration: panelDecoration(
          border: _hover ? AppColors.cyan.o(.45) : AppColors.line,
          fill: _hover ? AppColors.surfaceElevated : AppColors.surface,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Clean error alert banner for inline state feedback.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.onDismiss,
  });

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.danger.o(.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.o(.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppColors.danger),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppText.body(size: 13, color: const Color(0xFFFCA5A5)),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
          if (onDismiss != null)
            IconButton(
              tooltip: 'Dismiss',
              onPressed: onDismiss,
              icon: const Icon(Icons.close, size: 16, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}

/// Empty state card shown when a list or filter returns zero items.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.cyan.o(.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cyan.o(.2)),
                ),
                child: Icon(icon, size: 24, color: AppColors.cyan),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: AppText.display(size: 16, weight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: AppText.body(size: 13, color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 18),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle animated loading skeleton placeholder.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = 8,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.35 + (_controller.value * 0.35);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated.o(alpha),
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: AppColors.line),
          ),
        );
      },
    );
  }
}

/// Lays children out in rows of equal-height cards.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    required this.columns,
    this.gap = 18,
  });

  final List<Widget> children;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final safeColumns = math.max(1, columns);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += safeColumns) {
      final slice = children.sublist(
        i,
        math.min(i + safeColumns, children.length),
      );
      final cells = <Widget>[];
      for (var j = 0; j < safeColumns; j++) {
        if (j > 0) cells.add(SizedBox(width: gap));
        cells.add(
          Expanded(
            child: j < slice.length ? slice[j] : const SizedBox.shrink(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cells,
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [AppColors.cyan, AppColors.gradientEnd],
      ).createShader(rect),
      child: Text(text, style: style.copyWith(color: Colors.white)),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.label,
    required this.title,
    required this.accent,
    this.subtitle,
  });

  final String label;
  final String title;
  final String accent;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final size = (R.width(context) * 0.04).clamp(28.0, 42.0).toDouble();
    final style = AppText.display(
      size: size,
      weight: FontWeight.w600,
      height: 1.2,
      letterSpacing: -size * 0.04,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.mono(size: 11, color: AppColors.cyan)),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$title '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GradientText(accent, style: style),
              ),
            ],
          ),
          style: style,
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(
                subtitle!,
                style: AppText.body(
                  size: 14,
                  color: AppColors.muted,
                  height: 1.65,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Re-runs [builder] every animation frame with t in 0..1, repeating forever.
class Loop extends StatefulWidget {
  const Loop({super.key, required this.duration, required this.builder});

  final Duration duration;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => widget.builder(context, _controller.value),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, this.size = 11});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        label,
        style: AppText.body(size: size, color: AppColors.tagText),
      ),
    );
  }
}

class StatusDot extends StatelessWidget {
  const StatusDot({super.key, this.size = 7, this.color = AppColors.green});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.o(.6), blurRadius: 8)],
      ),
    );
  }
}

class Brand extends StatelessWidget {
  const Brand({
    super.key,
    required this.onTap,
    this.name = '',
    this.size = 21,
    this.markSize = 34,
  });

  final VoidCallback onTap;
  final String name;
  final double size;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    final displayName = name.trim();
    final nameParts = displayName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    final initials = nameParts
        .take(2)
        .map((part) => part.substring(0, 1).toUpperCase())
        .join();
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: markSize,
              height: markSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.cyan.o(.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cyan.o(.45)),
              ),
              child: Text(
                initials.isEmpty ? '?' : initials,
                style: AppText.display(
                  size: 12,
                  weight: FontWeight.w700,
                  color: AppColors.cyan,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text.rich(
              TextSpan(
                text: nameParts.isEmpty ? 'Portfolio' : nameParts.first,
                children: const [
                  TextSpan(
                    text: '.',
                    style: TextStyle(color: AppColors.cyan),
                  ),
                ],
              ),
              style: AppText.display(
                size: size,
                weight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HoverLink extends StatefulWidget {
  const HoverLink({
    super.key,
    required this.label,
    required this.onTap,
    this.size = 12,
    this.color = AppColors.muted,
    this.hoverColor = AppColors.cyan,
    this.arrow = true,
    this.weight = FontWeight.w500,
  });

  final String label;
  final VoidCallback onTap;
  final double size;
  final Color color;
  final Color hoverColor;
  final bool arrow;
  final FontWeight weight;

  @override
  State<HoverLink> createState() => _HoverLinkState();
}

class _HoverLinkState extends State<HoverLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final color = _hover ? widget.hoverColor : widget.color;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: AppText.body(
                size: widget.size,
                color: color,
                weight: widget.weight,
              ),
            ),
            if (widget.arrow) ...[
              const SizedBox(width: 6),
              Icon(Icons.north_east, size: widget.size, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = true,
    this.arrow = true,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool primary;
  final bool arrow;
  final bool fullWidth;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final fg = widget.primary ? const Color(0xFF04111C) : AppColors.text;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: widget.primary ? AppColors.cyan : AppColors.surface,
            borderRadius: BorderRadius.circular(9),
            border: widget.primary
                ? null
                : Border.all(color: _hover ? AppColors.cyan : AppColors.line),
            boxShadow: widget.primary
                ? [
                    BoxShadow(
                      color: AppColors.cyan.o(_hover ? .24 : .12),
                      blurRadius: 24,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: widget.fullWidth
                ? MainAxisSize.max
                : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  widget.label,
                  style: AppText.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
              if (widget.arrow) ...[
                const SizedBox(width: 10),
                Icon(Icons.north_east, size: 14, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
