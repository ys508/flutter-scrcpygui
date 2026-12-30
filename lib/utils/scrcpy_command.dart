import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scrcpygui/models/adb_devices.dart';
import 'package:scrcpygui/models/device_info_model.dart';
import 'package:scrcpygui/models/scrcpy_related/scrcpy_config.dart';
import 'package:scrcpygui/models/scrcpy_related/scrcpy_enum.dart';
import 'package:scrcpygui/providers/device_info_provider.dart';
import 'package:scrcpygui/utils/const.dart';
import 'package:scrcpygui/utils/extension.dart';
import 'package:string_extensions/string_extensions.dart';

class ScrcpyCommand {
  /// Splits free-text additional flags on whitespace, keeping
  /// single- or double-quoted values (which may contain spaces)
  /// as a single argument, without the quotes.
  ///
  /// Example: `--vd-name="my display" --flex-display`
  /// becomes `['--vd-name=my display', '--flex-display']`.
  static List<String> parseAdditionalFlags(String flags) {
    final result = <String>[];
    final current = StringBuffer();
    String? quote;

    for (var i = 0; i < flags.length; i++) {
      final char = flags[i];
      if (quote != null) {
        if (char == quote) {
          quote = null;
        } else {
          current.write(char);
        }
      } else if (char == "'" || char == '"') {
        quote = char;
      } else if (char.trim().isEmpty) {
        if (current.isNotEmpty) {
          result.add(current.toString());
          current.clear();
        }
      } else {
        current.write(char);
      }
    }
    if (current.isNotEmpty) {
      result.add(current.toString());
    }
    return result;
  }

  static List<String> buildCommand(
      WidgetRef ref, ScrcpyConfig config, AdbDevices device,
      {String? customName}) {
    final deviceInfo = ref
        .read(infoProvider)
        .firstWhere((info) => info.serialNo == device.serialNo);
    String command = '';

    command = command
            .append('-s ${device.id}')
            .append(config.scrcpyMode.command) // Both / video / audio
            .append(_displayOptions(config)) // display id
            .append(_videoCodec(config)) // video codec
            .append(_videoEncoder(config)) // video encoder
            .append(_videoBitrate(config)) // video bitrate
            .append(_maxFps(config)) // fps limit
            .append(_maxSize(config, deviceInfo)) // resolution scale
            .append(_hwdec(config)) // host hardware decoding
            .append(_audioCodec(config)) // audio codec
            .append(_audioEncoder(config)) // audio encoder
            .append(_audioSourceAndDup(config)) // Audio source + audio dup
            .append(_audioBitrate(config)) // audio bitrate
            .append(_stayAwake(config)) // stay awake
            .append(_keepActive(config)) // keep active
            .append(_showTouches(config)) // show touches
            .append(_noScreenSaver(config)) // disable screensaver
            .append(_screenOffOnStart(config)) // turn off display on start
            .append(_screenOffOnExit(config)) // turn off display on start
            .append(_noWindow(config)) // hide window
            .append(_noBorder(config)) // no border
            .append(_alwaysOnTop(config)) // always ontop
            .append(_fullscreen(config))
            .append(_backgroundColor(config))
            .append(_noAspectRatioLock(config))
            .append(_renderFit(config))
            .append(_timeLimit(config)) // time limit
            .append(_mouseMode(config))
            .append(_mouseNoHover(config))
            .append(_keyboardMode(config))
            .append(_keyboardDisableRepeat(config))
            .append(_gamepadMode(config))
            .append(_position(config))
            .append(_size(config))
            .append(_startApp(config)) // start app
        ;

    // recording, savepath, video/audio format
    var comm = command.split(' ') +
        [
          "--window-title=${customName ?? config.configName}",
          // Passed as a single argument so names with spaces work.
          _vdName(config),
          _recordingFormat(config, customName ?? config.configName),
          ...parseAdditionalFlags(config.additionalFlags),
        ];

    comm.removeWhere((e) => e.trim().isEmpty);

    return comm;
  }

  static String _recordingFormat(ScrcpyConfig config, String filename) {
    final sep = Platform.pathSeparator;
    if (config.isRecording) {
      switch (config.scrcpyMode) {
        case ScrcpyMode.audioOnly:
          return "--record=${config.savePath}$sep${_nameAfterDuplicateCheck(config.savePath!, '$filename${config.audioOptions.audioFormat.command}')}";

        default:
          return "--record=${config.savePath}$sep${_nameAfterDuplicateCheck(config.savePath!, '$filename${config.videoOptions.videoFormat.command}')}";
      }
    } else {
      return '';
    }
  }

  static String _nameAfterDuplicateCheck(String savePath, String oldname) {
    String newname = oldname;
    final sep = Platform.pathSeparator;
    File toSave = File('$savePath$sep$oldname');
    DateTime now = DateTime.timestamp().toLocal();

    if (toSave.existsSync()) {
      newname = oldname.insertAt(
          oldname.lastIndexOf('.'), '-${now.millisecondsSinceEpoch}');
    }

    return newname;
  }

  //video options

  static String _videoBitrate(ScrcpyConfig config) {
    if (config.videoOptions.videoBitrate != 8) {
      return ' --video-bit-rate=${config.videoOptions.videoBitrate}M';
    } else {
      return '';
    }
  }

  static String _videoCodec(ScrcpyConfig config) {
    if (config.videoOptions.videoCodec != 'h264') {
      return ' --video-codec=${config.videoOptions.videoCodec}';
    } else {
      return '';
    }
  }

  static String _videoEncoder(ScrcpyConfig config) {
    if (config.videoOptions.videoEncoder != 'default') {
      return ' --video-encoder=${config.videoOptions.videoEncoder}';
    } else {
      return '';
    }
  }

  static String _displayOptions(ScrcpyConfig config) {
    if (config.videoOptions.displayId == 'new') {
      final newVd = ' --new-display';

      final vdOptions = config.videoOptions.virtualDisplayOptions;

      final res = vdOptions.resolution != DEFAULT
          ? vdOptions.resolution.isValidResolution
              ? vdOptions.resolution
              : ''
          : '';

      final dpi = vdOptions.dpi != DEFAULT ? '/${vdOptions.dpi}' : '';

      // Desktop mode and disabled decorations cannot be combined.
      final deco = vdOptions.disableDecorations && !vdOptions.desktopMode
          ? ' --no-vd-system-decorations'
          : '';

      final preseve =
          vdOptions.preseveContent ? ' --no-vd-destroy-content' : '';

      final flex = vdOptions.flexDisplay ? ' --flex-display' : '';

      final desktop = vdOptions.desktopMode ? ' --vd-desktop-mode' : '';

      return '$newVd${res.isNotEmpty || dpi.isNotEmpty ? '=' : ''}$res$dpi$deco$preseve$flex$desktop';
    }

    if (config.videoOptions.displayId != '0') {
      return ' --display-id=${config.videoOptions.displayId}';
    }
    return '';
  }

  static String _hwdec(ScrcpyConfig config) {
    if (config.videoOptions.hwdec != 'default') {
      return ' --hwdec=${config.videoOptions.hwdec}';
    }
    return '';
  }

  static String _vdName(ScrcpyConfig config) {
    final vdOptions = config.videoOptions.virtualDisplayOptions;
    if (config.videoOptions.displayId == 'new' &&
        vdOptions.vdName.trim().isNotEmpty) {
      return '--vd-name=${vdOptions.vdName.trim()}';
    }
    return '';
  }

  static String _maxFps(ScrcpyConfig config) {
    if (config.videoOptions.maxFPS != 0) {
      return ' --max-fps=${config.videoOptions.maxFPS}';
    }
    return '';
  }

  static String _maxSize(ScrcpyConfig config, DeviceInfo info) {
    if (config.videoOptions.displayId == 'new') {
      return '';
    } else if (config.videoOptions.displayId != 'new') {
      final matches = info.displays
          .where((d) => d.id == config.videoOptions.displayId.toString())
          .toList();
      final display = matches.isEmpty ? null : matches.first;
      if (display == null) {
        // Display list unavailable (e.g. unparsable --list-displays
        // output): skip --max-size instead of crashing.
        return '';
      }
      final maxRes = display.resolution.split('x');

      final max = maxRes.map((e) => int.parse(e.removeLetters!)).toList();
      max.sort((a, b) => b.compareTo(a));

      if (config.videoOptions.resolutionScale != 100) {
        return ' --max-size=${((config.videoOptions.resolutionScale / 100) * max.first).toInt()}';
      }
    }

    return '';
  }

  //audio options

  static String _audioSourceAndDup(ScrcpyConfig config) {
    if (config.audioOptions.duplicateAudio) {
      return ' --audio-dup';
    } else {
      return config.audioOptions.audioSource.command;
    }
  }

  static String _audioCodec(ScrcpyConfig config) {
    if (config.audioOptions.audioCodec != 'opus') {
      return ' --audio-codec=${config.audioOptions.audioCodec}';
    } else {
      return '';
    }
  }

  static String _audioEncoder(ScrcpyConfig config) {
    if (config.audioOptions.audioEncoder != 'default') {
      return ' --audio-encoder=${config.audioOptions.audioEncoder}';
    } else {
      return '';
    }
  }

  static String _audioBitrate(ScrcpyConfig config) {
    if (config.audioOptions.audioBitrate != 128) {
      return ' --audio-bit-rate=${config.audioOptions.audioBitrate}K';
    } else {
      return '';
    }
  }

  //device options

  static String _stayAwake(ScrcpyConfig config) {
    return config.deviceOptions.stayAwake ? ' --stay-awake' : '';
  }

  static String _keepActive(ScrcpyConfig config) {
    return config.deviceOptions.keepActive ? ' --keep-active' : '';
  }

  static String _showTouches(ScrcpyConfig config) {
    return config.deviceOptions.showTouches ? ' --show-touches' : '';
  }

  static String _noScreenSaver(ScrcpyConfig config) {
    return config.deviceOptions.noScreensaver ? ' --disable-screensaver' : '';
  }

  static String _screenOffOnStart(ScrcpyConfig config) {
    return config.deviceOptions.turnOffDisplay ? ' --turn-screen-off' : '';
  }

  static String _screenOffOnExit(ScrcpyConfig config) {
    return config.deviceOptions.offScreenOnClose ? ' --power-off-on-close' : '';
  }

  //window options

  static String _noWindow(ScrcpyConfig config) {
    return config.windowOptions.noWindow ? ' --no-window' : '';
  }

  static String _noBorder(ScrcpyConfig config) {
    return config.windowOptions.noBorder ? ' --window-borderless' : '';
  }

  static String _alwaysOnTop(ScrcpyConfig config) {
    return config.windowOptions.alwaysOntop ? ' --always-on-top' : '';
  }

  static String _fullscreen(ScrcpyConfig config) {
    return config.windowOptions.fullscreen && !config.windowOptions.noWindow
        ? ' --fullscreen'
        : '';
  }

  static String _backgroundColor(ScrcpyConfig config) {
    final color = config.windowOptions.backgroundColor.trim();
    if (color.isNotEmpty) {
      return ' --background-color=$color';
    }
    return '';
  }

  static String _noAspectRatioLock(ScrcpyConfig config) {
    return config.windowOptions.noAspectRatioLock
        ? ' --no-window-aspect-ratio-lock'
        : '';
  }

  static String _renderFit(ScrcpyConfig config) {
    if (config.windowOptions.renderFit != 'default') {
      return ' --render-fit=${config.windowOptions.renderFit}';
    }
    return '';
  }

  static String _timeLimit(ScrcpyConfig config) {
    if (config.windowOptions.timeLimit != 0) {
      return ' --time-limit=${config.windowOptions.timeLimit}';
    }

    return '';
  }

  static String _position(ScrcpyConfig config) {
    String res = '';

    if (config.windowOptions.position != null) {
      if (config.windowOptions.position!.x != null) {
        res += ' --window-x=${config.windowOptions.position!.x}';
      }

      if (config.windowOptions.position!.y != null) {
        res += ' --window-y=${config.windowOptions.position!.y}';
      }
    }

    return res;
  }

  static String _size(ScrcpyConfig config) {
    String res = '';

    if (config.windowOptions.size != null) {
      if (config.windowOptions.size!.width != null) {
        res += ' --window-width=${config.windowOptions.size!.width}';
      }

      if (config.windowOptions.size!.height != null) {
        res += ' --window-height=${config.windowOptions.size!.height}';
      }
    }

    return res;
  }

  static String _startApp(ScrcpyConfig config) {
    if (config.appOptions.selectedApp != null) {
      final forceClose = config.appOptions.forceClose;
      final packageName = config.appOptions.selectedApp?.packageName;
      return ' --start-app=${forceClose ? '+' : ''}$packageName';
    }

    return '';
  }

  // control options

  static String _mouseMode(ScrcpyConfig config) {
    return config.controlOptions.mouseMode.command;
  }

  static String _mouseNoHover(ScrcpyConfig config) {
    return config.controlOptions.mouseNoHover ? ' --no-mouse-hover' : '';
  }

  static String _keyboardMode(ScrcpyConfig config) {
    return config.controlOptions.keyboardMode.command;
  }

  static String _keyboardDisableRepeat(ScrcpyConfig config) {
    return config.controlOptions.keyboardDisableRepeat
        ? ' --no-key-repeat'
        : '';
  }

  static String _gamepadMode(ScrcpyConfig config) {
    return config.controlOptions.gamepadMode.command;
  }
}
