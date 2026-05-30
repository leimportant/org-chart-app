import 'package:uuid/uuid.dart';
import 'org_node.dart';

class OrgChart {
  final String id;
  String name;
  int themeIndex;
  int colorSchemeIndex;
  OrgNode root;
  DateTime createdAt;

  OrgChart({
    String? id,
    required this.name,
    required this.themeIndex,
    this.colorSchemeIndex = 0,
    required this.root,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'themeIndex': themeIndex,
    'colorSchemeIndex': colorSchemeIndex,
    'root': root.toJson(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory OrgChart.fromJson(Map<String, dynamic> json) => OrgChart(
    id: json['id'],
    name: json['name'],
    themeIndex: json['themeIndex'],
    colorSchemeIndex: json['colorSchemeIndex'] ?? 0,
    root: OrgNode.fromJson(json['root']),
    createdAt: DateTime.parse(json['createdAt']),
  );
}
