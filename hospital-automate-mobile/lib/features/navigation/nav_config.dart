import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/localization/l10n.dart';

typedef LocalizedText = String Function(AppLocalizations l10n);

/// One sidebar entry. [module] is the permission module checked with
/// `canView` (`null`: every signed-in staff member sees it).
@immutable
class NavItem {
  const NavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.module,
    this.emoji,
    this.hideFor = const {},
    this.end = false,
  });

  final String path;
  final LocalizedText label;
  final IconData icon;

  /// The sidebar icon (`NAV_EMOJI` in Sidebar.jsx). Entries without one show
  /// [icon], which search and page headings use as well.
  final String? emoji;
  final String? module;

  /// Roles that hold [module] but must not see this entry.
  final Set<String> hideFor;

  /// Matches only the exact path (React Router `end`), not its children.
  final bool end;

  bool matches(String location) => end
      ? location == path
      : location == path || location.startsWith('$path/');
}

@immutable
class NavGroup {
  const NavGroup({
    required this.id,
    required this.label,
    required this.items,
    this.adminOnly = false,
  });

  final String id;
  final LocalizedText label;
  final List<NavItem> items;
  final bool adminOnly;

  /// Overview and the patient menu are drawn without a heading, as on the web.
  bool get showsHeading => id != 'overview' && id != patientSidebarGroupId;
}

/// Staff navigation, item for item the web's `STAFF_NAV` (src/config/navigation.js).
final List<NavGroup> staffNav = [
  NavGroup(
    id: 'overview',
    label: (t) => t.groupOverview,
    items: [
      NavItem(
        path: '/',
        emoji: '🏠',
        label: (t) => t.navHome,
        icon: LucideIcons.house,
        module: null,
        end: true,
      ),
    ],
  ),
  NavGroup(
    id: 'front-desk',
    label: (t) => t.groupFrontDesk,
    items: [
      NavItem(
        path: '/patients',
        emoji: '🧑‍🤝‍🧑',
        label: (t) => t.navPatients,
        icon: LucideIcons.usersRound,
        module: 'Patients',
      ),
      NavItem(
        path: '/appointments',
        emoji: '📅',
        label: (t) => t.navAppointments,
        icon: LucideIcons.calendarDays,
        module: 'Appointments',
      ),
      NavItem(
        path: '/queue',
        emoji: '🎫',
        label: (t) => t.navQueue,
        icon: LucideIcons.listOrdered,
        module: 'Queue',
      ),
    ],
  ),
  NavGroup(
    id: 'clinical',
    label: (t) => t.groupClinical,
    items: [
      // Consultation reuses the Doctors permission gate (no separate module exists).
      NavItem(
        path: '/consultation',
        emoji: '👨‍⚕️',
        label: (t) => t.navConsultation,
        icon: LucideIcons.stethoscope,
        module: 'Doctors',
      ),
      NavItem(
        path: '/prescription',
        emoji: '📄',
        label: (t) => t.navPrescription,
        icon: LucideIcons.fileText,
        module: 'Prescriptions',
      ),
      NavItem(
        path: '/nurses',
        emoji: '❤️',
        label: (t) => t.navNurses,
        icon: LucideIcons.heartPulse,
        module: 'Nurses',
      ),
      NavItem(
        path: '/ipd',
        emoji: '🛏️',
        label: (t) => t.navIpd,
        icon: LucideIcons.bedDouble,
        module: 'IPD',
      ),
      NavItem(
        path: '/emergency',
        emoji: '🚑',
        label: (t) => t.navEmergency,
        icon: LucideIcons.siren,
        module: 'Emergency',
      ),
      NavItem(
        path: '/ai-scribe',
        emoji: '✨',
        label: (t) => t.navAiScribe,
        icon: LucideIcons.sparkles,
        module: 'AIScribe',
      ),
    ],
  ),
  NavGroup(
    id: 'diagnostics',
    label: (t) => t.groupDiagnostics,
    items: [
      NavItem(
        path: '/laboratory',
        emoji: '🧪',
        label: (t) => t.navLaboratory,
        icon: LucideIcons.flaskConical,
        module: 'Laboratory',
        // They hold Laboratory for imaging, but have no lab-test access.
        hideFor: {'Radiology Staff'},
      ),
      NavItem(
        path: '/radiology',
        emoji: '🩻',
        label: (t) => t.navRadiology,
        icon: LucideIcons.scanSearch,
        module: 'Laboratory',
      ),
      NavItem(
        path: '/pharmacy',
        emoji: '💊',
        label: (t) => t.navPharmacy,
        icon: LucideIcons.pill,
        module: 'Pharmacy',
      ),
      NavItem(
        path: '/compounter',
        emoji: '💉',
        label: (t) => t.navCompounder,
        icon: LucideIcons.syringe,
        module: 'Compounders',
      ),
      NavItem(
        path: '/blood-bank',
        emoji: '🩸',
        label: (t) => t.navBloodBank,
        icon: LucideIcons.droplet,
        module: 'BloodBank',
      ),
    ],
  ),
  NavGroup(
    id: 'operations',
    label: (t) => t.groupOperations,
    items: [
      NavItem(
        path: '/billing',
        emoji: '🧾',
        label: (t) => t.navBilling,
        icon: LucideIcons.receiptIndianRupee,
        module: 'Billing',
      ),
      NavItem(
        path: '/inventory',
        emoji: '📦',
        label: (t) => t.navInventory,
        icon: LucideIcons.package,
        module: 'Inventory',
      ),
      // Every staff member applies for leave here; other tabs follow the role.
      NavItem(
        path: '/services',
        emoji: '🏥',
        label: (t) => t.navHospitalServices,
        icon: LucideIcons.ambulance,
        module: null,
      ),
      NavItem(
        path: '/reports',
        emoji: '📊',
        label: (t) => t.navReports,
        icon: LucideIcons.chartColumn,
        module: 'Reports',
      ),
    ],
  ),
  NavGroup(
    id: 'people',
    label: (t) => t.groupStaff,
    items: [
      NavItem(
        path: '/doctors',
        emoji: '🧑‍⚕️',
        label: (t) => t.navDoctors,
        icon: LucideIcons.userRound,
        module: 'Doctors',
      ),
    ],
  ),
  NavGroup(
    id: 'admin',
    label: (t) => t.groupAdministration,
    adminOnly: true,
    items: [
      NavItem(
        path: '/admin',
        emoji: '🗂️',
        label: (t) => t.navAdminDashboard,
        icon: LucideIcons.layoutDashboard,
        module: null,
        end: true,
      ),
      NavItem(
        path: '/admin/users',
        emoji: '👤',
        label: (t) => t.navUsers,
        icon: LucideIcons.users,
        module: 'Users',
      ),
      NavItem(
        path: '/admin/roles',
        emoji: '🛡️',
        label: (t) => t.navRoles,
        icon: LucideIcons.shieldCheck,
        module: 'Roles',
      ),
      NavItem(
        path: '/admin/hospitals',
        emoji: '🏨',
        label: (t) => t.navHospitals,
        icon: LucideIcons.hospital,
        module: 'Hospitals',
      ),
      NavItem(
        path: '/admin/departments',
        emoji: '🏢',
        label: (t) => t.navDepartments,
        icon: LucideIcons.clipboardList,
        module: 'Departments',
      ),
      NavItem(
        path: '/admin/nurse-duty',
        emoji: '🗓️',
        label: (t) => t.navNurseDuty,
        icon: LucideIcons.calendarClock,
        module: 'Departments',
      ),
      NavItem(
        path: '/admin/permissions',
        emoji: '🔑',
        label: (t) => t.navPermissions,
        icon: LucideIcons.keyRound,
        module: 'Permissions',
      ),
      NavItem(
        path: '/admin/audit',
        emoji: '📜',
        label: (t) => t.navAuditLog,
        icon: LucideIcons.history,
        module: 'Permissions',
      ),
      // Review queue for break-glass grants.
      NavItem(
        path: '/emergency-access',
        emoji: '🚨',
        label: (t) => t.navEmergencyAccess,
        icon: LucideIcons.shieldAlert,
        module: null,
      ),
      NavItem(
        path: '/admin/security',
        emoji: '🔒',
        label: (t) => t.navSecuritySettings,
        icon: LucideIcons.shieldCheck,
        module: 'Permissions',
      ),
    ],
  ),
  NavGroup(
    id: 'system',
    label: (t) => t.groupSystem,
    items: [
      NavItem(
        path: '/settings',
        emoji: '⚙️',
        label: (t) => t.settings,
        icon: LucideIcons.settings,
        module: null,
      ),
    ],
  ),
];

/// Modules whose view permission opens the Administration group.
const adminModules = [
  'Users',
  'Roles',
  'Hospitals',
  'Departments',
  'Permissions',
];

/// Navigation filtered to what the current role may view.
List<NavGroup> visibleStaffNav(
  bool Function(String? module) canView, {
  String? role,
}) {
  final hasAdminAccess = adminModules.any(canView);
  return [
    for (final group in staffNav)
      if (!group.adminOnly || hasAdminAccess)
        NavGroup(
          id: group.id,
          label: group.label,
          adminOnly: group.adminOnly,
          items: [
            for (final item in group.items)
              if ((item.module == null || canView(item.module)) &&
                  !item.hideFor.contains(role))
                item,
          ],
        ),
  ].where((group) => group.items.isNotEmpty).toList();
}

/// Navigation for visitors: the same menu staff see, without Administration.
List<NavGroup> guestStaffNav() => [
  for (final group in staffNav)
    if (!group.adminOnly) group,
];

/// Every patient page, for routes, search and breadcrumbs. The sidebar shows
/// [patientSidebarNav]. Home is `/` in the app (the web uses `/patient`); the
/// rest keep the web paths.
final List<NavGroup> patientNav = [
  NavGroup(
    id: 'patient-overview',
    label: (t) => t.groupOverview,
    items: [
      NavItem(
        path: '/',
        emoji: '🏠',
        label: (t) => t.patientNavHome,
        icon: LucideIcons.house,
        module: null,
        end: true,
      ),
    ],
  ),
  NavGroup(
    id: 'patient-portal',
    label: (t) => t.groupPatientPortal,
    items: [
      NavItem(
        path: '/patient/appointments',
        emoji: '📅',
        label: (t) => t.patientNavAppointments,
        icon: LucideIcons.calendarDays,
        module: null,
      ),
      NavItem(
        path: '/patient/queue',
        emoji: '🎫',
        label: (t) => t.patientNavQueue,
        icon: LucideIcons.ticket,
        module: null,
      ),
      NavItem(
        path: '/patient/documents',
        emoji: '🗂️',
        label: (t) => t.patientNavRecords,
        icon: LucideIcons.fileText,
        module: null,
      ),
      NavItem(
        path: '/patient/prescriptions',
        emoji: '💊',
        label: (t) => t.patientNavPrescriptions,
        icon: LucideIcons.pill,
        module: null,
      ),
      NavItem(
        path: '/patient/lab-results',
        emoji: '🧪',
        label: (t) => t.patientNavLab,
        icon: LucideIcons.flaskConical,
        module: null,
      ),
      NavItem(
        path: '/patient/bills',
        emoji: '🧾',
        label: (t) => t.patientNavBills,
        icon: LucideIcons.receiptIndianRupee,
        module: null,
      ),
      NavItem(
        path: '/patient/consent',
        emoji: '🔔',
        label: (t) => t.patientNavConsent,
        icon: LucideIcons.bell,
        module: null,
      ),
      // App pages (not in the web sidebar): the in-app inbox and the profile.
      NavItem(
        path: '/patient/notifications',
        label: (t) => t.patientNavNotifications,
        icon: LucideIcons.bellRing,
        module: null,
      ),
      NavItem(
        path: '/patient/profile',
        label: (t) => t.myProfile,
        icon: LucideIcons.userRound,
        module: null,
      ),
    ],
  ),
  NavGroup(
    id: 'patient-system',
    label: (t) => t.groupSystem,
    items: [
      NavItem(
        path: '/settings',
        emoji: '⚙️',
        label: (t) => t.settings,
        icon: LucideIcons.settings,
        module: null,
      ),
    ],
  ),
];

const patientSidebarGroupId = 'patient-sidebar';

/// App pages that are not in the web's patient sidebar. They open from the
/// patient home page, the header's profile menu and search.
const _notInPatientSidebar = {
  '/patient/notifications',
  '/patient/profile',
  '/settings',
};

/// The patient sidebar, item for item the web's `PatientLayout.jsx`: one
/// list without headings.
final List<NavGroup> patientSidebarNav = [
  NavGroup(
    id: patientSidebarGroupId,
    label: (t) => t.groupPatientPortal,
    items: [
      for (final group in patientNav)
        for (final item in group.items)
          if (!_notInPatientSidebar.contains(item.path)) item,
    ],
  ),
];

/// The group and entry for [location], for breadcrumbs and titles. Null when none matches.
({NavGroup group, NavItem item})? findNavMatch(String location) {
  for (final group in [...staffNav, ...patientNav.skip(1)]) {
    for (final item in group.items) {
      if (item.matches(location)) return (group: group, item: item);
    }
  }
  return null;
}
