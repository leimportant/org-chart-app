import 'package:flutter/material.dart';

enum OrgLayoutType { standard, withJobDesc, withPhoto }

class OrgLayout {
  final String name;
  final String description;
  final OrgLayoutType type;
  final IconData icon;

  const OrgLayout({
    required this.name,
    required this.description,
    required this.type,
    required this.icon,
  });
}

class AppLayouts {
  static const List<OrgLayout> layouts = [
    OrgLayout(
      name: 'Standard',
      description: 'Name and position only',
      type: OrgLayoutType.standard,
      icon: Icons.account_tree,
    ),
    OrgLayout(
      name: 'With Job Description',
      description: 'Includes job description on the right',
      type: OrgLayoutType.withJobDesc,
      icon: Icons.description,
    ),
    OrgLayout(
      name: 'With Photo',
      description: 'Includes avatar/photo',
      type: OrgLayoutType.withPhoto,
      icon: Icons.person,
    ),
  ];
}
