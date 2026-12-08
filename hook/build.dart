import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

Future<void> main(List<String> args) => build(args, (input, output) async {
  if (!input.config.buildCodeAssets) return;
  final code = input.config.code;
  final goOS = switch (code.targetOS) {
    OS.android => 'android',
    OS.linux => 'linux',
    OS.macOS => 'darwin',
    OS.windows when code.targetArchitecture == Architecture.x64 => 'windows',
    _ => null,
  };
  final goArch = switch (code.targetArchitecture) {
    Architecture.arm => 'arm',
    Architecture.arm64 => 'arm64',
    Architecture.x64 => 'amd64',
    _ => null,
  };
  if (goOS == null || goArch == null) return;

  final source = input.packageRoot.resolve('native/torrent_engine/');
  await for (final entity in Directory.fromUri(source).list()) {
    if (entity is File && RegExp(r'\.(go|mod|sum)$').hasMatch(entity.path)) {
      output.dependencies.add(entity.uri);
    }
  }

  final libraryName = switch (goOS) {
    'darwin' => 'libtvbox_torrent.dylib',
    'windows' => 'tvbox_torrent.dll',
    _ => 'libtvbox_torrent.so',
  };
  final asset = input.outputDirectory.resolve(libraryName);
  await Directory.fromUri(input.outputDirectory).create(recursive: true);
  final compiler = code.cCompiler;
  final environment = <String, String>{
    'GOOS': goOS,
    'GOARCH': goArch,
    'CGO_ENABLED': '1',
    if (compiler != null) 'CC': compiler.compiler.toFilePath(),
  };
  if (goOS == 'android') {
    if (compiler == null) {
      throw StateError('The Android NDK C compiler is required for P2P.');
    }
    final triple = switch (goArch) {
      'arm' => 'armv7a-linux-androideabi',
      'arm64' => 'aarch64-linux-android',
      _ => 'x86_64-linux-android',
    };
    final target = '--target=$triple${code.android.targetNdkApi}';
    environment['CGO_CFLAGS'] = target;
    environment['CGO_LDFLAGS'] = '$target -Wl,-z,max-page-size=16384';
    if (goArch == 'arm') environment['GOARM'] = '7';
  } else if (goOS == 'windows') {
    // Go's cgo needs a GCC-compatible Windows compiler.
    environment['CC'] = Platform.isWindows ? 'gcc' : 'x86_64-w64-mingw32-gcc';
  } else if (goOS == 'darwin') {
    final sdk = await Process.run('xcrun', [
      '--sdk',
      'macosx',
      '--show-sdk-path',
    ]);
    if (sdk.exitCode != 0) {
      throw StateError('The macOS SDK is required for P2P.\n${sdk.stderr}');
    }
    environment['SDKROOT'] = (sdk.stdout as String).trim();
    final version = code.macOS.deploymentVersion;
    environment['MACOSX_DEPLOYMENT_TARGET'] =
        '${version.major}.${version.minor}.${version.patch}';
  }

  final buildResult = await Process.run(
    'go',
    [
      'build',
      '-mod=readonly',
      '-trimpath',
      '-tags=disable_libutp',
      '-buildmode=c-shared',
      switch (goOS) {
        'darwin' =>
          '-ldflags=-s -w -extldflags=-Wl,-headerpad_max_install_names',
        // Pion's Android interface discovery uses anet's zone cache bindings.
        'android' => '-ldflags=-s -w -checklinkname=0',
        'windows' => '-ldflags=-s -w -extldflags=-static',
        _ => '-ldflags=-s -w',
      },
      '-o',
      asset.toFilePath(),
      '.',
    ],
    workingDirectory: source.toFilePath(),
    environment: environment,
  );
  if (buildResult.exitCode != 0) {
    throw StateError('Go torrent library build failed.\n${buildResult.stderr}');
  }
  output.assets.code.add(
    CodeAsset(
      package: input.packageName,
      name: 'torrent_engine',
      linkMode: DynamicLoadingBundled(),
      file: asset,
    ),
  );
});
