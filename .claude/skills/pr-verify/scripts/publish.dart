// PR 검증 결과물을 개인 포크의 미디어 브랜치에 올리고 주소를 출력합니다.
//
// GitHub 는 PR 에 파일을 올리는 공개 API 가 없어서, 영상·캡처를 포크의 별도
// 브랜치(기본 `pr-media`)에 올리고 raw 주소를 PR 본문에 넣습니다. 지금 작업
// 브랜치나 작업 폴더는 건드리지 않고, 임시 index 로 커밋을 만들어 push 합니다.
//
// 사용법:
//   dart run .claude/skills/pr-verify/scripts/publish.dart --name <결과 폴더 이름> \
//     [--out build/pr-media] [--remote origin] [--branch pr-media]
//
// 올리는 파일: verify.mp4, preview.gif, shots/*.png
// 출력: 파일별 raw 주소(JSON). upstream 에는 push 하지 않습니다.
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final values = <String, String>{};
  for (var i = 0; i + 1 < args.length; i += 2) {
    if (args[i].startsWith('--')) values[args[i].substring(2)] = args[i + 1];
  }
  final name = values['name'];
  if (name == null) {
    stderr.writeln(
      '사용법: dart run publish.dart --name <이름> '
      '[--out build/pr-media] [--remote origin] [--branch pr-media]',
    );
    exit(64);
  }
  final remote = values['remote'] ?? 'origin';
  final branch = values['branch'] ?? 'pr-media';
  final dir = Directory('${values['out'] ?? 'build/pr-media'}/$name');
  if (!dir.existsSync()) _fail('결과 폴더가 없습니다: ${dir.path}');

  final remoteUrl = (await _git(['remote', 'get-url', remote])).trim();
  final repo = RegExp(r'github\.com[:/]([^/]+)/([^/]+?)(\.git)?$')
      .firstMatch(remoteUrl);
  if (repo == null) _fail('$remote 가 GitHub 저장소가 아닙니다: $remoteUrl');
  final slug = '${repo.group(1)}/${repo.group(2)}';
  if (slug.toLowerCase() == 'team-ani/moamoa-flutter') {
    _fail('$remote 가 팀 저장소입니다. 개인 포크 remote 를 --remote 로 지정해 주세요.');
  }

  final files = <File>[
    File('${dir.path}/verify.mp4'),
    File('${dir.path}/preview.gif'),
    ...(Directory('${dir.path}/shots').existsSync()
        ? (Directory('${dir.path}/shots').listSync().whereType<File>().toList()
            ..sort((a, b) => a.path.compareTo(b.path)))
        : const <File>[]),
  ].where((file) => file.existsSync()).toList();
  if (files.isEmpty) _fail('올릴 파일이 없습니다: ${dir.path}');

  // 미디어 브랜치의 최신 커밋을 받아 그 위에 쌓습니다. 처음이면 빈 상태에서 시작합니다.
  final trackingRef = 'refs/remotes/$remote/$branch';
  await _git([
    'fetch',
    '--quiet',
    remote,
    '+refs/heads/$branch:$trackingRef',
  ], allowFailure: true);
  final parent = (await _git([
    'rev-parse',
    '--verify',
    '--quiet',
    trackingRef,
  ], allowFailure: true)).trim();

  final indexFile = File('${dir.path}/.publish-index');
  final env = {'GIT_INDEX_FILE': indexFile.absolute.path};
  try {
    if (parent.isEmpty) {
      await _git(['read-tree', '--empty'], env: env);
    } else {
      await _git(['read-tree', parent], env: env);
      await _git([
        'rm',
        '--cached',
        '-r',
        '-q',
        '--ignore-unmatch',
        name,
      ], env: env);
    }
    for (final file in files) {
      final relative = file.path
          .substring(dir.path.length + 1)
          .replaceAll(r'\', '/');
      final path = '$name/$relative';
      final blob = (await _git(['hash-object', '-w', file.path])).trim();
      await _git([
        'update-index',
        '--add',
        '--cacheinfo',
        '100644,$blob,$path',
      ], env: env);
    }
    final tree = (await _git(['write-tree'], env: env)).trim();
    final commit = (await _git([
      'commit-tree',
      tree,
      if (parent.isNotEmpty) ...['-p', parent],
      '-m',
      'chore: $name 검증 영상',
    ])).trim();
    // 미디어 전용 브랜치라 코드 검사(pre-push 훅)는 건너뜁니다.
    await _git([
      'push',
      '--quiet',
      '--no-verify',
      remote,
      '$commit:refs/heads/$branch',
    ]);

    // 주소는 git 이 실제로 저장한 경로로 만듭니다. macOS 는 한글 파일 이름을 풀어쓴(NFD)
    // 형태로 돌려주지만 git 은 모아쓴(NFC) 형태로 저장해서, 파일 목록의 이름을 그대로
    // 쓰면 주소가 404 가 됩니다.
    // Windows 에서는 줄 끝에 \r 이 붙을 수 있어 LineSplitter 로 나눕니다.
    final stored = const LineSplitter()
        .convert(
          await _git([
            '-c',
            'core.quotepath=false',
            'ls-tree',
            '-r',
            '--name-only',
            commit,
            '--',
            name,
          ]),
        )
        .where((line) => line.isNotEmpty);
    final base = 'https://raw.githubusercontent.com/$slug/$commit';
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert({
        'branch': '$slug@$branch',
        'commit': commit,
        'files': {
          for (final path in stored) path: Uri.encodeFull('$base/$path'),
        },
      }),
    );
  } finally {
    if (indexFile.existsSync()) indexFile.deleteSync();
  }
}

Never _fail(String message) {
  stderr.writeln('✗ $message');
  exit(1);
}

Future<String> _git(
  List<String> args, {
  Map<String, String>? env,
  bool allowFailure = false,
}) async {
  final result = await Process.run(
    'git',
    args,
    environment: env,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (result.exitCode != 0 && !allowFailure) {
    _fail('git ${args.join(' ')}\n${result.stderr}');
  }
  return result.stdout as String;
}
