// PR 검증 실행기.
//
// 시나리오 integration test 를 고른 기기에서 실행하고, 테스트가 출력하는 표시줄에
// 맞춰 화면을 녹화·캡처합니다. macOS·Windows·Linux 에서 같은 명령으로 동작합니다.
//
// 사용법:
//   dart run .claude/skills/pr-verify/scripts/verify.dart \
//     --device <기기 id> --name <결과 폴더 이름> \
//     [--test integration_test/pr_verify_test.dart] [--out build/pr-media] \
//     [-- <flutter test 에 그대로 넘길 인자, 예: --dart-define=API_BASE_URL=...>]
//
// 테스트가 출력하는 표시줄:
//   PR_VERIFY_RECORD_START   녹화 시작
//   PR_VERIFY_SHOT:<이름>     캡처 한 장
//   PR_VERIFY_RECORD_STOP    녹화 종료
//
// 녹화: iOS 시뮬레이터는 `xcrun simctl io recordVideo`, Android 는
// `adb shell screenrecord`. 그 밖의 기기(iOS 실기기·데스크톱·웹)는 녹화·캡처 없이
// 테스트만 실행합니다. ffmpeg 가 있으면 MP4 를 줄이고 미리보기 GIF 를 만듭니다.
//
// 결과: <out>/<name>/ 에 verify.mp4, preview.gif, shots/*.png, flutter_test.log,
// result.json. 종료 코드는 flutter test 의 종료 코드입니다.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final options = _Options.parse(args);
  final device = await _findDevice(options.deviceId);
  final outDir = Directory('${options.outRoot}/${options.name}');
  if (outDir.existsSync()) outDir.deleteSync(recursive: true);
  Directory('${outDir.path}/shots').createSync(recursive: true);

  final capture = _Capture.forDevice(device, outDir);
  if (!capture.canRecord) {
    _say('! ${device.name}(${device.platform}) 는 녹화·캡처를 지원하지 않아 테스트만 실행합니다.');
  }

  final log = File('${outDir.path}/flutter_test.log').openWrite();
  final testArgs = [
    'test',
    options.testPath,
    '-d',
    device.id,
    ...options.passThrough,
  ];
  _say('==> flutter ${testArgs.join(' ')}');
  final process = await Process.start(
    'flutter',
    testArgs,
    runInShell: Platform.isWindows,
  );

  final shots = <String>[];
  final stderrDone = process.stderr
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .forEach((line) {
        log.writeln(line);
        stderr.writeln(line);
      });

  await for (final line
      in process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())) {
    log.writeln(line);
    stdout.writeln(line);
    final marker = _markerPattern.firstMatch(line);
    if (marker == null || !capture.canRecord) continue;
    final shotName = marker.group(2);
    if (shotName != null) {
      final file = await capture.screenshot(shots.length + 1, shotName);
      if (file != null) shots.add(file);
    } else if (marker.group(1) == 'RECORD_START') {
      await capture.startRecording();
    } else if (marker.group(1) == 'RECORD_STOP') {
      await capture.stopRecording();
    }
  }

  final exitCode = await process.exitCode;
  await stderrDone;
  await capture.stopRecording();
  await log.close();

  final video = await _finishVideo(outDir);
  final result = {
    'device': {
      'id': device.id,
      'name': device.name,
      'platform': device.platform,
    },
    'testPassed': exitCode == 0,
    'testExitCode': exitCode,
    'video': video?.path,
    'videoBytes': video?.lengthSync(),
    'gif': File('${outDir.path}/preview.gif').existsSync()
        ? '${outDir.path}/preview.gif'
        : null,
    'shots': shots,
    'log': '${outDir.path}/flutter_test.log',
  };
  File('${outDir.path}/result.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(result));
  _say('');
  _say(exitCode == 0 ? '✓ 시나리오 통과' : '✗ 시나리오 실패 (종료 코드 $exitCode)');
  _say('  결과: ${outDir.path}/result.json');
  exit(exitCode);
}

final _markerPattern = RegExp(
  r'PR_VERIFY_(RECORD_START|RECORD_STOP|SHOT:(.+))$',
);

void _say(String message) => stdout.writeln(message);

class _Options {
  _Options({
    required this.deviceId,
    required this.name,
    required this.testPath,
    required this.outRoot,
    required this.passThrough,
  });

  factory _Options.parse(List<String> args) {
    final values = <String, String>{};
    final passThrough = <String>[];
    for (var i = 0; i < args.length; i++) {
      if (args[i] == '--') {
        passThrough.addAll(args.sublist(i + 1));
        break;
      }
      if (args[i].startsWith('--') && i + 1 < args.length) {
        values[args[i].substring(2)] = args[++i];
      }
    }
    final deviceId = values['device'];
    final name = values['name'];
    if (deviceId == null || name == null) {
      stderr.writeln(
        '사용법: dart run verify.dart --device <기기 id> --name <이름> '
        '[--test <경로>] [--out <폴더>] [-- <flutter test 인자>]',
      );
      exit(64);
    }
    return _Options(
      deviceId: deviceId,
      name: name.replaceAll(RegExp(r'[^\w.-]'), '-'),
      testPath: values['test'] ?? 'integration_test/pr_verify_test.dart',
      outRoot: values['out'] ?? 'build/pr-media',
      passThrough: passThrough,
    );
  }

  final String deviceId;
  final String name;
  final String testPath;
  final String outRoot;
  final List<String> passThrough;
}

class _Device {
  _Device({
    required this.id,
    required this.name,
    required this.platform,
    required this.isEmulator,
  });

  final String id;
  final String name;
  final String platform;
  final bool isEmulator;

  bool get isIosSimulator => platform.startsWith('ios') && isEmulator;
  bool get isAndroid => platform.startsWith('android');
}

Future<_Device> _findDevice(String idOrName) async {
  final result = await Process.run(
    'flutter',
    ['devices', '--machine'],
    runInShell: Platform.isWindows,
    // 기기 이름에 한글이 들어갈 수 있어 Windows 기본 인코딩 대신 UTF-8 로 읽습니다.
    stdoutEncoding: utf8,
  );
  final output = result.stdout as String;
  final start = output.indexOf('[');
  final devices = start < 0
      ? const <dynamic>[]
      : jsonDecode(output.substring(start)) as List<dynamic>;
  for (final raw in devices) {
    final device = raw as Map<String, dynamic>;
    if (device['id'] == idOrName || device['name'] == idOrName) {
      return _Device(
        id: device['id'] as String,
        name: device['name'] as String,
        platform: device['targetPlatform'] as String,
        isEmulator: device['emulator'] == true,
      );
    }
  }
  stderr.writeln('기기를 찾지 못했습니다: $idOrName (flutter devices 로 확인)');
  exit(66);
}

/// 기기 종류별 녹화·캡처 방법.
class _Capture {
  _Capture._(this._device, this._outDir);

  factory _Capture.forDevice(_Device device, Directory outDir) =>
      _Capture._(device, outDir);

  static const _androidVideoPath = '/sdcard/pr_verify.mp4';

  final _Device _device;
  final Directory _outDir;
  Process? _recording;

  bool get canRecord => _device.isIosSimulator || _device.isAndroid;

  String get _rawVideoPath => '${_outDir.path}/raw.mp4';

  Future<void> startRecording() async {
    if (_recording != null) return;
    if (_device.isIosSimulator) {
      final process = await Process.start('xcrun', [
        'simctl',
        'io',
        _device.id,
        'recordVideo',
        '--codec=h264',
        '--force',
        _rawVideoPath,
      ]);
      _recording = process;
      // simctl 은 녹화가 실제로 시작되면 stderr 에 "Recording started" 를 출력합니다.
      final started = Completer<void>();
      process.stderr.transform(utf8.decoder).listen((text) {
        if (text.contains('Recording started') && !started.isCompleted) {
          started.complete();
        }
      });
      await started.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () => _say('! 녹화 시작 신호를 받지 못했습니다. 계속 진행합니다.'),
      );
    } else if (_device.isAndroid) {
      // screenrecord 는 한 번에 최대 180초까지 녹화합니다.
      _recording = await Process.start('adb', [
        '-s',
        _device.id,
        'shell',
        'screenrecord',
        '--time-limit',
        '180',
        '--bit-rate',
        '6000000',
        _androidVideoPath,
      ], runInShell: Platform.isWindows);
      await Future<void>.delayed(const Duration(milliseconds: 800));
    }
    _say('==> 녹화 시작');
  }

  Future<void> stopRecording() async {
    final process = _recording;
    if (process == null) return;
    _recording = null;
    if (_device.isIosSimulator) {
      // SIGINT 로 멈춰야 파일이 정상적으로 닫힙니다.
      process.kill(ProcessSignal.sigint);
      await process.exitCode.timeout(
        const Duration(seconds: 20),
        onTimeout: () => -1,
      );
    } else if (_device.isAndroid) {
      await _adb(['shell', 'pkill', '-INT', 'screenrecord']);
      await process.exitCode.timeout(
        const Duration(seconds: 15),
        onTimeout: () => -1,
      );
      await Future<void>.delayed(const Duration(seconds: 1));
      await _adb(['pull', _androidVideoPath, _rawVideoPath]);
      await _adb(['shell', 'rm', '-f', _androidVideoPath]);
    }
    _say('==> 녹화 종료');
  }

  Future<String?> screenshot(int index, String name) async {
    final safeName = name.trim().replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-');
    final path =
        '${_outDir.path}/shots/${index.toString().padLeft(2, '0')}-$safeName.png';
    if (_device.isIosSimulator) {
      await Process.run('xcrun', [
        'simctl',
        'io',
        _device.id,
        'screenshot',
        path,
      ]);
    } else if (_device.isAndroid) {
      final process = await Process.start('adb', [
        '-s',
        _device.id,
        'exec-out',
        'screencap',
        '-p',
      ], runInShell: Platform.isWindows);
      final sink = File(path).openWrite();
      await process.stdout.pipe(sink);
      await process.exitCode;
    }
    if (!File(path).existsSync()) return null;
    _say('==> 캡처 $path');
    return path;
  }

  Future<void> _adb(List<String> args) => Process.run('adb', [
    '-s',
    _device.id,
    ...args,
  ], runInShell: Platform.isWindows);
}

/// raw.mp4 를 PR 에 올리기 좋은 verify.mp4 로 만들고, 가능하면 preview.gif 도 만듭니다.
Future<File?> _finishVideo(Directory outDir) async {
  final raw = File('${outDir.path}/raw.mp4');
  if (!raw.existsSync()) return null;
  final video = File('${outDir.path}/verify.mp4');
  if (!await _hasFfmpeg()) {
    _say('! ffmpeg 가 없어 원본 MP4 를 그대로 쓰고 GIF 는 만들지 않습니다.');
    raw.renameSync(video.path);
    return video;
  }
  final encoded = await _ffmpeg([
    '-i',
    raw.path,
    '-vf',
    "scale='min(720,iw)':-2",
    '-c:v',
    'libx264',
    '-preset',
    'veryfast',
    '-crf',
    '28',
    '-pix_fmt',
    'yuv420p',
    '-movflags',
    '+faststart',
    '-an',
    video.path,
  ]);
  if (encoded) {
    raw.deleteSync();
  } else {
    _say('! MP4 압축에 실패해 원본을 그대로 씁니다.');
    raw.renameSync(video.path);
  }
  await _ffmpeg([
    '-i',
    video.path,
    '-vf',
    'fps=8,scale=280:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse',
    '${outDir.path}/preview.gif',
  ]);
  if (video.lengthSync() > 10 * 1024 * 1024) {
    _say('! verify.mp4 가 10MB 를 넘습니다. GitHub 웹에 끌어다 놓으려면 시나리오를 줄여 주세요.');
  }
  return video;
}

Future<bool> _hasFfmpeg() async {
  try {
    final result = await Process.run('ffmpeg', [
      '-version',
    ], runInShell: Platform.isWindows);
    return result.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

Future<bool> _ffmpeg(List<String> args) async {
  final result = await Process.run('ffmpeg', [
    '-y',
    '-loglevel',
    'error',
    ...args,
  ], runInShell: Platform.isWindows);
  if (result.exitCode != 0) stderr.writeln(result.stderr);
  return result.exitCode == 0;
}
