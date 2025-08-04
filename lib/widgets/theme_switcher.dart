import 'package:flutter/material.dart';
import 'package:weathor/utils/app_theme.dart';

class ThemeSwitcher extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  const ThemeSwitcher({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<ThemeSwitcher> createState() => _ThemeSwitcherState();
}

class _ThemeSwitcherState extends State<ThemeSwitcher>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    if (widget.isDarkMode) {
      _animationController.reverse();
    } else {
      _animationController.forward();
    }
    widget.onThemeChanged(!widget.isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleTheme,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 60,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: LinearGradient(
            colors: widget.isDarkMode
                ? [Colors.grey[800]!, Colors.grey[600]!]
                : [Colors.orange[300]!, Colors.yellow[300]!],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Sun icon (visible in light mode)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: widget.isDarkMode ? 0.0 : 1.0,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 30,
                  height: 30,
                  child: const Center(
                    child: Icon(
                      Icons.wb_sunny,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
            // Moon icon (visible in dark mode)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: widget.isDarkMode ? 1.0 : 0.0,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 30,
                  height: 30,
                  child: const Center(
                    child: Icon(
                      Icons.nightlight_round,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
            // Sliding circle
            AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: widget.isDarkMode
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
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