import 'package:flutter/material.dart';
import 'package:yaru/yaru.dart';

import '../../extensions/platform_x.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.body});

  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isMobile
          ? null
          : const YaruWindowTitleBar(
              border: BorderSide.none,
              backgroundColor: Colors.transparent,
            ),
      body:
          body ??
          Center(
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/icon.png', height: 250, width: 250),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: isLinux
                          ? const YaruCircularProgressIndicator()
                          : const CircularProgressIndicator.adaptive(),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}
