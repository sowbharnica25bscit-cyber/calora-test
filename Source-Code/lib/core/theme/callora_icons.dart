import 'package:material_ui/material_ui.dart';

import '../../domain/enums/user_role.dart';
import '../../domain/models/alert_item.dart';
import '../../domain/models/announcement.dart';
import '../../domain/models/emergency_contact.dart';
import 'callora_spacing.dart';

/// Semantic icon registry for Callora domains and actions.
abstract final class CalloraIcons {
  static const IconData brandBeacon = Icons.shield_outlined;
  static const IconData dashboard = Icons.space_dashboard_outlined;
  static const IconData dashboardActive = Icons.space_dashboard_rounded;
  static const IconData community = Icons.groups_outlined;
  static const IconData communityActive = Icons.groups_rounded;
  static const IconData contacts = Icons.contact_phone_outlined;
  static const IconData contactsActive = Icons.contact_phone_rounded;
  static const IconData alerts = Icons.notifications_active_outlined;
  static const IconData alertsActive = Icons.notifications_active_rounded;
  static const IconData profile = Icons.person_outline_rounded;
  static const IconData settings = Icons.tune_rounded;
  static const IconData sos = Icons.sos_rounded;
  static const IconData phone = Icons.call_rounded;
  static const IconData locationOn = Icons.my_location_rounded;
  static const IconData locationZone = Icons.location_searching_rounded;
  static const IconData locationOff = Icons.location_disabled_rounded;
  static const IconData announcement = Icons.campaign_outlined;
  static const IconData pin = Icons.push_pin_rounded;
  static const IconData verified = Icons.verified_rounded;
  static const IconData accessibility = Icons.accessibility_new_rounded;
  static const IconData darkMode = Icons.dark_mode_outlined;
  static const IconData checkCircle = Icons.check_circle_outline_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData search = Icons.search_rounded;

  static IconData forRole(UserRole role) {
    switch (role) {
      case UserRole.resident:
        return Icons.home_outlined;
      case UserRole.blockCoordinator:
        return Icons.hub_outlined;
      case UserRole.communityAdmin:
        return Icons.admin_panel_settings_outlined;
      case UserRole.emergencyResponder:
        return Icons.medical_services_outlined;
    }
  }

  static IconData forAlertSeverity(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return Icons.emergency_rounded;
      case AlertSeverity.urgent:
        return Icons.warning_amber_rounded;
      case AlertSeverity.advisory:
        return Icons.info_outline_rounded;
    }
  }

  static IconData forContactCategory(ContactCategory category) {
    switch (category) {
      case ContactCategory.medical:
        return Icons.local_hospital_outlined;
      case ContactCategory.fireRescue:
        return Icons.local_fire_department_outlined;
      case ContactCategory.neighborhoodWatch:
        return Icons.shield_outlined;
      case ContactCategory.family:
        return Icons.family_restroom_outlined;
      case ContactCategory.utility:
        return Icons.bolt_outlined;
    }
  }

  static IconData forAnnouncementCategory(AnnouncementCategory category) {
    switch (category) {
      case AnnouncementCategory.safety:
        return Icons.health_and_safety_outlined;
      case AnnouncementCategory.maintenance:
        return Icons.build_circle_outlined;
      case AnnouncementCategory.event:
        return Icons.event_available_outlined;
      case AnnouncementCategory.general:
        return Icons.article_outlined;
    }
  }
}

/// Decorative tonal icon container with semantic exclusion by default.
class CalloraIconBadge extends StatelessWidget {
  const CalloraIconBadge({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.size = 40,
    this.iconSize = 22,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: CalloraRadii.badge,
        ),
        child: Icon(icon, color: foregroundColor, size: iconSize),
      ),
    );
  }
}
