import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movie_explorer/app.dart';

void main() {
  runApp(const ProviderScope(child: MovieExplorerApp()));
}
