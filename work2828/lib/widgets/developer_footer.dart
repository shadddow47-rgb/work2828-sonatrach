import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Signature band shown at the bottom of every screen
/// "SOUDANI.AK...INST" — the developer/owner signature for this app build.
class DeveloperFooter extends StatelessWidget {
  const DeveloperFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.paleOrange.withOpacity(0.45),
        border: Border(top: BorderSide(color: AppTheme.primaryOrange, width: 0.8)),
      ),
      width: double.infinity,
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.code_rounded, size: 14, color: AppTheme.primaryOrange),
            const SizedBox(width: 6),
            const Text(
              'Développé par ',
              style: TextStyle(
                color: AppTheme.grayText,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Text(
              'SOUDANI.AK...INST',
              style: TextStyle(
                color: AppTheme.deepOrange,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
