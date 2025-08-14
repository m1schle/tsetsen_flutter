import 'package:flutter/material.dart';
import 'package:tsetsen_flutter/app/constants.dart';

class InitialPage extends StatelessWidget {
  const InitialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Slogan behind the logo (faint, centered)
          Center(
            child: IgnorePointer(
              child: Text(
                AppConstants.slogan,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: Colors.black.withOpacity(0.08),
                ),
              ),
            ),
          ),

          // Centered logo
          Center(
            child: Image.asset(
              'assets/logo.png',
              width: 160,
              height: 160,
              fit: BoxFit.contain,
            ),
          ),

          // Version bottom-center
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: Text(
              AppConstants.version,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black.withOpacity(0.45),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
