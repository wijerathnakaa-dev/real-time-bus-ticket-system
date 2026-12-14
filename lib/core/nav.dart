import 'package:flutter/material.dart';

/// Small navigation helpers used by every screen.
Future<T?> push<T>(BuildContext context, Widget page) => Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => page));

void goHome(BuildContext context, Widget page) =>
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => page), (route) => false);
