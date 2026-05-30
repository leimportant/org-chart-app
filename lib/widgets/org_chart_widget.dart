import 'package:flutter/material.dart';
import '../models/org_node.dart';
import '../themes/app_themes.dart';
import '../themes/color_schemes.dart';

class OrgChartWidget extends StatelessWidget {
  final OrgNode root;
  final OrgLayoutType layoutType;
  final ChartColorScheme colorScheme;
  final bool isExporting;
  final String? highlightId;
  final Function(OrgNode draggedNode, OrgNode targetNode) onNodeDropped;
  final Function(OrgNode node) onNodeTap;
  final Function(OrgNode node) onAddChild;
  final Function(OrgNode node) onDeleteNode;

  const OrgChartWidget({
    super.key,
    required this.root,
    required this.layoutType,
    required this.colorScheme,
    this.isExporting = false,
    this.highlightId,
    required this.onNodeDropped,
    required this.onNodeTap,
    required this.onAddChild,
    required this.onDeleteNode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: _buildTree(root, isRoot: true),
    );
  }

  Widget _buildTree(OrgNode node, {bool isRoot = false}) {
    return Column(
      children: [
        _buildNodeCard(node, isRoot: isRoot),
        if (node.children.isNotEmpty) ...[
          SizedBox(
            height: 40,
            width: 2,
            child: CustomPaint(painter: _VerticalLinePainter(colorScheme.lineColor)),
          ),
          _buildChildrenRow(node.children),
        ],
      ],
    );
  }

  Widget _buildChildrenRow(List<OrgNode> children) {
    return CustomPaint(
      painter: _BezierConnectorPainter(
        childCount: children.length,
        color: colorScheme.lineColor,
      ),
      child: IntrinsicWidth(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: children.map((child) {
            return Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
              child: _buildTree(child),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNodeCard(OrgNode node, {bool isRoot = false}) {
    final isHighlighted = highlightId == node.id;
    final card = _cardContent(node, isRoot: isRoot, isHighlighted: isHighlighted);
    if (isExporting) return card;

    return DragTarget<OrgNode>(
      onAcceptWithDetails: (details) => onNodeDropped(details.data, node),
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        return Draggable<OrgNode>(
          data: node,
          feedback: Material(
            elevation: 12,
            borderRadius: BorderRadius.circular(16),
            child: _cardContent(node, isRoot: isRoot, isDragging: true, isHighlighted: false),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: card),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: hovering
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: colorScheme.primary.withValues(alpha: 0.4), blurRadius: 12)],
                  )
                : null,
            child: card,
          ),
        );
      },
    );
  }

  Widget _cardContent(OrgNode node, {bool isRoot = false, bool isDragging = false, bool isHighlighted = false}) {
    switch (layoutType) {
      case OrgLayoutType.standard:
        return _standardCard(node, isRoot: isRoot, isDragging: isDragging, isHighlighted: isHighlighted);
      case OrgLayoutType.withJobDesc:
        return _jobDescCard(node, isRoot: isRoot, isDragging: isDragging, isHighlighted: isHighlighted);
      case OrgLayoutType.withPhoto:
        return _photoCard(node, isRoot: isRoot, isDragging: isDragging, isHighlighted: isHighlighted);
    }
  }

  Widget _standardCard(OrgNode node, {bool isRoot = false, bool isDragging = false, bool isHighlighted = false}) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(isRoot: isRoot, isDragging: isDragging, isHighlighted: isHighlighted),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: colorScheme.primary.withValues(alpha: 0.15),
            child: Text(node.name.isNotEmpty ? node.name[0].toUpperCase() : '?',
                style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 8),
          Text(node.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.textColor),
              textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(node.title, style: TextStyle(fontSize: 10, color: colorScheme.textColor.withValues(alpha: 0.6)),
              textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (!isExporting) _actionButtons(node),
        ],
      ),
    );
  }

  Widget _jobDescCard(OrgNode node, {bool isRoot = false, bool isDragging = false, bool isHighlighted = false}) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(isRoot: isRoot, isDragging: isDragging, isHighlighted: isHighlighted),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(node.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.textColor),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(node.title, style: TextStyle(fontSize: 10, color: colorScheme.primary),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                if (node.jobDesc != null && node.jobDesc!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(node.jobDesc!, style: TextStyle(fontSize: 9, color: colorScheme.textColor.withValues(alpha: 0.5)),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          if (!isExporting) ...[
            const SizedBox(width: 4),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _iconBtn(Icons.edit, () => onNodeTap(node)),
                _iconBtn(Icons.add, () => onAddChild(node)),
                if (node.parentId != null) _iconBtn(Icons.close, () => onDeleteNode(node)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _photoCard(OrgNode node, {bool isRoot = false, bool isDragging = false, bool isHighlighted = false}) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(isRoot: isRoot, isDragging: isDragging, isHighlighted: isHighlighted),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundImage: node.photoUrl != null && node.photoUrl!.isNotEmpty
                ? NetworkImage(node.photoUrl!) : null,
            backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
            child: node.photoUrl == null || node.photoUrl!.isEmpty
                ? Icon(Icons.person, size: 28, color: colorScheme.primary) : null,
          ),
          const SizedBox(height: 8),
          Text(node.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: colorScheme.textColor),
              textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(node.title, style: TextStyle(fontSize: 10, color: colorScheme.textColor.withValues(alpha: 0.6)),
              textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (!isExporting) _actionButtons(node),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration({bool isRoot = false, bool isDragging = false, bool isHighlighted = false}) {
    return BoxDecoration(
      color: colorScheme.cardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isHighlighted ? Colors.amber : (isRoot ? colorScheme.primary : colorScheme.primary.withValues(alpha: 0.2)),
        width: isHighlighted ? 2.5 : (isRoot ? 2 : 1),
      ),
      boxShadow: [
        BoxShadow(
          color: isDragging ? colorScheme.primary.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.06),
          blurRadius: isDragging ? 16 : 8,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _actionButtons(OrgNode node) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _iconBtn(Icons.edit_outlined, () => onNodeTap(node)),
          _iconBtn(Icons.person_add_outlined, () => onAddChild(node)),
          if (node.parentId != null) _iconBtn(Icons.remove_circle_outline, () => onDeleteNode(node)),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Icon(icon, size: 15, color: colorScheme.primary.withValues(alpha: 0.7)),
      ),
    );
  }
}

class _VerticalLinePainter extends CustomPainter {
  final Color color;
  _VerticalLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 2..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..cubicTo(size.width / 2, size.height * 0.3, size.width / 2, size.height * 0.7, size.width / 2, size.height);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BezierConnectorPainter extends CustomPainter {
  final int childCount;
  final Color color;
  _BezierConnectorPainter({required this.childCount, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (childCount <= 0) return;
    final paint = Paint()..color = color..strokeWidth = 2..style = PaintingStyle.stroke;

    final topCenter = Offset(size.width / 2, 0);
    final childWidth = size.width / childCount;

    for (int i = 0; i < childCount; i++) {
      final childCenter = Offset(childWidth * i + childWidth / 2, 40);
      final path = Path()..moveTo(topCenter.dx, topCenter.dy);

      // Smooth bezier curve from top center to each child
      final controlY = 25.0;
      path.cubicTo(
        topCenter.dx, controlY,
        childCenter.dx, controlY - 10,
        childCenter.dx, childCenter.dy,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
