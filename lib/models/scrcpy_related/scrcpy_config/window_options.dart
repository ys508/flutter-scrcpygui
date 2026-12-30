// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:scrcpygui/models/scrcpy_related/scrcpy_config/position_and_size.dart';

class SWindowOptions {
  final bool noWindow;
  final bool noBorder;
  final bool alwaysOntop;
  final int timeLimit;
  final ScrcpyPosition? position;
  final ScrcpySize? size;

  /// Start in fullscreen.
  final bool fullscreen;

  /// Window background color, e.g. '#234567' (scrcpy >= 4.0).
  /// Empty = no flag.
  final String backgroundColor;

  /// Do not lock the window aspect ratio (scrcpy >= 4.0).
  final bool noAspectRatioLock;

  /// How the video fits the window (scrcpy >= 4.0).
  /// 'default' passes no flag; otherwise letterbox/unscaled/stretched.
  final String renderFit;

  SWindowOptions({
    required this.noWindow,
    required this.noBorder,
    required this.alwaysOntop,
    required this.timeLimit,
    this.position,
    this.size,
    this.fullscreen = false,
    this.backgroundColor = '',
    this.noAspectRatioLock = false,
    this.renderFit = 'default',
  });

  SWindowOptions copyWith({
    bool? noWindow,
    bool? noBorder,
    bool? alwaysOntop,
    int? timeLimit,
    ScrcpyPosition? position,
    ScrcpySize? size,
    bool? fullscreen,
    String? backgroundColor,
    bool? noAspectRatioLock,
    String? renderFit,
  }) {
    return SWindowOptions(
      noWindow: noWindow ?? this.noWindow,
      noBorder: noBorder ?? this.noBorder,
      alwaysOntop: alwaysOntop ?? this.alwaysOntop,
      timeLimit: timeLimit ?? this.timeLimit,
      position: position ?? this.position,
      size: size ?? this.size,
      fullscreen: fullscreen ?? this.fullscreen,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      noAspectRatioLock: noAspectRatioLock ?? this.noAspectRatioLock,
      renderFit: renderFit ?? this.renderFit,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'noWindow': noWindow,
      'noBorder': noBorder,
      'alwaysOntop': alwaysOntop,
      'timeLimit': timeLimit,
      'position': position?.toMap(),
      'size': size?.toMap(),
      'fullscreen': fullscreen,
      'backgroundColor': backgroundColor,
      'noAspectRatioLock': noAspectRatioLock,
      'renderFit': renderFit,
    };
  }

  factory SWindowOptions.fromMap(Map<String, dynamic> map) {
    return SWindowOptions(
      noWindow: map['noWindow'] as bool,
      noBorder: map['noBorder'] as bool,
      alwaysOntop: map['alwaysOntop'] as bool,
      timeLimit: map['timeLimit'] as int,
      position: map['position'] == null
          ? ScrcpyPosition()
          : ScrcpyPosition.fromMap(map['position'] as Map<String, dynamic>),
      size: map['size'] == null
          ? ScrcpySize()
          : ScrcpySize.fromMap(map['size'] as Map<String, dynamic>),
      fullscreen: map['fullscreen'] as bool? ?? false,
      backgroundColor: map['backgroundColor'] as String? ?? '',
      noAspectRatioLock: map['noAspectRatioLock'] as bool? ?? false,
      renderFit: map['renderFit'] as String? ?? 'default',
    );
  }

  String toJson() => json.encode(toMap());

  factory SWindowOptions.fromJson(String source) =>
      SWindowOptions.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'SWindowOptions(noWindow: $noWindow, noBorder: $noBorder, alwaysOntop: $alwaysOntop, timeLimit: $timeLimit, position: $position, size: $size)';
  }

  @override
  bool operator ==(covariant SWindowOptions other) {
    if (identical(this, other)) return true;

    return other.noWindow == noWindow &&
        other.noBorder == noBorder &&
        other.alwaysOntop == alwaysOntop &&
        other.timeLimit == timeLimit &&
        other.position == position &&
        other.size == size &&
        other.fullscreen == fullscreen &&
        other.backgroundColor == backgroundColor &&
        other.noAspectRatioLock == noAspectRatioLock &&
        other.renderFit == renderFit;
  }

  @override
  int get hashCode {
    return noWindow.hashCode ^
        noBorder.hashCode ^
        alwaysOntop.hashCode ^
        timeLimit.hashCode ^
        position.hashCode ^
        size.hashCode ^
        fullscreen.hashCode ^
        backgroundColor.hashCode ^
        noAspectRatioLock.hashCode ^
        renderFit.hashCode;
  }
}
