import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../l10n/app_strings.dart';
import '../models/org_chart.dart';
import '../models/org_node.dart';
import '../widgets/org_chart_widget.dart';
import '../themes/app_themes.dart';
import '../themes/color_schemes.dart';
import '../services/export_service.dart';
import '../services/ad_helper.dart';

class OrgChartEditor extends StatefulWidget {
  final OrgChart chart;
  const OrgChartEditor({super.key, required this.chart});

  @override
  State<OrgChartEditor> createState() => _OrgChartEditorState();
}

class _OrgChartEditorState extends State<OrgChartEditor> with TickerProviderStateMixin {
  final GlobalKey _chartKey = GlobalKey();
  final TransformationController _transformController = TransformationController();
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isExporting = false;
  double _zoomLevel = 1.0;
  String? _searchHighlightId;

  // Undo/Redo
  final List<String> _undoStack = [];
  final List<String> _redoStack = [];

  OrgChart get chart => widget.chart;
  OrgLayoutType get layoutType => AppLayouts.layouts[chart.themeIndex].type;
  ChartColorScheme get colorScheme => ColorSchemes.schemes[chart.colorSchemeIndex];

  @override
  void initState() {
    super.initState();
    _loadAds();
    _saveState(); // Initial state
    _transformController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    if ((scale - _zoomLevel).abs() > 0.01) {
      setState(() => _zoomLevel = scale);
    }
  }

  // --- Undo/Redo ---
  void _saveState() {
    _undoStack.add(jsonEncode(chart.root.toJson()));
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.length <= 1) return;
    _redoStack.add(_undoStack.removeLast());
    setState(() => chart.root = OrgNode.fromJson(jsonDecode(_undoStack.last)));
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    final state = _redoStack.removeLast();
    _undoStack.add(state);
    setState(() => chart.root = OrgNode.fromJson(jsonDecode(state)));
  }

  void _doAction(VoidCallback action) {
    action();
    _saveState();
    setState(() {});
  }

  // --- Ads ---
  void _loadAds() {
    if (!AdHelper.isSupported) return;
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() {}),
        onAdFailedToLoad: (ad, _) { ad.dispose(); _bannerAd = null; },
      ),
    )..load();
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _transformController.dispose();
    super.dispose();
  }

  // --- Node actions ---
  void _onNodeDropped(OrgNode dragged, OrgNode target) {
    if (dragged.id == target.id) return;
    if (OrgNode.findById(dragged, target.id) != null) return;

    if (target.id == chart.root.id) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppStrings.edit),
          content: Text(_isId()
              ? 'Jadikan "${dragged.name}" sebagai pimpinan baru?'
              : 'Make "${dragged.name}" the new top leader?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _doAction(() {
                  OrgNode.removeNode(chart.root, dragged.id);
                  dragged.parentId = target.id;
                  target.children.add(dragged);
                });
              },
              child: Text(_isId() ? 'Tambah sebagai bawahan' : 'Add as subordinate'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _doAction(() {
                  OrgNode.removeNode(chart.root, dragged.id);
                  final oldRoot = chart.root;
                  oldRoot.parentId = dragged.id;
                  dragged.children.add(oldRoot);
                  dragged.parentId = null;
                  chart.root = dragged;
                });
              },
              child: Text(_isId() ? 'Jadikan pimpinan' : 'Make top leader'),
            ),
          ],
        ),
      );
      return;
    }

    _doAction(() {
      OrgNode.removeNode(chart.root, dragged.id);
      dragged.parentId = target.id;
      target.children.add(dragged);
    });
  }

  bool _isId() => AppStrings.orgCharts.contains('Organisasi');

  void _editNode(OrgNode node) {
    final nameCtrl = TextEditingController(text: node.name);
    final titleCtrl = TextEditingController(text: node.title);
    final jobDescCtrl = TextEditingController(text: node.jobDesc ?? '');
    final photoCtrl = TextEditingController(text: node.photoUrl ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.edit),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: AppStrings.name)),
              const SizedBox(height: 8),
              TextField(controller: titleCtrl, decoration: InputDecoration(labelText: AppStrings.title)),
              if (layoutType == OrgLayoutType.withJobDesc) ...[
                const SizedBox(height: 8),
                TextField(controller: jobDescCtrl, decoration: InputDecoration(labelText: AppStrings.jobDescription), maxLines: 2),
              ],
              if (layoutType == OrgLayoutType.withPhoto) ...[
                const SizedBox(height: 8),
                TextField(controller: photoCtrl, decoration: InputDecoration(labelText: AppStrings.photoUrl)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () {
              _doAction(() {
                node.name = nameCtrl.text;
                node.title = titleCtrl.text;
                node.jobDesc = jobDescCtrl.text;
                node.photoUrl = photoCtrl.text;
              });
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.save),
          ),
        ],
      ),
    );
  }

  void _addChild(OrgNode parent) {
    final nameCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final jobDescCtrl = TextEditingController();
    final photoCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.addMember),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: AppStrings.name)),
              const SizedBox(height: 8),
              TextField(controller: titleCtrl, decoration: InputDecoration(labelText: AppStrings.title)),
              if (layoutType == OrgLayoutType.withJobDesc) ...[
                const SizedBox(height: 8),
                TextField(controller: jobDescCtrl, decoration: InputDecoration(labelText: AppStrings.jobDescription), maxLines: 2),
              ],
              if (layoutType == OrgLayoutType.withPhoto) ...[
                const SizedBox(height: 8),
                TextField(controller: photoCtrl, decoration: InputDecoration(labelText: AppStrings.photoUrl)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                _doAction(() {
                  parent.children.add(OrgNode(
                    name: nameCtrl.text,
                    title: titleCtrl.text.isEmpty ? 'Member' : titleCtrl.text,
                    jobDesc: jobDescCtrl.text.isNotEmpty ? jobDescCtrl.text : null,
                    photoUrl: photoCtrl.text.isNotEmpty ? photoCtrl.text : null,
                    parentId: parent.id,
                  ));
                });
              }
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.add),
          ),
        ],
      ),
    );
  }

  void _deleteNode(OrgNode node) {
    _doAction(() => OrgNode.removeNode(chart.root, node.id));
  }

  // --- Search ---
  void _showSearch() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Search'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Search name...', prefixIcon: Icon(Icons.search)),
        ),
        actions: [
          TextButton(onPressed: () { Navigator.pop(ctx); setState(() => _searchHighlightId = null); }, child: Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () {
              final found = _findNode(chart.root, ctrl.text);
              Navigator.pop(ctx);
              setState(() => _searchHighlightId = found?.id);
              if (found == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not found')));
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  OrgNode? _findNode(OrgNode node, String query) {
    if (node.name.toLowerCase().contains(query.toLowerCase())) return node;
    for (final child in node.children) {
      final found = _findNode(child, query);
      if (found != null) return found;
    }
    return null;
  }

  // --- Color Scheme Picker ---
  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Color Scheme', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(ColorSchemes.schemes.length, (i) {
                final scheme = ColorSchemes.schemes[i];
                final selected = i == chart.colorSchemeIndex;
                return GestureDetector(
                  onTap: () { setState(() => chart.colorSchemeIndex = i); Navigator.pop(ctx); },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: scheme.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? scheme.primary : Colors.grey.shade300, width: selected ? 3 : 1),
                    ),
                    child: Center(child: CircleAvatar(radius: 14, backgroundColor: scheme.primary,
                        child: selected ? const Icon(Icons.check, size: 14, color: Colors.white) : null)),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // --- Export ---
  Future<void> _export(String type) async {
    setState(() => _isExporting = true);
    await Future.delayed(const Duration(milliseconds: 150));
    if (type == 'image') {
      await ExportService.shareImage(_chartKey);
    } else {
      await ExportService.exportAsPdf(_chartKey);
    }
    setState(() => _isExporting = false);
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      _loadAds();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chart.name),
        actions: [
          IconButton(icon: const Icon(Icons.undo), onPressed: _undoStack.length > 1 ? _undo : null, tooltip: 'Undo'),
          IconButton(icon: const Icon(Icons.redo), onPressed: _redoStack.isNotEmpty ? _redo : null, tooltip: 'Redo'),
          IconButton(icon: const Icon(Icons.search), onPressed: _showSearch, tooltip: 'Search'),
          IconButton(icon: const Icon(Icons.palette_outlined), onPressed: _showColorPicker, tooltip: 'Color'),
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            onSelected: _export,
            itemBuilder: (_) => [
              PopupMenuItem(value: 'image', child: Text(AppStrings.exportImage)),
              PopupMenuItem(value: 'pdf', child: Text(AppStrings.exportPdf)),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          InteractiveViewer(
            transformationController: _transformController,
            constrained: false,
            boundaryMargin: const EdgeInsets.all(300),
            minScale: 0.2,
            maxScale: 4.0,
            child: RepaintBoundary(
              key: _chartKey,
              child: Container(
                color: Colors.grey.shade50,
                child: OrgChartWidget(
                  root: chart.root,
                  layoutType: layoutType,
                  colorScheme: colorScheme,
                  isExporting: _isExporting,
                  highlightId: _searchHighlightId,
                  onNodeDropped: _onNodeDropped,
                  onNodeTap: _editNode,
                  onAddChild: _addChild,
                  onDeleteNode: _deleteNode,
                ),
              ),
            ),
          ),
          // Zoom indicator
          Positioned(
            bottom: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${(_zoomLevel * 100).round()}%',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addChild(chart.root),
        backgroundColor: colorScheme.primary,
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
      bottomNavigationBar: _bannerAd != null
          ? SizedBox(height: _bannerAd!.size.height.toDouble(), child: AdWidget(ad: _bannerAd!))
          : null,
    );
  }
}
