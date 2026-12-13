import 'package:flutter/material.dart';

import '../theme.dart';

/// Kotak bergaya arkade: border hitam tebal + bayangan keras tanpa blur.
class PixelFrame extends StatelessWidget {
  const PixelFrame({
    super.key,
    required this.child,
    this.color = AppColors.panel,
    this.padding = const EdgeInsets.all(12),
    this.borderWidth = 3,
    this.shadowOffset = const Offset(3, 3),
    this.width,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final double borderWidth;
  final Offset shadowOffset;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.black, width: borderWidth),
        boxShadow: shadowOffset == Offset.zero
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: AppColors.black,
                  offset: shadowOffset,
                  blurRadius: 0,
                  spreadRadius: 0,
                ),
              ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Colors.white.withValues(alpha: 0.07),
              Colors.transparent,
            ],
          ),
        ),
        child: child,
      ),
    );
  }
}

class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    this.onPressed,
    this.primary = false,
    this.height = 50,
    this.fontSize = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final double height;
  final double fontSize;
  final EdgeInsets padding;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final Color bg = widget.primary ? AppColors.accent : AppColors.panel;
    final Color fg = widget.primary ? AppColors.ink : AppColors.fg;

    return Padding(
      padding: const EdgeInsets.only(right: 3, bottom: 3),
      child: Transform.translate(
        offset: _down ? const Offset(2, 2) : Offset.zero,
        child: Semantics(
          button: true,
          label: widget.label,
          enabled: widget.onPressed != null,
          onTap: widget.onPressed,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _setDown(true),
            onTapUp: (_) => _setDown(false),
            onTapCancel: () => _setDown(false),
            onTap: widget.onPressed,
            child: Container(
              height: widget.height,
              padding: widget.padding,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Color.lerp(bg, Colors.white, 0.13)!,
                    bg,
                  ],
                ),
                border: Border.all(color: AppColors.black, width: 3),
              ),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: pixelText(
                  size: widget.fontSize,
                  weight: FontWeight.w700,
                  color: fg,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PixelChip extends StatelessWidget {
  const PixelChip({
    super.key,
    required this.label,
    this.color = AppColors.panel,
    this.textColor = AppColors.fg,
    this.fontSize = 13,
    this.borderWidth = 2,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  });

  final String label;
  final Color color;
  final Color textColor;
  final double fontSize;
  final double borderWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppColors.black, width: borderWidth),
      ),
      child: Text(
        label,
        style: pixelText(
          size: fontSize,
          color: textColor,
          weight: FontWeight.w600,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Judul layar dengan tombol kembali bergaya tombol arkade.
class PixelHeader extends StatelessWidget {
  const PixelHeader({super.key, required this.title, this.onBack, this.trailing});

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (onBack != null) ...<Widget>[
          SizedBox(
            width: 46,
            child: PixelButton(
              label: '\u25C0',
              height: 42,
              fontSize: 14,
              onPressed: onBack,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: pixelText(
              size: 23,
              weight: FontWeight.w700,
              letterSpacing: 1,
              shadows: kHardShadow,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Latar titik-titik halus supaya layar tidak terasa kosong.
class DotGridPainter extends CustomPainter {
  const DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = const Color(0xFF23253A)
      ..isAntiAlias = false;
    for (double y = 6; y < size.height; y += 16) {
      for (double x = 6; x < size.width; x += 16) {
        canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter oldDelegate) => false;
}

/// Scaffold dasar semua layar mockup: lebar maksimal 460 seperti HTML asli.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.child,
    this.scroll = true,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 19, 19),
  });

  final Widget child;
  final bool scroll;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: DotGridPainter())),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: scroll
                    ? SingleChildScrollView(padding: padding, child: child)
                    : Padding(padding: padding, child: child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
