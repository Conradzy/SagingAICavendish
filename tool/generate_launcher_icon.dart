// ignore_for_file: avoid_print

import 'dart:io';

/// Renders splash-matched launcher PNG and applies flutter_launcher_icons.
void main() {
  print('Generating splash-matched launcher icon...');
  final gen = Process.runSync('dart', ['run', 'tool/generate_launcher_icon_asset.dart'], runInShell: true);
  stdout.write(gen.stdout);
  stderr.write(gen.stderr);
  if (gen.exitCode != 0) exit(gen.exitCode);

  print('Applying launcher icons...');
  final icons = Process.runSync('dart', ['run', 'flutter_launcher_icons'], runInShell: true);
  stdout.write(icons.stdout);
  stderr.write(icons.stderr);
  exit(icons.exitCode);
}
