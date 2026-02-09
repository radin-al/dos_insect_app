import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class XAppLogo extends StatelessWidget {
  const XAppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'E',
          style: GoogleFonts.poppins(
            textStyle: Theme.of(context).textTheme.displayLarge!.copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Text(
          'Book',
          style: GoogleFonts.poppins(
            textStyle: Theme.of(context).textTheme.displayLarge!.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ],
    );
  }
}
