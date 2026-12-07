import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'asset_image.dart';
import 'settings_button.dart';

class AuthBackground extends StatelessWidget {
  final String backgroundPath;
  final String title;
  final Widget child;
  final void Function(Locale) onLocaleChanged;
  final bool alignLeftOnWideScreen;

  const AuthBackground({
    super.key,
    required this.backgroundPath,
    required this.title,
    required this.child,
    required this.onLocaleChanged,
    this.alignLeftOnWideScreen = true,
  });

  Widget _buildResponsiveBackground(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final aspectRatio = height > 0 ? width / height : 1.0;

    // 78.jpg is a wide landscape photo (~1.94:1). On landscape screens, cover
    // fills the viewport naturally while keeping the right-side arch visible.
    if (aspectRatio >= 1.25) {
      return AssetImageWidget(
        path: backgroundPath,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        alignment: aspectRatio < 1.65
            ? const Alignment(0.3, 0.0)
            : Alignment.center,
        filterQuality: FilterQuality.high,
        fallbackIcon: Icons.travel_explore,
      );
    }

    // On portrait/narrow screens, show the entire uncropped image across the
    // width at the top over a soft blurred backdrop so nothing is cropped out
    // or stretched.
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: AssetImageWidget(
            path: backgroundPath,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.low,
            fallbackIcon: Icons.travel_explore,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.16),
          ),
        ),
        AssetImageWidget(
          path: backgroundPath,
          width: width,
          fit: BoxFit.fitWidth,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          fallbackIcon: Icons.travel_explore,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            shadows: [
              Shadow(
                offset: Offset(0, 1),
                blurRadius: 0.0,
                color: Colors.black,
              ),
              Shadow(
                offset: Offset(1, 0),
                blurRadius: 0.0,
                color: Colors.black,
              ),
              Shadow(
                offset: Offset(-1, 0),
                blurRadius: 0.0,
                color: Colors.black,
              ),
              Shadow(
                offset: Offset(0, -1),
                blurRadius: 0.0,
                color: Colors.black,
              ),
            ],
          ),
        ),
        actions: [SettingsButton(onLocaleChanged: onLocaleChanged)],
      ),
      body: LayoutBuilder(
        builder: (context, screenConstraints) {
          final isPortrait =
              screenConstraints.maxHeight > 0 &&
              (screenConstraints.maxWidth / screenConstraints.maxHeight) < 1.25;

          return Stack(
            fit: StackFit.expand,
            children: [
              _buildResponsiveBackground(screenConstraints),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final alignLeft =
                        alignLeftOnWideScreen && constraints.maxWidth >= 600;
                    final minContentHeight =
                        (constraints.maxHeight - 48).clamp(0.0, double.infinity);

                    final Alignment alignment;
                    if (alignLeft) {
                      alignment = Alignment.centerLeft;
                    } else if (isPortrait) {
                      alignment = Alignment.bottomCenter;
                    } else {
                      alignment = Alignment.center;
                    }

                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: alignLeft ? 48 : 24,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: minContentHeight),
                        child: Align(
                          alignment: alignment,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Card(
                              elevation: 8,
                              color: theme.colorScheme.surface.withValues(
                                alpha: 0.93,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
