import 'package:flutter/material.dart';

class NativeBackendVideo extends StatelessWidget {
  const NativeBackendVideo({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
