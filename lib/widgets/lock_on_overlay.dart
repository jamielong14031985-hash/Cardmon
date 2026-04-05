import 'package:flutter/material.dart';

class LockOnOverlay extends StatelessWidget {
  const LockOnOverlay({
    super.key,
    required this.isLocked,
    required this.isScanning,
    required this.pulse,
    required this.statusText,
  });

  final bool isLocked;
  final bool isScanning;
  final Animation<double> pulse;
  final String statusText;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final frameWidth = constraints.maxWidth * 0.74;
          final frameHeight = frameWidth * 1.4;

          return Stack(
            children: [
              Center(
                child: SizedBox(
                  width: frameWidth,
                  height: frameHeight,
                  child: AnimatedBuilder(
                    animation: pulse,
                    builder: (context, child) {
                      final scale = isLocked ? 1.0 : (0.985 + (pulse.value * 0.03));
                      return Transform.scale(
                        scale: scale,
                        child: child,
                      );
                    },
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isLocked
                                    ? Colors.lightGreenAccent
                                    : Colors.redAccent.withValues(alpha: 0.95),
                                width: isLocked ? 3.5 : 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isLocked
                                      ? Colors.lightGreenAccent.withValues(alpha: 0.35)
                                      : Colors.redAccent.withValues(alpha: 0.25),
                                  blurRadius: isLocked ? 26 : 18,
                                  spreadRadius: isLocked ? 3 : 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                        _Corner(top: 0, left: 0, locked: isLocked),
                        _Corner(top: 0, right: 0, locked: isLocked),
                        _Corner(bottom: 0, left: 0, locked: isLocked),
                        _Corner(bottom: 0, right: 0, locked: isLocked),
                        if (isScanning || isLocked)
                          _ScanLine(
                            locked: isLocked,
                          ),
                        if (isLocked)
                          const Center(
                            child: _LockBadge(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 40,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isLocked
                            ? Colors.lightGreenAccent.withValues(alpha: 0.65)
                            : Colors.redAccent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      statusText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isLocked ? Colors.lightGreenAccent : Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.locked,
  });

  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = locked ? Colors.lightGreenAccent : Colors.redAccent;

    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Align(
        alignment: Alignment(
          left != null ? -1 : 1,
          top != null ? -1 : 1,
        ),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            border: Border(
              top: top != null ? BorderSide(color: color, width: 5) : BorderSide.none,
              left: left != null ? BorderSide(color: color, width: 5) : BorderSide.none,
              right: right != null ? BorderSide(color: color, width: 5) : BorderSide.none,
              bottom: bottom != null ? BorderSide(color: color, width: 5) : BorderSide.none,
            ),
            borderRadius: BorderRadius.only(
              topLeft: top != null && left != null ? const Radius.circular(16) : Radius.zero,
              topRight: top != null && right != null ? const Radius.circular(16) : Radius.zero,
              bottomLeft: bottom != null && left != null ? const Radius.circular(16) : Radius.zero,
              bottomRight: bottom != null && right != null ? const Radius.circular(16) : Radius.zero,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanLine extends StatefulWidget {
  const _ScanLine({required this.locked});

  final bool locked;

  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat(reverse: true);

  @override
  void didUpdateWidget(covariant _ScanLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.locked && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lineColor = widget.locked ? Colors.lightGreenAccent : Colors.redAccent;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: 18,
          right: 18,
          top: 24 + (_controller.value * 420),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: lineColor,
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  color: lineColor.withValues(alpha: 0.7),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.lightGreenAccent.withValues(alpha: 0.8),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.lightGreenAccent.withValues(alpha: 0.28),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.gps_fixed, color: Colors.lightGreenAccent),
          SizedBox(width: 8),
          Text(
            'LOCKED ON',
            style: TextStyle(
              color: Colors.lightGreenAccent,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
