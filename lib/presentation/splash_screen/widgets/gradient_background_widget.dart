import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class GradientBackgroundWidget extends StatefulWidget {
  final Widget child;

  const GradientBackgroundWidget({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  State<GradientBackgroundWidget> createState() =>
      _GradientBackgroundWidgetState();
}

class _GradientBackgroundWidgetState extends State<GradientBackgroundWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _gradientAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _gradientAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _gradientAnimation,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  const Color(0xFFFAFBFC), // Very light blue-gray
                  const Color(0xFFF8F9FA), // Very light warm gray
                  _gradientAnimation.value,
                )!,
                Color.lerp(
                  const Color(0xFFF5F7FA), // Very light cool gray
                  const Color(0xFFF8F9FA), // Very light warm gray
                  _gradientAnimation.value,
                )!,
                Color.lerp(
                  const Color(0xFFF8F9FA), // Very light warm gray
                  const Color(0xFFF5F7FA), // Very light cool gray
                  _gradientAnimation.value,
                )!,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}
