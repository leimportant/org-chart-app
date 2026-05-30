import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_strings.dart';
import '../main.dart';
import '../models/org_chart.dart';
import '../models/org_node.dart';
import '../data/templates.dart';
import '../themes/app_themes.dart';
import 'theme_picker_page.dart';
import 'org_chart_editor.dart';
import 'settings_page.dart';
import 'cv_analyzer_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;
  List<OrgChart> _charts = [];

  @override
  void initState() {
    super.initState();
    _loadCharts();
  }

  Future<void> _loadCharts() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('charts');
    if (data != null) {
      final list = jsonDecode(data) as List;
      setState(() => _charts = list.map((e) => OrgChart.fromJson(e)).toList());
    }
  }

  Future<void> _saveCharts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('charts', jsonEncode(_charts.map((c) => c.toJson()).toList()));
  }

  void _createNew() async {
    final chart = await Navigator.push<OrgChart>(
      context,
      MaterialPageRoute(builder: (_) => const ThemePickerPage()),
    );
    if (chart != null) {
      setState(() => _charts.add(chart));
      _saveCharts();
      if (!mounted) return;
      _openEditor(chart);
    }
  }

  void _createFromTemplate(TemplateData template) {
    final chart = OrgChart(name: template.name, themeIndex: 0, root: template.root);
    setState(() => _charts.add(chart));
    _saveCharts();
    _openEditor(chart);
  }

  void _openEditor(OrgChart chart) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => OrgChartEditor(chart: chart))).then((_) {
      setState(() {});
      _saveCharts();
    });
  }

  void _deleteChart(int index) {
    setState(() => _charts.removeAt(index));
    _saveCharts();
  }

  void _duplicateChart(int index) {
    final original = _charts[index];
    final copy = OrgChart(
      name: '${original.name} (copy)',
      themeIndex: original.themeIndex,
      colorSchemeIndex: original.colorSchemeIndex,
      root: OrgNode.fromJson(original.root.toJson()),
    );
    setState(() => _charts.insert(index + 1, copy));
    _saveCharts();
  }

  void _renameChart(int index) {
    final ctrl = TextEditingController(text: _charts[index].name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.rename),
        content: TextField(controller: ctrl, autofocus: true, decoration: InputDecoration(labelText: AppStrings.chartName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel)),
          FilledButton(onPressed: () {
            if (ctrl.text.isNotEmpty) {
              setState(() => _charts[index].name = ctrl.text);
              _saveCharts();
            }
            Navigator.pop(ctx);
          }, child: Text(AppStrings.save)),
        ],
      ),
    );
  }

  void _shareChart(int index) {
    final chart = _charts[index];
    final data = jsonEncode(chart.toJson());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.share),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.currentLang == 'id'
                ? 'Data chart bisa di-copy dan dibagikan:'
                : 'Chart data can be copied and shared:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: SelectableText(data, style: const TextStyle(fontSize: 10), maxLines: 5),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SettingsPage(onLanguageChanged: () => setState(() {}))),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final appState = OrgChartApp.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_tabIndex == 0 ? AppStrings.orgCharts : 'CV Analyzer'),
        actions: [
          IconButton(icon: Icon(appState?.isDark == true ? Icons.light_mode : Icons.dark_mode), tooltip: 'Dark Mode', onPressed: () => appState?.toggleDarkMode()),
          IconButton(icon: const Icon(Icons.settings_outlined), tooltip: AppStrings.settings, onPressed: _openSettings),
          if (_tabIndex == 0)
            IconButton(icon: const Icon(Icons.add), tooltip: AppStrings.createNew, onPressed: _createNew),
        ],
      ),
      body: _tabIndex == 0 ? _orgChartsTab() : const CvAnalyzerPage(embedded: true),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.account_tree_outlined), selectedIcon: const Icon(Icons.account_tree), label: AppStrings.currentLang == 'id' ? 'Organisasi' : 'Org Chart'),
          NavigationDestination(icon: const Icon(Icons.description_outlined), selectedIcon: const Icon(Icons.description), label: 'CV ANALYZER'),
        ],
      ),
    );
  }

  Widget _orgChartsTab() {
    return _charts.isEmpty ? _emptyState() : _chartList();
  }

  Widget _emptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.account_tree_rounded, size: 48, color: Colors.white),
                const SizedBox(height: 12),
                Text(AppStrings.noChartsYet, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(AppStrings.tapToCreate, style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Quick Start Templates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
          ),
          const SizedBox(height: 12),
          ...OrgTemplates.templates.map((t) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Colors.grey.shade200)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(t.icon, size: 22, color: Theme.of(context).colorScheme.primary),
              ),
              title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => _createFromTemplate(t),
            ),
          )),
        ],
      ),
    );
  }

  Widget _chartList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ..._charts.asMap().entries.map((entry) {
          final i = entry.key;
          final chart = entry.value;
          final layout = AppLayouts.layouts[chart.themeIndex];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: Colors.grey.shade200)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(layout.icon, color: Colors.white, size: 20),
              ),
              title: Text(chart.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${layout.name} • ${AppStrings.members(_countNodes(chart.root))}',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (v) {
                  switch (v) {
                    case 'duplicate': _duplicateChart(i);
                    case 'rename': _renameChart(i);
                    case 'share': _shareChart(i);
                    case 'delete': _deleteChart(i);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'duplicate', child: ListTile(leading: const Icon(Icons.copy, size: 20), title: Text(AppStrings.duplicate), dense: true)),
                  PopupMenuItem(value: 'rename', child: ListTile(leading: const Icon(Icons.edit, size: 20), title: Text(AppStrings.rename), dense: true)),
                  PopupMenuItem(value: 'share', child: ListTile(leading: const Icon(Icons.share, size: 20), title: Text(AppStrings.share), dense: true)),
                  PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete, size: 20, color: Colors.red.shade400), title: Text(AppStrings.delete, style: TextStyle(color: Colors.red.shade400)), dense: true)),
                ],
              ),
              onTap: () => _openEditor(chart),
            ),
          );
        }),
        const SizedBox(height: 16),
        Text('Templates', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: OrgTemplates.templates.map((t) => ActionChip(
            avatar: Icon(t.icon, size: 18),
            label: Text(t.name),
            onPressed: () => _createFromTemplate(t),
          )).toList(),
        ),
      ],
    );
  }

  int _countNodes(dynamic node) {
    int count = 1;
    for (final child in node.children) {
      count += _countNodes(child);
    }
    return count;
  }
}
