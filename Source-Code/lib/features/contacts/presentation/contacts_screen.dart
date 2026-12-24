import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../core/theme/callora_typography.dart';
import '../../../domain/models/emergency_contact.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Emergency contacts directory with search, category filters, priority pinning,
/// and quick call/check-in actions.
class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final _searchController = TextEditingController();
  ContactCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddContactSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var category = ContactCategory.family;
    var isPrimary = true;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            return Padding(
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
                  Text(
                    'Add Emergency Contact',
                    style: context.textTheme.titleLarge,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Contact Name',
                    hintText: 'e.g. Dr. Kavita Rao',
                    controller: nameCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Role or Service',
                    hintText: 'e.g. On-call Physician',
                    controller: roleCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  CalloraTextField(
                    label: 'Phone Number',
                    hintText: '+1 (555) 000-1234',
                    keyboardType: TextInputType.phone,
                    controller: phoneCtrl,
                  ),
                  const SizedBox(height: CalloraSpacing.sm),
                  Wrap(
                    spacing: CalloraSpacing.xs,
                    runSpacing: CalloraSpacing.xs,
                    children: ContactCategory.values.map((c) {
                      return CalloraFilterChip(
                        label: c.label,
                        selected: category == c,
                        onSelected: () => setModalState(() => category = c),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as primary ICE contact'),
                    value: isPrimary,
                    onChanged: (v) => setModalState(() => isPrimary = v),
                  ),
                  CalloraButton(
                    label: 'Save Emergency Contact',
                    icon: CalloraIcons.contacts,
                    expanded: true,
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty ||
                          phoneCtrl.text.trim().isEmpty) {
                        return;
                      }
                      widget.controller.addEmergencyContact(
                        name: nameCtrl.text,
                        roleOrService: roleCtrl.text.trim().isEmpty
                            ? category.label
                            : roleCtrl.text,
                        phone: phoneCtrl.text,
                        category: category,
                        isPrimary: isPrimary,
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

  void _showContactActionDialog(
    BuildContext context,
    EmergencyContact contact,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(CalloraSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(contact.name, style: context.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${contact.roleOrService} • ${contact.phone}',
                style: CalloraTypography.tabularNumeric(
                  context.textTheme.bodyMedium,
                ),
              ),
              if (contact.notes.isNotEmpty) ...[
                const SizedBox(height: CalloraSpacing.xs),
                Text(contact.notes, style: context.textTheme.bodySmall),
              ],
              const SizedBox(height: CalloraSpacing.md),
              CalloraButton(
                label: 'Place Priority Call (${contact.phone})',
                icon: CalloraIcons.phone,
                variant: contact.category == ContactCategory.fireRescue ||
                        contact.category == ContactCategory.medical
                    ? CalloraButtonVariant.emergency
                    : CalloraButtonVariant.primary,
                expanded: true,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Dialing ${contact.name} (${contact.phone})...',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: CalloraSpacing.xs),
              CalloraButton(
                label: contact.isPrimary
                    ? 'Remove Primary Pin'
                    : 'Pin as Primary ICE',
                variant: CalloraButtonVariant.outlined,
                expanded: true,
                onPressed: () {
                  widget.controller.togglePrimaryContact(contact.id);
                  Navigator.of(sheetContext).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.calloraColors;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = widget.controller.contacts.where((contact) {
      if (_selectedCategory != null && contact.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return contact.name.toLowerCase().contains(query) ||
          contact.roleOrService.toLowerCase().contains(query) ||
          contact.phone.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => (b.isPrimary ? 1 : 0) - (a.isPrimary ? 1 : 0));

    return ListView(
      padding: CalloraSpacing.screenPadding,
      children: [
        Row(
          children: [
            Expanded(
              child: CalloraSearchField(
                controller: _searchController,
                hintText: 'Search contacts, dispatch, or phone',
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: CalloraSpacing.xs),
            CalloraButton(
              label: 'Add',
              icon: CalloraIcons.add,
              variant: CalloraButtonVariant.tonal,
              onPressed: () => _openAddContactSheet(context),
            ),
          ],
        ),
        const SizedBox(height: CalloraSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              CalloraFilterChip(
                label: 'All',
                selected: _selectedCategory == null,
                onSelected: () => setState(() => _selectedCategory = null),
              ),
              const SizedBox(width: CalloraSpacing.xs),
              ...ContactCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                  child: CalloraFilterChip(
                    label: category.label,
                    icon: CalloraIcons.forContactCategory(category),
                    selected: _selectedCategory == category,
                    onSelected: () =>
                        setState(() => _selectedCategory = category),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CalloraSpacing.md),
        if (filtered.isEmpty)
          const CalloraStatusBanner(
            title: 'No contacts match your filter',
            subtitle: 'Clear the search text or select All categories.',
            icon: CalloraIcons.search,
            tone: CalloraTone.info,
          )
        else
          ...filtered.map(
            (contact) => Padding(
              padding: const EdgeInsets.only(bottom: CalloraSpacing.sm),
              child: CalloraCard(
                accentColor: contact.isPrimary ? colors.primary : null,
                onTap: () => _showContactActionDialog(context, contact),
                child: Row(
                  children: [
                    CalloraIconBadge(
                      icon: CalloraIcons.forContactCategory(contact.category),
                      backgroundColor: contact.isPrimary
                          ? colors.primaryContainer
                          : colors.surfaceMuted,
                      foregroundColor: contact.isPrimary
                          ? colors.onPrimaryContainer
                          : colors.textSecondary,
                      size: 46,
                    ),
                    const SizedBox(width: CalloraSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  contact.name,
                                  style: context.textTheme.titleMedium,
                                ),
                              ),
                              if (contact.isVerified) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  CalloraIcons.verified,
                                  size: 16,
                                  color: colors.primary,
                                ),
                              ],
                            ],
                          ),
                          Text(
                            contact.roleOrService,
                            style: context.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: CalloraSpacing.xxs),
                          Wrap(
                            spacing: CalloraSpacing.xs,
                            runSpacing: CalloraSpacing.xxs,
                            children: [
                              CalloraToneChip(
                                label: contact.responseWindowLabel,
                                tone: contact.isPrimary
                                    ? CalloraTone.primary
                                    : CalloraTone.info,
                              ),
                              Text(
                                contact.phone,
                                style: CalloraTypography.tabularNumeric(
                                  context.textTheme.titleSmall?.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Call ${contact.name}',
                      icon: Icon(CalloraIcons.phone, color: colors.primary),
                      onPressed: () =>
                          _showContactActionDialog(context, contact),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
