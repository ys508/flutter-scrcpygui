import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:scrcpygui/providers/version_provider.dart';
import 'package:scrcpygui/utils/extension.dart';
import 'package:scrcpygui/widgets/custom_ui/pg_section_card.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../../../providers/config_provider.dart';
import '../../../../../../widgets/config_tiles.dart';

class WindowConfig extends ConsumerStatefulWidget {
  const WindowConfig({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _WindowConfigState();
}

class _WindowConfigState extends ConsumerState<WindowConfig> {
  late TextEditingController timeLimitController;
  late TextEditingController backgroundColorController;

  @override
  void initState() {
    final windowOptions = ref.read(configScreenConfig)!.windowOptions;
    final timeLimit = windowOptions.timeLimit;
    timeLimitController = TextEditingController(
        text: timeLimit == 0 ? '-' : timeLimit.toString());
    backgroundColorController =
        TextEditingController(text: windowOptions.backgroundColor);
    super.initState();
  }

  @override
  void dispose() {
    timeLimitController.dispose();
    backgroundColorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedConfig = ref.watch(configScreenConfig)!;
    final showInfo = ref.watch(configScreenShowInfo);

    return PgSectionCard(
      label: el.windowSection.title,
      children: [
        ConfigCustom(
          onPressed: _toggleWindow,
          childBackgroundColor: Colors.transparent,
          childExpand: false,
          title: el.windowSection.hideWindow.label,
          showinfo: showInfo,
          subtitle: selectedConfig.windowOptions.noWindow
              ? el.windowSection.hideWindow.info.alt
              : el.windowSection.hideWindow.info.default$,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Checkbox(
              state: selectedConfig.windowOptions.noWindow
                  ? CheckboxState.checked
                  : CheckboxState.unchecked,
              onChanged: (value) => _toggleWindow(),
            ),
          ),
        ),
        const Divider(),
        ConfigCustom(
          onPressed: _toggleBorder,
          childExpand: false,
          showinfo: showInfo,
          childBackgroundColor: Colors.transparent,
          title: el.windowSection.borderless.label,
          subtitle: selectedConfig.windowOptions.noBorder
              ? el.windowSection.borderless.info.alt
              : el.windowSection.borderless.info.default$,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Checkbox(
              state: selectedConfig.windowOptions.noBorder
                  ? CheckboxState.checked
                  : CheckboxState.unchecked,
              onChanged: (value) => _toggleBorder(),
            ),
          ),
        ),
        const Divider(),
        ConfigCustom(
          onPressed: _toggleOntop,
          childExpand: false,
          showinfo: showInfo,
          childBackgroundColor: Colors.transparent,
          title: el.windowSection.alwaysOnTop.label,
          subtitle: selectedConfig.windowOptions.alwaysOntop
              ? el.windowSection.alwaysOnTop.info.alt
              : el.windowSection.alwaysOnTop.info.default$,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Checkbox(
              state: selectedConfig.windowOptions.alwaysOntop
                  ? CheckboxState.checked
                  : CheckboxState.unchecked,
              onChanged: (value) => _toggleOntop(),
            ),
          ),
        ),
        const Divider(),
        ConfigCustom(
          onPressed: _toggleFullscreen,
          childExpand: false,
          showinfo: showInfo,
          childBackgroundColor: Colors.transparent,
          title: 'Fullscreen',
          subtitle: selectedConfig.windowOptions.fullscreen
              ? "'--fullscreen' flag"
              : 'Start in fullscreen',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Checkbox(
              state: selectedConfig.windowOptions.fullscreen
                  ? CheckboxState.checked
                  : CheckboxState.unchecked,
              onChanged: (value) => _toggleFullscreen(),
            ),
          ),
        ),
        const Divider(),
        ConfigCustom(
          onPressed: _toggleAspectRatioLock,
          childExpand: false,
          showinfo: showInfo,
          childBackgroundColor: Colors.transparent,
          title: 'Unlock aspect ratio',
          subtitle: selectedConfig.windowOptions.noAspectRatioLock
              ? "'--no-window-aspect-ratio-lock' flag (scrcpy >= 4.0)"
              : 'Allow resizing the window freely',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Checkbox(
              state: selectedConfig.windowOptions.noAspectRatioLock
                  ? CheckboxState.checked
                  : CheckboxState.unchecked,
              onChanged: (value) => _toggleAspectRatioLock(),
            ),
          ),
        ),
        const Divider(),
        ConfigDropdownOthers(
          showinfo: showInfo,
          initialValue: selectedConfig.windowOptions.renderFit,
          onSelected: (value) {
            ref
                .read(configScreenConfig.notifier)
                .setWindowConfig(renderFit: value as String);
          },
          items: const ['default', 'letterbox', 'unscaled', 'stretched']
              .map((e) => SelectItemButton(value: e, child: Text(e)))
              .toList(),
          label: 'Render fit',
          subtitle: selectedConfig.windowOptions.renderFit == 'default'
              ? 'How the video fits the window (scrcpy >= 4.0)'
              : "'--render-fit=${selectedConfig.windowOptions.renderFit}' flag",
        ),
        const Divider(),
        ConfigUserInput(
          showinfo: showInfo,
          label: 'Background color',
          placeholder: const Text('eg: #234567'),
          inputFormatters: [],
          controller: backgroundColorController,
          subtitle: backgroundColorController.text.isEmpty
              ? 'Window background color (scrcpy >= 4.0)'
              : "'--background-color=${backgroundColorController.text}' flag",
          onChanged: (value) {
            ref
                .read(configScreenConfig.notifier)
                .setWindowConfig(backgroundColor: value);
          },
        ),
        const Divider(),
        ConfigUserInput(
          showinfo: showInfo,
          label: el.windowSection.timeLimit.label,
          controller: timeLimitController,
          subtitle: timeLimitController.text == '-'
              ? el.windowSection.timeLimit.info.default$
              : el.windowSection.timeLimit.info
                  .alt(time: timeLimitController.text.trim()),
          unit: 's',
          onTap: () => setState(() {
            timeLimitController.selection = TextSelection(
                baseOffset: 0, extentOffset: timeLimitController.text.length);
          }),
          onChanged: _setTimeLimit,
        )
      ],
    );
  }

  void _toggleWindow() {
    final config = ref.read(configScreenConfig);
    final noWindow = config!.windowOptions.noWindow;
    final scrcpyVersion = ref.read(scrcpyVersionProvider);

    ref.read(configScreenConfig.notifier).setWindowConfig(noWindow: !noWindow);

    if (scrcpyVersion.parseVersionToInt()! < '3.2'.parseVersionToInt()!) {
      if (!noWindow) {
        ref.read(configScreenConfig.notifier).setDeviceConfig(
              stayAwake: false,
              showTouches: false,
              offScreenOnClose: false,
              turnOffDisplay: false,
            );
      }
    }
  }

  void _toggleBorder() {
    final config = ref.read(configScreenConfig);
    final noBorder = config!.windowOptions.noBorder;

    ref.read(configScreenConfig.notifier).setWindowConfig(noBorder: !noBorder);
  }

  void _toggleOntop() {
    final config = ref.read(configScreenConfig);
    final alwaysOntop = config!.windowOptions.alwaysOntop;

    ref
        .read(configScreenConfig.notifier)
        .setWindowConfig(alwaysOntop: !alwaysOntop);
  }

  void _toggleFullscreen() {
    final config = ref.read(configScreenConfig);
    final fullscreen = config!.windowOptions.fullscreen;
    ref
        .read(configScreenConfig.notifier)
        .setWindowConfig(fullscreen: !fullscreen);
  }

  void _toggleAspectRatioLock() {
    final config = ref.read(configScreenConfig);
    final noAspectRatioLock = config!.windowOptions.noAspectRatioLock;
    ref
        .read(configScreenConfig.notifier)
        .setWindowConfig(noAspectRatioLock: !noAspectRatioLock);
  }

  void _setTimeLimit(String value) {
    if (value.isEmpty) {
      ref.read(configScreenConfig.notifier).setWindowConfig(timeLimit: 0);

      setState(() {
        timeLimitController.text = '-';
      });
    } else {
      ref
          .read(configScreenConfig.notifier)
          .setWindowConfig(timeLimit: int.parse(value));
    }
  }
}
