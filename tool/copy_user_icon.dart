// ignore_for_file: avoid_print

import 'dart:io';

/// Copies the user-provided launcher icon from Cursor assets into the project.
void main() {
  const assetsDir =
      r'C:\Users\raymo\.cursor\projects\c-Users-raymo-OneDrive-Documents-bananacavendish\assets';
  const dest = r'assets\images\saging_app_icon.png';

  final dir = Directory(assetsDir);
  if (!dir.existsSync()) {
    stderr.writeln('Assets dir not found: $assetsDir');
    exit(1);
  }

  File? source;
  for (final entity in dir.listSync()) {
    if (entity is File && entity.path.contains('eb724970')) {
      source = entity;
      break;
    }
  }

  source ??= File('$assetsDir${Platform.pathSeparator}C_E070~1.PNG');

  if (!source.existsSync()) {
    stderr.writeln('Source icon not found in $assetsDir');
    exit(1);
  }

  final bytes = source.readAsBytesSync();
  final out = File(dest);
  out.parent.createSync(recursive: true);
  out.writeAsBytesSync(bytes);
  print('Copied ${bytes.length} bytes from ${source.path}');
}
