import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/org_chart.dart';
import '../models/org_node.dart';
import '../themes/app_themes.dart';

class ThemePickerPage extends StatefulWidget {
  const ThemePickerPage({super.key});

  @override
  State<ThemePickerPage> createState() => _ThemePickerPageState();
}

class _ThemePickerPageState extends State<ThemePickerPage> {
  int? _selectedIndex;

  void _proceed() {
    if (_selectedIndex == null) return;
    final nameCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final chartNameCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.createOrgChart),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: chartNameCtrl, decoration: InputDecoration(labelText: AppStrings.chartName, hintText: 'e.g. My Company')),
            const SizedBox(height: 12),
            TextField(controller: nameCtrl, decoration: InputDecoration(labelText: AppStrings.rootPersonName, hintText: 'e.g. John Smith')),
            const SizedBox(height: 8),
            TextField(controller: titleCtrl, decoration: InputDecoration(labelText: AppStrings.position, hintText: 'e.g. CEO')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty) return;
              final chart = OrgChart(
                name: chartNameCtrl.text.isEmpty ? nameCtrl.text : chartNameCtrl.text,
                themeIndex: _selectedIndex!,
                root: OrgNode(name: nameCtrl.text, title: titleCtrl.text.isEmpty ? 'Leader' : titleCtrl.text),
              );
              Navigator.pop(ctx);
              Navigator.pop(context, chart);
            },
            child: Text(AppStrings.create),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.chooseLayout)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.selectLayout,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                itemCount: AppLayouts.layouts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) {
                  final layout = AppLayouts.layouts[i];
                  final isSelected = i == _selectedIndex;
                  final gradients = [
                    [const Color(0xFF667EEA), const Color(0xFF764BA2)],
                    [const Color(0xFF11998E), const Color(0xFF38EF7D)],
                    [const Color(0xFFFC5C7D), const Color(0xFF6A82FB)],
                  ];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: isSelected ? LinearGradient(colors: gradients[i]) : null,
                        color: isSelected ? null : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: isSelected ? null : Border.all(color: Colors.grey.shade300),
                        boxShadow: isSelected ? [BoxShadow(color: gradients[i][0].withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))] : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white.withValues(alpha: 0.2) : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(layout.icon, size: 26, color: isSelected ? Colors.white : Colors.grey.shade600),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(layout.name, style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: isSelected ? Colors.white : null)),
                                const SizedBox(height: 4),
                                Text(layout.description, style: TextStyle(fontSize: 13, color: isSelected ? Colors.white70 : Colors.grey.shade600)),
                              ],
                            ),
                          ),
                          if (isSelected) const Icon(Icons.check_circle, color: Colors.white),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _selectedIndex != null ? _proceed : null,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          child: Text(AppStrings.next),
        ),
      ),
    );
  }
}
