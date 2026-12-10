import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/design_system/theme/app_colors.dart';

class DaymarkSplashScreen extends StatefulWidget {
  const DaymarkSplashScreen({required this.onAnimationComplete, super.key});

  final VoidCallback onAnimationComplete;

  @override
  State<DaymarkSplashScreen> createState() => _DaymarkSplashScreenState();
}

class _DaymarkSplashScreenState extends State<DaymarkSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  bool _didNotifyCompletion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _scale = Tween<double>(begin: 0.985, end: 1).animate(curved);
    _controller.addStatusListener(_handleAnimationStatus);
    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_didNotifyCompletion) {
      _didNotifyCompletion = true;
      widget.onAnimationComplete();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleAnimationStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandWhite,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Semantics(
                label: 'DAYMARK',
                image: true,
                child: Image.asset(
                  AppAssets.horizontalLogo,
                  width: 280,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
