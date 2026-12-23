import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A photo over the whole screen with [children] at the bottom, for the
/// screens before the app itself. Looks the same in light and dark.
class PhotoBackdrop extends StatelessWidget {
  const PhotoBackdrop({super.key, required this.asset, required this.children});

  static const dusk = 'assets/demo/prau/prau-09.jpg';
  static const dawn = 'assets/demo/prau/prau-02.jpg';

  final String asset;
  final List<Widget> children;

  /// The main action: ink on light, whatever the theme.
  static final ButtonStyle mainButton = FilledButton.styleFrom(
    backgroundColor: const Color(0xFFF2F2F0),
    foregroundColor: const Color(0xFF111214),
  );

  static final ButtonStyle secondButton = OutlinedButton.styleFrom(
    backgroundColor: Colors.white.withValues(alpha: 0.1),
    foregroundColor: Colors.white,
    side: BorderSide(color: Colors.white.withValues(alpha: 0.55), width: 1.5),
  );

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B0B0C),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true),
            // Keeps the status bar readable on a bright sky.
            const Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x59000000), Color(0x00000000)],
                    ),
                  ),
                ),
              ),
            ),
            // The content sits at the bottom and scrolls when large text or a
            // low screen leaves too little room. The shade grows with it.
            LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                reverse: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 96, 20, 0),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, 0.3, 1],
                            colors: [Color(0x00080C10), Color(0xA6080C10), Color(0xE6080C10)],
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          minimum: const EdgeInsets.only(bottom: 28),
                          child: DefaultTextStyle.merge(
                            style: const TextStyle(color: Colors.white),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: children,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
