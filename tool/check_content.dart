import 'dart:io';

const bannedPhrases = <String>[
  'dive into',
  'unleash the',
  'game-changing',
  'revolutionary',
  'transformative',
  'leverage',
  'optimize',
  'unlock potential',
  'unlock the secrets',
  'transform your life',
];

void main() {
  final roots = [
    Directory('lib'),
    Directory('docs'),
    Directory('test'),
    Directory('tool'),
    File('claude.md'),
    File('README.md'),
  ];
  final issues = <String>[];

  for (final root in roots) {
    if (root is Directory) {
      if (!root.existsSync()) continue;
      for (final entity in root.listSync(recursive: true)) {
        if (entity is File) _scan(entity, issues);
      }
    } else if (root is File && root.existsSync()) {
      _scan(root, issues);
    }
  }

  if (issues.isNotEmpty) {
    stderr.writeln(issues.join('\n'));
    exitCode = 1;
    return;
  }
  stdout.writeln('Content writing checks passed.');
}

void _scan(File file, List<String> issues) {
  if (file.path == 'tool/check_content.dart') return;
  const textExtensions = {'.dart', '.md', '.txt', '.json', '.yaml', '.yml'};
  if (!textExtensions.contains(_extension(file.path))) return;
  final text = file.readAsStringSync();
  final lower = text.toLowerCase();
  if (text.contains('\u2014') || text.contains('\u2013')) {
    issues.add('${file.path}: contains an em dash or en dash');
  }
  for (final phrase in bannedPhrases) {
    if (lower.contains(phrase)) {
      issues.add('${file.path}: contains banned phrase "$phrase"');
    }
  }
}

String _extension(String path) {
  final dot = path.lastIndexOf('.');
  return dot == -1 ? '' : path.substring(dot).toLowerCase();
}
