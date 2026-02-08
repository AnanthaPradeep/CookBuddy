import "package:flutter/material.dart";

class SectionLoader extends StatelessWidget {
  const SectionLoader({super.key, this.height = 120});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          _SkeletonBlock(height: 16, widthFactor: 0.5),
          SizedBox(height: 12),
          _SkeletonBlock(height: 200, widthFactor: 1),
          SizedBox(height: 16),
          _SkeletonBlock(height: 16, widthFactor: 0.4),
          SizedBox(height: 12),
          _SkeletonBlock(height: 140, widthFactor: 1),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatefulWidget {
  const _SkeletonBlock({required this.height, required this.widthFactor});

  final double height;
  final double widthFactor;

  @override
  State<_SkeletonBlock> createState() => _SkeletonBlockState();
}

class _SkeletonBlockState extends State<_SkeletonBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.45, end: 0.85).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: AnimatedBuilder(
        animation: _opacity,
        builder: (context, child) {
          return Opacity(opacity: _opacity.value, child: child);
        },
        child: FractionallySizedBox(
          widthFactor: widget.widthFactor,
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}
