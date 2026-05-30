import 'package:uuid/uuid.dart';

class OrgNode {
  String id;
  String title;
  String name;
  String? jobDesc;
  String? photoUrl;
  String? parentId;
  List<OrgNode> children;

  OrgNode({
    String? id,
    required this.title,
    required this.name,
    this.jobDesc,
    this.photoUrl,
    this.parentId,
    List<OrgNode>? children,
  })  : id = id ?? const Uuid().v4(),
        children = children ?? [];

  OrgNode copyWith({
    String? title,
    String? name,
    String? jobDesc,
    String? photoUrl,
    String? parentId,
  }) =>
      OrgNode(
        id: id,
        title: title ?? this.title,
        name: name ?? this.name,
        jobDesc: jobDesc ?? this.jobDesc,
        photoUrl: photoUrl ?? this.photoUrl,
        parentId: parentId ?? this.parentId,
        children: children,
      );

  // Find node by id in tree
  static OrgNode? findById(OrgNode root, String id) {
    if (root.id == id) return root;
    for (final child in root.children) {
      final found = findById(child, id);
      if (found != null) return found;
    }
    return null;
  }

  // Remove node from parent's children
  static bool removeNode(OrgNode root, String nodeId) {
    for (int i = 0; i < root.children.length; i++) {
      if (root.children[i].id == nodeId) {
        root.children.removeAt(i);
        return true;
      }
      if (removeNode(root.children[i], nodeId)) return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'name': name,
    'jobDesc': jobDesc,
    'photoUrl': photoUrl,
    'parentId': parentId,
    'children': children.map((c) => c.toJson()).toList(),
  };

  factory OrgNode.fromJson(Map<String, dynamic> json) => OrgNode(
    id: json['id'],
    title: json['title'] ?? '',
    name: json['name'] ?? '',
    jobDesc: json['jobDesc'],
    photoUrl: json['photoUrl'],
    parentId: json['parentId'],
    children: (json['children'] as List?)?.map((c) => OrgNode.fromJson(c)).toList(),
  );
}
