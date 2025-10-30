import 'package:flutter/material.dart';

Widget gradient() => Container(
  decoration: const BoxDecoration(
    gradient: LinearGradient(
      colors: [Colors.black87, Colors.transparent, Colors.black87],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [0.0, 0.5, 1.0],
    ),
  ),
);
