import 'package:flutter/widgets.dart';

import '../features/admin/data/admin_repository.dart';
import '../features/ai/data/ai_repository.dart';
import '../features/ai/data/scribe_recorder.dart';
import '../features/auth/auth_service.dart';
import '../features/billing/data/billing_repository.dart';
import '../features/chatbot/data/chat_memory.dart';
import '../features/chatbot/data/chat_repository.dart';
import '../features/laboratory/data/lab_repository.dart';
import '../features/dashboard/dashboard_repository.dart';
import '../features/doctor/data/doctor_repository.dart';
import '../features/doctor/data/visit_documents.dart';
import '../features/emergency/data/emergency_repository.dart';
import '../features/hospital/data/hospital_repository.dart';
import '../features/billing/data/billing_extras.dart';
import '../features/bloodbank/data/blood_bank_repository.dart';
import '../features/emergency/data/er_care_repository.dart';
import '../features/inventory/data/inventory_repository.dart';
import '../features/ipd/data/ipd_beds_repository.dart';
import '../features/reports/data/reports_repository.dart';
import '../features/rxpad/data/pending_store.dart';
import '../features/rxpad/data/rxpad_repository.dart';
import '../features/patient/data/consent_repository.dart';
import 'platform/device_files.dart';
import '../features/services/data/hospital_services_repository.dart';
import '../features/ipd/data/clinical_work_repository.dart';
import '../features/ipd/data/ipd_repository.dart';
import '../features/nursing/data/nursing_repository.dart';
import '../features/patient/data/patient_repository.dart';
import '../features/pharmacy/data/pharmacy_repository.dart';
import '../features/doctors/data/directory_repository.dart';
import '../features/nursing/data/staff_roster.dart';
import '../features/radiology/data/imaging_repository.dart';
import '../features/reception/data/reception_repository.dart';
import 'config/api_config.dart';
import 'localization/locale_controller.dart';
import 'network/api_client.dart';
import 'network/backend_health.dart';
import 'security/session_controller.dart';

/// The app's long-lived services, built once in `main.dart` (or by a test)
/// and handed down the widget tree. Screens read them with [AppScope.of].
@immutable
class AppServices {
  const AppServices({
    required this.config,
    required this.api,
    required this.session,
    required this.auth,
    required this.locale,
    required this.checkHealth,
    required this.dashboard,
    required this.patient,
    required this.doctor,
    required this.laboratory,
    required this.billing,
    required this.nursing,
    required this.pharmacy,
    required this.emergency,
    required this.ipd,
    required this.hospital,
    this.aiOverride,
    this.receptionOverride,
    this.clinicalWorkOverride,
    this.scribeRecorderFactory,
    this.adminOverride,
    this.directoryOverride,
    this.visitDocumentsOverride,
    this.rxpadOverride,
    this.rxpadPendingOverride,
    this.rosterOverride,
    this.imagingOverride,
    this.inventoryOverride,
    this.billingExtrasOverride,
    this.bloodBankOverride,
    this.hospitalServicesOverride,
    this.reportsOverride,
    this.consentOverride,
    this.deviceFilesOverride,
    this.erCareOverride,
    this.ipdBedsOverride,
    this.chatOverride,
    this.chatMemoryOverride,
  });

  final ApiConfig config;
  final ApiClient api;
  final SessionController session;

  /// Sign-in, sign-out, token refresh and session restore.
  final AuthService auth;
  final LocaleController locale;
  final HealthCheck checkHealth;
  final DashboardRepository dashboard;

  /// The signed-in patient's own records (patient portal pages).
  final PatientRepository patient;

  /// Clinical work of the signed-in doctor (doctor pages).
  final DoctorRepository doctor;

  /// Laboratory orders and their workflow (lab desk pages).
  final LabRepository laboratory;

  /// Invoices, payments and refunds (billing desk pages).
  final BillingRepository billing;

  /// Ward work of the signed-in nurse (nursing pages).
  final NursingRepository nursing;

  /// Stock, prescriptions and dispensing (pharmacy pages).
  final PharmacyRepository pharmacy;

  /// Emergency department visits of the acting hospital (Emergency pages).
  final EmergencyRepository emergency;

  /// Admissions, beds and discharges (IPD pages).
  final IpdRepository ipd;

  /// The acting hospital's record, departments, wards and staff.
  final HospitalRepository hospital;

  /// Tests pass a fake here; the app uses the API (see [ai]).
  final AiRepository? aiOverride;

  /// AI scribe and AI status pages. Optional so existing wiring in
  /// `main.dart` and tests keeps compiling; the repository holds no state.
  AiRepository get ai => aiOverride ?? ApiAiRepository(api);

  /// Tests pass a fake here; the app uses the API (see [reception]).
  final ReceptionRepository? receptionOverride;

  /// Front desk writes: register, link and check in (BUG-01). Optional for
  /// the same reason as [ai]; the repository holds no state.
  ReceptionRepository get reception =>
      receptionOverride ?? ApiReceptionRepository(api);

  /// Tests pass a fake here; the app uses the API (see [clinicalWork]).
  final ClinicalWorkRepository? clinicalWorkOverride;

  /// Allergies, admitting, ward orders, discharge forms, the stay's final
  /// bill and the patient's history (Prompt 3). Holds no state.
  ClinicalWorkRepository get clinicalWork =>
      clinicalWorkOverride ?? ApiClinicalWorkRepository(api);

  /// Tests pass a fake here; the app uses the API (see [admin]).
  final AdminRepository? adminOverride;

  /// Audit trail, message logs and data requests (Administration pages).
  /// Optional for the same reason as [ai]; the repository holds no state.
  AdminRepository get admin => adminOverride ?? ApiAdminRepository(api);

  /// Tests pass a fake here; the app uses the API (see [directory]).
  final DirectoryRepository? directoryOverride;

  /// The hospital's doctors (the `/doctors` directory).
  DirectoryRepository get directory =>
      directoryOverride ?? ApiDirectoryRepository(api);

  /// Tests pass a fake here; the app uses the API (see [visitDocuments]).
  final VisitDocumentsRepository? visitDocumentsOverride;

  /// Medical certificates and referrals (the consultation's documents).
  VisitDocumentsRepository get visitDocuments =>
      visitDocumentsOverride ?? ApiVisitDocumentsRepository(api);

  /// Tests pass a fake here; the app uses the API (see [rxpad]).
  final RxpadRepository? rxpadOverride;

  /// The Digital Prescription Pad's server API.
  RxpadRepository get rxpad => rxpadOverride ?? ApiRxpadRepository(api);

  /// Tests pass an in-memory store; the app keeps unsaved ink in files.
  final PendingInkStore? rxpadPendingOverride;

  /// Where handwriting waits until the server confirms it.
  PendingInkStore get rxpadPending => rxpadPendingOverride ?? _defaultPending;
  static final PendingInkStore _defaultPending = FilePendingInkStore();

  /// Tests pass a fake here; the app uses the API (see [roster]).
  final RosterRepository? rosterOverride;

  /// The hospital's nurses and compounders (web Nurses and Compounder).
  RosterRepository get roster => rosterOverride ?? ApiRosterRepository(api);

  /// Tests pass a fake here; the app uses the API (see [imaging]).
  final ImagingRepository? imagingOverride;

  /// Radiology studies (web Radiology page).
  ImagingRepository get imaging => imagingOverride ?? ApiImagingRepository(api);

  /// Tests pass a fake here; the app uses the API (see [inventory]).
  final InventoryRepository? inventoryOverride;

  /// The store: suppliers and stock changes (web Inventory page).
  InventoryRepository get inventory =>
      inventoryOverride ?? ApiInventoryRepository(api);

  /// Tests pass a fake here; the app uses the API (see [billingExtras]).
  final BillingExtrasRepository? billingExtrasOverride;

  /// Billing desk work beyond invoices: advances (web billing page cards).
  BillingExtrasRepository get billingExtras =>
      billingExtrasOverride ?? ApiBillingExtrasRepository(api);

  /// Tests pass a fake here; the app uses the API (see [bloodBank]).
  final BloodBankRepository? bloodBankOverride;

  /// Blood stock and requests (web Blood bank page).
  BloodBankRepository get bloodBank =>
      bloodBankOverride ?? ApiBloodBankRepository(api);

  /// Tests pass a fake here; the app uses the API (see [hospitalServices]).
  final HospitalServicesRepository? hospitalServicesOverride;

  /// OT, ambulance, mortuary, CSSD, laundry, leave, feedback, templates.
  HospitalServicesRepository get hospitalServices =>
      hospitalServicesOverride ?? ApiHospitalServicesRepository(api);

  /// Tests pass a fake here; the app uses the API (see [reports]).
  final ReportsRepository? reportsOverride;

  /// The Reports page figures (web reports.jsx).
  ReportsRepository get reports => reportsOverride ?? ApiReportsRepository(api);

  /// Tests pass a fake here; the app uses the API (see [consent]).
  final ConsentRepository? consentOverride;

  /// The patient portal's Consent page (web PatientConsent.jsx).
  ConsentRepository get consent => consentOverride ?? ApiConsentRepository(api);

  /// Tests pass a fake here; the app uses the phone's picker and print
  /// dialog (see [deviceFiles]).
  final DeviceFiles? deviceFilesOverride;

  /// The file picker and print dialog (certificates, referrals, imaging).
  DeviceFiles get deviceFiles =>
      deviceFilesOverride ?? const PlatformDeviceFiles();

  /// Tests pass a fake here; the app uses the API (see [erCare]).
  final ErCareRepository? erCareOverride;

  /// ER orders, medicines and the charge slip.
  ErCareRepository get erCare => erCareOverride ?? ApiErCareRepository(api);

  /// Tests pass a fake here; the app uses the API (see [ipdBeds]).
  final IpdBedsRepository? ipdBedsOverride;

  /// Releasing an admission's bed.
  IpdBedsRepository get ipdBeds => ipdBedsOverride ?? ApiIpdBedsRepository(api);

  /// Tests pass a fake here; the app uses the API (see [chat]).
  final ChatRepository? chatOverride;

  /// The AI assistant opened from the round button on every page.
  ChatRepository get chat => chatOverride ?? ApiChatRepository(api);

  /// Tests pass a memory-only one here (see [chatMemory]).
  final ChatMemory? chatMemoryOverride;

  /// Which conversation to bring back after the app restarts.
  ChatMemory get chatMemory =>
      chatMemoryOverride ?? const SharedPreferencesChatMemory();

  /// Tests pass a fake microphone here.
  final ScribeRecorder Function()? scribeRecorderFactory;

  /// A new recorder for one scribe screen (disposed with it).
  ScribeRecorder newScribeRecorder() =>
      (scribeRecorderFactory ?? DeviceScribeRecorder.new)();
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.services;
  }

  /// Like [of] without subscribing to changes, so it may be called from
  /// `initState` (the services are built once and never replaced).
  static AppServices read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      !identical(services, oldWidget.services);
}
