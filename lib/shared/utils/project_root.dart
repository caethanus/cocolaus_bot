import 'dart:io';

import 'package:path/path.dart' as p;

/// Raiz do projeto: sobe a partir da pasta atual até achar o pubspec.yaml.
/// Assim o bot funciona rodando da raiz ou de subpastas (ex.: `bin/`).
/// Se não achar (ex.: executável compilado fora do projeto), usa a pasta atual.
final String projectRoot = _findProjectRoot();

String _findProjectRoot() {
  var dir = Directory.current.absolute;
  while (true) {
    if (File(p.join(dir.path, 'pubspec.yaml')).existsSync()) return dir.path;
    final parent = dir.parent;
    if (parent.path == dir.path) return Directory.current.path;
    dir = parent;
  }
}
