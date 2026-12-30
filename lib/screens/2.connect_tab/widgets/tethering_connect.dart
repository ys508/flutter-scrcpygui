// ignore_for_file: use_build_context_synchronously

import 'package:awesome_extensions/awesome_extensions.dart' show NumExtension;
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../db/db.dart';
import '../../../models/adb_devices.dart';
import '../../../providers/adb_provider.dart';
import '../../../providers/version_provider.dart';
import '../../../utils/adb_utils.dart';
import '../../1.home_tab/widgets/home/widgets/connection_error_dialog.dart';

/// Connect to a phone that this PC is tethered to.
///
/// mDNS discovery does not work across the phone's hotspot, but
/// the phone is this PC's default gateway, so connecting to
/// `gateway:port` (port from the wireless debugging screen)
/// works. Pairing by code is also supported for first-time setup.
class TetheringConnect extends ConsumerStatefulWidget {
  const TetheringConnect({super.key});

  @override
  ConsumerState<TetheringConnect> createState() => _TetheringConnectState();
}

class _TetheringConnectState extends ConsumerState<TetheringConnect> {
  final portController = TextEditingController();
  final pairPortController = TextEditingController();
  final pairCodeController = TextEditingController();

  List<String> gateways = [];
  String? selectedGateway;
  bool loading = false;
  bool pairing = false;
  bool switching = false;

  @override
  void initState() {
    super.initState();
    _refreshGateways();
  }

  @override
  void dispose() {
    portController.dispose();
    pairPortController.dispose();
    pairCodeController.dispose();
    super.dispose();
  }

  Future<void> _refreshGateways() async {
    final res = await AdbUtils.getDefaultGateways();
    if (mounted) {
      setState(() {
        gateways = res;
        selectedGateway =
            res.contains(selectedGateway) ? selectedGateway : res.firstOrNull;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final usbDevices = ref
        .watch(adbProvider)
        .where((d) => !d.id.contains(':') && !d.id.contains('._adb'))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (usbDevices.isNotEmpty) ...[
          Text('USB connected: switch to wireless in one tap')
              .muted()
              .xSmall(),
          for (final dev in usbDevices)
            Row(
              spacing: 8,
              children: [
                Expanded(child: Text(dev.modelName)),
                switching
                    ? const CircularProgressIndicator()
                    : PrimaryButton(
                        onPressed: () => _switchFromUsb(dev),
                        child: const Text('Switch to wireless'),
                      ),
              ],
            ),
          const Divider(),
        ],
        Text(
          'When tethered to the phone hotspot, the phone is the '
          'default gateway. Enter the port shown on the wireless '
          'debugging screen.',
        ).muted().xSmall(),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: gateways.isEmpty
                  ? const Text('Gateway not found').muted()
                  : Select<String>(
                      filled: true,
                      value: selectedGateway,
                      onChanged: (value) =>
                          setState(() => selectedGateway = value),
                      popup: SelectPopup(
                        items: SelectItemList(
                          children: gateways
                              .map((g) =>
                                  SelectItemButton(value: g, child: Text(g)))
                              .toList(),
                        ),
                      ).call,
                      itemBuilder: (context, value) => Text(value),
                    ),
            ),
            IconButton.ghost(
              density: ButtonDensity.dense,
              onPressed: _refreshGateways,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: TextField(
                filled: true,
                placeholder: const Text('Port (wireless debugging)'),
                controller: portController,
                keyboardType: TextInputType.number,
                onSubmitted: (_) => _connect(),
              ),
            ),
            loading
                ? const CircularProgressIndicator()
                : PrimaryButton(
                    onPressed: selectedGateway == null ? null : _connect,
                    child: const Text('Connect'),
                  ),
          ],
        ),
        const Divider(),
        Text('First time only: pair with code').muted().xSmall(),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: TextField(
                filled: true,
                placeholder: const Text('Pairing port'),
                controller: pairPortController,
                keyboardType: TextInputType.number,
              ),
            ),
            Expanded(
              child: TextField(
                filled: true,
                placeholder: const Text('6-digit code'),
                controller: pairCodeController,
                keyboardType: TextInputType.number,
              ),
            ),
            pairing
                ? const CircularProgressIndicator()
                : Button.secondary(
                    onPressed: selectedGateway == null ? null : _pair,
                    child: const Text('Pair'),
                  ),
          ],
        ),
      ],
    );
  }

  Future<void> _switchFromUsb(AdbDevices dev) async {
    setState(() => switching = true);
    try {
      final workDir = ref.read(execDirProvider);
      final ipport = await AdbUtils.switchUsbToWireless(workDir, dev);
      showToast(
        showDuration: 2.seconds,
        context: context,
        location: ToastLocation.bottomCenter,
        builder: (context, overlay) => SurfaceCard(
            child: Basic(
          title: Text(ipport != null
              ? 'Connected to $ipport. You can unplug USB.'
              : 'Failed to switch to wireless'),
          trailing: Icon(
            ipport != null ? Icons.check : Icons.cancel,
            color: ipport != null ? Colors.green : Colors.red,
          ),
        )),
      );
    } finally {
      if (mounted) setState(() => switching = false);
    }
  }

  Future<void> _connect() async {
    final gateway = selectedGateway;
    final port = portController.text.trim();
    if (gateway == null || port.isEmpty) return;
    final ipport = '$gateway:$port';

    setState(() => loading = true);
    try {
      final workDir = ref.read(execDirProvider);
      final res = await AdbUtils.connectWithIp(workDir, ipport: ipport);

      if (res.success) {
        ref.read(ipHistoryProvider.notifier).update((state) {
          if (state.length == 10) {
            state.removeLast();
          }
          return [ipport, ...state.where((ip) => ip != ipport)];
        });
        await Db.saveWirelessHistory(ref.read(ipHistoryProvider));
        showToast(
          showDuration: 1.5.seconds,
          context: context,
          location: ToastLocation.bottomCenter,
          builder: (context, overlay) => SurfaceCard(
              child: Basic(
            title: Text('Connected to $ipport'),
            trailing: const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.green,
            ),
          )),
        );
      } else {
        showDialog(
          barrierDismissible: true,
          context: context,
          builder: (context) => ErrorDialog(
            title: 'Error',
            content: [Text(res.errorMessage)],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pair() async {
    final gateway = selectedGateway;
    final port = pairPortController.text.trim();
    final code = pairCodeController.text.trim();
    if (gateway == null || port.isEmpty || code.isEmpty) return;

    setState(() => pairing = true);
    try {
      final res = await AdbUtils.pairWithCode('$gateway:$port', code, ref);
      final success = res.contains('Successfully paired');
      showToast(
        showDuration: 2.seconds,
        context: context,
        location: ToastLocation.bottomCenter,
        builder: (context, overlay) => SurfaceCard(
            child: Basic(
          title: Text(success ? 'Paired' : res.trim()),
          trailing: Icon(
            success ? Icons.check : Icons.cancel,
            color: success ? Colors.green : Colors.red,
          ),
        )),
      );
    } finally {
      if (mounted) setState(() => pairing = false);
    }
  }
}
