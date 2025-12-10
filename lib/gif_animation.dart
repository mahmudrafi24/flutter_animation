import 'package:flutter/material.dart';

class GifAnimation extends StatelessWidget {
  const GifAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Image.asset(
        'assets/gif/Splash32-ezgif.com-crop.gif',
        height: MediaQuery.of(context).size.height,
      ),
    );
  }
}
