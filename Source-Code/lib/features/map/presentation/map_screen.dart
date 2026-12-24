import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/models/map_location.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Phase 17: Interactive community map displaying boundaries, meeting points,
/// shelters, safe locations, and emergency incident pins.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  MapLocationType? _filterType;
  String? _selectedPinId;

  Color _pinColor(BuildContext context, MapLocationType type) {
    final c = context.calloraColors;
    switch (type) {
      case MapLocationType.meetingPoint:
        return c.primary;
      case MapLocationType.shelter:
        return c.info;
      case MapLocationType.safeLocation:
        return c.success;
      case MapLocationType.incident:
        return c.emergency;
    }
  }

  IconData _pinIcon(MapLocationType type) {
    switch (type) {
      case MapLocationType.meetingPoint:
        return Icons.groups_rounded;
      case MapLocationType.shelter:
        return Icons.night_shelter_rounded;
      case MapLocationType.safeLocation:
        return Icons.health_and_safety_rounded;
      case MapLocationType.incident:
        return Icons.warning_amber_rounded;
    }
  }

  void _openAddPinSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final zoneCtrl = TextEditingController(
      text: widget.controller.locationShare.zoneLabel,
    );
    var type = MapLocationType.meetingPoint;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: CalloraSpacing.md,
                right: CalloraSpacing.md,
                top: CalloraSpacing.md,
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom +
                    CalloraSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Add Map Location Pin',
                      style: context.textTheme.titleLarge),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Location Name',
                    hintText: 'e.g. Gate C Muster Point',
                    controller: titleCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Zone / Landmark',
                    controller: zoneCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Notes',
                    maxLines: 2,
                    controller: descCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: MapLocationType.values.map((t) {
                      return CalloraFilterChip(
                        label: t.label,
                        selected: type == t,
                        onSelected: () => setModalState(() => type = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: CalloraSpacing.md),
                  CalloraButton(
                    label: 'Place Pin on Map',
                    icon: Icons.add_location_alt_rounded,
                    expanded: true,
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) return;
                      widget.controller.addMapPin(
                        title: titleCtrl.text,
                        type: type,
                        description: descCtrl.text.trim().isEmpty
                            ? 'Added by ${widget.controller.currentUser.fullName}.'
                            : descCtrl.text,
                        zoneLabel: zoneCtrl.text,
                        x: 0.36 +
                            ((widget.controller.mapPins.length * 0.13) % 0.4),
                        y: 0.26 +
                            ((widget.controller.mapPins.length * 0.11) % 0.45),
                      );
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final colors = context.calloraColors;
        final boundary = widget.controller.communityBoundary;
        final visiblePins = widget.controller.mapPins.where((p) {
          if (_filterType == null) return true;
          return p.type == _filterType;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community Safety Map'),
            actions: [
              IconButton(
                tooltip: 'Add location pin',
                icon: const Icon(Icons.add_location_alt_outlined),
                onPressed: () => _openAddPinSheet(context),
              ),
            ],
          ),
          body: ListView(
            padding: CalloraSpacing.screenPadding,
            children: [
              CalloraStatusBanner(
                title: '${boundary.communityName} • ${boundary.sectorCode}',
                subtitle:
                    '${boundary.radiusLabel} • ${boundary.northLandmark} to ${boundary.southLandmark}',
                icon: CalloraIcons.locationZone,
                tone: CalloraTone.primary,
              ),
              const SizedBox(height: CalloraSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    CalloraFilterChip(
                      label: 'All Pins',
                      selected: _filterType == null,
                      onSelected: () => setState(() => _filterType = null),
                    ),
                    const SizedBox(width: CalloraSpacing.xs),
                    ...MapLocationType.values.map(
                      (t) => Padding(
                        padding:
                            const EdgeInsets.only(right: CalloraSpacing.xs),
                        child: CalloraFilterChip(
                          label: t.label,
                          icon: _pinIcon(t),
                          selected: _filterType == t,
                          onSelected: () => setState(() => _filterType = t),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              CalloraCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: 240,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _BoundaryMapPainter(
                                gridColor: colors.border,
                                fillColor: colors.primaryContainer
                                    .withValues(alpha: 0.25),
                                strokeColor: colors.primary,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 12,
                            child: CalloraToneChip(
                              label: 'Community Boundary',
                              tone: CalloraTone.primary,
                            ),
                          ),
                          ...visiblePins.map((pin) {
                            final pinColor = _pinColor(context, pin.type);
                            final isSelected = _selectedPinId == pin.id;
                            return Positioned(
                              left: (pin.x * constraints.maxWidth) - 18,
                              top: (pin.y * constraints.maxHeight) - 18,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedPinId = pin.id),
                                child: Semantics(
                                  button: true,
                                  label: '${pin.type.label}: ${pin.title}',
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    width: isSelected ? 40 : 34,
                                    height: isSelected ? 40 : 34,
                                    decoration: BoxDecoration(
                                      color: pinColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.surface,
                                        width: 2.5,
                                      ),
                                    ),
                                    child: Icon(
                                      _pinIcon(pin.type),
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: CalloraSpacing.md),
              ...visiblePins.map(
                (pin) => Padding(
                  padding: const EdgeInsets.only(bottom: CalloraSpacing.xs),
                  child: CalloraCard(
                    accentColor: _pinColor(context, pin.type),
                    onTap: () => setState(() => _selectedPinId = pin.id),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CalloraToneChip(
                              label: pin.type.label,
                              icon: _pinIcon(pin.type),
                              tone: switch (pin.type) {
                                MapLocationType.meetingPoint =>
                                  CalloraTone.primary,
                                MapLocationType.shelter => CalloraTone.info,
                                MapLocationType.safeLocation =>
                                  CalloraTone.success,
                                MapLocationType.incident =>
                                  CalloraTone.emergency,
                              },
                            ),
                            const Spacer(),
                            if (pin.capacityLabel.isNotEmpty)
                              Text(
                                pin.capacityLabel,
                                style: context.textTheme.bodySmall,
                              ),
                          ],
                        ),
                        const SizedBox(height: CalloraSpacing.xs),
                        Text(pin.title, style: context.textTheme.titleMedium),
                        Text(
                          '${pin.zoneLabel} — ${pin.description}',
                          style: context.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BoundaryMapPainter extends CustomPainter {
  const _BoundaryMapPainter({
    required this.gridColor,
    required this.fillColor,
    required this.strokeColor,
  });

  final Color gridColor;
  final Color fillColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    for (var x = 0.0; x <= size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y <= size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final polygon = Path()
      ..moveTo(size.width * 0.14, size.height * 0.2)
      ..lineTo(size.width * 0.82, size.height * 0.16)
      ..lineTo(size.width * 0.9, size.height * 0.72)
      ..lineTo(size.width * 0.62, size.height * 0.88)
      ..lineTo(size.width * 0.16, size.height * 0.8)
      ..close();

    canvas.drawPath(polygon, Paint()..color = fillColor);
    canvas.drawPath(
      polygon,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _BoundaryMapPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeColor != strokeColor;
}
