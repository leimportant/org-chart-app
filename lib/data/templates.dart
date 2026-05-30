import 'package:flutter/material.dart';
import '../models/org_node.dart';

class OrgTemplates {
  static List<TemplateData> get templates => [
    TemplateData(
      name: 'Startup',
      icon: Icons.rocket_launch,
      root: OrgNode(title: 'CEO', name: 'Founder', children: [
        OrgNode(title: 'CTO', name: 'Tech Lead', parentId: 'x', children: [
          OrgNode(title: 'Developer', name: 'Engineer 1', parentId: 'x'),
          OrgNode(title: 'Designer', name: 'UI/UX', parentId: 'x'),
        ]),
        OrgNode(title: 'CMO', name: 'Marketing', parentId: 'x', children: [
          OrgNode(title: 'Content', name: 'Content Creator', parentId: 'x'),
        ]),
        OrgNode(title: 'COO', name: 'Operations', parentId: 'x'),
      ]),
    ),
    TemplateData(
      name: 'Corporate',
      icon: Icons.business,
      root: OrgNode(title: 'President Director', name: 'Director', children: [
        OrgNode(title: 'VP Finance', name: 'CFO', parentId: 'x', children: [
          OrgNode(title: 'Accounting Manager', name: 'Manager', parentId: 'x'),
          OrgNode(title: 'Tax Manager', name: 'Manager', parentId: 'x'),
        ]),
        OrgNode(title: 'VP Operations', name: 'COO', parentId: 'x', children: [
          OrgNode(title: 'Production Manager', name: 'Manager', parentId: 'x'),
          OrgNode(title: 'QC Manager', name: 'Manager', parentId: 'x'),
          OrgNode(title: 'Logistics Manager', name: 'Manager', parentId: 'x'),
        ]),
        OrgNode(title: 'VP HR', name: 'CHRO', parentId: 'x', children: [
          OrgNode(title: 'Recruitment', name: 'Staff', parentId: 'x'),
          OrgNode(title: 'Training', name: 'Staff', parentId: 'x'),
        ]),
      ]),
    ),
    TemplateData(
      name: 'School',
      icon: Icons.school,
      root: OrgNode(title: 'Kepala Sekolah', name: 'Principal', children: [
        OrgNode(title: 'Wakil Kurikulum', name: 'Vice Principal', parentId: 'x', children: [
          OrgNode(title: 'Guru Matematika', name: 'Teacher', parentId: 'x'),
          OrgNode(title: 'Guru Bahasa', name: 'Teacher', parentId: 'x'),
          OrgNode(title: 'Guru IPA', name: 'Teacher', parentId: 'x'),
        ]),
        OrgNode(title: 'Wakil Kesiswaan', name: 'Vice Principal', parentId: 'x', children: [
          OrgNode(title: 'Pembina OSIS', name: 'Advisor', parentId: 'x'),
          OrgNode(title: 'BK', name: 'Counselor', parentId: 'x'),
        ]),
        OrgNode(title: 'Tata Usaha', name: 'Admin', parentId: 'x'),
      ]),
    ),
    TemplateData(
      name: 'Government',
      icon: Icons.account_balance,
      root: OrgNode(title: 'Kepala Dinas', name: 'Head', children: [
        OrgNode(title: 'Sekretaris', name: 'Secretary', parentId: 'x', children: [
          OrgNode(title: 'Sub Bag Umum', name: 'Staff', parentId: 'x'),
          OrgNode(title: 'Sub Bag Keuangan', name: 'Staff', parentId: 'x'),
        ]),
        OrgNode(title: 'Bidang I', name: 'Head of Division', parentId: 'x', children: [
          OrgNode(title: 'Seksi A', name: 'Staff', parentId: 'x'),
          OrgNode(title: 'Seksi B', name: 'Staff', parentId: 'x'),
        ]),
        OrgNode(title: 'Bidang II', name: 'Head of Division', parentId: 'x', children: [
          OrgNode(title: 'Seksi C', name: 'Staff', parentId: 'x'),
          OrgNode(title: 'Seksi D', name: 'Staff', parentId: 'x'),
        ]),
      ]),
    ),
  ];
}

class TemplateData {
  final String name;
  final IconData icon;
  final OrgNode root;
  const TemplateData({required this.name, required this.icon, required this.root});
}
