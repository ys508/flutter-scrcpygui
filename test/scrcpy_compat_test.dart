import 'package:flutter_test/flutter_test.dart';
import 'package:scrcpygui/utils/adb_utils.dart';
import 'package:scrcpygui/utils/scrcpy_command.dart';

void main() {
  group('getDisplays', () {
    test('parses scrcpy <= 5.0 output', () {
      final displays = getDisplays(
        '[server] INFO: List of displays:\n'
        '    --display-id=0    (1080x2340)\n'
        '    --display-id=2    (1920x1080)\n',
      );

      expect(displays.length, 2);
      expect(displays.first.id, '0');
      expect(displays.first.resolution, '1080x2340');
      expect(displays.first.dpi, '');
      expect(displays.first.name, '');
    });

    test('parses scrcpy >= 5.1 output with dpi, type and name', () {
      final displays = getDisplays(
        '[server] INFO: List of displays:\n'
        '    --display-id=0    (1080x2340 420dpi, internal, "Built-in Screen")\n'
        '    --display-id=2    (1920x1080 160dpi, virtual, "Desktop")\n',
      );

      expect(displays.length, 2);
      expect(displays.first.resolution, '1080x2340');
      expect(displays.first.dpi, '420');
      expect(displays.first.type, 'internal');
      expect(displays.first.name, 'Built-in Screen');
      expect(displays.last.type, 'virtual');
      expect(displays.last.name, 'Desktop');
    });
  });

  group('default gateway parsing (tethering)', () {
    test('windows ipconfig', () {
      expect(
        AdbUtils.parseWindowsGateways(
          '   IPv4 Address. . . . . . . . . . . : 192.168.43.10\n'
          '   Subnet Mask . . . . . . . . . . . : 255.255.255.0\n'
          '   Default Gateway . . . . . . . . . : 192.168.43.1\n',
        ),
        ['192.168.43.1'],
      );
      expect(
        AdbUtils.parseWindowsGateways(
          '   デフォルト ゲートウェイ . . . . . : 10.0.0.1\n',
        ),
        ['10.0.0.1'],
      );
    });

    test('linux ip route', () {
      expect(
        AdbUtils.parseLinuxGateways(
            'default via 192.168.43.1 dev wlan0 proto dhcp metric 600\n'),
        ['192.168.43.1'],
      );
    });

    test('macos route', () {
      expect(
        AdbUtils.parseMacGateways('   gateway: 172.20.10.1\n'),
        ['172.20.10.1'],
      );
    });
  });

  group('parseAdditionalFlags', () {
    test('splits on whitespace', () {
      expect(
        ScrcpyCommand.parseAdditionalFlags('--flex-display --keep-active'),
        ['--flex-display', '--keep-active'],
      );
    });

    test('keeps quoted values with spaces as one argument', () {
      expect(
        ScrcpyCommand.parseAdditionalFlags(
            '--vd-name="my display" --vd-desktop-mode'),
        ['--vd-name=my display', '--vd-desktop-mode'],
      );
      expect(
        ScrcpyCommand.parseAdditionalFlags("--window-title='a b c'"),
        ['--window-title=a b c'],
      );
    });

    test('handles empty input', () {
      expect(ScrcpyCommand.parseAdditionalFlags('  '), isEmpty);
    });
  });
}
