// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class ScrcpyDisplay {
  final String id;
  final String resolution;

  /// Details reported by scrcpy >= 5.1 in `--list-displays`.
  /// All empty when parsed from older scrcpy output.
  final String dpi;
  final String type;
  final String name;

  ScrcpyDisplay({
    required this.id,
    required this.resolution,
    this.dpi = '',
    this.type = '',
    this.name = '',
  });

  /// Human-readable label, e.g. `0: Built-in Screen (1080x2340, 420dpi)`.
  String get label {
    final details = [
      resolution,
      if (dpi.isNotEmpty) '${dpi}dpi',
      if (type.isNotEmpty) type,
    ].join(', ');
    return name.isNotEmpty ? '$id: $name ($details)' : '$id ($details)';
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'resolution': resolution,
      'dpi': dpi,
      'type': type,
      'name': name,
    };
  }

  factory ScrcpyDisplay.fromMap(Map<String, dynamic> map) {
    return ScrcpyDisplay(
      id: map['id'] as String,
      resolution: map['resolution'] as String,
      dpi: map['dpi'] as String? ?? '',
      type: map['type'] as String? ?? '',
      name: map['name'] as String? ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory ScrcpyDisplay.fromJson(String source) =>
      ScrcpyDisplay.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'id: $id, resolution: $resolution, dpi: $dpi, type: $type, name: $name';

  @override
  bool operator ==(covariant ScrcpyDisplay other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.resolution == resolution &&
        other.dpi == dpi &&
        other.type == type &&
        other.name == name;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      resolution.hashCode ^
      dpi.hashCode ^
      type.hashCode ^
      name.hashCode;
}
