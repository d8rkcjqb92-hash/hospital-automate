import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @accountFamily.
  ///
  /// In en, this message translates to:
  /// **'Family member (view only)'**
  String get accountFamily;

  /// No description provided for @accountPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get accountPatient;

  /// No description provided for @actingAs.
  ///
  /// In en, this message translates to:
  /// **'Acting as {role}'**
  String actingAs(String role);

  /// No description provided for @actionAiScribe.
  ///
  /// In en, this message translates to:
  /// **'AI scribe'**
  String get actionAiScribe;

  /// No description provided for @actionBloodStock.
  ///
  /// In en, this message translates to:
  /// **'Blood stock and requests'**
  String get actionBloodStock;

  /// No description provided for @actionCompounding.
  ///
  /// In en, this message translates to:
  /// **'Compounding'**
  String get actionCompounding;

  /// No description provided for @actionCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get actionCreateInvoice;

  /// No description provided for @actionDispenseMedicines.
  ///
  /// In en, this message translates to:
  /// **'Dispense medicines'**
  String get actionDispenseMedicines;

  /// No description provided for @actionFindPatient.
  ///
  /// In en, this message translates to:
  /// **'Find a patient'**
  String get actionFindPatient;

  /// No description provided for @actionLabResults.
  ///
  /// In en, this message translates to:
  /// **'Lab results'**
  String get actionLabResults;

  /// No description provided for @actionLabWorklist.
  ///
  /// In en, this message translates to:
  /// **'Lab worklist'**
  String get actionLabWorklist;

  /// No description provided for @actionMedicineStock.
  ///
  /// In en, this message translates to:
  /// **'Medicine stock'**
  String get actionMedicineStock;

  /// No description provided for @actionNewAppointment.
  ///
  /// In en, this message translates to:
  /// **'New appointment'**
  String get actionNewAppointment;

  /// No description provided for @actionOpenQueue.
  ///
  /// In en, this message translates to:
  /// **'Open queue'**
  String get actionOpenQueue;

  /// No description provided for @actionPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get actionPrescriptions;

  /// No description provided for @actionRegisterPatient.
  ///
  /// In en, this message translates to:
  /// **'Register patient'**
  String get actionRegisterPatient;

  /// No description provided for @actionStartConsultation.
  ///
  /// In en, this message translates to:
  /// **'Start consultation'**
  String get actionStartConsultation;

  /// No description provided for @actionVitalsNursing.
  ///
  /// In en, this message translates to:
  /// **'Vitals and nursing'**
  String get actionVitalsNursing;

  /// No description provided for @actionWardBeds.
  ///
  /// In en, this message translates to:
  /// **'Ward and beds'**
  String get actionWardBeds;

  /// No description provided for @addDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Add diagnosis'**
  String get addDiagnosis;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicine;

  /// No description provided for @addOneMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add at least one medicine.'**
  String get addOneMedicine;

  /// No description provided for @admissionAndVisits.
  ///
  /// In en, this message translates to:
  /// **'Admission and visits'**
  String get admissionAndVisits;

  /// No description provided for @admissionReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for admission'**
  String get admissionReason;

  /// No description provided for @admitAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'This patient already has an active admission here.'**
  String get admitAlreadyActive;

  /// No description provided for @admitBed.
  ///
  /// In en, this message translates to:
  /// **'Free bed'**
  String get admitBed;

  /// No description provided for @admitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm admission'**
  String get admitConfirm;

  /// No description provided for @admitIntro.
  ///
  /// In en, this message translates to:
  /// **'Admit this patient under your care. Choose a ward to see its free beds.'**
  String get admitIntro;

  /// No description provided for @admitNoBedNow.
  ///
  /// In en, this message translates to:
  /// **'No bed now (allocate later)'**
  String get admitNoBedNow;

  /// No description provided for @admitNoFreeBeds.
  ///
  /// In en, this message translates to:
  /// **'No free bed in this hospital now. You can admit and allocate a bed later.'**
  String get admitNoFreeBeds;

  /// No description provided for @admitPatient.
  ///
  /// In en, this message translates to:
  /// **'Admit patient'**
  String get admitPatient;

  /// No description provided for @admitReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for admission'**
  String get admitReason;

  /// No description provided for @admitReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the reason for admission.'**
  String get admitReasonRequired;

  /// No description provided for @admittedOn.
  ///
  /// In en, this message translates to:
  /// **'Admitted on'**
  String get admittedOn;

  /// No description provided for @admittingDoctor.
  ///
  /// In en, this message translates to:
  /// **'Admitting doctor'**
  String get admittingDoctor;

  /// No description provided for @admitWard.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get admitWard;

  /// No description provided for @ageLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageLabel;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} y'**
  String ageYears(String age);

  /// No description provided for @aiApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve and save'**
  String get aiApprove;

  /// No description provided for @aiApproveBody.
  ///
  /// In en, this message translates to:
  /// **'You confirm you have read and corrected every section. It is saved as your clinical note for this visit. No prescription is created.'**
  String get aiApproveBody;

  /// No description provided for @aiApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this draft to the medical record?'**
  String get aiApproveTitle;

  /// No description provided for @aiAudioUploaded.
  ///
  /// In en, this message translates to:
  /// **'Audio uploaded'**
  String get aiAudioUploaded;

  /// No description provided for @aiCnnBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get aiCnnBlocked;

  /// No description provided for @aiCnnBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'No validated imaging model, dataset or approved medical use case is set up, so the app makes no image predictions. Any future prediction will need review by a qualified clinician and will never be a diagnosis.'**
  String get aiCnnBlockedBody;

  /// No description provided for @aiCnnTitle.
  ///
  /// In en, this message translates to:
  /// **'Image prediction (CNN)'**
  String get aiCnnTitle;

  /// No description provided for @aiConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'The patient agrees to this consultation being recorded'**
  String get aiConsentLabel;

  /// No description provided for @aiConsentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Patient consent recorded'**
  String get aiConsentRecorded;

  /// No description provided for @aiDraftApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved and saved to the record'**
  String get aiDraftApproved;

  /// No description provided for @aiDraftFailed.
  ///
  /// In en, this message translates to:
  /// **'The last draft attempt failed. Try again or document manually.'**
  String get aiDraftFailed;

  /// No description provided for @aiDraftPending.
  ///
  /// In en, this message translates to:
  /// **'AI draft v{version}: pending your review'**
  String aiDraftPending(int version);

  /// No description provided for @aiDraftRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected: nothing was saved'**
  String get aiDraftRejected;

  /// No description provided for @aiDrafting.
  ///
  /// In en, this message translates to:
  /// **'Clinical draft'**
  String get aiDrafting;

  /// No description provided for @aiEditHint.
  ///
  /// In en, this message translates to:
  /// **'One item per line. Leave it empty if it was not discussed.'**
  String get aiEditHint;

  /// No description provided for @aiEditSection.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get aiEditSection;

  /// No description provided for @aiEngineNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured on this server'**
  String get aiEngineNotConfigured;

  /// No description provided for @aiGenerateDraft.
  ///
  /// In en, this message translates to:
  /// **'Generate draft'**
  String get aiGenerateDraft;

  /// No description provided for @aiIntro.
  ///
  /// In en, this message translates to:
  /// **'Drafts that a qualified clinician reviews before anything is saved.'**
  String get aiIntro;

  /// No description provided for @aiLangAuto.
  ///
  /// In en, this message translates to:
  /// **'Detect'**
  String get aiLangAuto;

  /// No description provided for @aiLangEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get aiLangEn;

  /// No description provided for @aiLangHi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get aiLangHi;

  /// No description provided for @aiLangHinglish.
  ///
  /// In en, this message translates to:
  /// **'Hinglish'**
  String get aiLangHinglish;

  /// No description provided for @aiMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed to record.'**
  String get aiMicDenied;

  /// No description provided for @aiMockDraftWarning.
  ///
  /// In en, this message translates to:
  /// **'This draft came from the development mock and cannot be approved into a record.'**
  String get aiMockDraftWarning;

  /// No description provided for @aiMockEngine.
  ///
  /// In en, this message translates to:
  /// **'Development mock: its text can never be approved into a record'**
  String get aiMockEngine;

  /// No description provided for @aiNoDraftYet.
  ///
  /// In en, this message translates to:
  /// **'Transcribe the audio, then generate a draft.'**
  String get aiNoDraftYet;

  /// No description provided for @aiNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No scribe sessions yet'**
  String get aiNoSessions;

  /// No description provided for @aiNoSessionsHint.
  ///
  /// In en, this message translates to:
  /// **'Open one of your consultations and choose AI scribe.'**
  String get aiNoSessionsHint;

  /// No description provided for @aiNoTranscriptYet.
  ///
  /// In en, this message translates to:
  /// **'Upload the audio, then transcribe it.'**
  String get aiNoTranscriptYet;

  /// No description provided for @aiNotConsultingDoctor.
  ///
  /// In en, this message translates to:
  /// **'Only the consulting doctor of this visit can use the scribe.'**
  String get aiNotConsultingDoctor;

  /// No description provided for @aiNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded in this consultation'**
  String get aiNotRecorded;

  /// No description provided for @aiNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing was recorded. Try again.'**
  String get aiNothingRecorded;

  /// No description provided for @aiOpenConsultations.
  ///
  /// In en, this message translates to:
  /// **'Open consultations'**
  String get aiOpenConsultations;

  /// No description provided for @aiProviderUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI service is not available. Document the consultation manually.'**
  String get aiProviderUnavailable;

  /// No description provided for @aiReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view this scribe session but not change it.'**
  String get aiReadOnly;

  /// No description provided for @aiRecordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get aiRecordAgain;

  /// No description provided for @aiRecordingNow.
  ///
  /// In en, this message translates to:
  /// **'Recording… speak normally.'**
  String get aiRecordingNow;

  /// No description provided for @aiRegenerate.
  ///
  /// In en, this message translates to:
  /// **'New draft'**
  String get aiRegenerate;

  /// No description provided for @aiReject.
  ///
  /// In en, this message translates to:
  /// **'Reject draft'**
  String get aiReject;

  /// No description provided for @aiRejectBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing from it is saved to the record.'**
  String get aiRejectBody;

  /// No description provided for @aiRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this draft?'**
  String get aiRejectTitle;

  /// No description provided for @aiSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Every AI suggestion needs review by a qualified doctor. AI never completes a consultation or writes a prescription.'**
  String get aiSafetyBody;

  /// No description provided for @aiSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'AI output is a draft, not a diagnosis'**
  String get aiSafetyTitle;

  /// No description provided for @aiSaveSection.
  ///
  /// In en, this message translates to:
  /// **'Save section'**
  String get aiSaveSection;

  /// No description provided for @aiScribeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical scribe'**
  String get aiScribeCardTitle;

  /// No description provided for @aiScribeTitle.
  ///
  /// In en, this message translates to:
  /// **'AI scribe'**
  String get aiScribeTitle;

  /// No description provided for @aiSecAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get aiSecAllergies;

  /// No description provided for @aiSecAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get aiSecAssessment;

  /// No description provided for @aiSecChiefComplaint.
  ///
  /// In en, this message translates to:
  /// **'Chief complaint'**
  String get aiSecChiefComplaint;

  /// No description provided for @aiSecExamination.
  ///
  /// In en, this message translates to:
  /// **'Examination'**
  String get aiSecExamination;

  /// No description provided for @aiSecFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get aiSecFollowUp;

  /// No description provided for @aiSecHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get aiSecHistory;

  /// No description provided for @aiSecInvestigations.
  ///
  /// In en, this message translates to:
  /// **'Investigations'**
  String get aiSecInvestigations;

  /// No description provided for @aiSecMedications.
  ///
  /// In en, this message translates to:
  /// **'Current medications'**
  String get aiSecMedications;

  /// No description provided for @aiSecPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get aiSecPlan;

  /// No description provided for @aiSecSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get aiSecSummary;

  /// No description provided for @aiSecSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get aiSecSymptoms;

  /// No description provided for @aiSecVitals.
  ///
  /// In en, this message translates to:
  /// **'Vital signs'**
  String get aiSecVitals;

  /// No description provided for @aiSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your scribe sessions'**
  String get aiSessionsTitle;

  /// No description provided for @aiSpeechToText.
  ///
  /// In en, this message translates to:
  /// **'Speech to text'**
  String get aiSpeechToText;

  /// No description provided for @aiSpokenLanguage.
  ///
  /// In en, this message translates to:
  /// **'Spoken language'**
  String get aiSpokenLanguage;

  /// No description provided for @aiStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get aiStartRecording;

  /// No description provided for @aiStepApprove.
  ///
  /// In en, this message translates to:
  /// **'4. Approve and save'**
  String get aiStepApprove;

  /// No description provided for @aiStepDraft.
  ///
  /// In en, this message translates to:
  /// **'3. Review and edit the draft'**
  String get aiStepDraft;

  /// No description provided for @aiStepRecord.
  ///
  /// In en, this message translates to:
  /// **'1. Record the consultation'**
  String get aiStepRecord;

  /// No description provided for @aiStepTranscript.
  ///
  /// In en, this message translates to:
  /// **'2. Review the transcript'**
  String get aiStepTranscript;

  /// No description provided for @aiStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop and upload'**
  String get aiStopRecording;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI assist'**
  String get aiTitle;

  /// No description provided for @aiTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get aiTranscribe;

  /// No description provided for @aiTranscriptFailed.
  ///
  /// In en, this message translates to:
  /// **'Transcription failed. Try again or document manually.'**
  String get aiTranscriptFailed;

  /// No description provided for @aiWorking.
  ///
  /// In en, this message translates to:
  /// **'Working on it… this can take up to a minute. You can leave this page; the result is saved.'**
  String get aiWorking;

  /// No description provided for @allergiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get allergiesTitle;

  /// No description provided for @allergyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add allergy'**
  String get allergyAdd;

  /// No description provided for @allergyCategory.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get allergyCategory;

  /// No description provided for @allergyCategoryDrug.
  ///
  /// In en, this message translates to:
  /// **'Drug'**
  String get allergyCategoryDrug;

  /// No description provided for @allergyCategoryEnvironmental.
  ///
  /// In en, this message translates to:
  /// **'Environmental'**
  String get allergyCategoryEnvironmental;

  /// No description provided for @allergyCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get allergyCategoryFood;

  /// No description provided for @allergyCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get allergyCategoryOther;

  /// No description provided for @allergyMarkNone.
  ///
  /// In en, this message translates to:
  /// **'Record: no known allergies'**
  String get allergyMarkNone;

  /// No description provided for @allergyMarkUnknown.
  ///
  /// In en, this message translates to:
  /// **'Record: not known'**
  String get allergyMarkUnknown;

  /// No description provided for @allergyName.
  ///
  /// In en, this message translates to:
  /// **'Allergic to (medicine, food…)'**
  String get allergyName;

  /// No description provided for @allergyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter what the patient is allergic to.'**
  String get allergyNameRequired;

  /// No description provided for @allergyNoneBlocked.
  ///
  /// In en, this message translates to:
  /// **'An allergy is on record, so no known allergies cannot be recorded.'**
  String get allergyNoneBlocked;

  /// No description provided for @allergyReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get allergyReaction;

  /// No description provided for @allergySeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get allergySeverity;

  /// No description provided for @allergyStatusNone.
  ///
  /// In en, this message translates to:
  /// **'No known allergies'**
  String get allergyStatusNone;

  /// No description provided for @allergyStatusRecorded.
  ///
  /// In en, this message translates to:
  /// **'Has allergies'**
  String get allergyStatusRecorded;

  /// No description provided for @allergyStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known (not asked yet)'**
  String get allergyStatusUnknown;

  /// No description provided for @alreadyDispensed.
  ///
  /// In en, this message translates to:
  /// **'This prescription has already been dispensed.'**
  String get alreadyDispensed;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get amountPaid;

  /// No description provided for @anotherDoctorsVisit.
  ///
  /// In en, this message translates to:
  /// **'This is another doctor\'s visit. You can read it but not add to it.'**
  String get anotherDoctorsVisit;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'HMS'**
  String get appName;

  /// No description provided for @appSettingsIntro.
  ///
  /// In en, this message translates to:
  /// **'Settings for this device.'**
  String get appSettingsIntro;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital Management'**
  String get appSubtitle;

  /// No description provided for @appointmentChangesAtHospital.
  ///
  /// In en, this message translates to:
  /// **'To cancel or change an appointment, please contact the hospital reception.'**
  String get appointmentChangesAtHospital;

  /// No description provided for @appointmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Appointment details'**
  String get appointmentDetails;

  /// No description provided for @appointmentId.
  ///
  /// In en, this message translates to:
  /// **'Appointment ID'**
  String get appointmentId;

  /// No description provided for @appointmentStatus.
  ///
  /// In en, this message translates to:
  /// **'Appointment status'**
  String get appointmentStatus;

  /// No description provided for @appointmentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Your bookings at the selected hospital.'**
  String get appointmentsIntro;

  /// No description provided for @assignedForShift.
  ///
  /// In en, this message translates to:
  /// **'Assigned to you · {shift}'**
  String assignedForShift(String shift);

  /// No description provided for @assignedToMe.
  ///
  /// In en, this message translates to:
  /// **'Assigned to me'**
  String get assignedToMe;

  /// No description provided for @atLeast8Characters.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get atLeast8Characters;

  /// No description provided for @atMost.
  ///
  /// In en, this message translates to:
  /// **'At most {count}'**
  String atMost(int count);

  /// No description provided for @attentionBilling.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invoice awaiting payment} other{{count} invoices awaiting payment}}'**
  String attentionBilling(int count);

  /// No description provided for @attentionEmergency.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active emergency case} other{{count} active emergency cases}}'**
  String attentionEmergency(int count);

  /// No description provided for @attentionLabPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lab test pending} other{{count} lab tests pending}}'**
  String attentionLabPending(int count);

  /// No description provided for @attentionQueue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 patient waiting in the queue} other{{count} patients waiting in the queue}}'**
  String attentionQueue(int count);

  /// No description provided for @attentionUrgentLab.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 urgent lab test} other{{count} urgent lab tests}}'**
  String attentionUrgentLab(int count);

  /// No description provided for @authAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Contact your hospital administrator.'**
  String get authAccountDisabled;

  /// No description provided for @authChallengeExpired.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in step expired. Enter your password again.'**
  String get authChallengeExpired;

  /// No description provided for @authDobRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your date of birth.'**
  String get authDobRequired;

  /// No description provided for @authHospitalRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the hospital you want to register at.'**
  String get authHospitalRequired;

  /// No description provided for @authRegistrationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not create an account with these details. If you already have an account, sign in or reset your password.'**
  String get authRegistrationUnavailable;

  /// No description provided for @authEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. Send an email OTP to verify it.'**
  String get authEmailNotVerified;

  /// No description provided for @authEmailSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The verification email could not be sent. Try again later.'**
  String get authEmailSendFailed;

  /// No description provided for @authFamilyNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This family access is not available for your mobile number.'**
  String get authFamilyNotAvailable;

  /// No description provided for @authFamilyTicketExpired.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Request a new code.'**
  String get authFamilyTicketExpired;

  /// No description provided for @authFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email and password.'**
  String get authFieldsRequired;

  /// No description provided for @authGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Try again, or use another sign-in method.'**
  String get authGoogleFailed;

  /// No description provided for @authGoogleNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not set up for this app yet. Use another sign-in method.'**
  String get authGoogleNotSetUp;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The username, email or password is not correct.'**
  String get authInvalidCredentials;

  /// No description provided for @authInvalidDob.
  ///
  /// In en, this message translates to:
  /// **'The date of birth is not valid.'**
  String get authInvalidDob;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authInvalidEmail;

  /// No description provided for @authInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'The code is not correct.'**
  String get authInvalidOtp;

  /// No description provided for @authInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number.'**
  String get authInvalidPhone;

  /// No description provided for @authLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many failed sign-in attempts. Try again in 15 minutes or reset your password.'**
  String get authLockedOut;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get authNameRequired;

  /// No description provided for @authNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This sign-in is not allowed for this account.'**
  String get authNotAllowed;

  /// No description provided for @authNotStaff.
  ///
  /// In en, this message translates to:
  /// **'This account is not an active staff account. Patients sign in on the patient portal.'**
  String get authNotStaff;

  /// No description provided for @authOtpCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait a minute before asking for another code.'**
  String get authOtpCooldown;

  /// No description provided for @authOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Ask for a new one.'**
  String get authOtpExpired;

  /// No description provided for @authOtpLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Sign in again in 15 minutes.'**
  String get authOtpLocked;

  /// No description provided for @authOtpRequiredUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server requires an SMS code, but SMS is not set up. Contact your hospital administrator.'**
  String get authOtpRequiredUnavailable;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Password and confirm password do not match.'**
  String get authPasswordMismatch;

  /// No description provided for @authPasswordRejected.
  ///
  /// In en, this message translates to:
  /// **'This password was not accepted. Choose a longer, less common password.'**
  String get authPasswordRejected;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authResetCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is not correct or has expired.'**
  String get authResetCodeInvalid;

  /// No description provided for @authResetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset is not set up on this server. Contact your hospital administrator.'**
  String get authResetUnavailable;

  /// No description provided for @authSmsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'SMS codes are not set up on this server. Use another sign-in method or contact the hospital.'**
  String get authSmsUnavailable;

  /// No description provided for @authStaffInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts are created by your hospital. Ask its administrator for an invitation.'**
  String get authStaffInviteOnly;

  /// No description provided for @authStaffUseStaffLogin.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts sign in on the staff portal.'**
  String get authStaffUseStaffLogin;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get authTooManyRequests;

  /// No description provided for @authUnsupportedAccount.
  ///
  /// In en, this message translates to:
  /// **'This account cannot use the mobile app. Use the web app.'**
  String get authUnsupportedAccount;

  /// No description provided for @authorNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Author not recorded'**
  String get authorNotRecorded;

  /// No description provided for @availabilityDone.
  ///
  /// In en, this message translates to:
  /// **'Fully issued'**
  String get availabilityDone;

  /// No description provided for @availabilityInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get availabilityInStock;

  /// No description provided for @availabilityNone.
  ///
  /// In en, this message translates to:
  /// **'Not in stock'**
  String get availabilityNone;

  /// No description provided for @availabilityShort.
  ///
  /// In en, this message translates to:
  /// **'Not enough stock'**
  String get availabilityShort;

  /// No description provided for @availabilitySplit.
  ///
  /// In en, this message translates to:
  /// **'Needs several batches'**
  String get availabilitySplit;

  /// No description provided for @awaitingBed.
  ///
  /// In en, this message translates to:
  /// **'Awaiting bed'**
  String get awaitingBed;

  /// No description provided for @awaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get awaitingVerification;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToEmailLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to email login'**
  String get backToEmailLogin;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @backend.
  ///
  /// In en, this message translates to:
  /// **'Backend'**
  String get backend;

  /// No description provided for @balanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get balanceDue;

  /// No description provided for @batch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batch;

  /// No description provided for @batchCode.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String batchCode(String batch);

  /// No description provided for @bedAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get bedAvailable;

  /// No description provided for @bedCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get bedCleaning;

  /// No description provided for @bedMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get bedMaintenance;

  /// No description provided for @bedNumber.
  ///
  /// In en, this message translates to:
  /// **'Bed {bed}'**
  String bedNumber(String bed);

  /// No description provided for @bedOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get bedOccupied;

  /// No description provided for @bedReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get bedReserved;

  /// No description provided for @bedsOccupiedOf.
  ///
  /// In en, this message translates to:
  /// **'{occupied} occupied of {total}'**
  String bedsOccupiedOf(String occupied, String total);

  /// No description provided for @billDate.
  ///
  /// In en, this message translates to:
  /// **'Bill date'**
  String get billDate;

  /// No description provided for @billTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get billTotal;

  /// No description provided for @billingAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get billingAmount;

  /// No description provided for @billingAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount in rupees, like 500 or 499.50.'**
  String get billingAmountInvalid;

  /// No description provided for @billingAmountRefused.
  ///
  /// In en, this message translates to:
  /// **'The hospital system did not accept this amount. Check the balance and try again.'**
  String get billingAmountRefused;

  /// No description provided for @billingAmountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'The amount is more than the balance due ({limit}).'**
  String billingAmountTooHigh(String limit);

  /// No description provided for @billingAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get billingAnyDate;

  /// No description provided for @billingBackToDesk.
  ///
  /// In en, this message translates to:
  /// **'Back to billing'**
  String get billingBackToDesk;

  /// No description provided for @billingBackToInvoice.
  ///
  /// In en, this message translates to:
  /// **'Back to invoice'**
  String get billingBackToInvoice;

  /// No description provided for @billingChargeConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get billingChargeConsultation;

  /// No description provided for @billingChargeLaboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory'**
  String get billingChargeLaboratory;

  /// No description provided for @billingChargeOther.
  ///
  /// In en, this message translates to:
  /// **'Other charge'**
  String get billingChargeOther;

  /// No description provided for @billingChargePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get billingChargePharmacy;

  /// No description provided for @billingChoosePatient.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient by searching their name, phone or UHID.'**
  String get billingChoosePatient;

  /// No description provided for @billingClearDates.
  ///
  /// In en, this message translates to:
  /// **'Clear dates'**
  String get billingClearDates;

  /// No description provided for @billingConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Record {amount} received by {method} for invoice {invoice} ({patient})? This records money already received at the desk; it does not charge anyone.'**
  String billingConfirmPayment(
    String amount,
    String method,
    String invoice,
    String patient,
  );

  /// No description provided for @billingConfirmPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Record this payment?'**
  String get billingConfirmPaymentTitle;

  /// No description provided for @billingConfirmRefund.
  ///
  /// In en, this message translates to:
  /// **'Record a refund of {amount} by {method} on invoice {invoice}? A refund cannot be edited or deleted later.'**
  String billingConfirmRefund(String amount, String method, String invoice);

  /// No description provided for @billingConfirmRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Record this refund?'**
  String get billingConfirmRefundTitle;

  /// No description provided for @billingCountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Billing figures could not be loaded'**
  String get billingCountsUnavailable;

  /// No description provided for @billingCreateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get billingCreateInvoice;

  /// No description provided for @billingCreateNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Your role at this hospital cannot create invoices.'**
  String get billingCreateNotAllowed;

  /// No description provided for @billingDeskIntro.
  ///
  /// In en, this message translates to:
  /// **'Invoices and payments of the selected hospital. Totals and balances come from the hospital system.'**
  String get billingDeskIntro;

  /// No description provided for @billingDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get billingDiscount;

  /// No description provided for @billingDiscountHint.
  ///
  /// In en, this message translates to:
  /// **'Taken off before GST, as the hospital system calculates it.'**
  String get billingDiscountHint;

  /// No description provided for @billingDiscountRefused.
  ///
  /// In en, this message translates to:
  /// **'The discount cannot be negative or more than the bill before tax.'**
  String get billingDiscountRefused;

  /// No description provided for @billingDue.
  ///
  /// In en, this message translates to:
  /// **'Due {amount}'**
  String billingDue(String amount);

  /// No description provided for @billingFromPharmacy.
  ///
  /// In en, this message translates to:
  /// **'from pharmacy'**
  String get billingFromPharmacy;

  /// No description provided for @billingGstPercent.
  ///
  /// In en, this message translates to:
  /// **'GST %'**
  String get billingGstPercent;

  /// No description provided for @billingGstRate.
  ///
  /// In en, this message translates to:
  /// **'GST {rate}%'**
  String billingGstRate(String rate);

  /// No description provided for @billingInvoiceClosed.
  ///
  /// In en, this message translates to:
  /// **'This invoice is cancelled or closed, so no money can be recorded on it.'**
  String get billingInvoiceClosed;

  /// No description provided for @billingInvoiceMaybeCreated.
  ///
  /// In en, this message translates to:
  /// **'No answer came from the hospital system, so the invoice may have been created. Check the invoice list before creating it again.'**
  String get billingInvoiceMaybeCreated;

  /// No description provided for @billingInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get billingInvoiceTitle;

  /// No description provided for @billingInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get billingInvoices;

  /// No description provided for @billingItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get billingItems;

  /// No description provided for @billingKeyReused.
  ///
  /// In en, this message translates to:
  /// **'This request was already used for another record. Go back to the invoice and start again.'**
  String get billingKeyReused;

  /// No description provided for @billingLatestRecords.
  ///
  /// In en, this message translates to:
  /// **'Latest {count} records'**
  String billingLatestRecords(int count);

  /// No description provided for @billingLineDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get billingLineDescription;

  /// No description provided for @billingLineDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the charge.'**
  String get billingLineDescriptionRequired;

  /// No description provided for @billingLineNumber.
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String billingLineNumber(int number);

  /// No description provided for @billingNetOfRefunds.
  ///
  /// In en, this message translates to:
  /// **'After refunds'**
  String get billingNetOfRefunds;

  /// No description provided for @billingNewInvoice.
  ///
  /// In en, this message translates to:
  /// **'New invoice'**
  String get billingNewInvoice;

  /// No description provided for @billingNewInvoiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient and add the charges. The hospital system works out tax, the total and the invoice number.'**
  String get billingNewInvoiceIntro;

  /// No description provided for @billingNoGateway.
  ///
  /// In en, this message translates to:
  /// **'Payments are recorded at the desk'**
  String get billingNoGateway;

  /// No description provided for @billingNoGatewayBody.
  ///
  /// In en, this message translates to:
  /// **'There is no online payment gateway. Record cash, UPI, card or bank transfer only after the money has been received. Nothing here is pending or failed: every record is a confirmed receipt.'**
  String get billingNoGatewayBody;

  /// No description provided for @billingNoInvoicesMatch.
  ///
  /// In en, this message translates to:
  /// **'No invoices match these filters'**
  String get billingNoInvoicesMatch;

  /// No description provided for @billingNoItems.
  ///
  /// In en, this message translates to:
  /// **'This invoice has no items.'**
  String get billingNoItems;

  /// No description provided for @billingOpenInvoiceList.
  ///
  /// In en, this message translates to:
  /// **'Open invoice list'**
  String get billingOpenInvoiceList;

  /// No description provided for @billingPatientSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search patient by name, phone or UHID'**
  String get billingPatientSearchHint;

  /// No description provided for @billingPaymentIntro.
  ///
  /// In en, this message translates to:
  /// **'Money received at the desk against this invoice.'**
  String get billingPaymentIntro;

  /// No description provided for @billingPaymentKind.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get billingPaymentKind;

  /// No description provided for @billingPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get billingPaymentMethod;

  /// No description provided for @billingPaymentNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'A payment cannot be recorded on this invoice by your role.'**
  String get billingPaymentNotAllowed;

  /// No description provided for @billingPaymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded by the hospital system'**
  String get billingPaymentRecorded;

  /// No description provided for @billingPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get billingPayments;

  /// No description provided for @billingPaymentsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payments recorded'**
  String get billingPaymentsRecorded;

  /// No description provided for @billingPharmacyAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Medicines sold by the pharmacy are billed automatically, so they are not added here.'**
  String get billingPharmacyAutomatic;

  /// No description provided for @billingPrintOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Printed bills and PDFs are made from the web app; the hospital system has no invoice PDF for the phone.'**
  String get billingPrintOnWeb;

  /// No description provided for @billingQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be a whole number of at least 1.'**
  String get billingQuantityInvalid;

  /// No description provided for @billingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt number'**
  String get billingReceipt;

  /// No description provided for @billingRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get billingRecordPayment;

  /// No description provided for @billingRecordRefund.
  ///
  /// In en, this message translates to:
  /// **'Record refund'**
  String get billingRecordRefund;

  /// No description provided for @billingReference.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference'**
  String get billingReference;

  /// No description provided for @billingReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'UPI transaction ID, card slip or transfer number. Never a card number, CVV or PIN.'**
  String get billingReferenceHint;

  /// No description provided for @billingRefundIntro.
  ///
  /// In en, this message translates to:
  /// **'Money paid back to the patient on this invoice.'**
  String get billingRefundIntro;

  /// No description provided for @billingRefundNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'A refund cannot be recorded on this invoice by your role.'**
  String get billingRefundNotAllowed;

  /// No description provided for @billingRefundReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for the refund'**
  String get billingRefundReason;

  /// No description provided for @billingRefundReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the reason for the refund.'**
  String get billingRefundReasonRequired;

  /// No description provided for @billingRefundRecorded.
  ///
  /// In en, this message translates to:
  /// **'Refund recorded by the hospital system'**
  String get billingRefundRecorded;

  /// No description provided for @billingRefundTooHigh.
  ///
  /// In en, this message translates to:
  /// **'A refund cannot be more than the amount received ({limit}).'**
  String billingRefundTooHigh(String limit);

  /// No description provided for @billingRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get billingRefunds;

  /// No description provided for @billingRefused.
  ///
  /// In en, this message translates to:
  /// **'The hospital system did not accept this. Refresh and try again.'**
  String get billingRefused;

  /// No description provided for @billingRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get billingRemoveLine;

  /// No description provided for @billingSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search invoice number, patient or UHID'**
  String get billingSearchHint;

  /// No description provided for @billingServerTotals.
  ///
  /// In en, this message translates to:
  /// **'Tax, the total and the invoice number are calculated by the hospital system when you create the invoice.'**
  String get billingServerTotals;

  /// No description provided for @billingSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get billingSubtotal;

  /// No description provided for @billingTax.
  ///
  /// In en, this message translates to:
  /// **'Tax (GST)'**
  String get billingTax;

  /// No description provided for @billingTaxRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'GST must be between 0 and 100 percent.'**
  String get billingTaxRateInvalid;

  /// No description provided for @billingTotalInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get billingTotalInvoices;

  /// No description provided for @billingUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get billingUnitPrice;

  /// No description provided for @billsIntro.
  ///
  /// In en, this message translates to:
  /// **'Invoices and the payments recorded against them.'**
  String get billsIntro;

  /// No description provided for @billsWithBalance.
  ///
  /// In en, this message translates to:
  /// **'Bills with balance due'**
  String get billsWithBalance;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmi;

  /// No description provided for @bmiByServer.
  ///
  /// In en, this message translates to:
  /// **'BMI is calculated by the hospital system from weight (kg) and height (cm): kg ÷ m².'**
  String get bmiByServer;

  /// No description provided for @bookAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get bookAppointment;

  /// No description provided for @bookAppointmentIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a doctor, a date and a free time.'**
  String get bookAppointmentIntro;

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked'**
  String get bookingConfirmed;

  /// No description provided for @bookingConfirmedBody.
  ///
  /// In en, this message translates to:
  /// **'The hospital has recorded your booking. Please arrive a little before your time.'**
  String get bookingConfirmedBody;

  /// No description provided for @bookingDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'This date cannot be booked. Choose a date within the booking window.'**
  String get bookingDateInvalid;

  /// No description provided for @bookingDoctorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This doctor is not taking online bookings. Choose another doctor.'**
  String get bookingDoctorUnavailable;

  /// No description provided for @bookingLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You already have the most upcoming appointments allowed. Attend or cancel one at the hospital first.'**
  String get bookingLimitReached;

  /// No description provided for @bookingNoHospital.
  ///
  /// In en, this message translates to:
  /// **'You are not registered at any hospital yet. Please register at the reception first.'**
  String get bookingNoHospital;

  /// No description provided for @bookingRejected.
  ///
  /// In en, this message translates to:
  /// **'The hospital could not accept this booking. Check the details and try again.'**
  String get bookingRejected;

  /// No description provided for @bookingSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'This time was just booked by someone else. Please choose another time.'**
  String get bookingSlotTaken;

  /// No description provided for @bookingSlotUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This time is no longer available. Please choose another time.'**
  String get bookingSlotUnavailable;

  /// No description provided for @bpNeedsBoth.
  ///
  /// In en, this message translates to:
  /// **'Enter both systolic and diastolic blood pressure, or neither.'**
  String get bpNeedsBoth;

  /// No description provided for @calledPatients.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get calledPatients;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @careTasks.
  ///
  /// In en, this message translates to:
  /// **'Care tasks'**
  String get careTasks;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @chargedOnBill.
  ///
  /// In en, this message translates to:
  /// **'Charged on bill {invoice} ({total}).'**
  String chargedOnBill(String invoice, String total);

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @checkAndSavePrescription.
  ///
  /// In en, this message translates to:
  /// **'Check safety and save prescription'**
  String get checkAndSavePrescription;

  /// No description provided for @checkDispenseLines.
  ///
  /// In en, this message translates to:
  /// **'Check these lines before dispensing'**
  String get checkDispenseLines;

  /// No description provided for @checkPatientBeforeDose.
  ///
  /// In en, this message translates to:
  /// **'Check the patient\'s name and ID, the medicine, dose and route against the patient before you confirm.'**
  String get checkPatientBeforeDose;

  /// No description provided for @checkTheseFields.
  ///
  /// In en, this message translates to:
  /// **'Please check: {fields}'**
  String checkTheseFields(String fields);

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @checkingConnection.
  ///
  /// In en, this message translates to:
  /// **'Checking connection…'**
  String get checkingConnection;

  /// No description provided for @chooseDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Choose date of birth'**
  String get chooseDateOfBirth;

  /// No description provided for @chooseDoctorFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a doctor to see free times.'**
  String get chooseDoctorFirst;

  /// No description provided for @clinicalHistory.
  ///
  /// In en, this message translates to:
  /// **'Clinical history'**
  String get clinicalHistory;

  /// No description provided for @clinicalNotes.
  ///
  /// In en, this message translates to:
  /// **'Clinical notes'**
  String get clinicalNotes;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @closeNavigation.
  ///
  /// In en, this message translates to:
  /// **'Close navigation'**
  String get closeNavigation;

  /// No description provided for @codeFromSms.
  ///
  /// In en, this message translates to:
  /// **'Code from SMS'**
  String get codeFromSms;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get codeResent;

  /// No description provided for @codeSentToMobile.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to your mobile ({maskedPhone}).'**
  String codeSentToMobile(String maskedPhone);

  /// No description provided for @collapseSidebar.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get collapseSidebar;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @completeConsultation.
  ///
  /// In en, this message translates to:
  /// **'Complete consultation'**
  String get completeConsultation;

  /// No description provided for @completeConsultationBody.
  ///
  /// In en, this message translates to:
  /// **'The visit will be marked Completed. Records already saved stay as they are.'**
  String get completeConsultationBody;

  /// No description provided for @completeConsultationTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete this consultation?'**
  String get completeConsultationTitle;

  /// No description provided for @completeTask.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeTask;

  /// No description provided for @completeTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this task complete?'**
  String get completeTaskTitle;

  /// No description provided for @completedToday.
  ///
  /// In en, this message translates to:
  /// **'Completed today'**
  String get completedToday;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @confirmDispenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Dispense these medicines?'**
  String get confirmDispenseTitle;

  /// No description provided for @confirmGiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Record this dose as given?'**
  String get confirmGiveTitle;

  /// No description provided for @confirmHoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold this dose?'**
  String get confirmHoldTitle;

  /// No description provided for @confirmMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'Record this dose as missed?'**
  String get confirmMissedTitle;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @confirmRefuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Record that the patient refused this dose?'**
  String get confirmRefuseTitle;

  /// No description provided for @consultationIntro.
  ///
  /// In en, this message translates to:
  /// **'Your visits. Open one to record vitals, notes, diagnoses, prescriptions and lab orders.'**
  String get consultationIntro;

  /// No description provided for @consultationQueueHint.
  ///
  /// In en, this message translates to:
  /// **'Queue tokens are moved on the Queue page.'**
  String get consultationQueueHint;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @continueSaving.
  ///
  /// In en, this message translates to:
  /// **'Continue and save'**
  String get continueSaving;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @countPending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String countPending(String count);

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @currentPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Current prescriptions'**
  String get currentPrescriptions;

  /// No description provided for @dashboardLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Dashboard figures could not be loaded'**
  String get dashboardLoadFailed;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @departmentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Work in each department opens after the right staff member signs in.'**
  String get departmentsIntro;

  /// No description provided for @deptAppointmentsText.
  ///
  /// In en, this message translates to:
  /// **'Bookings and the daily schedule.'**
  String get deptAppointmentsText;

  /// No description provided for @deptBillingText.
  ///
  /// In en, this message translates to:
  /// **'Invoices and payments.'**
  String get deptBillingText;

  /// No description provided for @deptBloodBank.
  ///
  /// In en, this message translates to:
  /// **'Blood bank'**
  String get deptBloodBank;

  /// No description provided for @deptBloodBankText.
  ///
  /// In en, this message translates to:
  /// **'Blood stock and requests.'**
  String get deptBloodBankText;

  /// No description provided for @deptConsultationText.
  ///
  /// In en, this message translates to:
  /// **'Doctors\' clinical work.'**
  String get deptConsultationText;

  /// No description provided for @deptDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get deptDescription;

  /// No description provided for @deptEmergencyText.
  ///
  /// In en, this message translates to:
  /// **'Triage and emergency care.'**
  String get deptEmergencyText;

  /// No description provided for @deptHead.
  ///
  /// In en, this message translates to:
  /// **'Head of department'**
  String get deptHead;

  /// No description provided for @deptIntro.
  ///
  /// In en, this message translates to:
  /// **'Departments of this hospital.'**
  String get deptIntro;

  /// No description provided for @deptInventoryText.
  ///
  /// In en, this message translates to:
  /// **'Store, suppliers and purchase orders.'**
  String get deptInventoryText;

  /// No description provided for @deptLaboratoryText.
  ///
  /// In en, this message translates to:
  /// **'Samples, results and reports.'**
  String get deptLaboratoryText;

  /// No description provided for @deptNone.
  ///
  /// In en, this message translates to:
  /// **'No departments set up yet.'**
  String get deptNone;

  /// No description provided for @deptNursing.
  ///
  /// In en, this message translates to:
  /// **'Nursing'**
  String get deptNursing;

  /// No description provided for @deptNursingText.
  ///
  /// In en, this message translates to:
  /// **'Vitals, nursing notes and medication rounds.'**
  String get deptNursingText;

  /// No description provided for @deptPatientsText.
  ///
  /// In en, this message translates to:
  /// **'Registration and patient records.'**
  String get deptPatientsText;

  /// No description provided for @deptPharmacyText.
  ///
  /// In en, this message translates to:
  /// **'Dispensing and medicine stock.'**
  String get deptPharmacyText;

  /// No description provided for @deptQueue.
  ///
  /// In en, this message translates to:
  /// **'OPD queue'**
  String get deptQueue;

  /// No description provided for @deptQueueText.
  ///
  /// In en, this message translates to:
  /// **'Tokens and consultation flow.'**
  String get deptQueueText;

  /// No description provided for @deptReportsText.
  ///
  /// In en, this message translates to:
  /// **'Hospital statistics.'**
  String get deptReportsText;

  /// No description provided for @deptWards.
  ///
  /// In en, this message translates to:
  /// **'Wards and beds'**
  String get deptWards;

  /// No description provided for @deptWardsText.
  ///
  /// In en, this message translates to:
  /// **'Admissions, beds and discharge.'**
  String get deptWardsText;

  /// No description provided for @diagnoses.
  ///
  /// In en, this message translates to:
  /// **'Diagnoses'**
  String get diagnoses;

  /// No description provided for @diagnosisName.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get diagnosisName;

  /// No description provided for @diagnosisNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the diagnosis.'**
  String get diagnosisNameRequired;

  /// No description provided for @diagnosisType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get diagnosisType;

  /// No description provided for @dischargeCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition at discharge'**
  String get dischargeCondition;

  /// No description provided for @dischargeFinalDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Final diagnosis'**
  String get dischargeFinalDiagnosis;

  /// No description provided for @dischargeFinalize.
  ///
  /// In en, this message translates to:
  /// **'Finalise summary'**
  String get dischargeFinalize;

  /// No description provided for @dischargeFinalizeBody.
  ///
  /// In en, this message translates to:
  /// **'After this the summary cannot be changed, and the patient sees it in their history.'**
  String get dischargeFinalizeBody;

  /// No description provided for @dischargeFinalizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Finalise the discharge summary?'**
  String get dischargeFinalizeTitle;

  /// No description provided for @dischargeFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up instructions'**
  String get dischargeFollowUp;

  /// No description provided for @dischargeMedications.
  ///
  /// In en, this message translates to:
  /// **'Discharge medications'**
  String get dischargeMedications;

  /// No description provided for @dischargeNotes.
  ///
  /// In en, this message translates to:
  /// **'Hospital course and other notes'**
  String get dischargeNotes;

  /// No description provided for @dischargePlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Discharge plan'**
  String get dischargePlanTitle;

  /// No description provided for @dischargeSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved by the hospital system.'**
  String get dischargeSaved;

  /// No description provided for @dischargeSavePlan.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get dischargeSavePlan;

  /// No description provided for @dischargeSaveSummary.
  ///
  /// In en, this message translates to:
  /// **'Save summary draft'**
  String get dischargeSaveSummary;

  /// No description provided for @dischargeSummaryFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalised by a doctor. It can no longer be changed.'**
  String get dischargeSummaryFinalized;

  /// No description provided for @dischargeSummaryRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the final diagnosis and the condition at discharge.'**
  String get dischargeSummaryRequired;

  /// No description provided for @dischargeSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Write the discharge summary'**
  String get dischargeSummaryTitle;

  /// No description provided for @dispense.
  ///
  /// In en, this message translates to:
  /// **'Dispense'**
  String get dispense;

  /// No description provided for @dispenseNoBatch.
  ///
  /// In en, this message translates to:
  /// **'{medicine}: choose a stock batch'**
  String dispenseNoBatch(String medicine);

  /// No description provided for @dispenseNoReason.
  ///
  /// In en, this message translates to:
  /// **'{medicine}: give the reason for the substitute'**
  String dispenseNoReason(String medicine);

  /// No description provided for @dispenseNothingChosen.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity for at least one medicine.'**
  String get dispenseNothingChosen;

  /// No description provided for @dispenseOutcomeUnknown.
  ///
  /// In en, this message translates to:
  /// **'The hospital system could not be reached, so it is not known whether the medicines were issued. The prescription has been reloaded: check the dispensing history before trying again.'**
  String get dispenseOutcomeUnknown;

  /// No description provided for @dispenseRefused.
  ///
  /// In en, this message translates to:
  /// **'The hospital system refused this dispense (stock, quantity, expiry or substitute check). Nothing was issued; the stock has been reloaded.'**
  String get dispenseRefused;

  /// No description provided for @dispenseTooMany.
  ///
  /// In en, this message translates to:
  /// **'{medicine}: at most {count} can still be issued'**
  String dispenseTooMany(String medicine, int count);

  /// No description provided for @dispensedInFull.
  ///
  /// In en, this message translates to:
  /// **'Dispensed in full. Stock was updated by the hospital system.'**
  String get dispensedInFull;

  /// No description provided for @dispensedInPart.
  ///
  /// In en, this message translates to:
  /// **'Part of the prescription was dispensed; the rest can be given later.'**
  String get dispensedInPart;

  /// No description provided for @dispensingHistory.
  ///
  /// In en, this message translates to:
  /// **'Dispensing history'**
  String get dispensingHistory;

  /// No description provided for @doctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctor;

  /// No description provided for @doctorAppointmentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Bookings with you at the selected hospital.'**
  String get doctorAppointmentsIntro;

  /// No description provided for @doctorLabIntro.
  ///
  /// In en, this message translates to:
  /// **'Lab tests of patients in your care. Values appear once the laboratory releases them.'**
  String get doctorLabIntro;

  /// No description provided for @doctorPatientsIntro.
  ///
  /// In en, this message translates to:
  /// **'Find a patient in your care by name, mobile number or UHID.'**
  String get doctorPatientsIntro;

  /// No description provided for @doctorPrescriptionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions of patients in your care.'**
  String get doctorPrescriptionsIntro;

  /// No description provided for @doctorProfileMissing.
  ///
  /// In en, this message translates to:
  /// **'No doctor profile is linked to your account at this hospital. Ask the hospital Admin.'**
  String get doctorProfileMissing;

  /// No description provided for @doctorQueueIntro.
  ///
  /// In en, this message translates to:
  /// **'Today\'s patients for you. This page checks again every 30 seconds while it is open.'**
  String get doctorQueueIntro;

  /// No description provided for @documentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Documents the hospital has shared with you.'**
  String get documentsIntro;

  /// No description provided for @documentsViewOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Opening files in the app is not available yet. Use the patient portal on the web to open them.'**
  String get documentsViewOnWeb;

  /// No description provided for @dosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get dosage;

  /// No description provided for @doseDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get doseDue;

  /// No description provided for @doseDueAt.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String doseDueAt(String time);

  /// No description provided for @doseExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded by doctor'**
  String get doseExcluded;

  /// No description provided for @doseGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get doseGiven;

  /// No description provided for @doseHeld.
  ///
  /// In en, this message translates to:
  /// **'Held'**
  String get doseHeld;

  /// No description provided for @doseMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get doseMissed;

  /// No description provided for @doseNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'This dose was not recorded: it was already recorded (perhaps by another nurse) or the doctor\'s order is no longer in force. The list has been refreshed.'**
  String get doseNotRecorded;

  /// No description provided for @doseOutcomeUnknown.
  ///
  /// In en, this message translates to:
  /// **'The hospital system could not be reached, so it is not known whether the dose was recorded. The list has been refreshed: check it before trying again.'**
  String get doseOutcomeUnknown;

  /// No description provided for @doseOverdueAt.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {time}'**
  String doseOverdueAt(String time);

  /// No description provided for @doseRecorded.
  ///
  /// In en, this message translates to:
  /// **'{medicine}: {status} at {time}, confirmed by the hospital system.'**
  String doseRecorded(String medicine, String status, String time);

  /// No description provided for @doseRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get doseRefused;

  /// No description provided for @doseVomited.
  ///
  /// In en, this message translates to:
  /// **'Vomited'**
  String get doseVomited;

  /// No description provided for @dosesDue.
  ///
  /// In en, this message translates to:
  /// **'Doses due'**
  String get dosesDue;

  /// No description provided for @dosesOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dosesOverdue;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @drugSchedule.
  ///
  /// In en, this message translates to:
  /// **'Drug schedule'**
  String get drugSchedule;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailCodeNotSent.
  ///
  /// In en, this message translates to:
  /// **'The verification email could not be sent. Ask the hospital to check its email settings.'**
  String get emailCodeNotSent;

  /// No description provided for @emailCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If this email has a patient account, a verification code was sent to it.'**
  String get emailCodeSent;

  /// No description provided for @emailLoginIntro.
  ///
  /// In en, this message translates to:
  /// **'Use the email and password from your patient account.'**
  String get emailLoginIntro;

  /// No description provided for @emailNotVerifiedSendOtp.
  ///
  /// In en, this message translates to:
  /// **'Email not verified? Send email OTP'**
  String get emailNotVerifiedSendOtp;

  /// No description provided for @emailOtpIntro.
  ///
  /// In en, this message translates to:
  /// **'We will send a verification code to your registered email.'**
  String get emailOtpIntro;

  /// No description provided for @emailVerifiedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Email verified. You can now sign in with your email and password.'**
  String get emailVerifiedSignIn;

  /// No description provided for @emergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get emergencyContact;

  /// No description provided for @emergencyVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'Emergency visits today'**
  String get emergencyVisitsToday;

  /// No description provided for @enter10DigitNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit number'**
  String get enter10DigitNumber;

  /// No description provided for @enterAtLeastOneVital.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one reading.'**
  String get enterAtLeastOneVital;

  /// No description provided for @enterTheCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get enterTheCode;

  /// No description provided for @erActiveNow.
  ///
  /// In en, this message translates to:
  /// **'In the ER now'**
  String get erActiveNow;

  /// No description provided for @erAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get erAddNote;

  /// No description provided for @erAdmitHint.
  ///
  /// In en, this message translates to:
  /// **'The server allocates the bed and closes the ER visit as Admitted.'**
  String get erAdmitHint;

  /// No description provided for @erAdmitToIpd.
  ///
  /// In en, this message translates to:
  /// **'Admit to IPD'**
  String get erAdmitToIpd;

  /// No description provided for @erAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Admission created by the hospital system.'**
  String get erAdmitted;

  /// No description provided for @erAlreadyAdmitted.
  ///
  /// In en, this message translates to:
  /// **'This patient already has an open admission:'**
  String get erAlreadyAdmitted;

  /// No description provided for @erArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get erArrival;

  /// No description provided for @erAttendingDoctor.
  ///
  /// In en, this message translates to:
  /// **'Attending doctor'**
  String get erAttendingDoctor;

  /// No description provided for @erBp.
  ///
  /// In en, this message translates to:
  /// **'BP'**
  String get erBp;

  /// No description provided for @erChiefComplaint.
  ///
  /// In en, this message translates to:
  /// **'Chief complaint'**
  String get erChiefComplaint;

  /// No description provided for @erChiefComplaintRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the chief complaint.'**
  String get erChiefComplaintRequired;

  /// No description provided for @erCompleteTriage.
  ///
  /// In en, this message translates to:
  /// **'Complete triage'**
  String get erCompleteTriage;

  /// No description provided for @erConsultationStarted.
  ///
  /// In en, this message translates to:
  /// **'Consultation started'**
  String get erConsultationStarted;

  /// No description provided for @erDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit details'**
  String get erDetails;

  /// No description provided for @erDischarge.
  ///
  /// In en, this message translates to:
  /// **'Discharge from ER'**
  String get erDischarge;

  /// No description provided for @erDischargeDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Discharge diagnosis'**
  String get erDischargeDiagnosis;

  /// No description provided for @erDischargeWarning.
  ///
  /// In en, this message translates to:
  /// **'The visit is closed after discharge and cannot be reopened here.'**
  String get erDischargeWarning;

  /// No description provided for @erDischarged.
  ///
  /// In en, this message translates to:
  /// **'Discharge saved by the hospital system.'**
  String get erDischarged;

  /// No description provided for @erFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get erFilterActive;

  /// No description provided for @erFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get erFilterClosed;

  /// No description provided for @erFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up instructions'**
  String get erFollowUp;

  /// No description provided for @erGcs.
  ///
  /// In en, this message translates to:
  /// **'Glasgow Coma Scale'**
  String get erGcs;

  /// No description provided for @erGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get erGiven;

  /// No description provided for @erIntro.
  ///
  /// In en, this message translates to:
  /// **'Patients in the emergency department, most urgent first.'**
  String get erIntro;

  /// No description provided for @erKeepDoctor.
  ///
  /// In en, this message translates to:
  /// **'Keep {name}'**
  String erKeepDoctor(String name);

  /// No description provided for @erLeftEr.
  ///
  /// In en, this message translates to:
  /// **'Left the ER'**
  String get erLeftEr;

  /// No description provided for @erMedicationsSection.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get erMedicationsSection;

  /// No description provided for @erNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Next steps'**
  String get erNextSteps;

  /// No description provided for @erNoActiveVisits.
  ///
  /// In en, this message translates to:
  /// **'No patients in the emergency department now.'**
  String get erNoActiveVisits;

  /// No description provided for @erNoDoctorYet.
  ///
  /// In en, this message translates to:
  /// **'No doctor assigned'**
  String get erNoDoctorYet;

  /// No description provided for @erNoMedications.
  ///
  /// In en, this message translates to:
  /// **'No medicines recorded.'**
  String get erNoMedications;

  /// No description provided for @erNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get erNoNotes;

  /// No description provided for @erNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders.'**
  String get erNoOrders;

  /// No description provided for @erNoPatientMatch.
  ///
  /// In en, this message translates to:
  /// **'No patient found at this hospital.'**
  String get erNoPatientMatch;

  /// No description provided for @erNoVisits.
  ///
  /// In en, this message translates to:
  /// **'No emergency visits.'**
  String get erNoVisits;

  /// No description provided for @erNoVitals.
  ///
  /// In en, this message translates to:
  /// **'No vitals recorded.'**
  String get erNoVitals;

  /// No description provided for @erNotGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given yet'**
  String get erNotGiven;

  /// No description provided for @erNotTriaged.
  ///
  /// In en, this message translates to:
  /// **'Not triaged yet.'**
  String get erNotTriaged;

  /// No description provided for @erNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get erNote;

  /// No description provided for @erNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Notes are kept permanently and cannot be edited.'**
  String get erNoteHint;

  /// No description provided for @erNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the note.'**
  String get erNoteRequired;

  /// No description provided for @erNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved by the hospital system.'**
  String get erNoteSaved;

  /// No description provided for @erNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get erNotes;

  /// No description provided for @erOpenAdmission.
  ///
  /// In en, this message translates to:
  /// **'Open the admission'**
  String get erOpenAdmission;

  /// No description provided for @erOrdersSection.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get erOrdersSection;

  /// No description provided for @erPainScore.
  ///
  /// In en, this message translates to:
  /// **'Pain score'**
  String get erPainScore;

  /// No description provided for @erReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view emergency visits. Changes need a doctor or nurse role at this hospital.'**
  String get erReadOnly;

  /// No description provided for @erRecordVitals.
  ///
  /// In en, this message translates to:
  /// **'Record vitals'**
  String get erRecordVitals;

  /// No description provided for @erRefer.
  ///
  /// In en, this message translates to:
  /// **'Refer out'**
  String get erRefer;

  /// No description provided for @erReferWarning.
  ///
  /// In en, this message translates to:
  /// **'The visit is closed after referral and cannot be reopened here.'**
  String get erReferWarning;

  /// No description provided for @erReferred.
  ///
  /// In en, this message translates to:
  /// **'Referral saved by the hospital system.'**
  String get erReferred;

  /// No description provided for @erReferredTo.
  ///
  /// In en, this message translates to:
  /// **'Referred to (facility)'**
  String get erReferredTo;

  /// No description provided for @erReferredToRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter where the patient is referred.'**
  String get erReferredToRequired;

  /// No description provided for @erRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get erRegister;

  /// No description provided for @erRegisterHint.
  ///
  /// In en, this message translates to:
  /// **'Only patients already registered at this hospital can be chosen.'**
  String get erRegisterHint;

  /// No description provided for @erRegisterPatient.
  ///
  /// In en, this message translates to:
  /// **'Register ER patient'**
  String get erRegisterPatient;

  /// No description provided for @erRegistered.
  ///
  /// In en, this message translates to:
  /// **'Emergency visit registered by the hospital system.'**
  String get erRegistered;

  /// No description provided for @erRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get erRemarks;

  /// No description provided for @erRr.
  ///
  /// In en, this message translates to:
  /// **'Resp.'**
  String get erRr;

  /// No description provided for @erSearchPatient.
  ///
  /// In en, this message translates to:
  /// **'Name, UHID or phone'**
  String get erSearchPatient;

  /// No description provided for @erStartConsultation.
  ///
  /// In en, this message translates to:
  /// **'Start consultation'**
  String get erStartConsultation;

  /// No description provided for @erStartTriage.
  ///
  /// In en, this message translates to:
  /// **'Start triage'**
  String get erStartTriage;

  /// No description provided for @erStartTriageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move this patient to triage?'**
  String get erStartTriageConfirm;

  /// No description provided for @erStatusAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Admitted to IPD'**
  String get erStatusAdmitted;

  /// No description provided for @erStatusDischarged.
  ///
  /// In en, this message translates to:
  /// **'Discharged'**
  String get erStatusDischarged;

  /// No description provided for @erStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get erStatusExpired;

  /// No description provided for @erStatusInvestigations.
  ///
  /// In en, this message translates to:
  /// **'Investigations'**
  String get erStatusInvestigations;

  /// No description provided for @erStatusLeftAgainstAdvice.
  ///
  /// In en, this message translates to:
  /// **'Left against advice'**
  String get erStatusLeftAgainstAdvice;

  /// No description provided for @erStatusObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get erStatusObservation;

  /// No description provided for @erStatusReferred.
  ///
  /// In en, this message translates to:
  /// **'Referred'**
  String get erStatusReferred;

  /// No description provided for @erStatusRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get erStatusRegistered;

  /// No description provided for @erStatusTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get erStatusTreatment;

  /// No description provided for @erStatusTriage.
  ///
  /// In en, this message translates to:
  /// **'In triage'**
  String get erStatusTriage;

  /// No description provided for @erStatusUnderConsultation.
  ///
  /// In en, this message translates to:
  /// **'Under consultation'**
  String get erStatusUnderConsultation;

  /// No description provided for @erSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get erSugar;

  /// No description provided for @erTriageLevel.
  ///
  /// In en, this message translates to:
  /// **'Triage level'**
  String get erTriageLevel;

  /// No description provided for @erTriageNotes.
  ///
  /// In en, this message translates to:
  /// **'Triage notes'**
  String get erTriageNotes;

  /// No description provided for @erTriageSection.
  ///
  /// In en, this message translates to:
  /// **'Triage'**
  String get erTriageSection;

  /// No description provided for @erTriageStarted.
  ///
  /// In en, this message translates to:
  /// **'Triage started'**
  String get erTriageStarted;

  /// No description provided for @erTriagedBy.
  ///
  /// In en, this message translates to:
  /// **'Triaged by'**
  String get erTriagedBy;

  /// No description provided for @erVisitClosed.
  ///
  /// In en, this message translates to:
  /// **'This visit is closed; only notes can be added.'**
  String get erVisitClosed;

  /// No description provided for @erVitalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one reading.'**
  String get erVitalsEmpty;

  /// No description provided for @erVitalsSection.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get erVitalsSection;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This record changed or already exists. Refresh and try again.'**
  String get errorConflict;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'Your role does not have access to this in the selected hospital.'**
  String get errorForbidden;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This record was not found in the selected hospital.'**
  String get errorNotFound;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get errorRateLimited;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again shortly.'**
  String get errorServer;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer in time. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This service is not set up on the server.'**
  String get errorUnavailable;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnknown;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some details are not valid. Check the form and try again.'**
  String get errorValidation;

  /// No description provided for @estimatedWait.
  ///
  /// In en, this message translates to:
  /// **'Estimated wait'**
  String get estimatedWait;

  /// No description provided for @estimatedWaitShort.
  ///
  /// In en, this message translates to:
  /// **'about {minutes} min (estimate)'**
  String estimatedWaitShort(String minutes);

  /// No description provided for @estimatesAreApproximate.
  ///
  /// In en, this message translates to:
  /// **'Wait times are estimates, not appointment times. Please stay nearby so you don\'t miss your call.'**
  String get estimatesAreApproximate;

  /// No description provided for @expandSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get expandSidebar;

  /// No description provided for @expectedAround.
  ///
  /// In en, this message translates to:
  /// **'Expected around'**
  String get expectedAround;

  /// No description provided for @expiredInStock.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredInStock;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// No description provided for @expiringSoonCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 batch in stock expires within 30 days} other{{count} batches in stock expire within 30 days}}'**
  String expiringSoonCount(int count);

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get expiryDate;

  /// No description provided for @familyChoosePatient.
  ///
  /// In en, this message translates to:
  /// **'Whose records do you want to view?'**
  String get familyChoosePatient;

  /// No description provided for @familyCodeSentIfAccess.
  ///
  /// In en, this message translates to:
  /// **'If {phone} has family access, a 6-digit code was sent to it.'**
  String familyCodeSentIfAccess(String phone);

  /// No description provided for @familyIntro.
  ///
  /// In en, this message translates to:
  /// **'View a relative\'s records with the access they gave you. Use your own mobile number. View only: you cannot change anything.'**
  String get familyIntro;

  /// No description provided for @familyNoAccessHint.
  ///
  /// In en, this message translates to:
  /// **'No access yet? Ask the patient to add you under Consent & Sharing → Family access in their portal.'**
  String get familyNoAccessHint;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family member or caregiver'**
  String get familyTitle;

  /// No description provided for @familyYouAre.
  ///
  /// In en, this message translates to:
  /// **'You: {relationship}'**
  String familyYouAre(String relationship);

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get filterCancelled;

  /// No description provided for @filterPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get filterPast;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get filterUpcoming;

  /// No description provided for @finalBillBedCharges.
  ///
  /// In en, this message translates to:
  /// **'Bed charges from the price list: {amount}'**
  String finalBillBedCharges(String amount);

  /// No description provided for @finalBillCreate.
  ///
  /// In en, this message translates to:
  /// **'Create final bill'**
  String get finalBillCreate;

  /// No description provided for @finalBillDays.
  ///
  /// In en, this message translates to:
  /// **'Days in hospital: {days}'**
  String finalBillDays(String days);

  /// No description provided for @finalBillDone.
  ///
  /// In en, this message translates to:
  /// **'Final bill created.'**
  String get finalBillDone;

  /// No description provided for @finalBillNoBedPrice.
  ///
  /// In en, this message translates to:
  /// **'Bed days cannot be priced yet'**
  String get finalBillNoBedPrice;

  /// No description provided for @finalBillNone.
  ///
  /// In en, this message translates to:
  /// **'No stay is waiting for its final bill.'**
  String get finalBillNone;

  /// No description provided for @finalBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Stays awaiting the final bill'**
  String get finalBillTitle;

  /// No description provided for @fixHighlightedFields.
  ///
  /// In en, this message translates to:
  /// **'Fix the highlighted readings.'**
  String get fixHighlightedFields;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @groupAdministration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get groupAdministration;

  /// No description provided for @groupClinical.
  ///
  /// In en, this message translates to:
  /// **'Clinical care'**
  String get groupClinical;

  /// No description provided for @groupDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & pharmacy'**
  String get groupDiagnostics;

  /// No description provided for @groupFrontDesk.
  ///
  /// In en, this message translates to:
  /// **'Front desk'**
  String get groupFrontDesk;

  /// No description provided for @groupOperations.
  ///
  /// In en, this message translates to:
  /// **'Finance & operations'**
  String get groupOperations;

  /// No description provided for @groupOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get groupOverview;

  /// No description provided for @groupPatientPortal.
  ///
  /// In en, this message translates to:
  /// **'My health'**
  String get groupPatientPortal;

  /// No description provided for @groupStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get groupStaff;

  /// No description provided for @groupSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get groupSystem;

  /// No description provided for @guestBody.
  ///
  /// In en, this message translates to:
  /// **'Book an appointment, then sign in to follow your visits, prescriptions, reports and bills.'**
  String get guestBody;

  /// No description provided for @guestEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Hospital services'**
  String get guestEyebrow;

  /// No description provided for @guestTitle.
  ///
  /// In en, this message translates to:
  /// **'Your care, organised in one place'**
  String get guestTitle;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccountSignIn;

  /// No description provided for @historyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyAll;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your history yet.'**
  String get historyEmpty;

  /// No description provided for @historyIntro.
  ///
  /// In en, this message translates to:
  /// **'Visits, diagnoses, prescriptions, reports, vitals, admissions and discharges at your hospitals, newest first.'**
  String get historyIntro;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'My health history'**
  String get historyTitle;

  /// No description provided for @hospActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get hospActive;

  /// No description provided for @hospAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get hospAddress;

  /// No description provided for @hospCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get hospCode;

  /// No description provided for @hospCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get hospCurrent;

  /// No description provided for @hospDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get hospDepartments;

  /// No description provided for @hospDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get hospDoctors;

  /// No description provided for @hospEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get hospEmail;

  /// No description provided for @hospGrievanceOfficer.
  ///
  /// In en, this message translates to:
  /// **'Grievance officer'**
  String get hospGrievanceOfficer;

  /// No description provided for @hospInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get hospInactive;

  /// No description provided for @hospIntro.
  ///
  /// In en, this message translates to:
  /// **'The hospital you are working in now.'**
  String get hospIntro;

  /// No description provided for @hospitalsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The list of hospitals could not be loaded. Try again.'**
  String get hospitalsUnavailable;

  /// No description provided for @hospNoWards.
  ///
  /// In en, this message translates to:
  /// **'No wards set up yet.'**
  String get hospNoWards;

  /// No description provided for @hospNurses.
  ///
  /// In en, this message translates to:
  /// **'Nurses'**
  String get hospNurses;

  /// No description provided for @hospPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get hospPhone;

  /// No description provided for @hospSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get hospSwitch;

  /// No description provided for @hospType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get hospType;

  /// No description provided for @hospWards.
  ///
  /// In en, this message translates to:
  /// **'Wards'**
  String get hospWards;

  /// No description provided for @hospYourHospitals.
  ///
  /// In en, this message translates to:
  /// **'Your hospitals'**
  String get hospYourHospitals;

  /// No description provided for @hospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get hospital;

  /// No description provided for @howBookingWorks.
  ///
  /// In en, this message translates to:
  /// **'How booking works'**
  String get howBookingWorks;

  /// No description provided for @howBookingWorksIntro.
  ///
  /// In en, this message translates to:
  /// **'You can see the steps before signing in.'**
  String get howBookingWorksIntro;

  /// No description provided for @icd10Search.
  ///
  /// In en, this message translates to:
  /// **'Search ICD-10 (optional)'**
  String get icd10Search;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @inStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {unit} in stock'**
  String inStockCount(int count, String unit);

  /// No description provided for @inStockMedicines.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStockMedicines;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get interfaceLanguage;

  /// No description provided for @invoicesPaidTotal.
  ///
  /// In en, this message translates to:
  /// **'Invoices paid / total'**
  String get invoicesPaidTotal;

  /// No description provided for @ipdAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Admitted'**
  String get ipdAdmitted;

  /// No description provided for @ipdAdmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Admitted on'**
  String get ipdAdmittedOn;

  /// No description provided for @ipdAdmittingDoctor.
  ///
  /// In en, this message translates to:
  /// **'Admitting doctor'**
  String get ipdAdmittingDoctor;

  /// No description provided for @ipdAllocateBed.
  ///
  /// In en, this message translates to:
  /// **'Allocate bed'**
  String get ipdAllocateBed;

  /// No description provided for @ipdAvailableBeds.
  ///
  /// In en, this message translates to:
  /// **'Free beds'**
  String get ipdAvailableBeds;

  /// No description provided for @ipdBedReleased.
  ///
  /// In en, this message translates to:
  /// **'Bed {bed} · released {day}'**
  String ipdBedReleased(String bed, String day);

  /// No description provided for @ipdAwaitingBed.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a bed'**
  String get ipdAwaitingBed;

  /// No description provided for @ipdBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get ipdBalanceDue;

  /// No description provided for @ipdBedHistory.
  ///
  /// In en, this message translates to:
  /// **'Bed history'**
  String get ipdBedHistory;

  /// No description provided for @ipdBedSaved.
  ///
  /// In en, this message translates to:
  /// **'Bed saved by the hospital system.'**
  String get ipdBedSaved;

  /// No description provided for @ipdBedTaken.
  ///
  /// In en, this message translates to:
  /// **'That bed is no longer free. The list has been refreshed.'**
  String get ipdBedTaken;

  /// No description provided for @ipdBedsPartial.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} beds; the counts may be incomplete.'**
  String ipdBedsPartial(int count);

  /// No description provided for @ipdBillDue.
  ///
  /// In en, this message translates to:
  /// **'The final bill still has money due.'**
  String get ipdBillDue;

  /// No description provided for @ipdBillTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get ipdBillTotal;

  /// No description provided for @ipdCheckCounselled.
  ///
  /// In en, this message translates to:
  /// **'Patient and family counselled'**
  String get ipdCheckCounselled;

  /// No description provided for @ipdCheckDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents handed over'**
  String get ipdCheckDocuments;

  /// No description provided for @ipdCheckFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Follow-up arranged'**
  String get ipdCheckFollowUp;

  /// No description provided for @ipdCheckMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications reconciled'**
  String get ipdCheckMedications;

  /// No description provided for @ipdChecklist.
  ///
  /// In en, this message translates to:
  /// **'Discharge checklist'**
  String get ipdChecklist;

  /// No description provided for @ipdChooseBed.
  ///
  /// In en, this message translates to:
  /// **'Choose a free bed:'**
  String get ipdChooseBed;

  /// No description provided for @ipdCompleteDischarge.
  ///
  /// In en, this message translates to:
  /// **'Complete discharge'**
  String get ipdCompleteDischarge;

  /// No description provided for @ipdConfirmComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete the discharge? The bed is released and the stay is closed.'**
  String get ipdConfirmComplete;

  /// No description provided for @ipdConfirmInitiate.
  ///
  /// In en, this message translates to:
  /// **'Start the discharge? The checklist, summary and final bill must still be finished.'**
  String get ipdConfirmInitiate;

  /// No description provided for @ipdCurrentBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get ipdCurrentBed;

  /// No description provided for @ipdDaysBilled.
  ///
  /// In en, this message translates to:
  /// **'Days billed'**
  String get ipdDaysBilled;

  /// No description provided for @ipdDischarge.
  ///
  /// In en, this message translates to:
  /// **'Discharge'**
  String get ipdDischarge;

  /// No description provided for @ipdDischargeDone.
  ///
  /// In en, this message translates to:
  /// **'Discharge completed by the hospital system.'**
  String get ipdDischargeDone;

  /// No description provided for @ipdDischargeInitiated.
  ///
  /// In en, this message translates to:
  /// **'Discharge started'**
  String get ipdDischargeInitiated;

  /// No description provided for @ipdDischargeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready: every discharge step is done.'**
  String get ipdDischargeReady;

  /// No description provided for @ipdDischargeStepsOnWeb.
  ///
  /// In en, this message translates to:
  /// **'The doctor writes the plan and the summary here; the billing desk creates the final bill.'**
  String get ipdDischargeStepsOnWeb;

  /// No description provided for @ipdDischarged.
  ///
  /// In en, this message translates to:
  /// **'Discharged'**
  String get ipdDischarged;

  /// No description provided for @ipdDischargedOn.
  ///
  /// In en, this message translates to:
  /// **'Discharged on'**
  String get ipdDischargedOn;

  /// No description provided for @ipdFilterCurrent.
  ///
  /// In en, this message translates to:
  /// **'In hospital'**
  String get ipdFilterCurrent;

  /// No description provided for @ipdFinalBill.
  ///
  /// In en, this message translates to:
  /// **'Final bill'**
  String get ipdFinalBill;

  /// No description provided for @ipdInitiateDischarge.
  ///
  /// In en, this message translates to:
  /// **'Start discharge'**
  String get ipdInitiateDischarge;

  /// No description provided for @ipdIntro.
  ///
  /// In en, this message translates to:
  /// **'Admitted patients, their beds and discharges.'**
  String get ipdIntro;

  /// No description provided for @ipdNoAdmissions.
  ///
  /// In en, this message translates to:
  /// **'No admissions.'**
  String get ipdNoAdmissions;

  /// No description provided for @ipdNoBedHistory.
  ///
  /// In en, this message translates to:
  /// **'No bed allocated yet.'**
  String get ipdNoBedHistory;

  /// No description provided for @ipdNoBeds.
  ///
  /// In en, this message translates to:
  /// **'No beds set up at this hospital.'**
  String get ipdNoBeds;

  /// No description provided for @ipdNoFinalBill.
  ///
  /// In en, this message translates to:
  /// **'The final bill has not been created.'**
  String get ipdNoFinalBill;

  /// No description provided for @ipdNoFreeBeds.
  ///
  /// In en, this message translates to:
  /// **'No free beds at this hospital right now.'**
  String get ipdNoFreeBeds;

  /// No description provided for @ipdNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No discharge plan written yet.'**
  String get ipdNoPlan;

  /// No description provided for @ipdNoSummary.
  ///
  /// In en, this message translates to:
  /// **'No discharge summary written yet.'**
  String get ipdNoSummary;

  /// No description provided for @ipdNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Discharge has not been started.'**
  String get ipdNotStarted;

  /// No description provided for @ipdReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view admissions. Bed and discharge changes need a doctor or nurse role at this hospital.'**
  String get ipdReadOnly;

  /// No description provided for @ipdReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for admission'**
  String get ipdReason;

  /// No description provided for @ipdSince.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get ipdSince;

  /// No description provided for @ipdStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get ipdStay;

  /// No description provided for @ipdStillToDo.
  ///
  /// In en, this message translates to:
  /// **'Still to do before discharge'**
  String get ipdStillToDo;

  /// No description provided for @ipdSummary.
  ///
  /// In en, this message translates to:
  /// **'Discharge summary'**
  String get ipdSummary;

  /// No description provided for @ipdSummaryDoctorsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only doctors and hospital managers can read discharge summaries.'**
  String get ipdSummaryDoctorsOnly;

  /// No description provided for @ipdSummaryDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft, not finalised'**
  String get ipdSummaryDraft;

  /// No description provided for @ipdSummaryFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalised by a doctor'**
  String get ipdSummaryFinalized;

  /// No description provided for @ipdSummaryNotFinalized.
  ///
  /// In en, this message translates to:
  /// **'A doctor must finalise the discharge summary.'**
  String get ipdSummaryNotFinalized;

  /// No description provided for @ipdTabAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Admissions'**
  String get ipdTabAdmissions;

  /// No description provided for @ipdTabBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get ipdTabBeds;

  /// No description provided for @ipdTransferBed.
  ///
  /// In en, this message translates to:
  /// **'Transfer bed'**
  String get ipdTransferBed;

  /// No description provided for @ipdTransferred.
  ///
  /// In en, this message translates to:
  /// **'Transferred'**
  String get ipdTransferred;

  /// No description provided for @joinHospital.
  ///
  /// In en, this message translates to:
  /// **'Register at this hospital'**
  String get joinHospital;

  /// No description provided for @joinHospitalIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a hospital to register at. It gives you a patient ID (UHID) there, then you can book.'**
  String get joinHospitalIntro;

  /// No description provided for @jumpTo.
  ///
  /// In en, this message translates to:
  /// **'Jump to…'**
  String get jumpTo;

  /// No description provided for @jumpToPage.
  ///
  /// In en, this message translates to:
  /// **'Jump to a page'**
  String get jumpToPage;

  /// No description provided for @knownCondition.
  ///
  /// In en, this message translates to:
  /// **'Known condition'**
  String get knownCondition;

  /// No description provided for @labBackToWorklist.
  ///
  /// In en, this message translates to:
  /// **'Back to worklist'**
  String get labBackToWorklist;

  /// No description provided for @labCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel the order for {test}? It stays in the record as cancelled.'**
  String labCancelConfirm(String test);

  /// No description provided for @labCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get labCancelOrder;

  /// No description provided for @labChoosePatient.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient first.'**
  String get labChoosePatient;

  /// No description provided for @labCollectedAt.
  ///
  /// In en, this message translates to:
  /// **'Collected at'**
  String get labCollectedAt;

  /// No description provided for @labCollectedBy.
  ///
  /// In en, this message translates to:
  /// **'Collected by'**
  String get labCollectedBy;

  /// No description provided for @labCollectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Collection notes'**
  String get labCollectionNotes;

  /// No description provided for @labCommonTestsNote.
  ///
  /// In en, this message translates to:
  /// **'Common tests (names only; the hospital system has no test catalogue with prices):'**
  String get labCommonTestsNote;

  /// No description provided for @labContainerType.
  ///
  /// In en, this message translates to:
  /// **'Container'**
  String get labContainerType;

  /// No description provided for @labCountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Laboratory counts could not be loaded'**
  String get labCountsUnavailable;

  /// No description provided for @labDeskIntro.
  ///
  /// In en, this message translates to:
  /// **'Orders of the selected hospital, from sample collection to released result.'**
  String get labDeskIntro;

  /// No description provided for @labDispatchNotes.
  ///
  /// In en, this message translates to:
  /// **'Dispatch notes'**
  String get labDispatchNotes;

  /// No description provided for @labDispatchedBy.
  ///
  /// In en, this message translates to:
  /// **'Dispatched by'**
  String get labDispatchedBy;

  /// No description provided for @labEnteredAt.
  ///
  /// In en, this message translates to:
  /// **'Entered at'**
  String get labEnteredAt;

  /// No description provided for @labEnteredBy.
  ///
  /// In en, this message translates to:
  /// **'Entered by'**
  String get labEnteredBy;

  /// No description provided for @labExternalLab.
  ///
  /// In en, this message translates to:
  /// **'External laboratory'**
  String get labExternalLab;

  /// No description provided for @labExternalLabHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty when the sample goes to this hospital\'s laboratory.'**
  String get labExternalLabHint;

  /// No description provided for @labFindSample.
  ///
  /// In en, this message translates to:
  /// **'Find a sample'**
  String get labFindSample;

  /// No description provided for @labFindSampleHint.
  ///
  /// In en, this message translates to:
  /// **'Scan or type a sample number, then press enter'**
  String get labFindSampleHint;

  /// No description provided for @labIntro.
  ///
  /// In en, this message translates to:
  /// **'Results released by the laboratory.'**
  String get labIntro;

  /// No description provided for @labNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New lab order'**
  String get labNewOrder;

  /// No description provided for @labNewOrderIntro.
  ///
  /// In en, this message translates to:
  /// **'A walk-in order from the laboratory desk. Doctors order from the consultation, linked to the visit.'**
  String get labNewOrderIntro;

  /// No description provided for @labNextStepByOthers.
  ///
  /// In en, this message translates to:
  /// **'Next step: {step}. Your role at this hospital cannot do it.'**
  String labNextStepByOthers(String step);

  /// No description provided for @labNoOrdersMatch.
  ///
  /// In en, this message translates to:
  /// **'No orders match these filters'**
  String get labNoOrdersMatch;

  /// No description provided for @labNoOrdersYet.
  ///
  /// In en, this message translates to:
  /// **'No laboratory orders yet'**
  String get labNoOrdersYet;

  /// No description provided for @labNoResultYet.
  ///
  /// In en, this message translates to:
  /// **'No result has been entered yet.'**
  String get labNoResultYet;

  /// No description provided for @labNotADiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Values are shown as the laboratory entered them. Please discuss them with your doctor.'**
  String get labNotADiagnosis;

  /// No description provided for @labOpenWorklist.
  ///
  /// In en, this message translates to:
  /// **'Open worklist'**
  String get labOpenWorklist;

  /// No description provided for @labOrderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled by the hospital system.'**
  String get labOrderCancelled;

  /// No description provided for @labOrderMaybeCreated.
  ///
  /// In en, this message translates to:
  /// **'No answer came from the hospital system, so the order may have been placed. Check the worklist before ordering again.'**
  String get labOrderMaybeCreated;

  /// No description provided for @labOrderNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Your role at this hospital cannot place laboratory orders.'**
  String get labOrderNotAllowed;

  /// No description provided for @labOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Laboratory order'**
  String get labOrderTitle;

  /// No description provided for @labOrders.
  ///
  /// In en, this message translates to:
  /// **'Lab orders'**
  String get labOrders;

  /// No description provided for @labPatientSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type at least 3 letters of the name, phone or UHID'**
  String get labPatientSearchHint;

  /// No description provided for @labPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get labPlaceOrder;

  /// No description provided for @labPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get labPriorityNormal;

  /// No description provided for @labProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Stage {stage} of {total}'**
  String labProgressLabel(int stage, int total);

  /// No description provided for @labQueueAwaitingCollection.
  ///
  /// In en, this message translates to:
  /// **'To collect'**
  String get labQueueAwaitingCollection;

  /// No description provided for @labQueueAwaitingRelease.
  ///
  /// In en, this message translates to:
  /// **'To release'**
  String get labQueueAwaitingRelease;

  /// No description provided for @labQueueCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get labQueueCancelled;

  /// No description provided for @labQueueInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get labQueueInProgress;

  /// No description provided for @labQueueReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get labQueueReleased;

  /// No description provided for @labQueueSampleCollected.
  ///
  /// In en, this message translates to:
  /// **'Sample collected'**
  String get labQueueSampleCollected;

  /// No description provided for @labReceivedBy.
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get labReceivedBy;

  /// No description provided for @labReleaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Release the verified result of {test}? The doctor and the patient will then see it.'**
  String labReleaseConfirm(String test);

  /// No description provided for @labReleasedOnly.
  ///
  /// In en, this message translates to:
  /// **'Reports appear here after the laboratory has checked and released them.'**
  String get labReleasedOnly;

  /// No description provided for @labResultAwaitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get labResultAwaitingVerification;

  /// No description provided for @labResultNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Type the result as the laboratory reports it. It stays unverified until it is verified as a separate step.'**
  String get labResultNotVerifiedYet;

  /// No description provided for @labResultRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the result.'**
  String get labResultRequired;

  /// No description provided for @labResultText.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get labResultText;

  /// No description provided for @labResultVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get labResultVerified;

  /// No description provided for @labReviewOrder.
  ///
  /// In en, this message translates to:
  /// **'Review order'**
  String get labReviewOrder;

  /// No description provided for @labReviewOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Check the patient and the test. The order is placed only when the hospital system confirms it.'**
  String get labReviewOrderHint;

  /// No description provided for @labSample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get labSample;

  /// No description provided for @labSampleNumber.
  ///
  /// In en, this message translates to:
  /// **'Sample number'**
  String get labSampleNumber;

  /// No description provided for @labSampleNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the label, or leave empty and the hospital system numbers the sample.'**
  String get labSampleNumberHint;

  /// No description provided for @labSampleType.
  ///
  /// In en, this message translates to:
  /// **'Sample type'**
  String get labSampleType;

  /// No description provided for @labSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search test, patient or sample number'**
  String get labSearchHint;

  /// No description provided for @labStatusCollected.
  ///
  /// In en, this message translates to:
  /// **'Sample collected'**
  String get labStatusCollected;

  /// No description provided for @labStatusDispatched.
  ///
  /// In en, this message translates to:
  /// **'Dispatched'**
  String get labStatusDispatched;

  /// No description provided for @labStatusOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get labStatusOrdered;

  /// No description provided for @labStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get labStatusProcessing;

  /// No description provided for @labStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received in lab'**
  String get labStatusReceived;

  /// No description provided for @labStatusResultEntered.
  ///
  /// In en, this message translates to:
  /// **'Result entered'**
  String get labStatusResultEntered;

  /// No description provided for @labStatusSamplePending.
  ///
  /// In en, this message translates to:
  /// **'Sample pending'**
  String get labStatusSamplePending;

  /// No description provided for @labStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get labStatusVerified;

  /// No description provided for @labStepCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect sample'**
  String get labStepCollect;

  /// No description provided for @labStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'{step} for {test}?'**
  String labStepConfirm(String step, String test);

  /// No description provided for @labStepDispatch.
  ///
  /// In en, this message translates to:
  /// **'Dispatch sample'**
  String get labStepDispatch;

  /// No description provided for @labStepDone.
  ///
  /// In en, this message translates to:
  /// **'{step}: saved by the hospital system.'**
  String labStepDone(String step);

  /// No description provided for @labStepEnterResult.
  ///
  /// In en, this message translates to:
  /// **'Enter result'**
  String get labStepEnterResult;

  /// No description provided for @labStepReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive in lab'**
  String get labStepReceive;

  /// No description provided for @labStepRefused.
  ///
  /// In en, this message translates to:
  /// **'The hospital system refused this step: the order has probably moved on. It has been reloaded.'**
  String get labStepRefused;

  /// No description provided for @labStepRelease.
  ///
  /// In en, this message translates to:
  /// **'Release result'**
  String get labStepRelease;

  /// No description provided for @labStepStartProcessing.
  ///
  /// In en, this message translates to:
  /// **'Start processing'**
  String get labStepStartProcessing;

  /// No description provided for @labStepVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify result'**
  String get labStepVerify;

  /// No description provided for @labTestName.
  ///
  /// In en, this message translates to:
  /// **'Test name'**
  String get labTestName;

  /// No description provided for @labTestNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the test name.'**
  String get labTestNameRequired;

  /// No description provided for @labTestNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String labTestNameTooLong(int max);

  /// No description provided for @labTestStatus.
  ///
  /// In en, this message translates to:
  /// **'Lab test status'**
  String get labTestStatus;

  /// No description provided for @labTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get labTimeline;

  /// No description provided for @labTotalOrders.
  ///
  /// In en, this message translates to:
  /// **'Lab orders'**
  String get labTotalOrders;

  /// No description provided for @labVerifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Verified by'**
  String get labVerifiedBy;

  /// No description provided for @labVerifySameUser.
  ///
  /// In en, this message translates to:
  /// **'You entered this result, so a different authorised person must verify it.'**
  String get labVerifySameUser;

  /// No description provided for @labVerifyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Verify the result of {test}? Verify only after checking the entered result against the sample and the instrument report.'**
  String labVerifyConfirm(String test);

  /// No description provided for @labWorklist.
  ///
  /// In en, this message translates to:
  /// **'Worklist'**
  String get labWorklist;

  /// No description provided for @labWorklistNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest orders first'**
  String get labWorklistNewestFirst;

  /// No description provided for @laboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory'**
  String get laboratory;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get languageHindi;

  /// No description provided for @lastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active {time}'**
  String lastActive(String time);

  /// No description provided for @lastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked at {time}'**
  String lastChecked(String time);

  /// No description provided for @liveCounts.
  ///
  /// In en, this message translates to:
  /// **'Live counts for the selected hospital.'**
  String get liveCounts;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @loginWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Login with Email'**
  String get loginWithEmail;

  /// No description provided for @loginWithMobile.
  ///
  /// In en, this message translates to:
  /// **'Login with Mobile'**
  String get loginWithMobile;

  /// No description provided for @loginWithTokenId.
  ///
  /// In en, this message translates to:
  /// **'Login with Token / ID'**
  String get loginWithTokenId;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @lookupAndLogin.
  ///
  /// In en, this message translates to:
  /// **'Lookup & Login'**
  String get lookupAndLogin;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStock;

  /// No description provided for @manufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get manufacturer;

  /// No description provided for @markGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get markGiven;

  /// No description provided for @markHeld.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get markHeld;

  /// No description provided for @markMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get markMissed;

  /// No description provided for @markReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark as read'**
  String get markReadFailed;

  /// No description provided for @markRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get markRefused;

  /// No description provided for @medicationAdministration.
  ///
  /// In en, this message translates to:
  /// **'Medication administration'**
  String get medicationAdministration;

  /// No description provided for @medicationOrdersByDoctor.
  ///
  /// In en, this message translates to:
  /// **'Medication orders are written by the doctor. Nurses record the doses given under them.'**
  String get medicationOrdersByDoctor;

  /// No description provided for @medicationSafetyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Medication safety alerts'**
  String get medicationSafetyAlerts;

  /// No description provided for @medicineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 medicine} other{{count} medicines}}'**
  String medicineCount(int count);

  /// No description provided for @medicineName.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicineName;

  /// No description provided for @medicineNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Medicine {number}: enter the name.'**
  String medicineNameRequired(int number);

  /// No description provided for @medicineNumber.
  ///
  /// In en, this message translates to:
  /// **'Medicine {number}'**
  String medicineNumber(int number);

  /// No description provided for @medicineQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Medicine {number}: quantity must be at least 1.'**
  String medicineQuantityInvalid(int number);

  /// No description provided for @medicineStock.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicineStock;

  /// No description provided for @medicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicines;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(String minutes);

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @moduleNotOnMobileBody.
  ///
  /// In en, this message translates to:
  /// **'This module will be added in a later app update. Use the web app for this work until then.'**
  String get moduleNotOnMobileBody;

  /// No description provided for @moduleNotOnMobileTitle.
  ///
  /// In en, this message translates to:
  /// **'{module} is not in the mobile app yet'**
  String moduleNotOnMobileTitle(String module);

  /// No description provided for @mrp.
  ///
  /// In en, this message translates to:
  /// **'MRP'**
  String get mrp;

  /// No description provided for @myDoctorProfile.
  ///
  /// In en, this message translates to:
  /// **'My doctor profile'**
  String get myDoctorProfile;

  /// No description provided for @myHospitals.
  ///
  /// In en, this message translates to:
  /// **'My hospitals'**
  String get myHospitals;

  /// No description provided for @myNurseProfile.
  ///
  /// In en, this message translates to:
  /// **'My nurse profile'**
  String get myNurseProfile;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @navAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get navAdminDashboard;

  /// No description provided for @navAiScribe.
  ///
  /// In en, this message translates to:
  /// **'AI Scribe'**
  String get navAiScribe;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get navAuditLog;

  /// No description provided for @navBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get navBilling;

  /// No description provided for @navBloodBank.
  ///
  /// In en, this message translates to:
  /// **'Blood Bank'**
  String get navBloodBank;

  /// No description provided for @navCompounder.
  ///
  /// In en, this message translates to:
  /// **'Compounder'**
  String get navCompounder;

  /// No description provided for @navConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get navConsultation;

  /// No description provided for @navDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get navDepartments;

  /// No description provided for @navDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get navDoctors;

  /// No description provided for @navEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get navEmergency;

  /// No description provided for @navEmergencyAccess.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get navEmergencyAccess;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHospitalServices.
  ///
  /// In en, this message translates to:
  /// **'Hospital services'**
  String get navHospitalServices;

  /// No description provided for @navHospitals.
  ///
  /// In en, this message translates to:
  /// **'Hospitals'**
  String get navHospitals;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navIpd.
  ///
  /// In en, this message translates to:
  /// **'IPD / Ward / Beds'**
  String get navIpd;

  /// No description provided for @navLaboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory'**
  String get navLaboratory;

  /// No description provided for @navMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get navMain;

  /// No description provided for @navNurseDuty.
  ///
  /// In en, this message translates to:
  /// **'Nurse duty'**
  String get navNurseDuty;

  /// No description provided for @navNurses.
  ///
  /// In en, this message translates to:
  /// **'Nurses / Vitals'**
  String get navNurses;

  /// No description provided for @navPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get navPatients;

  /// No description provided for @navPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get navPermissions;

  /// No description provided for @navPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get navPharmacy;

  /// No description provided for @navPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get navPrescription;

  /// No description provided for @navQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get navQueue;

  /// No description provided for @navRadiology.
  ///
  /// In en, this message translates to:
  /// **'Radiology'**
  String get navRadiology;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get navRoles;

  /// No description provided for @navSecuritySettings.
  ///
  /// In en, this message translates to:
  /// **'Security settings'**
  String get navSecuritySettings;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newToHms.
  ///
  /// In en, this message translates to:
  /// **'New to the Hospital Management System?'**
  String get newToHms;

  /// No description provided for @noAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access'**
  String get noAccessTitle;

  /// No description provided for @noActiveStay.
  ///
  /// In en, this message translates to:
  /// **'No current admission or open visit'**
  String get noActiveStay;

  /// No description provided for @noActiveToken.
  ///
  /// In en, this message translates to:
  /// **'No active token'**
  String get noActiveToken;

  /// No description provided for @noActiveTokenHint.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a consultation waiting at the moment.'**
  String get noActiveTokenHint;

  /// No description provided for @noAppointmentsMatch.
  ///
  /// In en, this message translates to:
  /// **'No appointments match this filter'**
  String get noAppointmentsMatch;

  /// No description provided for @noAppointmentsToday.
  ///
  /// In en, this message translates to:
  /// **'No appointments today'**
  String get noAppointmentsToday;

  /// No description provided for @noAppointmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet'**
  String get noAppointmentsYet;

  /// No description provided for @noAppointmentsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Use Book appointment to choose a doctor and a time.'**
  String get noAppointmentsYetHint;

  /// No description provided for @noBedsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No beds available'**
  String get noBedsAvailable;

  /// No description provided for @noBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get noBillsYet;

  /// No description provided for @noConsultationsYet.
  ///
  /// In en, this message translates to:
  /// **'No completed consultations yet'**
  String get noConsultationsYet;

  /// No description provided for @noDiagnosesYet.
  ///
  /// In en, this message translates to:
  /// **'No diagnoses yet'**
  String get noDiagnosesYet;

  /// No description provided for @noDispensingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing dispensed yet'**
  String get noDispensingYet;

  /// No description provided for @noDoctorInbox.
  ///
  /// In en, this message translates to:
  /// **'Doctor notifications are not available: the hospital system has no inbox for staff yet.'**
  String get noDoctorInbox;

  /// No description provided for @noDocumentsYet.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get noDocumentsYet;

  /// No description provided for @noDosesDue.
  ///
  /// In en, this message translates to:
  /// **'No doses due'**
  String get noDosesDue;

  /// No description provided for @noDutyToday.
  ///
  /// In en, this message translates to:
  /// **'No duty assigned for today'**
  String get noDutyToday;

  /// No description provided for @noEncounterForVitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals are recorded on an admission or an open OPD visit; this patient has neither.'**
  String get noEncounterForVitals;

  /// No description provided for @noFreeSlots.
  ///
  /// In en, this message translates to:
  /// **'No free time on this day. Try another date.'**
  String get noFreeSlots;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No history recorded'**
  String get noHistoryYet;

  /// No description provided for @noHospitalAccess.
  ///
  /// In en, this message translates to:
  /// **'Your account is not active in any hospital yet. Ask your hospital administrator.'**
  String get noHospitalAccess;

  /// No description provided for @noHospitalMatches.
  ///
  /// In en, this message translates to:
  /// **'No hospital matches your search.'**
  String get noHospitalMatches;

  /// No description provided for @noLabOrdersForVisit.
  ///
  /// In en, this message translates to:
  /// **'No lab tests ordered on this visit'**
  String get noLabOrdersForVisit;

  /// No description provided for @noLabReportsYet.
  ///
  /// In en, this message translates to:
  /// **'No lab reports yet'**
  String get noLabReportsYet;

  /// No description provided for @noLabReportsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Reports for tests in progress appear once they are released.'**
  String get noLabReportsYetHint;

  /// No description provided for @noMedicationOrders.
  ///
  /// In en, this message translates to:
  /// **'No active medication orders'**
  String get noMedicationOrders;

  /// No description provided for @noMedicinesFound.
  ///
  /// In en, this message translates to:
  /// **'No medicines found'**
  String get noMedicinesFound;

  /// No description provided for @noMedicinesListed.
  ///
  /// In en, this message translates to:
  /// **'No medicines listed'**
  String get noMedicinesListed;

  /// No description provided for @noNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotesYet;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @noOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'No open tasks'**
  String get noOpenTasks;

  /// No description provided for @noOtherDevices.
  ///
  /// In en, this message translates to:
  /// **'No signed-in devices.'**
  String get noOtherDevices;

  /// No description provided for @noPageMatches.
  ///
  /// In en, this message translates to:
  /// **'No page matches “{query}”.'**
  String noPageMatches(String query);

  /// No description provided for @noPatientsFound.
  ///
  /// In en, this message translates to:
  /// **'No patient found'**
  String get noPatientsFound;

  /// No description provided for @noPatientsFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Only patients in your care are shown.'**
  String get noPatientsFoundHint;

  /// No description provided for @noPatientsYet.
  ///
  /// In en, this message translates to:
  /// **'No patients registered yet'**
  String get noPatientsYet;

  /// No description provided for @noPaymentsYet.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded'**
  String get noPaymentsYet;

  /// No description provided for @noPrescriptionsForVisit.
  ///
  /// In en, this message translates to:
  /// **'No prescription on this visit yet'**
  String get noPrescriptionsForVisit;

  /// No description provided for @noPrescriptionsInQueue.
  ///
  /// In en, this message translates to:
  /// **'No prescriptions here'**
  String get noPrescriptionsInQueue;

  /// No description provided for @noPrescriptionsYet.
  ///
  /// In en, this message translates to:
  /// **'No prescriptions yet'**
  String get noPrescriptionsYet;

  /// No description provided for @noPrescriptionsYetHint.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions from your visits will appear here.'**
  String get noPrescriptionsYetHint;

  /// No description provided for @noReadingsYet.
  ///
  /// In en, this message translates to:
  /// **'No readings recorded yet'**
  String get noReadingsYet;

  /// No description provided for @noResultValues.
  ///
  /// In en, this message translates to:
  /// **'No values in this report'**
  String get noResultValues;

  /// No description provided for @noShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as no-show?'**
  String get noShowTitle;

  /// No description provided for @noStaffInbox.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not available: the hospital system has no inbox for staff yet.'**
  String get noStaffInbox;

  /// No description provided for @noStockMovements.
  ///
  /// In en, this message translates to:
  /// **'No stock movements yet'**
  String get noStockMovements;

  /// No description provided for @noTokenServed.
  ///
  /// In en, this message translates to:
  /// **'No token being served'**
  String get noTokenServed;

  /// No description provided for @noUpcomingAppointments.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments'**
  String get noUpcomingAppointments;

  /// No description provided for @noUsableBatch.
  ///
  /// In en, this message translates to:
  /// **'No unexpired batch of this medicine is in stock.'**
  String get noUsableBatch;

  /// No description provided for @noVisitsToShow.
  ///
  /// In en, this message translates to:
  /// **'No visits to show'**
  String get noVisitsToShow;

  /// No description provided for @noVisitsToShowHint.
  ///
  /// In en, this message translates to:
  /// **'Visits are created at the reception when a patient arrives.'**
  String get noVisitsToShowHint;

  /// No description provided for @noVisitsYet.
  ///
  /// In en, this message translates to:
  /// **'No visits yet'**
  String get noVisitsYet;

  /// No description provided for @noVitalsYet.
  ///
  /// In en, this message translates to:
  /// **'No vitals recorded on this visit'**
  String get noVitalsYet;

  /// No description provided for @noWardPatients.
  ///
  /// In en, this message translates to:
  /// **'No patients on your duty'**
  String get noWardPatients;

  /// No description provided for @noWardPatientsHint.
  ///
  /// In en, this message translates to:
  /// **'Patients appear here when they are in a ward you are on duty in, or assigned to you for today\'s shift.'**
  String get noWardPatientsHint;

  /// No description provided for @opdTriage.
  ///
  /// In en, this message translates to:
  /// **'OPD triage'**
  String get opdTriage;

  /// No description provided for @opdTriageIntro.
  ///
  /// In en, this message translates to:
  /// **'Today\'s OPD patients waiting for the doctor. Open one to record vitals before the consultation.'**
  String get opdTriageIntro;

  /// No description provided for @noOpdTriage.
  ///
  /// In en, this message translates to:
  /// **'No OPD patient is waiting for the doctor.'**
  String get noOpdTriage;

  /// No description provided for @nobodyCalled.
  ///
  /// In en, this message translates to:
  /// **'Nobody called'**
  String get nobodyCalled;

  /// No description provided for @nobodyInConsultation.
  ///
  /// In en, this message translates to:
  /// **'Nobody in consultation'**
  String get nobodyInConsultation;

  /// No description provided for @nobodyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nobody waiting'**
  String get nobodyWaiting;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @notAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Not available right now'**
  String get notAvailableNow;

  /// No description provided for @notEligibleBody.
  ///
  /// In en, this message translates to:
  /// **'{department} work is only for {roles}. Please sign in with an account that has one of these roles.'**
  String notEligibleBody(String department, String roles);

  /// No description provided for @notEligibleForPage.
  ///
  /// In en, this message translates to:
  /// **'You are not eligible for that page'**
  String get notEligibleForPage;

  /// No description provided for @notEligibleForPageBody.
  ///
  /// In en, this message translates to:
  /// **'{module} is not open to your role in this hospital.'**
  String notEligibleForPageBody(String module);

  /// No description provided for @notEligibleTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not eligible for this work'**
  String get notEligibleTitle;

  /// No description provided for @notMemberOfAnyHospital.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of any hospital yet.'**
  String get notMemberOfAnyHospital;

  /// No description provided for @notScheduled.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled'**
  String get notScheduled;

  /// No description provided for @notSignedInSignIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in · Sign in'**
  String get notSignedInSignIn;

  /// No description provided for @notVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get notVerified;

  /// No description provided for @noteAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get noteAssessment;

  /// No description provided for @noteChiefComplaint.
  ///
  /// In en, this message translates to:
  /// **'Chief complaint'**
  String get noteChiefComplaint;

  /// No description provided for @noteCurrentMedications.
  ///
  /// In en, this message translates to:
  /// **'Current medications'**
  String get noteCurrentMedications;

  /// No description provided for @noteExamination.
  ///
  /// In en, this message translates to:
  /// **'Examination'**
  String get noteExamination;

  /// No description provided for @noteNeedsOneSection.
  ///
  /// In en, this message translates to:
  /// **'Write at least one part of the note.'**
  String get noteNeedsOneSection;

  /// No description provided for @noteOther.
  ///
  /// In en, this message translates to:
  /// **'Other notes'**
  String get noteOther;

  /// No description provided for @notePastHistory.
  ///
  /// In en, this message translates to:
  /// **'Past history'**
  String get notePastHistory;

  /// No description provided for @notePlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get notePlan;

  /// No description provided for @notePresentIllness.
  ///
  /// In en, this message translates to:
  /// **'History of present illness'**
  String get notePresentIllness;

  /// No description provided for @noteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved by the hospital system.'**
  String get noteSaved;

  /// No description provided for @noteText.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteText;

  /// No description provided for @noteTextRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the note first.'**
  String get noteTextRequired;

  /// No description provided for @noteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the note under {count} characters.'**
  String noteTooLong(int count);

  /// No description provided for @noteType.
  ///
  /// In en, this message translates to:
  /// **'Note type'**
  String get noteType;

  /// No description provided for @noteTypeCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get noteTypeCommunication;

  /// No description provided for @noteTypeEducation.
  ///
  /// In en, this message translates to:
  /// **'Patient education'**
  String get noteTypeEducation;

  /// No description provided for @noteTypeHandoff.
  ///
  /// In en, this message translates to:
  /// **'Shift handoff'**
  String get noteTypeHandoff;

  /// No description provided for @noteTypeIncident.
  ///
  /// In en, this message translates to:
  /// **'Incident report'**
  String get noteTypeIncident;

  /// No description provided for @noteTypeProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress note'**
  String get noteTypeProgress;

  /// No description provided for @notesAreFinal.
  ///
  /// In en, this message translates to:
  /// **'Saved notes cannot be edited. To correct one, add a new note.'**
  String get notesAreFinal;

  /// No description provided for @nothingLeftToDispense.
  ///
  /// In en, this message translates to:
  /// **'Nothing is left to dispense on this prescription.'**
  String get nothingLeftToDispense;

  /// No description provided for @nothingNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention'**
  String get nothingNeedsAttention;

  /// No description provided for @nothingNeedsAttentionText.
  ///
  /// In en, this message translates to:
  /// **'No waiting patients, urgent tests or active emergencies right now.'**
  String get nothingNeedsAttentionText;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Messages from your hospital. Open one to see the page it is about.'**
  String get notificationsIntro;

  /// No description provided for @nowServing.
  ///
  /// In en, this message translates to:
  /// **'Now serving'**
  String get nowServing;

  /// No description provided for @nowServingToken.
  ///
  /// In en, this message translates to:
  /// **'Now serving token {token}'**
  String nowServingToken(String token);

  /// No description provided for @nurseProfileMissing.
  ///
  /// In en, this message translates to:
  /// **'No nurse profile is linked to your login at this hospital. Ask the hospital Admin to link it.'**
  String get nurseProfileMissing;

  /// No description provided for @nursingNotes.
  ///
  /// In en, this message translates to:
  /// **'Nursing notes'**
  String get nursingNotes;

  /// No description provided for @onThisStay.
  ///
  /// In en, this message translates to:
  /// **'This admission'**
  String get onThisStay;

  /// No description provided for @opdVisitOn.
  ///
  /// In en, this message translates to:
  /// **'OPD visit · {date}'**
  String opdVisitOn(String date);

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @openConsultation.
  ///
  /// In en, this message translates to:
  /// **'Open consultation'**
  String get openConsultation;

  /// No description provided for @openNavigation.
  ///
  /// In en, this message translates to:
  /// **'Open navigation'**
  String get openNavigation;

  /// No description provided for @openPatientRecord.
  ///
  /// In en, this message translates to:
  /// **'Open patient record'**
  String get openPatientRecord;

  /// No description provided for @openTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get openTasks;

  /// No description provided for @openVisits.
  ///
  /// In en, this message translates to:
  /// **'Open visits'**
  String get openVisits;

  /// No description provided for @operations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get operations;

  /// No description provided for @opsBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to list'**
  String get opsBackToList;

  /// No description provided for @opsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved by the hospital system.'**
  String get opsSaved;

  /// No description provided for @opsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get opsSearch;

  /// No description provided for @opsStepRefused.
  ///
  /// In en, this message translates to:
  /// **'The hospital system did not allow this step for the record as it is now. Refresh to see its current state.'**
  String get opsStepRefused;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @orderLabTest.
  ///
  /// In en, this message translates to:
  /// **'Order lab test'**
  String get orderLabTest;

  /// No description provided for @orderedBy.
  ///
  /// In en, this message translates to:
  /// **'Ordered by'**
  String get orderedBy;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get otpLabel;

  /// No description provided for @otpPrintedOnServer.
  ///
  /// In en, this message translates to:
  /// **'Development server: the code is printed in the server log, not sent by SMS.'**
  String get otpPrintedOnServer;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit OTP sent to {phone}'**
  String otpSentTo(String phone);

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @outstandingBalance.
  ///
  /// In en, this message translates to:
  /// **'Outstanding balance'**
  String get outstandingBalance;

  /// No description provided for @overrideReason.
  ///
  /// In en, this message translates to:
  /// **'Reason to prescribe anyway'**
  String get overrideReason;

  /// No description provided for @overrideReasonHint.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters. It is recorded with the prescription.'**
  String overrideReasonHint(int count);

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with your new password.'**
  String get passwordUpdated;

  /// No description provided for @pastVisits.
  ///
  /// In en, this message translates to:
  /// **'Past visits'**
  String get pastVisits;

  /// No description provided for @patientDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your records could not be loaded. Check your connection and try again.'**
  String get patientDataUnavailable;

  /// No description provided for @patientHomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Your queue token, appointments, prescriptions, reports and bills in one place.'**
  String get patientHomeIntro;

  /// No description provided for @patientId.
  ///
  /// In en, this message translates to:
  /// **'Patient ID'**
  String get patientId;

  /// No description provided for @patientLabel.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patientLabel;

  /// No description provided for @patientNavAppointments.
  ///
  /// In en, this message translates to:
  /// **'My Appointments'**
  String get patientNavAppointments;

  /// No description provided for @patientNavBills.
  ///
  /// In en, this message translates to:
  /// **'My Bills'**
  String get patientNavBills;

  /// No description provided for @patientNavConsent.
  ///
  /// In en, this message translates to:
  /// **'Notifications / Consent'**
  String get patientNavConsent;

  /// No description provided for @patientNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get patientNavHome;

  /// No description provided for @patientNavLab.
  ///
  /// In en, this message translates to:
  /// **'My Lab Reports'**
  String get patientNavLab;

  /// No description provided for @patientNavNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get patientNavNotifications;

  /// No description provided for @patientNavPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'My Prescriptions'**
  String get patientNavPrescriptions;

  /// No description provided for @patientNavQueue.
  ///
  /// In en, this message translates to:
  /// **'My Queue / Token'**
  String get patientNavQueue;

  /// No description provided for @patientNavRecords.
  ///
  /// In en, this message translates to:
  /// **'My Medical Records'**
  String get patientNavRecords;

  /// No description provided for @patientNotInCare.
  ///
  /// In en, this message translates to:
  /// **'You cannot open this record'**
  String get patientNotInCare;

  /// No description provided for @patientNotInCareHint.
  ///
  /// In en, this message translates to:
  /// **'The hospital system shows a doctor only the patients in their care at this hospital.'**
  String get patientNotInCareHint;

  /// No description provided for @patientPortal.
  ///
  /// In en, this message translates to:
  /// **'Patient portal'**
  String get patientPortal;

  /// No description provided for @patientProfile.
  ///
  /// In en, this message translates to:
  /// **'Patient profile'**
  String get patientProfile;

  /// No description provided for @patientSignIn.
  ///
  /// In en, this message translates to:
  /// **'Patient sign in'**
  String get patientSignIn;

  /// No description provided for @patientSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Patients see their own appointments, prescriptions, reports and bills.'**
  String get patientSignInIntro;

  /// No description provided for @patientsInCare.
  ///
  /// In en, this message translates to:
  /// **'Patients in care'**
  String get patientsInCare;

  /// No description provided for @payAtHospital.
  ///
  /// In en, this message translates to:
  /// **'Bills are paid at the hospital'**
  String get payAtHospital;

  /// No description provided for @payAtHospitalBody.
  ///
  /// In en, this message translates to:
  /// **'Online payment is not available yet. Payments made at the billing desk appear here.'**
  String get payAtHospitalBody;

  /// No description provided for @paymentBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get paymentBankTransfer;

  /// No description provided for @paymentCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentCard;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistory;

  /// No description provided for @paymentUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get paymentUpi;

  /// No description provided for @pendingPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions to dispense'**
  String get pendingPrescriptions;

  /// No description provided for @pendingTasks.
  ///
  /// In en, this message translates to:
  /// **'Pending tasks'**
  String get pendingTasks;

  /// No description provided for @pharmacyActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get pharmacyActivity;

  /// No description provided for @pharmacyIntro.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions to dispense, medicine stock and recent activity at this hospital.'**
  String get pharmacyIntro;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @pickerChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get pickerChange;

  /// No description provided for @pickerTypeMore.
  ///
  /// In en, this message translates to:
  /// **'Type at least {count} characters.'**
  String pickerTypeMore(int count);

  /// No description provided for @platformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get platformAndroid;

  /// No description provided for @platformIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone / iPad'**
  String get platformIos;

  /// No description provided for @platformOther.
  ///
  /// In en, this message translates to:
  /// **'Other device'**
  String get platformOther;

  /// No description provided for @platformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web browser'**
  String get platformWeb;

  /// No description provided for @positionShort.
  ///
  /// In en, this message translates to:
  /// **'position {position}'**
  String positionShort(String position);

  /// No description provided for @prescribeAnyway.
  ///
  /// In en, this message translates to:
  /// **'Prescribe anyway'**
  String get prescribeAnyway;

  /// No description provided for @prescribedIssuedLeft.
  ///
  /// In en, this message translates to:
  /// **'Prescribed {prescribed} · Issued {issued} · Left {left}'**
  String prescribedIssuedLeft(int prescribed, int issued, int left);

  /// No description provided for @prescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get prescription;

  /// No description provided for @prescriptionCancelledNoDispense.
  ///
  /// In en, this message translates to:
  /// **'This prescription was cancelled; it cannot be dispensed.'**
  String get prescriptionCancelledNoDispense;

  /// No description provided for @prescriptionCode.
  ///
  /// In en, this message translates to:
  /// **'RX-{id}'**
  String prescriptionCode(int id);

  /// No description provided for @prescriptionFreeTextNote.
  ///
  /// In en, this message translates to:
  /// **'Write each medicine as on the web form. Medicines the hospital keeps are suggested as you type; any other name can still be written.'**
  String get prescriptionFreeTextNote;

  /// No description provided for @prescriptionMaybeSaved.
  ///
  /// In en, this message translates to:
  /// **'This prescription may already be saved. Check the list below before saving again.'**
  String get prescriptionMaybeSaved;

  /// No description provided for @prescriptionNeedsVerification.
  ///
  /// In en, this message translates to:
  /// **'This paper prescription must be verified by a second pharmacist or an Admin before it is dispensed.'**
  String get prescriptionNeedsVerification;

  /// No description provided for @prescriptionQueue.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get prescriptionQueue;

  /// No description provided for @prescriptionSaved.
  ///
  /// In en, this message translates to:
  /// **'Prescription #{id} saved by the hospital system.'**
  String prescriptionSaved(String id);

  /// No description provided for @prescriptionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Medicines your doctors have prescribed.'**
  String get prescriptionsIntro;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @priorityRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get priorityRoutine;

  /// No description provided for @priorityStat.
  ///
  /// In en, this message translates to:
  /// **'STAT'**
  String get priorityStat;

  /// No description provided for @profileChangesAtHospital.
  ///
  /// In en, this message translates to:
  /// **'To change your details, please contact the hospital reception.'**
  String get profileChangesAtHospital;

  /// No description provided for @profileIntro.
  ///
  /// In en, this message translates to:
  /// **'Your details as the hospital has recorded them.'**
  String get profileIntro;

  /// No description provided for @profileMenuFor.
  ///
  /// In en, this message translates to:
  /// **'Profile menu for {name}'**
  String profileMenuFor(String name);

  /// No description provided for @qualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get qualification;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @quantityNow.
  ///
  /// In en, this message translates to:
  /// **'Quantity to issue now'**
  String get quantityNow;

  /// No description provided for @queueCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get queueCall;

  /// No description provided for @queueComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get queueComplete;

  /// No description provided for @queueDoctorBusy.
  ///
  /// In en, this message translates to:
  /// **'This doctor already has a patient in consultation. Complete that one first.'**
  String get queueDoctorBusy;

  /// No description provided for @queueFinishedToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No token finished today} =1{1 token finished today} other{{count} tokens finished today}}'**
  String queueFinishedToday(int count);

  /// No description provided for @queueIntro.
  ///
  /// In en, this message translates to:
  /// **'Your place in today\'s consultation queue. This page checks again every 30 seconds while it is open.'**
  String get queueIntro;

  /// No description provided for @queueMoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Token #{token} will leave the queue. The patient may be notified by the hospital system.'**
  String queueMoveConfirm(String token);

  /// No description provided for @queueMoveFailed.
  ///
  /// In en, this message translates to:
  /// **'The queue could not be updated'**
  String get queueMoveFailed;

  /// No description provided for @queueNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get queueNoShow;

  /// No description provided for @queuePosition.
  ///
  /// In en, this message translates to:
  /// **'Position in queue'**
  String get queuePosition;

  /// No description provided for @queueSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get queueSkip;

  /// No description provided for @queueStartConsultation.
  ///
  /// In en, this message translates to:
  /// **'Start consultation'**
  String get queueStartConsultation;

  /// No description provided for @queueStatus.
  ///
  /// In en, this message translates to:
  /// **'Queue status'**
  String get queueStatus;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @reasonForVisit.
  ///
  /// In en, this message translates to:
  /// **'Reason for visit'**
  String get reasonForVisit;

  /// No description provided for @reasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get reasonRequired;

  /// No description provided for @recentConsultations.
  ///
  /// In en, this message translates to:
  /// **'Recent consultations'**
  String get recentConsultations;

  /// No description provided for @recentDispensing.
  ///
  /// In en, this message translates to:
  /// **'Recent dispensing'**
  String get recentDispensing;

  /// No description provided for @recentLabReports.
  ///
  /// In en, this message translates to:
  /// **'Recent lab reports'**
  String get recentLabReports;

  /// No description provided for @recentNursingActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent nursing activity'**
  String get recentNursingActivity;

  /// No description provided for @recentPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Recent prescriptions'**
  String get recentPrescriptions;

  /// No description provided for @recentStockMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent stock movements'**
  String get recentStockMovements;

  /// No description provided for @recentlyRegistered.
  ///
  /// In en, this message translates to:
  /// **'Recently registered patients'**
  String get recentlyRegistered;

  /// No description provided for @receptionAppointmentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Bookings at this hospital. Check patients in to give them a queue token.'**
  String get receptionAppointmentsIntro;

  /// No description provided for @receptionCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} is checked in. Token #{token}.'**
  String receptionCheckedIn(String name, String token);

  /// No description provided for @receptionCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get receptionCheckIn;

  /// No description provided for @receptionLink.
  ///
  /// In en, this message translates to:
  /// **'Register at this hospital'**
  String get receptionLink;

  /// No description provided for @receptionLinked.
  ///
  /// In en, this message translates to:
  /// **'{name} is now registered here. Patient ID: {uhid}'**
  String receptionLinked(String name, String uhid);

  /// No description provided for @receptionLinkIntro.
  ///
  /// In en, this message translates to:
  /// **'For a patient who already has an account, for example from the patient app. Ask for their mobile number and date of birth.'**
  String get receptionLinkIntro;

  /// No description provided for @receptionLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Register an existing patient here'**
  String get receptionLinkTitle;

  /// No description provided for @receptionMultipleMatch.
  ///
  /// In en, this message translates to:
  /// **'More than one patient has this mobile number and date of birth. Ask the patient to join from the patient app.'**
  String get receptionMultipleMatch;

  /// No description provided for @receptionNoAppointments.
  ///
  /// In en, this message translates to:
  /// **'No bookings on this day.'**
  String get receptionNoAppointments;

  /// No description provided for @receptionNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No patient has this mobile number and date of birth. Register them as new.'**
  String get receptionNoMatch;

  /// No description provided for @receptionNoResults.
  ///
  /// In en, this message translates to:
  /// **'No patient found.'**
  String get receptionNoResults;

  /// No description provided for @receptionPatientsIntro.
  ///
  /// In en, this message translates to:
  /// **'Find a patient, register a new one, or register an existing patient at this hospital.'**
  String get receptionPatientsIntro;

  /// No description provided for @receptionPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 10-digit mobile number.'**
  String get receptionPhoneInvalid;

  /// No description provided for @receptionPortalAccount.
  ///
  /// In en, this message translates to:
  /// **'This mobile number already has a patient app account. Register that patient here with their date of birth below.'**
  String get receptionPortalAccount;

  /// No description provided for @receptionPossibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A patient with this mobile number is already registered here. Check the list, or register anyway if this is a different person.'**
  String get receptionPossibleDuplicate;

  /// No description provided for @receptionQueueIntro.
  ///
  /// In en, this message translates to:
  /// **'Today\'s queue at this hospital. Doctors call and see patients from their own queue.'**
  String get receptionQueueIntro;

  /// No description provided for @receptionRegister.
  ///
  /// In en, this message translates to:
  /// **'Register patient'**
  String get receptionRegister;

  /// No description provided for @receptionRegisterAnyway.
  ///
  /// In en, this message translates to:
  /// **'Register anyway'**
  String get receptionRegisterAnyway;

  /// No description provided for @receptionRegistered.
  ///
  /// In en, this message translates to:
  /// **'{name} is registered. Patient ID: {uhid}'**
  String receptionRegistered(String name, String uhid);

  /// No description provided for @receptionRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Register a new patient'**
  String get receptionRegisterTitle;

  /// No description provided for @receptionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get receptionSearch;

  /// No description provided for @receptionSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, mobile number or patient ID'**
  String get receptionSearchHint;

  /// No description provided for @recordOn.
  ///
  /// In en, this message translates to:
  /// **'Record on'**
  String get recordOn;

  /// No description provided for @recordSignedNoChange.
  ///
  /// In en, this message translates to:
  /// **'This record is signed and cannot be changed. Add a new record instead.'**
  String get recordSignedNoChange;

  /// No description provided for @referenceRange.
  ///
  /// In en, this message translates to:
  /// **'Reference range'**
  String get referenceRange;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh'**
  String get refreshFailed;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refund;

  /// No description provided for @registerAtHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital to register at'**
  String get registerAtHospital;

  /// No description provided for @registerIntro.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts are created by invitation from your hospital.'**
  String get registerIntro;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your patient account'**
  String get registerTitle;

  /// No description provided for @registeredInTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} registered in total'**
  String registeredInTotal(String count);

  /// No description provided for @registration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get registration;

  /// No description provided for @releasedOn.
  ///
  /// In en, this message translates to:
  /// **'Released on'**
  String get releasedOn;

  /// No description provided for @releasedResults.
  ///
  /// In en, this message translates to:
  /// **'Released results'**
  String get releasedResults;

  /// No description provided for @remarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarks;

  /// No description provided for @removeMedicine.
  ///
  /// In en, this message translates to:
  /// **'Remove medicine'**
  String get removeMedicine;

  /// No description provided for @reorderLevel.
  ///
  /// In en, this message translates to:
  /// **'Reorder level'**
  String get reorderLevel;

  /// No description provided for @reportNotes.
  ///
  /// In en, this message translates to:
  /// **'Report notes'**
  String get reportNotes;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @resetCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If an active staff account matches, a code was sent to its registered mobile number or email address.'**
  String get resetCodeSent;

  /// No description provided for @resetConfirmIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from the SMS and choose a new password.'**
  String get resetConfirmIntro;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get resetPasswordTitle;

  /// No description provided for @resetRequestIntro.
  ///
  /// In en, this message translates to:
  /// **'A code is sent to the mobile number registered on your staff account.'**
  String get resetRequestIntro;

  /// No description provided for @restoreFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in is kept on this device. Check the connection and try again, or sign out.'**
  String get restoreFailedBody;

  /// No description provided for @restoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the hospital server'**
  String get restoreFailedTitle;

  /// No description provided for @restoringSession.
  ///
  /// In en, this message translates to:
  /// **'Opening your session…'**
  String get restoringSession;

  /// No description provided for @resultNotReleased.
  ///
  /// In en, this message translates to:
  /// **'Result not released yet'**
  String get resultNotReleased;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleBillingStaff.
  ///
  /// In en, this message translates to:
  /// **'Billing Staff'**
  String get roleBillingStaff;

  /// No description provided for @roleBloodBankStaff.
  ///
  /// In en, this message translates to:
  /// **'Blood Bank Staff'**
  String get roleBloodBankStaff;

  /// No description provided for @roleCompounder.
  ///
  /// In en, this message translates to:
  /// **'Compounder'**
  String get roleCompounder;

  /// No description provided for @roleDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get roleDoctor;

  /// No description provided for @roleHomeBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing today'**
  String get roleHomeBilling;

  /// No description provided for @roleHomeBloodBank.
  ///
  /// In en, this message translates to:
  /// **'Blood bank today'**
  String get roleHomeBloodBank;

  /// No description provided for @roleHomeDoctor.
  ///
  /// In en, this message translates to:
  /// **'Your clinic today'**
  String get roleHomeDoctor;

  /// No description provided for @roleHomeLaboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory today'**
  String get roleHomeLaboratory;

  /// No description provided for @roleHomeNurse.
  ///
  /// In en, this message translates to:
  /// **'Your ward today'**
  String get roleHomeNurse;

  /// No description provided for @roleHomePharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy today'**
  String get roleHomePharmacy;

  /// No description provided for @roleHomeReceptionist.
  ///
  /// In en, this message translates to:
  /// **'Front desk today'**
  String get roleHomeReceptionist;

  /// No description provided for @roleHomeStore.
  ///
  /// In en, this message translates to:
  /// **'Store today'**
  String get roleHomeStore;

  /// No description provided for @roleHospitalManager.
  ///
  /// In en, this message translates to:
  /// **'Hospital Manager'**
  String get roleHospitalManager;

  /// No description provided for @roleInventoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Inventory Staff'**
  String get roleInventoryStaff;

  /// No description provided for @roleLabStaff.
  ///
  /// In en, this message translates to:
  /// **'Lab Staff'**
  String get roleLabStaff;

  /// No description provided for @roleNurse.
  ///
  /// In en, this message translates to:
  /// **'Nurse'**
  String get roleNurse;

  /// No description provided for @rolePharmacist.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist'**
  String get rolePharmacist;

  /// No description provided for @roleReceptionist.
  ///
  /// In en, this message translates to:
  /// **'Receptionist'**
  String get roleReceptionist;

  /// No description provided for @roomNumber.
  ///
  /// In en, this message translates to:
  /// **'Room {room}'**
  String roomNumber(String room);

  /// No description provided for @route.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get route;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @saveNoteDraft.
  ///
  /// In en, this message translates to:
  /// **'Save note as draft'**
  String get saveNoteDraft;

  /// No description provided for @saveVitals.
  ///
  /// In en, this message translates to:
  /// **'Save vitals'**
  String get saveVitals;

  /// No description provided for @scheduledFor.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for'**
  String get scheduledFor;

  /// No description provided for @searchByNameOrCity.
  ///
  /// In en, this message translates to:
  /// **'Search by name or city'**
  String get searchByNameOrCity;

  /// No description provided for @searchHospitals.
  ///
  /// In en, this message translates to:
  /// **'Search hospitals'**
  String get searchHospitals;

  /// No description provided for @searchMedicinesHint.
  ///
  /// In en, this message translates to:
  /// **'Search medicines by name'**
  String get searchMedicinesHint;

  /// No description provided for @searchPages.
  ///
  /// In en, this message translates to:
  /// **'Search pages'**
  String get searchPages;

  /// No description provided for @searchPatientName.
  ///
  /// In en, this message translates to:
  /// **'Search by patient name'**
  String get searchPatientName;

  /// No description provided for @searchPatientsHint.
  ///
  /// In en, this message translates to:
  /// **'Name, mobile number or UHID'**
  String get searchPatientsHint;

  /// No description provided for @searchPrescriptionsHint.
  ///
  /// In en, this message translates to:
  /// **'RX number, patient name or UHID'**
  String get searchPrescriptionsHint;

  /// No description provided for @searchWardPatients.
  ///
  /// In en, this message translates to:
  /// **'Search by name, ward or bed'**
  String get searchWardPatients;

  /// No description provided for @selectDoctor.
  ///
  /// In en, this message translates to:
  /// **'Select doctor'**
  String get selectDoctor;

  /// No description provided for @selectHospital.
  ///
  /// In en, this message translates to:
  /// **'Select hospital'**
  String get selectHospital;

  /// No description provided for @selectHospitalForDashboard.
  ///
  /// In en, this message translates to:
  /// **'Select a hospital from the header to see its dashboard.'**
  String get selectHospitalForDashboard;

  /// No description provided for @selectHospitalTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Hospital'**
  String get selectHospitalTitle;

  /// No description provided for @selectedHospital.
  ///
  /// In en, this message translates to:
  /// **'Selected hospital'**
  String get selectedHospital;

  /// No description provided for @sendEmailOtp.
  ///
  /// In en, this message translates to:
  /// **'Send Email OTP'**
  String get sendEmailOtp;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @sendResetCode.
  ///
  /// In en, this message translates to:
  /// **'Send reset code'**
  String get sendResetCode;

  /// No description provided for @serverConnection.
  ///
  /// In en, this message translates to:
  /// **'Server connection'**
  String get serverConnection;

  /// No description provided for @serverConnectionText.
  ///
  /// In en, this message translates to:
  /// **'Check that this device can reach the hospital server.'**
  String get serverConnectionText;

  /// No description provided for @sessionEndedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get sessionEndedNotice;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get setNewPassword;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @shiftEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get shiftEvening;

  /// No description provided for @shiftMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get shiftMorning;

  /// No description provided for @shiftNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get shiftNight;

  /// No description provided for @showingFirstOf.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {shown} of {total}. Search to narrow the list.'**
  String showingFirstOf(int shown, int total);

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInMethod.
  ///
  /// In en, this message translates to:
  /// **'Sign-in method'**
  String get signInMethod;

  /// No description provided for @signInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign-in required'**
  String get signInRequired;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInToOpen.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a staff account that may open {module}.'**
  String signInToOpen(String module);

  /// No description provided for @signInToSee.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see'**
  String get signInToSee;

  /// No description provided for @signInUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Staff and patient sign-in come with the next app update. Until then, use the web app to sign in.'**
  String get signInUnavailableBody;

  /// No description provided for @signInUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not in this app version yet'**
  String get signInUnavailableTitle;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutDevice;

  /// No description provided for @signOutDeviceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign this device out?'**
  String get signOutDeviceConfirm;

  /// No description provided for @signOutEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get signOutEverywhere;

  /// No description provided for @signOutEverywhereConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of every device, including this one?'**
  String get signOutEverywhereConfirm;

  /// No description provided for @signRecord.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get signRecord;

  /// No description provided for @signRecordBody.
  ///
  /// In en, this message translates to:
  /// **'A signed record is final. Corrections are added as new records.'**
  String get signRecordBody;

  /// No description provided for @signRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign this record?'**
  String get signRecordTitle;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @signedInDevices.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get signedInDevices;

  /// No description provided for @signedInDevicesIntro.
  ///
  /// In en, this message translates to:
  /// **'Devices where your account is signed in. Sign out any you don\'t recognise.'**
  String get signedInDevicesIntro;

  /// No description provided for @signedOn.
  ///
  /// In en, this message translates to:
  /// **'Signed {date}'**
  String signedOn(String date);

  /// No description provided for @sixDigitCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get sixDigitCode;

  /// No description provided for @skipTokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip this token?'**
  String get skipTokenTitle;

  /// No description provided for @somePatientDataUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some of your records could not be loaded.'**
  String get somePatientDataUnavailable;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @specialization.
  ///
  /// In en, this message translates to:
  /// **'Specialisation'**
  String get specialization;

  /// No description provided for @staffAccessEnded.
  ///
  /// In en, this message translates to:
  /// **'Access ended'**
  String get staffAccessEnded;

  /// No description provided for @staffIntro.
  ///
  /// In en, this message translates to:
  /// **'Staff with access to this hospital.'**
  String get staffIntro;

  /// No description provided for @staffInvitePending.
  ///
  /// In en, this message translates to:
  /// **'Invite pending'**
  String get staffInvitePending;

  /// No description provided for @staffManagersOnly.
  ///
  /// In en, this message translates to:
  /// **'Only this hospital\'s Admin or Hospital Manager can see the staff list.'**
  String get staffManagersOnly;

  /// No description provided for @staffNone.
  ///
  /// In en, this message translates to:
  /// **'No staff found.'**
  String get staffNone;

  /// No description provided for @staffPortal.
  ///
  /// In en, this message translates to:
  /// **'Staff portal'**
  String get staffPortal;

  /// No description provided for @staffSearch.
  ///
  /// In en, this message translates to:
  /// **'Search staff by name or employee ID'**
  String get staffSearch;

  /// No description provided for @staffSignIn.
  ///
  /// In en, this message translates to:
  /// **'Staff sign in'**
  String get staffSignIn;

  /// No description provided for @staffSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Use your hospital staff account.'**
  String get staffSignInIntro;

  /// No description provided for @startConsultation.
  ///
  /// In en, this message translates to:
  /// **'Start consultation'**
  String get startConsultation;

  /// No description provided for @startTask.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startTask;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @statusAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get statusAcknowledged;

  /// No description provided for @statusAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Admitted'**
  String get statusAdmitted;

  /// No description provided for @statusCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get statusCalled;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get statusCheckedIn;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusDeferred.
  ///
  /// In en, this message translates to:
  /// **'Deferred'**
  String get statusDeferred;

  /// No description provided for @statusDischargeInitiated.
  ///
  /// In en, this message translates to:
  /// **'Discharge initiated'**
  String get statusDischargeInitiated;

  /// No description provided for @statusDischarged.
  ///
  /// In en, this message translates to:
  /// **'Discharged'**
  String get statusDischarged;

  /// No description provided for @statusDispensed.
  ///
  /// In en, this message translates to:
  /// **'Dispensed'**
  String get statusDispensed;

  /// No description provided for @statusInConsultation.
  ///
  /// In en, this message translates to:
  /// **'In consultation'**
  String get statusInConsultation;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'No show'**
  String get statusNoShow;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusPartiallyDispensed.
  ///
  /// In en, this message translates to:
  /// **'Partly dispensed'**
  String get statusPartiallyDispensed;

  /// No description provided for @statusPartiallyPaid.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get statusPartiallyPaid;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get statusReleased;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusUnpaid;

  /// No description provided for @statusUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get statusUrgent;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @stepChooseSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose a slot'**
  String get stepChooseSlot;

  /// No description provided for @stepChooseSlotText.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and an available time.'**
  String get stepChooseSlotText;

  /// No description provided for @stepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get stepConfirm;

  /// No description provided for @stepConfirmText.
  ///
  /// In en, this message translates to:
  /// **'Sign in to confirm the booking.'**
  String get stepConfirmText;

  /// No description provided for @stepSelectDoctor.
  ///
  /// In en, this message translates to:
  /// **'Select doctor'**
  String get stepSelectDoctor;

  /// No description provided for @stepSelectDoctorText.
  ///
  /// In en, this message translates to:
  /// **'Choose a department and doctor.'**
  String get stepSelectDoctorText;

  /// No description provided for @stepSelectHospitalText.
  ///
  /// In en, this message translates to:
  /// **'Pick where you want to be seen.'**
  String get stepSelectHospitalText;

  /// No description provided for @stockAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get stockAdjust;

  /// No description provided for @stockBatch.
  ///
  /// In en, this message translates to:
  /// **'Stock batch'**
  String get stockBatch;

  /// No description provided for @stockChangedByStore.
  ///
  /// In en, this message translates to:
  /// **'Stock is read-only here. It changes only when medicines are dispensed or received, or when the store (Admin, Hospital Manager or Inventory Staff) corrects it.'**
  String get stockChangedByStore;

  /// No description provided for @stockIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get stockIn;

  /// No description provided for @stockMovements.
  ///
  /// In en, this message translates to:
  /// **'Stock movements'**
  String get stockMovements;

  /// No description provided for @stockOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get stockOut;

  /// No description provided for @substitute.
  ///
  /// In en, this message translates to:
  /// **'Substitute'**
  String get substitute;

  /// No description provided for @substituteFor.
  ///
  /// In en, this message translates to:
  /// **'instead of {medicine}'**
  String substituteFor(String medicine);

  /// No description provided for @substituteReason.
  ///
  /// In en, this message translates to:
  /// **'Why is a substitute given?'**
  String get substituteReason;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @switchingHospitalNote.
  ///
  /// In en, this message translates to:
  /// **'Switching hospital changes every list you see to that hospital\'s records.'**
  String get switchingHospitalNote;

  /// No description provided for @tabEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get tabEmail;

  /// No description provided for @tabFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tabFamily;

  /// No description provided for @tabMobileOtp.
  ///
  /// In en, this message translates to:
  /// **'Mobile OTP'**
  String get tabMobileOtp;

  /// No description provided for @tabTokenId.
  ///
  /// In en, this message translates to:
  /// **'Token / ID'**
  String get tabTokenId;

  /// No description provided for @testDate.
  ///
  /// In en, this message translates to:
  /// **'Test date'**
  String get testDate;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @tileAppointmentsToday.
  ///
  /// In en, this message translates to:
  /// **'Appointments today'**
  String get tileAppointmentsToday;

  /// No description provided for @tileBedsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Beds available'**
  String get tileBedsAvailable;

  /// No description provided for @tileBillingPending.
  ///
  /// In en, this message translates to:
  /// **'Invoices awaiting payment'**
  String get tileBillingPending;

  /// No description provided for @tileCollectedToday.
  ///
  /// In en, this message translates to:
  /// **'Collected today'**
  String get tileCollectedToday;

  /// No description provided for @tileCurrentAdmissions.
  ///
  /// In en, this message translates to:
  /// **'Current admissions'**
  String get tileCurrentAdmissions;

  /// No description provided for @tileLabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lab tests completed'**
  String get tileLabCompleted;

  /// No description provided for @tileLabPending.
  ///
  /// In en, this message translates to:
  /// **'Lab tests pending'**
  String get tileLabPending;

  /// No description provided for @tileLabUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent lab tests'**
  String get tileLabUrgent;

  /// No description provided for @tilePatientsToday.
  ///
  /// In en, this message translates to:
  /// **'Patients registered today'**
  String get tilePatientsToday;

  /// No description provided for @tileWaitingInQueue.
  ///
  /// In en, this message translates to:
  /// **'Waiting in queue'**
  String get tileWaitingInQueue;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @toDispense.
  ///
  /// In en, this message translates to:
  /// **'To dispense'**
  String get toDispense;

  /// No description provided for @todayAtAGlance.
  ///
  /// In en, this message translates to:
  /// **'Today at a glance'**
  String get todayAtAGlance;

  /// No description provided for @todaysAppointments.
  ///
  /// In en, this message translates to:
  /// **'Today\'s appointments'**
  String get todaysAppointments;

  /// No description provided for @todaysPatientFlow.
  ///
  /// In en, this message translates to:
  /// **'Today\'s patient flow'**
  String get todaysPatientFlow;

  /// No description provided for @todaysShift.
  ///
  /// In en, this message translates to:
  /// **'Today\'s duty'**
  String get todaysShift;

  /// No description provided for @tokenCalled.
  ///
  /// In en, this message translates to:
  /// **'Your token has been called'**
  String get tokenCalled;

  /// No description provided for @tokenCalledBody.
  ///
  /// In en, this message translates to:
  /// **'Please go to the consultation area now.'**
  String get tokenCalledBody;

  /// No description provided for @tokenIdHint.
  ///
  /// In en, this message translates to:
  /// **'Use the patient ID from registration together with your account password.'**
  String get tokenIdHint;

  /// No description provided for @tokenIdIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your token number or hospital patient ID'**
  String get tokenIdIntro;

  /// No description provided for @tokenInConsultation.
  ///
  /// In en, this message translates to:
  /// **'You are with the doctor now. Your consultation is in progress.'**
  String get tokenInConsultation;

  /// No description provided for @tokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get tokenLabel;

  /// No description provided for @tokenNext.
  ///
  /// In en, this message translates to:
  /// **'You are next. The doctor will see you shortly.'**
  String get tokenNext;

  /// No description provided for @tokenNumber.
  ///
  /// In en, this message translates to:
  /// **'Token {number}'**
  String tokenNumber(String number);

  /// No description provided for @tokenOrPatientId.
  ///
  /// In en, this message translates to:
  /// **'Token Number / Patient ID'**
  String get tokenOrPatientId;

  /// No description provided for @totalMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicine batches'**
  String get totalMedicines;

  /// No description provided for @triageCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get triageCritical;

  /// No description provided for @triageEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get triageEmergency;

  /// No description provided for @triageNonUrgent.
  ///
  /// In en, this message translates to:
  /// **'Non-urgent'**
  String get triageNonUrgent;

  /// No description provided for @triageSemiUrgent.
  ///
  /// In en, this message translates to:
  /// **'Semi-urgent'**
  String get triageSemiUrgent;

  /// No description provided for @triageUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get triageUrgent;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @typeModuleName.
  ///
  /// In en, this message translates to:
  /// **'Type a module name…'**
  String get typeModuleName;

  /// No description provided for @typeToSearch.
  ///
  /// In en, this message translates to:
  /// **'Type at least {count} letters to search'**
  String typeToSearch(int count);

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 unread notification} other{You have {count} unread notifications}}'**
  String unreadNotifications(int count);

  /// No description provided for @upcomingAppointments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming appointments'**
  String get upcomingAppointments;

  /// No description provided for @useDifferentNumber.
  ///
  /// In en, this message translates to:
  /// **'Use a different number'**
  String get useDifferentNumber;

  /// No description provided for @usernameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get usernameOrEmail;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get verifyAndContinue;

  /// No description provided for @verifyAndContinueShort.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinueShort;

  /// No description provided for @verifyEmailIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {email}. Then sign in with your email and password.'**
  String verifyEmailIntro(String email);

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOtp;

  /// No description provided for @verifyUsingEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify using Email'**
  String get verifyUsingEmail;

  /// No description provided for @verifyYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verifyYourEmail;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @viewMyAppointments.
  ///
  /// In en, this message translates to:
  /// **'View my appointments'**
  String get viewMyAppointments;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @viewingHospital.
  ///
  /// In en, this message translates to:
  /// **'Showing records at {name}'**
  String viewingHospital(String name);

  /// No description provided for @visitClosedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This visit is closed. Its records are shown read-only.'**
  String get visitClosedReadOnly;

  /// No description provided for @visitNotYourPatient.
  ///
  /// In en, this message translates to:
  /// **'Only this visit\'s doctor can start or complete the consultation.'**
  String get visitNotYourPatient;

  /// No description provided for @visitPatientNotCalled.
  ///
  /// In en, this message translates to:
  /// **'This patient has not been called yet. Call them from the Queue first.'**
  String get visitPatientNotCalled;

  /// No description provided for @visits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get visits;

  /// No description provided for @visitStatusMovedOn.
  ///
  /// In en, this message translates to:
  /// **'This visit has already moved on, so its status was not changed. The page now shows its current status.'**
  String get visitStatusMovedOn;

  /// No description provided for @vitalBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get vitalBloodPressure;

  /// No description provided for @vitalBloodSugar.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar'**
  String get vitalBloodSugar;

  /// No description provided for @vitalDiastolic.
  ///
  /// In en, this message translates to:
  /// **'Diastolic BP'**
  String get vitalDiastolic;

  /// No description provided for @vitalHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get vitalHeight;

  /// No description provided for @vitalNegative.
  ///
  /// In en, this message translates to:
  /// **'Cannot be negative.'**
  String get vitalNegative;

  /// No description provided for @vitalNotANumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number.'**
  String get vitalNotANumber;

  /// No description provided for @vitalPainScore.
  ///
  /// In en, this message translates to:
  /// **'Pain score'**
  String get vitalPainScore;

  /// No description provided for @vitalPulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get vitalPulse;

  /// No description provided for @vitalRespiratoryRate.
  ///
  /// In en, this message translates to:
  /// **'Respiratory rate'**
  String get vitalRespiratoryRate;

  /// No description provided for @vitalSpo2.
  ///
  /// In en, this message translates to:
  /// **'SpO₂'**
  String get vitalSpo2;

  /// No description provided for @vitalSystolic.
  ///
  /// In en, this message translates to:
  /// **'Systolic BP'**
  String get vitalSystolic;

  /// No description provided for @vitalTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get vitalTemperature;

  /// No description provided for @vitalUnitNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'unit not recorded'**
  String get vitalUnitNotRecorded;

  /// No description provided for @vitalTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Above the allowed maximum.'**
  String get vitalTooHigh;

  /// No description provided for @vitalTooPrecise.
  ///
  /// In en, this message translates to:
  /// **'Use at most 2 decimal places.'**
  String get vitalTooPrecise;

  /// No description provided for @vitalWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get vitalWeight;

  /// No description provided for @vitalWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number.'**
  String get vitalWholeNumber;

  /// No description provided for @vitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get vitals;

  /// No description provided for @vitalsSaved.
  ///
  /// In en, this message translates to:
  /// **'Vitals saved by the hospital system.'**
  String get vitalsSaved;

  /// No description provided for @waitingPatients.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingPatients;

  /// No description provided for @wardAndBed.
  ///
  /// In en, this message translates to:
  /// **'Ward and bed'**
  String get wardAndBed;

  /// No description provided for @wardAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention on the ward'**
  String get wardAttention;

  /// No description provided for @wardOrderAdd.
  ///
  /// In en, this message translates to:
  /// **'Order medicine'**
  String get wardOrderAdd;

  /// No description provided for @wardOrderDose.
  ///
  /// In en, this message translates to:
  /// **'Dose (with strength)'**
  String get wardOrderDose;

  /// No description provided for @wardOrderEndDate.
  ///
  /// In en, this message translates to:
  /// **'Last day (optional)'**
  String get wardOrderEndDate;

  /// No description provided for @wardOrderFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a medicine and fill in dose, route and frequency.'**
  String get wardOrderFieldsRequired;

  /// No description provided for @wardOrderMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine (from the patient\'s prescriptions)'**
  String get wardOrderMedicine;

  /// No description provided for @wardOrderNoMedicines.
  ///
  /// In en, this message translates to:
  /// **'No prescribed medicine to order. Write a prescription in the consultation first.'**
  String get wardOrderNoMedicines;

  /// No description provided for @wardOrderNone.
  ///
  /// In en, this message translates to:
  /// **'No medication orders yet.'**
  String get wardOrderNone;

  /// No description provided for @wardOrdersIntro.
  ///
  /// In en, this message translates to:
  /// **'Orders for the nurses. A dose counts as given only when a nurse records it.'**
  String get wardOrdersIntro;

  /// No description provided for @wardOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Ward medication orders'**
  String get wardOrdersTitle;

  /// No description provided for @wardOrderStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get wardOrderStop;

  /// No description provided for @wardOrderStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get wardOrderStopped;

  /// No description provided for @wardPatients.
  ///
  /// In en, this message translates to:
  /// **'Ward patients'**
  String get wardPatients;

  /// No description provided for @wardPatientsIntro.
  ///
  /// In en, this message translates to:
  /// **'Patients of your duty today: in your wards, or assigned to you.'**
  String get wardPatientsIntro;

  /// No description provided for @weWillSendCode.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit verification code'**
  String get weWillSendCode;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @writeInConsultation.
  ///
  /// In en, this message translates to:
  /// **'Write in a consultation'**
  String get writeInConsultation;

  /// No description provided for @yourMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number'**
  String get yourMobileNumber;

  /// No description provided for @firstDoseLabel.
  ///
  /// In en, this message translates to:
  /// **'First dose'**
  String get firstDoseLabel;

  /// No description provided for @firstDoseNextRound.
  ///
  /// In en, this message translates to:
  /// **'Next medication round'**
  String get firstDoseNextRound;

  /// No description provided for @firstDoseNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get firstDoseNow;

  /// No description provided for @firstDoseAt.
  ///
  /// In en, this message translates to:
  /// **'Specific time'**
  String get firstDoseAt;

  /// No description provided for @firstDosePickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose the date and time of the first dose'**
  String get firstDosePickTime;

  /// No description provided for @firstDoseReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review the dose schedule'**
  String get firstDoseReviewTitle;

  /// No description provided for @firstDoseReviewFirst.
  ///
  /// In en, this message translates to:
  /// **'First dose: {when}'**
  String firstDoseReviewFirst(String when);

  /// No description provided for @firstDoseReviewNext.
  ///
  /// In en, this message translates to:
  /// **'Then: {times}'**
  String firstDoseReviewNext(String times);

  /// No description provided for @firstDoseReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count} doses scheduled'**
  String firstDoseReviewCount(int count);

  /// No description provided for @firstDosePrn.
  ///
  /// In en, this message translates to:
  /// **'As needed (PRN): no doses are scheduled. Nurses record each dose when it is given.'**
  String get firstDosePrn;

  /// No description provided for @firstDoseChoose.
  ///
  /// In en, this message translates to:
  /// **'The first dose cannot be set automatically: this hospital has no medication rounds for this order. Choose Start now or a specific time.'**
  String get firstDoseChoose;

  /// No description provided for @firstDoseRefused.
  ///
  /// In en, this message translates to:
  /// **'This first-dose time cannot be used: it is in the past or outside the order\'s dates. Choose another time.'**
  String get firstDoseRefused;

  /// No description provided for @finalBillConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Create the final bill for {patient}?'**
  String finalBillConfirmTitle(String patient);

  /// No description provided for @finalBillConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The final bill brings together the bed days above and the charges already captured for this stay. Once created it can be cancelled only by an Admin or Hospital Manager, with a reason.'**
  String get finalBillConfirmBody;

  /// No description provided for @prnGiveDose.
  ///
  /// In en, this message translates to:
  /// **'Give dose'**
  String get prnGiveDose;

  /// No description provided for @prnAsNeededHint.
  ///
  /// In en, this message translates to:
  /// **'As needed (PRN): give when the patient needs it, within the doctor\'s limits.'**
  String get prnAsNeededHint;

  /// No description provided for @prnLimitInterval.
  ///
  /// In en, this message translates to:
  /// **'At least {hours} h between doses'**
  String prnLimitInterval(String hours);

  /// No description provided for @prnLimitDaily.
  ///
  /// In en, this message translates to:
  /// **'At most {count} doses in 24 h'**
  String prnLimitDaily(int count);

  /// No description provided for @prnNoLimits.
  ///
  /// In en, this message translates to:
  /// **'No dose limits set by the doctor'**
  String get prnNoLimits;

  /// No description provided for @prnConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Give this as-needed dose now?'**
  String get prnConfirmTitle;

  /// No description provided for @prnNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason or note (optional)'**
  String get prnNoteLabel;

  /// No description provided for @prnTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: too soon after the last dose. This order allows one dose every {hours} h. Ask the doctor if the patient needs it sooner.'**
  String prnTooSoon(String hours);

  /// No description provided for @prnDailyLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: this order allows at most {count} doses in 24 hours, and that many have been given. Ask the doctor before giving more.'**
  String prnDailyLimitReached(int count);

  /// No description provided for @prnIntervalField.
  ///
  /// In en, this message translates to:
  /// **'Minimum hours between doses (optional)'**
  String get prnIntervalField;

  /// No description provided for @prnMaxDosesField.
  ///
  /// In en, this message translates to:
  /// **'Most doses in 24 hours (optional)'**
  String get prnMaxDosesField;

  /// No description provided for @prnLimitsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the dose limits as numbers (hours above 0, doses 1 to 48), or leave them empty.'**
  String get prnLimitsInvalid;

  /// No description provided for @labStepReject.
  ///
  /// In en, this message translates to:
  /// **'Reject result'**
  String get labStepReject;

  /// No description provided for @labRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Why is the result wrong?'**
  String get labRejectReason;

  /// No description provided for @labRejectHelp.
  ///
  /// In en, this message translates to:
  /// **'The test goes back to processing and the result is entered again, then verified by someone else. The rejected result is kept.'**
  String get labRejectHelp;

  /// No description provided for @labRejectReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Say why the result is wrong (at least 5 characters).'**
  String get labRejectReasonRequired;

  /// No description provided for @devSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Development sign-in (temporary)'**
  String get devSignInTitle;

  /// No description provided for @devSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Shared mobile number or email and password for every role. Replaced by OTP sign-in later.'**
  String get devSignInIntro;

  /// No description provided for @devSignInIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Mobile number or email'**
  String get devSignInIdentifier;

  /// No description provided for @devSignInPassword.
  ///
  /// In en, this message translates to:
  /// **'Demo password'**
  String get devSignInPassword;

  /// No description provided for @devSignInRole.
  ///
  /// In en, this message translates to:
  /// **'Sign in as'**
  String get devSignInRole;

  /// No description provided for @devSignInAs.
  ///
  /// In en, this message translates to:
  /// **'Sign in as {role}'**
  String devSignInAs(String role);

  /// No description provided for @adminIntro.
  ///
  /// In en, this message translates to:
  /// **'Staff, structure and activity for {hospital}.'**
  String adminIntro(String hospital);

  /// No description provided for @adminSelectHospital.
  ///
  /// In en, this message translates to:
  /// **'Select a hospital to administer.'**
  String get adminSelectHospital;

  /// No description provided for @adminSelectHospitalTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a hospital'**
  String get adminSelectHospitalTitle;

  /// No description provided for @adminSelectHospitalBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a hospital in the header.'**
  String get adminSelectHospitalBody;

  /// No description provided for @adminSomeFigures.
  ///
  /// In en, this message translates to:
  /// **'Some figures could not be loaded'**
  String get adminSomeFigures;

  /// No description provided for @adminActiveStaff.
  ///
  /// In en, this message translates to:
  /// **'Active staff'**
  String get adminActiveStaff;

  /// No description provided for @adminInTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} in total'**
  String adminInTotal(String count);

  /// No description provided for @adminInvitePending.
  ///
  /// In en, this message translates to:
  /// **'Invite pending'**
  String get adminInvitePending;

  /// No description provided for @adminInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Invited, password not set yet'**
  String get adminInviteHint;

  /// No description provided for @adminPatientsRegistered.
  ///
  /// In en, this message translates to:
  /// **'{total} patients registered'**
  String adminPatientsRegistered(String total);

  /// No description provided for @adminAreas.
  ///
  /// In en, this message translates to:
  /// **'Administration areas'**
  String get adminAreas;

  /// No description provided for @adminAreaSetup.
  ///
  /// In en, this message translates to:
  /// **'Hospital setup'**
  String get adminAreaSetup;

  /// No description provided for @adminAreaSetupText.
  ///
  /// In en, this message translates to:
  /// **'New hospital, wards, beds and staff'**
  String get adminAreaSetupText;

  /// No description provided for @adminAreaUsersText.
  ///
  /// In en, this message translates to:
  /// **'Invite staff and set roles'**
  String get adminAreaUsersText;

  /// No description provided for @adminAreaRolesText.
  ///
  /// In en, this message translates to:
  /// **'What each role is for'**
  String get adminAreaRolesText;

  /// No description provided for @adminAreaPermissionsText.
  ///
  /// In en, this message translates to:
  /// **'Module access per role'**
  String get adminAreaPermissionsText;

  /// No description provided for @adminAreaDepartmentsText.
  ///
  /// In en, this message translates to:
  /// **'Clinics and their heads'**
  String get adminAreaDepartmentsText;

  /// No description provided for @adminAreaHospitalsText.
  ///
  /// In en, this message translates to:
  /// **'Hospital details'**
  String get adminAreaHospitalsText;

  /// No description provided for @adminAreaDoctorsText.
  ///
  /// In en, this message translates to:
  /// **'Directory and availability'**
  String get adminAreaDoctorsText;

  /// No description provided for @adminAreaNursing.
  ///
  /// In en, this message translates to:
  /// **'Nursing'**
  String get adminAreaNursing;

  /// No description provided for @adminAreaNursingText.
  ///
  /// In en, this message translates to:
  /// **'Nurses and ward work'**
  String get adminAreaNursingText;

  /// No description provided for @adminAreaCompounders.
  ///
  /// In en, this message translates to:
  /// **'Compounders'**
  String get adminAreaCompounders;

  /// No description provided for @adminAreaCompoundersText.
  ///
  /// In en, this message translates to:
  /// **'Compounder workspace'**
  String get adminAreaCompoundersText;

  /// No description provided for @adminRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get adminRecentActivity;

  /// No description provided for @adminFromAudit.
  ///
  /// In en, this message translates to:
  /// **'From the audit trail'**
  String get adminFromAudit;

  /// No description provided for @adminOpenAudit.
  ///
  /// In en, this message translates to:
  /// **'Open audit log'**
  String get adminOpenAudit;

  /// No description provided for @adminAuditUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audit trail not available'**
  String get adminAuditUnavailable;

  /// No description provided for @adminAuditUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Only hospital administrators can read the audit trail.'**
  String get adminAuditUnavailableBody;

  /// No description provided for @adminNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No recorded activity yet'**
  String get adminNoActivity;

  /// No description provided for @adminJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get adminJustNow;

  /// No description provided for @adminMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String adminMinutesAgo(String count);

  /// No description provided for @adminHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String adminHoursAgo(String count);

  /// No description provided for @adminUserId.
  ///
  /// In en, this message translates to:
  /// **'user {id}'**
  String adminUserId(String id);

  /// No description provided for @adminDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Message delivery'**
  String get adminDeliveryTitle;

  /// No description provided for @adminDeliveryIntro.
  ///
  /// In en, this message translates to:
  /// **'Each attempt to send a notification, with its result.'**
  String get adminDeliveryIntro;

  /// No description provided for @adminNotForRole.
  ///
  /// In en, this message translates to:
  /// **'Not available for your role'**
  String get adminNotForRole;

  /// No description provided for @adminDeliveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load deliveries'**
  String get adminDeliveryFailed;

  /// No description provided for @adminNoDeliveries.
  ///
  /// In en, this message translates to:
  /// **'No messages sent yet'**
  String get adminNoDeliveries;

  /// No description provided for @adminVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice call fallback'**
  String get adminVoiceTitle;

  /// No description provided for @adminVoiceIntro.
  ///
  /// In en, this message translates to:
  /// **'Automated calls queued when a text message could not be delivered.'**
  String get adminVoiceIntro;

  /// No description provided for @adminVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load voice calls'**
  String get adminVoiceFailed;

  /// No description provided for @adminNoVoice.
  ///
  /// In en, this message translates to:
  /// **'No voice calls queued'**
  String get adminNoVoice;

  /// No description provided for @adminRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patients\' data requests'**
  String get adminRightsTitle;

  /// No description provided for @adminRightsIntro.
  ///
  /// In en, this message translates to:
  /// **'Requests and complaints under the DPDP Act, answered by their due date.'**
  String get adminRightsIntro;

  /// No description provided for @adminNoRights.
  ///
  /// In en, this message translates to:
  /// **'No open data requests'**
  String get adminNoRights;

  /// No description provided for @adminRightsFailed.
  ///
  /// In en, this message translates to:
  /// **'Data requests could not be loaded.'**
  String get adminRightsFailed;

  /// No description provided for @adminOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get adminOverdue;

  /// No description provided for @adminDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String adminDue(String date);

  /// No description provided for @adminAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get adminAnswer;

  /// No description provided for @adminAnswerTitle.
  ///
  /// In en, this message translates to:
  /// **'Answer the request'**
  String get adminAnswerTitle;

  /// No description provided for @adminOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get adminOutcome;

  /// No description provided for @adminInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get adminInProgress;

  /// No description provided for @adminCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get adminCompleted;

  /// No description provided for @adminRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get adminRefused;

  /// No description provided for @adminAnswerToPatient.
  ///
  /// In en, this message translates to:
  /// **'Answer to the patient'**
  String get adminAnswerToPatient;

  /// No description provided for @adminAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'What was done, or why not (for example a record that must be kept by law).'**
  String get adminAnswerHint;

  /// No description provided for @adminSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adminSave;

  /// No description provided for @adminAnswerRecorded.
  ///
  /// In en, this message translates to:
  /// **'Answer recorded.'**
  String get adminAnswerRecorded;

  /// No description provided for @adminAnswerFailed.
  ///
  /// In en, this message translates to:
  /// **'The answer was not saved.'**
  String get adminAnswerFailed;

  /// No description provided for @adminChannelStatus.
  ///
  /// In en, this message translates to:
  /// **'{channel} · {when}'**
  String adminChannelStatus(String channel, String when);

  /// No description provided for @usersTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Staff'**
  String get usersTotal;

  /// No description provided for @usersActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get usersActive;

  /// No description provided for @usersInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get usersInactive;

  /// No description provided for @usersAllRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get usersAllRoles;

  /// No description provided for @usersAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All status'**
  String get usersAllStatus;

  /// No description provided for @usersInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite staff'**
  String get usersInvite;

  /// No description provided for @usersInviteIntro.
  ///
  /// In en, this message translates to:
  /// **'They get a link to set their password, then sign in with the role you choose.'**
  String get usersInviteIntro;

  /// No description provided for @usersFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get usersFullName;

  /// No description provided for @usersMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get usersMobile;

  /// No description provided for @usersMobileHint.
  ///
  /// In en, this message translates to:
  /// **'Receives the sign-in code'**
  String get usersMobileHint;

  /// No description provided for @usersEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get usersEmail;

  /// No description provided for @usersEmailHint.
  ///
  /// In en, this message translates to:
  /// **'The invitation is emailed here when email is set up'**
  String get usersEmailHint;

  /// No description provided for @usersRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get usersRole;

  /// No description provided for @usersSpeciality.
  ///
  /// In en, this message translates to:
  /// **'Speciality'**
  String get usersSpeciality;

  /// No description provided for @usersSpecialityHint.
  ///
  /// In en, this message translates to:
  /// **'Shown when booking; the department is used if left empty'**
  String get usersSpecialityHint;

  /// No description provided for @usersDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get usersDepartment;

  /// No description provided for @usersDepartmentHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to work across all departments'**
  String get usersDepartmentHint;

  /// No description provided for @usersAllDepartments.
  ///
  /// In en, this message translates to:
  /// **'All departments'**
  String get usersAllDepartments;

  /// No description provided for @usersSend.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get usersSend;

  /// No description provided for @usersPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number. The sign-in code is sent to it.'**
  String get usersPhoneInvalid;

  /// No description provided for @usersNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the person\'s full name.'**
  String get usersNameRequired;

  /// No description provided for @usersInviteFor.
  ///
  /// In en, this message translates to:
  /// **'Invitation for {name}'**
  String usersInviteFor(String name);

  /// No description provided for @usersInviteUsername.
  ///
  /// In en, this message translates to:
  /// **'Username {username}.'**
  String usersInviteUsername(String username);

  /// No description provided for @usersEmailed.
  ///
  /// In en, this message translates to:
  /// **'The link was emailed to them.'**
  String get usersEmailed;

  /// No description provided for @usersNotEmailed.
  ///
  /// In en, this message translates to:
  /// **'Email is not set up, so send them this link yourself.'**
  String get usersNotEmailed;

  /// No description provided for @usersLinkOnce.
  ///
  /// In en, this message translates to:
  /// **'It works once and expires in a few days.'**
  String get usersLinkOnce;

  /// No description provided for @usersCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get usersCopyLink;

  /// No description provided for @usersCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get usersCopied;

  /// No description provided for @usersAlreadyStaff.
  ///
  /// In en, this message translates to:
  /// **'{name} already has a staff account and was added to this hospital as {role}. They sign in with their existing password.'**
  String usersAlreadyStaff(String name, String role);

  /// No description provided for @usersManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get usersManage;

  /// No description provided for @usersRoleChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} is now {role}.'**
  String usersRoleChanged(String name, String role);

  /// No description provided for @usersDeptChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} now works in {department}.'**
  String usersDeptChanged(String name, String department);

  /// No description provided for @usersAllDeptChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} now works across all departments.'**
  String usersAllDeptChanged(String name);

  /// No description provided for @usersRemoveAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get usersRemoveAccess;

  /// No description provided for @usersRestoreAccess.
  ///
  /// In en, this message translates to:
  /// **'Restore access'**
  String get usersRestoreAccess;

  /// No description provided for @usersRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}\'s access to this hospital?'**
  String usersRemoveConfirm(String name);

  /// No description provided for @usersRestored.
  ///
  /// In en, this message translates to:
  /// **'{name} can sign in to this hospital again.'**
  String usersRestored(String name);

  /// No description provided for @usersRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s access was removed.'**
  String usersRemoved(String name);

  /// No description provided for @usersNewLink.
  ///
  /// In en, this message translates to:
  /// **'New link'**
  String get usersNewLink;

  /// No description provided for @usersNewLinkNotice.
  ///
  /// In en, this message translates to:
  /// **'New invitation link for {name} is below.'**
  String usersNewLinkNotice(String name);

  /// No description provided for @usersNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The change was not saved.'**
  String get usersNotSaved;

  /// No description provided for @usersInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'The invitation was not sent.'**
  String get usersInviteFailed;

  /// No description provided for @usersInvitePendingTotal.
  ///
  /// In en, this message translates to:
  /// **'Invite Pending'**
  String get usersInvitePendingTotal;

  /// No description provided for @roleDescAdmin.
  ///
  /// In en, this message translates to:
  /// **'Full administration of this hospital, including staff and settings'**
  String get roleDescAdmin;

  /// No description provided for @roleDescHospitalManager.
  ///
  /// In en, this message translates to:
  /// **'Hospital operations, staff (except Admins), billing and reports'**
  String get roleDescHospitalManager;

  /// No description provided for @roleDescDoctor.
  ///
  /// In en, this message translates to:
  /// **'Consultations, diagnoses, prescriptions, orders, AI notes, discharge summaries'**
  String get roleDescDoctor;

  /// No description provided for @roleDescNurse.
  ///
  /// In en, this message translates to:
  /// **'Vitals, nursing notes and assessments, MAR, sample collection, IPD and ER care'**
  String get roleDescNurse;

  /// No description provided for @roleDescReceptionist.
  ///
  /// In en, this message translates to:
  /// **'Patient registration, appointments, queue and OPD billing'**
  String get roleDescReceptionist;

  /// No description provided for @roleDescPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Medicines, stock, dispensing and pharmacy sales'**
  String get roleDescPharmacist;

  /// No description provided for @roleDescCompounder.
  ///
  /// In en, this message translates to:
  /// **'Medicine preparation and dispensing support'**
  String get roleDescCompounder;

  /// No description provided for @roleDescLabStaff.
  ///
  /// In en, this message translates to:
  /// **'Sample handling, result entry, verification and release'**
  String get roleDescLabStaff;

  /// No description provided for @roleDescRadiologyStaff.
  ///
  /// In en, this message translates to:
  /// **'Imaging schedule, studies performed and images attached'**
  String get roleDescRadiologyStaff;

  /// No description provided for @roleDescBillingStaff.
  ///
  /// In en, this message translates to:
  /// **'Invoices, payments, refunds and insurance claims'**
  String get roleDescBillingStaff;

  /// No description provided for @roleDescInventoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Suppliers, purchase orders, goods receipt and stock'**
  String get roleDescInventoryStaff;

  /// No description provided for @roleDescBloodBankStaff.
  ///
  /// In en, this message translates to:
  /// **'Blood inventory, requests and issue'**
  String get roleDescBloodBankStaff;

  /// No description provided for @permDescAdmin.
  ///
  /// In en, this message translates to:
  /// **'Full system access to all modules and administration'**
  String get permDescAdmin;

  /// No description provided for @permDescDoctor.
  ///
  /// In en, this message translates to:
  /// **'Access to patients, consultations, appointments, lab results and prescriptions'**
  String get permDescDoctor;

  /// No description provided for @permDescNurse.
  ///
  /// In en, this message translates to:
  /// **'Manage patient vitals, queue triage, and view appointments'**
  String get permDescNurse;

  /// No description provided for @permDescCompounder.
  ///
  /// In en, this message translates to:
  /// **'Dispense medicines, manage stock and pharmacy orders'**
  String get permDescCompounder;

  /// No description provided for @permDescReceptionist.
  ///
  /// In en, this message translates to:
  /// **'Patient registration, token generation, appointments, and billing'**
  String get permDescReceptionist;

  /// No description provided for @permDescPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Manage pharmacy inventory, sales, and dispensing'**
  String get permDescPharmacist;

  /// No description provided for @permDescLabStaff.
  ///
  /// In en, this message translates to:
  /// **'Manage laboratory tests and results'**
  String get permDescLabStaff;

  /// No description provided for @permDescRadiologyStaff.
  ///
  /// In en, this message translates to:
  /// **'Schedule and perform imaging studies and attach images'**
  String get permDescRadiologyStaff;

  /// No description provided for @permDescBloodBankStaff.
  ///
  /// In en, this message translates to:
  /// **'Manage blood inventory, requests, and transactions'**
  String get permDescBloodBankStaff;

  /// No description provided for @permDescBillingStaff.
  ///
  /// In en, this message translates to:
  /// **'Manage invoices, payments, and insurance claims'**
  String get permDescBillingStaff;

  /// No description provided for @permDescInventoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Manage procurement and stock'**
  String get permDescInventoryStaff;

  /// No description provided for @permDescHospitalManager.
  ///
  /// In en, this message translates to:
  /// **'Hospital-level administration and oversight'**
  String get permDescHospitalManager;

  /// No description provided for @roleRadiologyStaff.
  ///
  /// In en, this message translates to:
  /// **'Radiology Staff'**
  String get roleRadiologyStaff;

  /// No description provided for @rolesIntro.
  ///
  /// In en, this message translates to:
  /// **'The server enforces these roles for each hospital membership. Assign roles to people on the Users page.'**
  String get rolesIntro;

  /// No description provided for @rolesActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String rolesActive(String count);

  /// No description provided for @rolesCountsFailed.
  ///
  /// In en, this message translates to:
  /// **'Staff counts unavailable.'**
  String get rolesCountsFailed;

  /// No description provided for @rolesMatrix.
  ///
  /// In en, this message translates to:
  /// **'Access Matrix'**
  String get rolesMatrix;

  /// No description provided for @rolesMatrixHint.
  ///
  /// In en, this message translates to:
  /// **'R = read, RW = read and write. Patients see only their own released records.'**
  String get rolesMatrixHint;

  /// No description provided for @rolesModule.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get rolesModule;

  /// No description provided for @permIntro.
  ///
  /// In en, this message translates to:
  /// **'What each role can see and do in this hospital system.'**
  String get permIntro;

  /// No description provided for @permBuiltInTitle.
  ///
  /// In en, this message translates to:
  /// **'Roles are built in'**
  String get permBuiltInTitle;

  /// No description provided for @permBuiltInAdmin.
  ///
  /// In en, this message translates to:
  /// **'These rules are part of the application, and the server checks every request against them. At this hospital you can make a module view only or turn it off for a role; you cannot give a role more than it has. To change what one person can do, give them a different role under Users.'**
  String get permBuiltInAdmin;

  /// No description provided for @permBuiltInReadOnly.
  ///
  /// In en, this message translates to:
  /// **'These rules are part of the application, and the server checks every request against them. They cannot be edited here. To change what a person can do, give them a different role for that hospital under Users.'**
  String get permBuiltInReadOnly;

  /// No description provided for @permAtHospital.
  ///
  /// In en, this message translates to:
  /// **'At this hospital'**
  String get permAtHospital;

  /// No description provided for @permBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get permBuiltIn;

  /// No description provided for @permViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get permViewOnly;

  /// No description provided for @permNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get permNoAccess;

  /// No description provided for @permAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permAllowed;

  /// No description provided for @permNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get permNotAllowed;

  /// No description provided for @permAdminFull.
  ///
  /// In en, this message translates to:
  /// **'Admin has full access to every module of their hospital.'**
  String get permAdminFull;

  /// No description provided for @permNotListed.
  ///
  /// In en, this message translates to:
  /// **'Modules not listed are not available to {name}.'**
  String permNotListed(String name);

  /// No description provided for @permSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved for {role}: {module}.'**
  String permSaved(String role, String module);

  /// No description provided for @permSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the restriction.'**
  String get permSaveFailed;

  /// No description provided for @deptIntroHospital.
  ///
  /// In en, this message translates to:
  /// **'Departments and clinics of {hospital}.'**
  String deptIntroHospital(String hospital);

  /// No description provided for @deptAdd.
  ///
  /// In en, this message translates to:
  /// **'Add department'**
  String get deptAdd;

  /// No description provided for @deptAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Department'**
  String get deptAddTitle;

  /// No description provided for @deptEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Department'**
  String get deptEditTitle;

  /// No description provided for @deptUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Department'**
  String get deptUpdate;

  /// No description provided for @deptEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get deptEdit;

  /// No description provided for @deptName.
  ///
  /// In en, this message translates to:
  /// **'Department Name'**
  String get deptName;

  /// No description provided for @deptCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get deptCode;

  /// No description provided for @deptHeadOf.
  ///
  /// In en, this message translates to:
  /// **'Head of Department'**
  String get deptHeadOf;

  /// No description provided for @deptNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get deptNotAssigned;

  /// No description provided for @deptDescriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get deptDescriptionField;

  /// No description provided for @deptStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get deptStatus;

  /// No description provided for @deptTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Departments'**
  String get deptTotal;

  /// No description provided for @deptDoctorsAssigned.
  ///
  /// In en, this message translates to:
  /// **'Doctors Assigned'**
  String get deptDoctorsAssigned;

  /// No description provided for @deptSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name, code or head'**
  String get deptSearch;

  /// No description provided for @deptAllStatus.
  ///
  /// In en, this message translates to:
  /// **'All Status'**
  String get deptAllStatus;

  /// No description provided for @deptNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter department name'**
  String get deptNameRequired;

  /// No description provided for @deptSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Department was not saved.'**
  String get deptSaveFailed;

  /// No description provided for @deptStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Status was not changed.'**
  String get deptStatusFailed;

  /// No description provided for @deptNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No departments yet.'**
  String get deptNoneYet;

  /// No description provided for @hospListAdd.
  ///
  /// In en, this message translates to:
  /// **'Add hospital'**
  String get hospListAdd;

  /// No description provided for @hospAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Hospital'**
  String get hospAddTitle;

  /// No description provided for @hospEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Hospital'**
  String get hospEditTitle;

  /// No description provided for @hospUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Hospital'**
  String get hospUpdate;

  /// No description provided for @hospFormIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter hospital information'**
  String get hospFormIntro;

  /// No description provided for @hospTotal.
  ///
  /// In en, this message translates to:
  /// **'Total Hospitals'**
  String get hospTotal;

  /// No description provided for @hospActiveTotal.
  ///
  /// In en, this message translates to:
  /// **'Active Hospitals'**
  String get hospActiveTotal;

  /// No description provided for @hospGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get hospGovernment;

  /// No description provided for @hospPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get hospPrivate;

  /// No description provided for @hospSearch.
  ///
  /// In en, this message translates to:
  /// **'Search hospital...'**
  String get hospSearch;

  /// No description provided for @hospAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get hospAllTypes;

  /// No description provided for @hospNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No hospitals found'**
  String get hospNoneFound;

  /// No description provided for @hospDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get hospDelete;

  /// No description provided for @hospDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this hospital?'**
  String get hospDeleteConfirm;

  /// No description provided for @hospNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital Name'**
  String get hospNameLabel;

  /// No description provided for @hospCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital Code'**
  String get hospCodeLabel;

  /// No description provided for @hospCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Example: CHB001'**
  String get hospCodeHint;

  /// No description provided for @hospUhidPrefix.
  ///
  /// In en, this message translates to:
  /// **'UHID prefix'**
  String get hospUhidPrefix;

  /// No description provided for @hospUhidHint.
  ///
  /// In en, this message translates to:
  /// **'Letters and digits. New patients get UHIDs like {example}. Blank uses the hospital code.'**
  String hospUhidHint(String example);

  /// No description provided for @hospGrievanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Grievance officer (data protection)'**
  String get hospGrievanceTitle;

  /// No description provided for @hospGrievanceName.
  ///
  /// In en, this message translates to:
  /// **'Grievance officer name'**
  String get hospGrievanceName;

  /// No description provided for @hospGrievanceEmail.
  ///
  /// In en, this message translates to:
  /// **'Grievance officer email'**
  String get hospGrievanceEmail;

  /// No description provided for @hospGrievancePhone.
  ///
  /// In en, this message translates to:
  /// **'Grievance officer phone'**
  String get hospGrievancePhone;

  /// No description provided for @hospAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get hospAddressLabel;

  /// No description provided for @hospContactNumber.
  ///
  /// In en, this message translates to:
  /// **'Contact Number'**
  String get hospContactNumber;

  /// No description provided for @hospEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get hospEmailLabel;

  /// No description provided for @hospTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital Type'**
  String get hospTypeLabel;

  /// No description provided for @hospNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter hospital name'**
  String get hospNameRequired;

  /// No description provided for @hospCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter hospital code'**
  String get hospCodeRequired;

  /// No description provided for @hospPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter valid 10 digit phone number'**
  String get hospPhoneInvalid;

  /// No description provided for @hospSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the hospital.'**
  String get hospSaveFailed;

  /// No description provided for @hospDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the hospital.'**
  String get hospDeleteFailed;

  /// No description provided for @hospStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the hospital status.'**
  String get hospStatusFailed;

  /// No description provided for @hospCounts.
  ///
  /// In en, this message translates to:
  /// **'{departments} departments · {doctors} doctors · {nurses} nurses'**
  String hospCounts(String departments, String doctors, String nurses);

  /// No description provided for @dutyIntro.
  ///
  /// In en, this message translates to:
  /// **'Ward and shift duty of {hospital}. A nurse sees the patients of their own duty.'**
  String dutyIntro(String hospital);

  /// No description provided for @dutyUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked to a staff login, so they see no ward patients yet: {names}. Set each nurse\'s email to their login email on the Nursing page.'**
  String dutyUnlinked(String names);

  /// No description provided for @dutyAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign duty'**
  String get dutyAssignTitle;

  /// No description provided for @dutyAssignIntro.
  ///
  /// In en, this message translates to:
  /// **'One nurse, one ward, one shift of the chosen day.'**
  String get dutyAssignIntro;

  /// No description provided for @dutyDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dutyDate;

  /// No description provided for @dutyNurse.
  ///
  /// In en, this message translates to:
  /// **'Nurse'**
  String get dutyNurse;

  /// No description provided for @dutyWard.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get dutyWard;

  /// No description provided for @dutyShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get dutyShift;

  /// No description provided for @dutyMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get dutyMorning;

  /// No description provided for @dutyEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get dutyEvening;

  /// No description provided for @dutyNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get dutyNight;

  /// No description provided for @dutyAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get dutyAssign;

  /// No description provided for @dutyOn.
  ///
  /// In en, this message translates to:
  /// **'Duty on {day}'**
  String dutyOn(String day);

  /// No description provided for @dutyNone.
  ///
  /// In en, this message translates to:
  /// **'No duty assigned for this day.'**
  String get dutyNone;

  /// No description provided for @dutyOnDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get dutyOnDuty;

  /// No description provided for @dutyCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get dutyCancelled;

  /// No description provided for @dutyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dutyCancel;

  /// No description provided for @dutyRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get dutyRestore;

  /// No description provided for @dutyAssigned.
  ///
  /// In en, this message translates to:
  /// **'Duty assigned.'**
  String get dutyAssigned;

  /// No description provided for @dutyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the duty roster.'**
  String get dutyLoadFailed;

  /// No description provided for @dutyAssignFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not assign the duty.'**
  String get dutyAssignFailed;

  /// No description provided for @dutyChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the duty.'**
  String get dutyChangeFailed;

  /// No description provided for @dutyNoWards.
  ///
  /// In en, this message translates to:
  /// **'No wards yet. Add wards under Hospital setup.'**
  String get dutyNoWards;

  /// No description provided for @auditIntroHospital.
  ///
  /// In en, this message translates to:
  /// **'Every recorded change at {hospital}, newest first. Read only.'**
  String auditIntroHospital(String hospital);

  /// No description provided for @auditIntro.
  ///
  /// In en, this message translates to:
  /// **'Every recorded change, newest first. Read only.'**
  String get auditIntro;

  /// No description provided for @auditAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get auditAction;

  /// No description provided for @auditRecordType.
  ///
  /// In en, this message translates to:
  /// **'Record type'**
  String get auditRecordType;

  /// No description provided for @auditUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get auditUser;

  /// No description provided for @auditFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get auditFrom;

  /// No description provided for @auditTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get auditTo;

  /// No description provided for @auditActionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. delete'**
  String get auditActionHint;

  /// No description provided for @auditModelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Patient'**
  String get auditModelHint;

  /// No description provided for @auditUserHint.
  ///
  /// In en, this message translates to:
  /// **'username'**
  String get auditUserHint;

  /// No description provided for @auditClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get auditClear;

  /// No description provided for @auditRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed records'**
  String get auditRemoved;

  /// No description provided for @auditApply.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get auditApply;

  /// No description provided for @auditNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No matching activity'**
  String get auditNoMatch;

  /// No description provided for @auditForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only this hospital\'s administrators can read the audit trail.'**
  String get auditForbidden;

  /// No description provided for @auditSystem.
  ///
  /// In en, this message translates to:
  /// **'system'**
  String get auditSystem;

  /// No description provided for @auditReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get auditReason;

  /// No description provided for @auditValuesBefore.
  ///
  /// In en, this message translates to:
  /// **'Values before'**
  String get auditValuesBefore;

  /// No description provided for @auditPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages} · {count} records'**
  String auditPageOf(String page, String pages, String count);

  /// No description provided for @auditNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get auditNext;

  /// No description provided for @auditPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get auditPrevious;

  /// No description provided for @auditAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get auditAnyDate;

  /// No description provided for @auditIp.
  ///
  /// In en, this message translates to:
  /// **'IP {ip}'**
  String auditIp(String ip);

  /// No description provided for @secTitle.
  ///
  /// In en, this message translates to:
  /// **'Security settings'**
  String get secTitle;

  /// No description provided for @secIntro.
  ///
  /// In en, this message translates to:
  /// **'Sessions, sign-ins, permissions and alerts for this hospital. Read only.'**
  String get secIntro;

  /// No description provided for @secAlertCount.
  ///
  /// In en, this message translates to:
  /// **'{count} security alert(s)'**
  String secAlertCount(String count);

  /// No description provided for @secNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No security alerts'**
  String get secNoAlerts;

  /// No description provided for @secVerifiedRequired.
  ///
  /// In en, this message translates to:
  /// **'Doctors sign only after their registration is verified.'**
  String get secVerifiedRequired;

  /// No description provided for @secUnverified.
  ///
  /// In en, this message translates to:
  /// **'{count} doctor(s) not yet verified; verification is not required yet.'**
  String secUnverified(String count);

  /// No description provided for @secAlerts.
  ///
  /// In en, this message translates to:
  /// **'Security alerts'**
  String get secAlerts;

  /// No description provided for @secAlertsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention.'**
  String get secAlertsEmpty;

  /// No description provided for @secSessions.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get secSessions;

  /// No description provided for @secSessionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No staff member is signed in.'**
  String get secSessionsEmpty;

  /// No description provided for @secSignIns.
  ///
  /// In en, this message translates to:
  /// **'Sign-in history (30 days)'**
  String get secSignIns;

  /// No description provided for @secSignInsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sign-ins recorded.'**
  String get secSignInsEmpty;

  /// No description provided for @secStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff permissions'**
  String get secStaff;

  /// No description provided for @secStaffEmpty.
  ///
  /// In en, this message translates to:
  /// **'No staff.'**
  String get secStaffEmpty;

  /// No description provided for @secSignedInLast.
  ///
  /// In en, this message translates to:
  /// **'Signed in {signedIn} · last used {lastUsed}'**
  String secSignedInLast(String signedIn, String lastUsed);

  /// No description provided for @secServer.
  ///
  /// In en, this message translates to:
  /// **'Server configuration (platform staff)'**
  String get secServer;

  /// No description provided for @secWeak.
  ///
  /// In en, this message translates to:
  /// **'{weak} setting(s) are not suitable for production'**
  String secWeak(String weak);

  /// No description provided for @secAllGood.
  ///
  /// In en, this message translates to:
  /// **'All checked settings are at their recommended values'**
  String get secAllGood;

  /// No description provided for @secRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get secRecommended;

  /// No description provided for @secNotProduction.
  ///
  /// In en, this message translates to:
  /// **'Not for production'**
  String get secNotProduction;

  /// No description provided for @secInformation.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get secInformation;

  /// No description provided for @secOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get secOn;

  /// No description provided for @secOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get secOff;

  /// No description provided for @secForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only this hospital\'s Admin can see its security overview.'**
  String get secForbidden;

  /// No description provided for @secUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Security settings not available'**
  String get secUnavailable;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital setup'**
  String get setupTitle;

  /// No description provided for @setupIntro.
  ///
  /// In en, this message translates to:
  /// **'Add a hospital, its departments, wards and beds, and invite its staff with their roles.'**
  String get setupIntro;

  /// No description provided for @setupStepHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get setupStepHospital;

  /// No description provided for @setupStepDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get setupStepDepartments;

  /// No description provided for @setupStepWards.
  ///
  /// In en, this message translates to:
  /// **'Wards & beds'**
  String get setupStepWards;

  /// No description provided for @setupStepStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get setupStepStaff;

  /// No description provided for @setupStepLabel.
  ///
  /// In en, this message translates to:
  /// **'{number}. {title}'**
  String setupStepLabel(String number, String title);

  /// No description provided for @setupSettingUp.
  ///
  /// In en, this message translates to:
  /// **'Setting up {hospital}. Continue to add its departments, wards and staff.'**
  String setupSettingUp(String hospital);

  /// No description provided for @setupAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add a new hospital instead'**
  String get setupAddNew;

  /// No description provided for @setupOnlyAdmin.
  ///
  /// In en, this message translates to:
  /// **'Only an Admin can add a hospital'**
  String get setupOnlyAdmin;

  /// No description provided for @setupOnlyAdminBody.
  ///
  /// In en, this message translates to:
  /// **'Ask your platform administrator for an Admin account, or for a hospital to be added for you.'**
  String get setupOnlyAdminBody;

  /// No description provided for @setupBecomeAdmin.
  ///
  /// In en, this message translates to:
  /// **'You become the Admin of the new hospital.'**
  String get setupBecomeAdmin;

  /// No description provided for @setupHospitalName.
  ///
  /// In en, this message translates to:
  /// **'Hospital name'**
  String get setupHospitalName;

  /// No description provided for @setupRegCode.
  ///
  /// In en, this message translates to:
  /// **'Registration code'**
  String get setupRegCode;

  /// No description provided for @setupRegCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Short code shown in lists, e.g. CCH01'**
  String get setupRegCodeHint;

  /// No description provided for @setupType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get setupType;

  /// No description provided for @setupTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get setupTrust;

  /// No description provided for @setupPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get setupPhone;

  /// No description provided for @setupCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get setupCity;

  /// No description provided for @setupState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get setupState;

  /// No description provided for @setupPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit phone number, or leave it empty.'**
  String get setupPhoneInvalid;

  /// No description provided for @setupCreateHospital.
  ///
  /// In en, this message translates to:
  /// **'Create hospital'**
  String get setupCreateHospital;

  /// No description provided for @setupCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'The hospital was not created.'**
  String get setupCreateFailed;

  /// No description provided for @setupDeptName.
  ///
  /// In en, this message translates to:
  /// **'Department name'**
  String get setupDeptName;

  /// No description provided for @setupDeptHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. General Medicine'**
  String get setupDeptHint;

  /// No description provided for @setupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get setupAdd;

  /// No description provided for @setupDeptFailed.
  ///
  /// In en, this message translates to:
  /// **'The department was not added.'**
  String get setupDeptFailed;

  /// No description provided for @setupNoDepts.
  ///
  /// In en, this message translates to:
  /// **'No departments yet.'**
  String get setupNoDepts;

  /// No description provided for @setupNoWards.
  ///
  /// In en, this message translates to:
  /// **'No wards yet.'**
  String get setupNoWards;

  /// No description provided for @setupWardCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} was created with {rooms} rooms and {beds} beds.'**
  String setupWardCreated(String name, String rooms, String beds);

  /// No description provided for @setupWardName.
  ///
  /// In en, this message translates to:
  /// **'Ward name'**
  String get setupWardName;

  /// No description provided for @setupWardHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. General Ward A'**
  String get setupWardHint;

  /// No description provided for @setupWardType.
  ///
  /// In en, this message translates to:
  /// **'Ward type'**
  String get setupWardType;

  /// No description provided for @setupRoomsBeds.
  ///
  /// In en, this message translates to:
  /// **'Rooms and beds'**
  String get setupRoomsBeds;

  /// No description provided for @setupRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {number}'**
  String setupRoom(String number);

  /// No description provided for @setupBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get setupBeds;

  /// No description provided for @setupAddRoom.
  ///
  /// In en, this message translates to:
  /// **'Add room'**
  String get setupAddRoom;

  /// No description provided for @setupRemoveRoom.
  ///
  /// In en, this message translates to:
  /// **'Remove room {number}'**
  String setupRemoveRoom(String number);

  /// No description provided for @setupRoomRequired.
  ///
  /// In en, this message translates to:
  /// **'Give every room a number or name.'**
  String get setupRoomRequired;

  /// No description provided for @setupCreateWard.
  ///
  /// In en, this message translates to:
  /// **'Create ward with {count} beds'**
  String setupCreateWard(String count);

  /// No description provided for @setupWardFailed.
  ///
  /// In en, this message translates to:
  /// **'The ward was not saved.'**
  String get setupWardFailed;

  /// No description provided for @setupBedsLater.
  ///
  /// In en, this message translates to:
  /// **'Beds can be renamed or put under maintenance later on the IPD page.'**
  String get setupBedsLater;

  /// No description provided for @setupInvitedOne.
  ///
  /// In en, this message translates to:
  /// **'1 person was invited. Manage everyone\'s roles on the Users page.'**
  String get setupInvitedOne;

  /// No description provided for @setupInvitedMany.
  ///
  /// In en, this message translates to:
  /// **'{count} people were invited. Manage everyone\'s roles on the Users page.'**
  String setupInvitedMany(String count);

  /// No description provided for @setupBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get setupBack;

  /// No description provided for @setupNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupNext;

  /// No description provided for @setupFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get setupFinish;

  /// No description provided for @setupSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'The app could not switch to {hospital}.'**
  String setupSwitchFailed(String hospital);

  /// No description provided for @setupSwitchFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Departments, wards and invitations on these steps are still saved to {hospital}. Try again to finish switching.'**
  String setupSwitchFailedBody(String hospital);

  /// No description provided for @setupNotMember.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of {hospital}'**
  String setupNotMember(String hospital);

  /// No description provided for @setupNotMemberBody.
  ///
  /// In en, this message translates to:
  /// **'Its departments, wards and staff are added by its Admin. Ask your platform administrator to add you to it.'**
  String get setupNotMemberBody;

  /// No description provided for @bgTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get bgTitle;

  /// No description provided for @bgIntro.
  ///
  /// In en, this message translates to:
  /// **'Break-glass access to patients outside a clinician\'s care, with the reason and review.'**
  String get bgIntro;

  /// No description provided for @bgSelectHospital.
  ///
  /// In en, this message translates to:
  /// **'Select a hospital'**
  String get bgSelectHospital;

  /// No description provided for @bgNotForRoleBody.
  ///
  /// In en, this message translates to:
  /// **'Doctors and Nurses open emergency access; Admins and Hospital Managers review it.'**
  String get bgNotForRoleBody;

  /// No description provided for @bgOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open emergency access'**
  String get bgOpenTitle;

  /// No description provided for @bgOpenIntro.
  ///
  /// In en, this message translates to:
  /// **'For a patient outside your care who needs you now. Access is time-limited, every record you open is logged, and an administrator reviews it.'**
  String get bgOpenIntro;

  /// No description provided for @bgPatientNumber.
  ///
  /// In en, this message translates to:
  /// **'Patient number'**
  String get bgPatientNumber;

  /// No description provided for @bgReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get bgReason;

  /// No description provided for @bgReasonHint.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters.'**
  String bgReasonHint(String count);

  /// No description provided for @bgPatientInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the patient number, for example P012.'**
  String get bgPatientInvalid;

  /// No description provided for @bgReasonShort.
  ///
  /// In en, this message translates to:
  /// **'Describe the emergency in at least {count} characters.'**
  String bgReasonShort(String count);

  /// No description provided for @bgOpen.
  ///
  /// In en, this message translates to:
  /// **'Open access'**
  String get bgOpen;

  /// No description provided for @bgYours.
  ///
  /// In en, this message translates to:
  /// **'Your emergency access'**
  String get bgYours;

  /// No description provided for @bgGrantsAt.
  ///
  /// In en, this message translates to:
  /// **'Grants at {hospital}'**
  String bgGrantsAt(String hospital);

  /// No description provided for @bgAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting review'**
  String get bgAwaiting;

  /// No description provided for @bgAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get bgAll;

  /// No description provided for @bgNothingAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing awaiting review'**
  String get bgNothingAwaiting;

  /// No description provided for @bgNone.
  ///
  /// In en, this message translates to:
  /// **'No emergency access yet'**
  String get bgNone;

  /// No description provided for @bgActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get bgActive;

  /// No description provided for @bgEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get bgEnded;

  /// No description provided for @bgExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get bgExpired;

  /// No description provided for @bgUntil.
  ///
  /// In en, this message translates to:
  /// **'{opened} until {until}'**
  String bgUntil(String opened, String until);

  /// No description provided for @bgEndNow.
  ///
  /// In en, this message translates to:
  /// **'End now'**
  String get bgEndNow;

  /// No description provided for @bgReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get bgReview;

  /// No description provided for @bgReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review emergency access'**
  String get bgReviewTitle;

  /// No description provided for @bgReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Review note (what you checked)'**
  String get bgReviewNote;

  /// No description provided for @bgSignOff.
  ///
  /// In en, this message translates to:
  /// **'Sign off'**
  String get bgSignOff;

  /// No description provided for @bgReviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by {name}'**
  String bgReviewedBy(String name);

  /// No description provided for @queueRequeue.
  ///
  /// In en, this message translates to:
  /// **'Back to queue'**
  String get queueRequeue;

  /// No description provided for @queueMissedGroup.
  ///
  /// In en, this message translates to:
  /// **'Skipped or no-show'**
  String get queueMissedGroup;

  /// No description provided for @queueSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Patient, doctor or token'**
  String get queueSearchHint;

  /// No description provided for @queueAllDepartments.
  ///
  /// In en, this message translates to:
  /// **'All Departments'**
  String get queueAllDepartments;

  /// No description provided for @queueTileWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get queueTileWaiting;

  /// No description provided for @queueTileCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get queueTileCalled;

  /// No description provided for @queueTileInConsultation.
  ///
  /// In en, this message translates to:
  /// **'In consultation'**
  String get queueTileInConsultation;

  /// No description provided for @queueTileCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get queueTileCompleted;

  /// No description provided for @queueNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No tokens match these filters'**
  String get queueNoMatch;

  /// No description provided for @deskQueueIntro.
  ///
  /// In en, this message translates to:
  /// **'Tokens and consultation flow at {hospital}.'**
  String deskQueueIntro(String hospital);

  /// No description provided for @queueCallNext.
  ///
  /// In en, this message translates to:
  /// **'Call next patient'**
  String get queueCallNext;

  /// No description provided for @queueIssueToken.
  ///
  /// In en, this message translates to:
  /// **'Issue token'**
  String get queueIssueToken;

  /// No description provided for @queueIssueTokenCount.
  ///
  /// In en, this message translates to:
  /// **'Issue token ({count})'**
  String queueIssueTokenCount(String count);

  /// No description provided for @queueIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in a booked appointment'**
  String get queueIssueTitle;

  /// No description provided for @queueIssueIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient at the desk. Each appointment gets one token.'**
  String get queueIssueIntro;

  /// No description provided for @queueIssueFor.
  ///
  /// In en, this message translates to:
  /// **'Issue token for {patient}'**
  String queueIssueFor(String patient);

  /// No description provided for @queueNoBooked.
  ///
  /// In en, this message translates to:
  /// **'No booked appointment is waiting for a token.'**
  String get queueNoBooked;

  /// No description provided for @queueTokenIssued.
  ///
  /// In en, this message translates to:
  /// **'Token #{tokenNumber} generated for {patient}.'**
  String queueTokenIssued(String tokenNumber, String patient);

  /// No description provided for @queueCalledNext.
  ///
  /// In en, this message translates to:
  /// **'Called token #{token}. Start the consultation when the patient comes in.'**
  String queueCalledNext(String token);

  /// No description provided for @queueBookedFailed.
  ///
  /// In en, this message translates to:
  /// **'Booked appointments could not be loaded, so tokens cannot be issued now.'**
  String get queueBookedFailed;

  /// No description provided for @queueNobodyToCall.
  ///
  /// In en, this message translates to:
  /// **'No patient is waiting in the queue.'**
  String get queueNobodyToCall;

  /// No description provided for @apptNew.
  ///
  /// In en, this message translates to:
  /// **'New appointment'**
  String get apptNew;

  /// No description provided for @apptIntro.
  ///
  /// In en, this message translates to:
  /// **'Bookings at {hospital}.'**
  String apptIntro(String hospital);

  /// No description provided for @apptSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Patient, phone or appointment ID'**
  String get apptSearchHint;

  /// No description provided for @apptAllDoctors.
  ///
  /// In en, this message translates to:
  /// **'All Doctors'**
  String get apptAllDoctors;

  /// No description provided for @apptAllDates.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get apptAllDates;

  /// No description provided for @apptStatusCount.
  ///
  /// In en, this message translates to:
  /// **'{status} ({count})'**
  String apptStatusCount(String status, String count);

  /// No description provided for @apptNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No appointments match these filters'**
  String get apptNoMatch;

  /// No description provided for @apptNoMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Change the status, doctor or date filter.'**
  String get apptNoMatchHint;

  /// No description provided for @apptShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total} appointments'**
  String apptShowing(String shown, String total);

  /// No description provided for @apptEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit appointment {appointmentId}'**
  String apptEditTitle(String appointmentId);

  /// No description provided for @apptSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get apptSaveChanges;

  /// No description provided for @apptBook.
  ///
  /// In en, this message translates to:
  /// **'Book appointment'**
  String get apptBook;

  /// No description provided for @apptNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get apptNotSaved;

  /// No description provided for @apptNoDoctors.
  ///
  /// In en, this message translates to:
  /// **'No doctors registered'**
  String get apptNoDoctors;

  /// No description provided for @apptNoDoctorsHint.
  ///
  /// In en, this message translates to:
  /// **'Add a doctor for this hospital before booking.'**
  String get apptNoDoctorsHint;

  /// No description provided for @apptDoctorsFailed.
  ///
  /// In en, this message translates to:
  /// **'The hospital\'s doctors could not be loaded. Close this form and try again.'**
  String get apptDoctorsFailed;

  /// No description provided for @apptPatientHint.
  ///
  /// In en, this message translates to:
  /// **'Start typing to pick an existing patient; a new record is created only if none matches.'**
  String get apptPatientHint;

  /// No description provided for @apptPatientName.
  ///
  /// In en, this message translates to:
  /// **'Patient name'**
  String get apptPatientName;

  /// No description provided for @apptTenDigits.
  ///
  /// In en, this message translates to:
  /// **'10 digits'**
  String get apptTenDigits;

  /// No description provided for @apptVillage.
  ///
  /// In en, this message translates to:
  /// **'Village / locality'**
  String get apptVillage;

  /// No description provided for @apptVisitSection.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get apptVisitSection;

  /// No description provided for @apptTimeHint.
  ///
  /// In en, this message translates to:
  /// **'HH:MM, 24-hour'**
  String get apptTimeHint;

  /// No description provided for @apptPickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get apptPickTime;

  /// No description provided for @apptDetails.
  ///
  /// In en, this message translates to:
  /// **'Appointment details'**
  String get apptDetails;

  /// No description provided for @apptDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get apptDelete;

  /// No description provided for @apptCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get apptCancel;

  /// No description provided for @apptEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get apptEdit;

  /// No description provided for @apptMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get apptMobile;

  /// No description provided for @apptDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete appointment?'**
  String get apptDeleteTitle;

  /// No description provided for @apptCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment?'**
  String get apptCancelTitle;

  /// No description provided for @apptKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get apptKeep;

  /// No description provided for @apptDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes the appointment for {patient} on {date} at {time}. It cannot be undone.'**
  String apptDeleteMessage(String patient, String date, String time);

  /// No description provided for @apptCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'This cancels the appointment for {patient} on {date} at {time}.'**
  String apptCancelMessage(String patient, String date, String time);

  /// No description provided for @apptBooked.
  ///
  /// In en, this message translates to:
  /// **'Appointment booked.'**
  String get apptBooked;

  /// No description provided for @apptUpdated.
  ///
  /// In en, this message translates to:
  /// **'Appointment updated.'**
  String get apptUpdated;

  /// No description provided for @apptDeleted.
  ///
  /// In en, this message translates to:
  /// **'Appointment deleted.'**
  String get apptDeleted;

  /// No description provided for @apptCancelled.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled.'**
  String get apptCancelled;

  /// No description provided for @apptNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Not deleted: {reason}'**
  String apptNotDeleted(String reason);

  /// No description provided for @apptNotCancelled.
  ///
  /// In en, this message translates to:
  /// **'Not cancelled: {reason}'**
  String apptNotCancelled(String reason);

  /// No description provided for @apptContactInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10 digit contact number.'**
  String get apptContactInvalid;

  /// No description provided for @apptFillRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill in every field marked *.'**
  String get apptFillRequired;

  /// No description provided for @apptTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the time as HH:MM (24-hour).'**
  String get apptTimeInvalid;

  /// No description provided for @apptPastDate.
  ///
  /// In en, this message translates to:
  /// **'A new booking cannot be on a past date.'**
  String get apptPastDate;

  /// No description provided for @ptListTitle.
  ///
  /// In en, this message translates to:
  /// **'Patients at this hospital'**
  String get ptListTitle;

  /// No description provided for @ptPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {pages} · {count} patients'**
  String ptPageOf(String page, String pages, String count);

  /// No description provided for @ptNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No patients registered yet'**
  String get ptNoneYet;

  /// No description provided for @ptNoneYetHint.
  ///
  /// In en, this message translates to:
  /// **'Registered patients for this hospital will appear here.'**
  String get ptNoneYetHint;

  /// No description provided for @ptClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get ptClearSearch;

  /// No description provided for @ptDetails.
  ///
  /// In en, this message translates to:
  /// **'Patient details'**
  String get ptDetails;

  /// No description provided for @ptEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit patient'**
  String get ptEditTitle;

  /// No description provided for @ptEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get ptEdit;

  /// No description provided for @ptRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get ptRemove;

  /// No description provided for @ptUpdated.
  ///
  /// In en, this message translates to:
  /// **'Patient updated successfully.'**
  String get ptUpdated;

  /// No description provided for @ptNotIssued.
  ///
  /// In en, this message translates to:
  /// **'Not issued'**
  String get ptNotIssued;

  /// No description provided for @ptMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital status'**
  String get ptMaritalStatus;

  /// No description provided for @ptIdLabel.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get ptIdLabel;

  /// No description provided for @ptIdEnding.
  ///
  /// In en, this message translates to:
  /// **'{type} ending {last4}'**
  String ptIdEnding(String type, String last4);

  /// No description provided for @ptPayer.
  ///
  /// In en, this message translates to:
  /// **'Payer'**
  String get ptPayer;

  /// No description provided for @ptRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove patient?'**
  String get ptRemoveTitle;

  /// No description provided for @ptRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleting {patient} ({uhid}) removes them from patient lists and search. Use it only for a registration made in error.'**
  String ptRemoveMessage(String patient, String uhid);

  /// No description provided for @ptRemoveKept.
  ///
  /// In en, this message translates to:
  /// **'The record is hidden, not erased. Your name, the time and the reason are kept.'**
  String get ptRemoveKept;

  /// No description provided for @ptRemoveReason.
  ///
  /// In en, this message translates to:
  /// **'Why was this entered in error?'**
  String get ptRemoveReason;

  /// No description provided for @ptRemoveReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Recorded for the wrong patient'**
  String get ptRemoveReasonHint;

  /// No description provided for @ptRemoveTypeName.
  ///
  /// In en, this message translates to:
  /// **'Type the patient\'s name to confirm'**
  String get ptRemoveTypeName;

  /// No description provided for @ptRemoved.
  ///
  /// In en, this message translates to:
  /// **'Patient removed. The record is kept with your name and the reason.'**
  String get ptRemoved;

  /// No description provided for @ptNotRemoved.
  ///
  /// In en, this message translates to:
  /// **'Not removed: {reason}'**
  String ptNotRemoved(String reason);

  /// No description provided for @ptNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved: {reason}'**
  String ptNotSaved(String reason);

  /// No description provided for @ptNameHint.
  ///
  /// In en, this message translates to:
  /// **'As on ID document'**
  String get ptNameHint;

  /// No description provided for @ptPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit number; used for appointment and token updates.'**
  String get ptPhoneHint;

  /// No description provided for @ptConditionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. fever for 3 days'**
  String get ptConditionHint;

  /// No description provided for @ptEmergencySection.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact (optional)'**
  String get ptEmergencySection;

  /// No description provided for @ptRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get ptRelation;

  /// No description provided for @ptRelationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. spouse'**
  String get ptRelationHint;

  /// No description provided for @ptPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get ptPhone;

  /// No description provided for @ptMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details (optional)'**
  String get ptMoreDetails;

  /// No description provided for @ptNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get ptNotRecorded;

  /// No description provided for @ptAddressHint.
  ///
  /// In en, this message translates to:
  /// **'House, street, locality'**
  String get ptAddressHint;

  /// No description provided for @ptCityVillage.
  ///
  /// In en, this message translates to:
  /// **'City / village'**
  String get ptCityVillage;

  /// No description provided for @ptDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get ptDistrict;

  /// No description provided for @ptState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get ptState;

  /// No description provided for @ptPincode.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get ptPincode;

  /// No description provided for @ptIdType.
  ///
  /// In en, this message translates to:
  /// **'ID type'**
  String get ptIdType;

  /// No description provided for @ptIdLast4.
  ///
  /// In en, this message translates to:
  /// **'Last 4 of ID'**
  String get ptIdLast4;

  /// No description provided for @ptIdLast4Hint.
  ///
  /// In en, this message translates to:
  /// **'Only the last 4 characters are kept, never the full number.'**
  String get ptIdLast4Hint;

  /// No description provided for @ptWhoPays.
  ///
  /// In en, this message translates to:
  /// **'Who pays'**
  String get ptWhoPays;

  /// No description provided for @ptPayerName.
  ///
  /// In en, this message translates to:
  /// **'Insurer / scheme / company'**
  String get ptPayerName;

  /// No description provided for @ptPolicy.
  ///
  /// In en, this message translates to:
  /// **'Policy / card number'**
  String get ptPolicy;

  /// No description provided for @ptErrName.
  ///
  /// In en, this message translates to:
  /// **'Patient name is required.'**
  String get ptErrName;

  /// No description provided for @ptErrAge.
  ///
  /// In en, this message translates to:
  /// **'Enter an age between 0 and 130.'**
  String get ptErrAge;

  /// No description provided for @ptErrGender.
  ///
  /// In en, this message translates to:
  /// **'Please select a gender.'**
  String get ptErrGender;

  /// No description provided for @ptErrPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number must have at least 10 digits.'**
  String get ptErrPhone;

  /// No description provided for @ptErrEmergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number for the emergency contact.'**
  String get ptErrEmergencyPhone;

  /// No description provided for @ptErrPincode.
  ///
  /// In en, this message translates to:
  /// **'A PIN code has 6 digits.'**
  String get ptErrPincode;

  /// No description provided for @ptErrIdLast4.
  ///
  /// In en, this message translates to:
  /// **'Enter only the last 4 characters.'**
  String get ptErrIdLast4;

  /// No description provided for @ptErrIdType.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of ID.'**
  String get ptErrIdType;

  /// No description provided for @ptErrPayerName.
  ///
  /// In en, this message translates to:
  /// **'Name the insurer, scheme or company.'**
  String get ptErrPayerName;

  /// No description provided for @drIntro.
  ///
  /// In en, this message translates to:
  /// **'Doctors, specialities and availability at {hospital}.'**
  String drIntro(String hospital);

  /// No description provided for @drWritePrescription.
  ///
  /// In en, this message translates to:
  /// **'Write prescription'**
  String get drWritePrescription;

  /// No description provided for @drAdd.
  ///
  /// In en, this message translates to:
  /// **'Add doctor'**
  String get drAdd;

  /// No description provided for @drSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, speciality or ID'**
  String get drSearchHint;

  /// No description provided for @drAllCount.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String drAllCount(String count);

  /// No description provided for @drAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'Available ({count})'**
  String drAvailableCount(String count);

  /// No description provided for @drOnLeaveCount.
  ///
  /// In en, this message translates to:
  /// **'On leave ({count})'**
  String drOnLeaveCount(String count);

  /// No description provided for @drNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No doctors yet'**
  String get drNoneYet;

  /// No description provided for @drNoneYetHint.
  ///
  /// In en, this message translates to:
  /// **'Add the doctors who practise at this hospital.'**
  String get drNoneYetHint;

  /// No description provided for @drNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No doctors match'**
  String get drNoMatch;

  /// No description provided for @drNoMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different name, speciality or filter.'**
  String get drNoMatchHint;

  /// No description provided for @drSpecialityNotSet.
  ///
  /// In en, this message translates to:
  /// **'Speciality not set'**
  String get drSpecialityNotSet;

  /// No description provided for @drHoursNotSet.
  ///
  /// In en, this message translates to:
  /// **'Hours not set'**
  String get drHoursNotSet;

  /// No description provided for @drDetails.
  ///
  /// In en, this message translates to:
  /// **'Doctor details'**
  String get drDetails;

  /// No description provided for @drId.
  ///
  /// In en, this message translates to:
  /// **'Doctor ID'**
  String get drId;

  /// No description provided for @drExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get drExperience;

  /// No description provided for @drExperienceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 8 years'**
  String get drExperienceHint;

  /// No description provided for @drOpdHours.
  ///
  /// In en, this message translates to:
  /// **'OPD hours'**
  String get drOpdHours;

  /// No description provided for @drOpdHoursHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mon–Sat, 10:00–14:00'**
  String get drOpdHoursHint;

  /// No description provided for @drDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete doctor?'**
  String get drDeleteTitle;

  /// No description provided for @drDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete doctor'**
  String get drDeleteConfirm;

  /// No description provided for @drDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleting {name} also permanently deletes all of their appointments and schedules. This cannot be undone. To stop new bookings while keeping history, edit the doctor and set the status to On Leave instead.'**
  String drDeleteMessage(String name);

  /// No description provided for @drAdded.
  ///
  /// In en, this message translates to:
  /// **'Doctor added.'**
  String get drAdded;

  /// No description provided for @drUpdated.
  ///
  /// In en, this message translates to:
  /// **'Doctor updated.'**
  String get drUpdated;

  /// No description provided for @drDeleted.
  ///
  /// In en, this message translates to:
  /// **'Doctor deleted.'**
  String get drDeleted;

  /// No description provided for @drNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Not deleted: {reason}'**
  String drNotDeleted(String reason);

  /// No description provided for @drEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String drEditTitle(String name);

  /// No description provided for @drAt.
  ///
  /// In en, this message translates to:
  /// **'At {hospital}'**
  String drAt(String hospital);

  /// No description provided for @drNameHint.
  ///
  /// In en, this message translates to:
  /// **'Dr. …'**
  String get drNameHint;

  /// No description provided for @drSpeciality.
  ///
  /// In en, this message translates to:
  /// **'Speciality'**
  String get drSpeciality;

  /// No description provided for @drRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get drRegistration;

  /// No description provided for @drRegistrationHint.
  ///
  /// In en, this message translates to:
  /// **'Medical council registration; printed in the Schedule H1 register'**
  String get drRegistrationHint;

  /// No description provided for @drLoginEmail.
  ///
  /// In en, this message translates to:
  /// **'Login email'**
  String get drLoginEmail;

  /// No description provided for @drLoginLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked to this doctor\'s staff login.'**
  String get drLoginLinked;

  /// No description provided for @drLoginHint.
  ///
  /// In en, this message translates to:
  /// **'The doctor\'s staff login email. Links the login so the doctor sees their own patients.'**
  String get drLoginHint;

  /// No description provided for @drStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get drStatusAvailable;

  /// No description provided for @drStatusOnLeave.
  ///
  /// In en, this message translates to:
  /// **'On Leave'**
  String get drStatusOnLeave;

  /// No description provided for @docTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificates & referrals'**
  String get docTitle;

  /// No description provided for @docListHint.
  ///
  /// In en, this message translates to:
  /// **'All of {patient}\'s, newest first'**
  String docListHint(String patient);

  /// No description provided for @docNoneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get docNoneYet;

  /// No description provided for @docNoneYetHint.
  ///
  /// In en, this message translates to:
  /// **'Issued certificates and referrals appear here.'**
  String get docNoneYetHint;

  /// No description provided for @docCertTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue medical certificate'**
  String get docCertTitle;

  /// No description provided for @docCertIntro.
  ///
  /// In en, this message translates to:
  /// **'For {patient}. Signed by you; cannot be edited later.'**
  String docCertIntro(String patient);

  /// No description provided for @docType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get docType;

  /// No description provided for @docKindSickLeave.
  ///
  /// In en, this message translates to:
  /// **'Sick leave'**
  String get docKindSickLeave;

  /// No description provided for @docKindFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get docKindFitness;

  /// No description provided for @docKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get docKindOther;

  /// No description provided for @docDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get docDiagnosis;

  /// No description provided for @docFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get docFrom;

  /// No description provided for @docTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get docTo;

  /// No description provided for @docNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get docNotSet;

  /// No description provided for @docRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get docRemarks;

  /// No description provided for @docIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue certificate'**
  String get docIssue;

  /// No description provided for @docEndRequired.
  ///
  /// In en, this message translates to:
  /// **'A sick-leave certificate needs an end date.'**
  String get docEndRequired;

  /// No description provided for @docEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end date cannot be before the start date.'**
  String get docEndBeforeStart;

  /// No description provided for @docIssued.
  ///
  /// In en, this message translates to:
  /// **'Certificate issued.'**
  String get docIssued;

  /// No description provided for @docCertificateRow.
  ///
  /// In en, this message translates to:
  /// **'Certificate: {kind}'**
  String docCertificateRow(String kind);

  /// No description provided for @docReferTitle.
  ///
  /// In en, this message translates to:
  /// **'Refer patient'**
  String get docReferTitle;

  /// No description provided for @docReferIntro.
  ///
  /// In en, this message translates to:
  /// **'To a colleague here, or to an outside doctor or facility.'**
  String get docReferIntro;

  /// No description provided for @docReferTo.
  ///
  /// In en, this message translates to:
  /// **'Refer to'**
  String get docReferTo;

  /// No description provided for @docInternal.
  ///
  /// In en, this message translates to:
  /// **'A doctor at this hospital'**
  String get docInternal;

  /// No description provided for @docExternal.
  ///
  /// In en, this message translates to:
  /// **'Outside doctor or facility'**
  String get docExternal;

  /// No description provided for @docChooseDoctor.
  ///
  /// In en, this message translates to:
  /// **'Choose a doctor'**
  String get docChooseDoctor;

  /// No description provided for @docFacility.
  ///
  /// In en, this message translates to:
  /// **'Doctor or facility'**
  String get docFacility;

  /// No description provided for @docSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get docSpecialty;

  /// No description provided for @docUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get docUrgency;

  /// No description provided for @docUrgencyRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get docUrgencyRoutine;

  /// No description provided for @docUrgencyUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get docUrgencyUrgent;

  /// No description provided for @docUrgencyEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get docUrgencyEmergency;

  /// No description provided for @docReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get docReason;

  /// No description provided for @docSend.
  ///
  /// In en, this message translates to:
  /// **'Send referral'**
  String get docSend;

  /// No description provided for @docSent.
  ///
  /// In en, this message translates to:
  /// **'Referral sent.'**
  String get docSent;

  /// No description provided for @docReferralRow.
  ///
  /// In en, this message translates to:
  /// **'Referral to {to}'**
  String docReferralRow(String to);

  /// No description provided for @docStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get docStatusPending;

  /// No description provided for @docStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get docStatusAccepted;

  /// No description provided for @docStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get docStatusDeclined;

  /// No description provided for @docStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get docStatusCompleted;

  /// No description provided for @docStatusMarked.
  ///
  /// In en, this message translates to:
  /// **'Referral marked {status}.'**
  String docStatusMarked(String status);

  /// No description provided for @docStatusOf.
  ///
  /// In en, this message translates to:
  /// **'Status of referral {id}'**
  String docStatusOf(String id);

  /// No description provided for @vacTitle.
  ///
  /// In en, this message translates to:
  /// **'Vaccination history'**
  String get vacTitle;

  /// No description provided for @vacListHint.
  ///
  /// In en, this message translates to:
  /// **'All of {patient}\'s doses, newest first'**
  String vacListHint(String patient);

  /// No description provided for @vacNone.
  ///
  /// In en, this message translates to:
  /// **'No vaccinations recorded yet'**
  String get vacNone;

  /// No description provided for @vacRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record vaccination'**
  String get vacRecordTitle;

  /// No description provided for @vacCorrectTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct dose'**
  String get vacCorrectTitle;

  /// No description provided for @vacFor.
  ///
  /// In en, this message translates to:
  /// **'For {patient}.'**
  String vacFor(String patient);

  /// No description provided for @vacCorrectIntro.
  ///
  /// In en, this message translates to:
  /// **'Corrections are kept in the audit log.'**
  String get vacCorrectIntro;

  /// No description provided for @vacVaccine.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get vacVaccine;

  /// No description provided for @vacVaccineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Hepatitis B'**
  String get vacVaccineHint;

  /// No description provided for @vacDoseNo.
  ///
  /// In en, this message translates to:
  /// **'Dose no.'**
  String get vacDoseNo;

  /// No description provided for @vacGivenOn.
  ///
  /// In en, this message translates to:
  /// **'Given on'**
  String get vacGivenOn;

  /// No description provided for @vacRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get vacRoute;

  /// No description provided for @vacSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get vacSite;

  /// No description provided for @vacSiteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Left deltoid'**
  String get vacSiteHint;

  /// No description provided for @vacBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch no.'**
  String get vacBatch;

  /// No description provided for @vacManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get vacManufacturer;

  /// No description provided for @vacNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next dose due'**
  String get vacNextDue;

  /// No description provided for @vacNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get vacNotes;

  /// No description provided for @vacClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get vacClear;

  /// No description provided for @vacSaveCorrection.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get vacSaveCorrection;

  /// No description provided for @vacRecordDose.
  ///
  /// In en, this message translates to:
  /// **'Record dose'**
  String get vacRecordDose;

  /// No description provided for @vacCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get vacCorrect;

  /// No description provided for @vacDoseLine.
  ///
  /// In en, this message translates to:
  /// **'Dose {number} · {date}'**
  String vacDoseLine(String number, String date);

  /// No description provided for @vacBatchLine.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String vacBatchLine(String batch);

  /// No description provided for @vacNextLine.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String vacNextLine(String date);

  /// No description provided for @vacRouteIM.
  ///
  /// In en, this message translates to:
  /// **'Intramuscular'**
  String get vacRouteIM;

  /// No description provided for @vacRouteSC.
  ///
  /// In en, this message translates to:
  /// **'Subcutaneous'**
  String get vacRouteSC;

  /// No description provided for @vacRouteID.
  ///
  /// In en, this message translates to:
  /// **'Intradermal'**
  String get vacRouteID;

  /// No description provided for @vacRouteOral.
  ///
  /// In en, this message translates to:
  /// **'Oral'**
  String get vacRouteOral;

  /// No description provided for @vacRouteNasal.
  ///
  /// In en, this message translates to:
  /// **'Intranasal'**
  String get vacRouteNasal;

  /// No description provided for @vacNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name the vaccine.'**
  String get vacNameRequired;

  /// No description provided for @vacDoseInvalid.
  ///
  /// In en, this message translates to:
  /// **'The dose number is at least 1.'**
  String get vacDoseInvalid;

  /// No description provided for @vacNextAfter.
  ///
  /// In en, this message translates to:
  /// **'The next dose must be due after this one.'**
  String get vacNextAfter;

  /// No description provided for @vacRecorded.
  ///
  /// In en, this message translates to:
  /// **'Dose recorded.'**
  String get vacRecorded;

  /// No description provided for @vacCorrected.
  ///
  /// In en, this message translates to:
  /// **'Dose corrected.'**
  String get vacCorrected;

  /// No description provided for @vacDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get vacDue;

  /// No description provided for @vacOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get vacOverdue;

  /// No description provided for @soTitle.
  ///
  /// In en, this message translates to:
  /// **'Service orders'**
  String get soTitle;

  /// No description provided for @soNone.
  ///
  /// In en, this message translates to:
  /// **'No service orders for this visit'**
  String get soNone;

  /// No description provided for @soAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add service order'**
  String get soAddTitle;

  /// No description provided for @soEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit service order'**
  String get soEditTitle;

  /// No description provided for @soService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get soService;

  /// No description provided for @soServiceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. CBC blood test'**
  String get soServiceHint;

  /// No description provided for @soQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get soQuantity;

  /// No description provided for @soRemarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get soRemarks;

  /// No description provided for @soAdd.
  ///
  /// In en, this message translates to:
  /// **'Add order'**
  String get soAdd;

  /// No description provided for @soQtyLine.
  ///
  /// In en, this message translates to:
  /// **'Qty {quantity}'**
  String soQtyLine(String quantity);

  /// No description provided for @soNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Service name is required.'**
  String get soNameRequired;

  /// No description provided for @soQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be at least 1.'**
  String get soQuantityInvalid;

  /// No description provided for @soAdded.
  ///
  /// In en, this message translates to:
  /// **'Service order added.'**
  String get soAdded;

  /// No description provided for @soUpdated.
  ///
  /// In en, this message translates to:
  /// **'Service order updated.'**
  String get soUpdated;

  /// No description provided for @soDeleted.
  ///
  /// In en, this message translates to:
  /// **'Service order deleted.'**
  String get soDeleted;

  /// No description provided for @soRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this service order?'**
  String get soRemoveTitle;

  /// No description provided for @soRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes the record from the patient\'s visit.'**
  String get soRemoveMessage;

  /// No description provided for @soStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get soStatusPending;

  /// No description provided for @soStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get soStatusCompleted;

  /// No description provided for @soStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get soStatusCancelled;

  /// No description provided for @aiAcceptSection.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get aiAcceptSection;

  /// No description provided for @aiRejectSection.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get aiRejectSection;

  /// No description provided for @aiSectionAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get aiSectionAccepted;

  /// No description provided for @aiSectionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get aiSectionRejected;

  /// No description provided for @aiSectionEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited by Doctor'**
  String get aiSectionEdited;

  /// No description provided for @aiReviewHistory.
  ///
  /// In en, this message translates to:
  /// **'Review History'**
  String get aiReviewHistory;

  /// No description provided for @aiNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No review actions recorded yet.'**
  String get aiNoReviews;

  /// No description provided for @aiReviewLine.
  ///
  /// In en, this message translates to:
  /// **'{section} · by {doctor}'**
  String aiReviewLine(String section, String doctor);

  /// No description provided for @aiReviewAiValue.
  ///
  /// In en, this message translates to:
  /// **'AI value: {value}'**
  String aiReviewAiValue(String value);

  /// No description provided for @aiReviewDoctorValue.
  ///
  /// In en, this message translates to:
  /// **'Doctor value: {value}'**
  String aiReviewDoctorValue(String value);

  /// No description provided for @aiReviewRecorded.
  ///
  /// In en, this message translates to:
  /// **'Review recorded'**
  String get aiReviewRecorded;

  /// No description provided for @wardAssessTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient Assessment'**
  String get wardAssessTitle;

  /// No description provided for @wardAssessHint.
  ///
  /// In en, this message translates to:
  /// **'Nursing assessments'**
  String get wardAssessHint;

  /// No description provided for @wardAssessNew.
  ///
  /// In en, this message translates to:
  /// **'New assessment'**
  String get wardAssessNew;

  /// No description provided for @wardAssessNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New Patient Assessment'**
  String get wardAssessNewTitle;

  /// No description provided for @wardAssessField.
  ///
  /// In en, this message translates to:
  /// **'Assessment and plan of care'**
  String get wardAssessField;

  /// No description provided for @wardAssessRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the assessment.'**
  String get wardAssessRequired;

  /// No description provided for @wardAssessNone.
  ///
  /// In en, this message translates to:
  /// **'No shift assessments yet'**
  String get wardAssessNone;

  /// No description provided for @wardAssessSaved.
  ///
  /// In en, this message translates to:
  /// **'Assessment saved.'**
  String get wardAssessSaved;

  /// No description provided for @wardAssessNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Assessment was not saved: {reason}'**
  String wardAssessNotSaved(String reason);

  /// No description provided for @wardStartDischarge.
  ///
  /// In en, this message translates to:
  /// **'Start Discharge'**
  String get wardStartDischarge;

  /// No description provided for @wardStartDischargeAsk.
  ///
  /// In en, this message translates to:
  /// **'Start discharge process for {patient}?'**
  String wardStartDischargeAsk(String patient);

  /// No description provided for @wardDischargeStarted.
  ///
  /// In en, this message translates to:
  /// **'Discharge started.'**
  String get wardDischargeStarted;

  /// No description provided for @wardDischargeNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Discharge was not started: {reason}'**
  String wardDischargeNotStarted(String reason);

  /// No description provided for @rosterNursesIntro.
  ///
  /// In en, this message translates to:
  /// **'The nurses of {hospital}.'**
  String rosterNursesIntro(String hospital);

  /// No description provided for @rosterCompoundersIntro.
  ///
  /// In en, this message translates to:
  /// **'The compounders of {hospital}.'**
  String rosterCompoundersIntro(String hospital);

  /// No description provided for @rosterSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, department or phone'**
  String get rosterSearchHint;

  /// No description provided for @rosterOnDutyCount.
  ///
  /// In en, this message translates to:
  /// **'On duty: {onDuty} of {total}'**
  String rosterOnDutyCount(String onDuty, String total);

  /// No description provided for @rosterNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody is listed yet'**
  String get rosterNone;

  /// No description provided for @rosterNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nobody matches this search'**
  String get rosterNoMatch;

  /// No description provided for @rosterAddNurse.
  ///
  /// In en, this message translates to:
  /// **'Add Nurse'**
  String get rosterAddNurse;

  /// No description provided for @rosterAddNurseTo.
  ///
  /// In en, this message translates to:
  /// **'Add nurse to {hospital}'**
  String rosterAddNurseTo(String hospital);

  /// No description provided for @rosterNurseName.
  ///
  /// In en, this message translates to:
  /// **'Nurse Name'**
  String get rosterNurseName;

  /// No description provided for @rosterDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get rosterDepartment;

  /// No description provided for @rosterShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get rosterShift;

  /// No description provided for @rosterQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get rosterQualification;

  /// No description provided for @rosterJoiningDate.
  ///
  /// In en, this message translates to:
  /// **'Joining Date'**
  String get rosterJoiningDate;

  /// No description provided for @rosterNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the nurse\'s name.'**
  String get rosterNameRequired;

  /// No description provided for @rosterAdded.
  ///
  /// In en, this message translates to:
  /// **'Nurse added.'**
  String get rosterAdded;

  /// No description provided for @rosterNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Could not add nurse: {reason}'**
  String rosterNotAdded(String reason);

  /// No description provided for @rosterOnDuty.
  ///
  /// In en, this message translates to:
  /// **'On Duty'**
  String get rosterOnDuty;

  /// No description provided for @rosterOffDuty.
  ///
  /// In en, this message translates to:
  /// **'Off Duty'**
  String get rosterOffDuty;

  /// No description provided for @rosterMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get rosterMorning;

  /// No description provided for @rosterEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get rosterEvening;

  /// No description provided for @rosterNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get rosterNight;

  /// No description provided for @labCriticalTitle.
  ///
  /// In en, this message translates to:
  /// **'Critical results awaiting a doctor ({count})'**
  String labCriticalTitle(String count);

  /// No description provided for @labCriticalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Critical results could not be loaded: {reason}'**
  String labCriticalLoadFailed(String reason);

  /// No description provided for @labCriticalOrderedBy.
  ///
  /// In en, this message translates to:
  /// **'Ordered by {doctor}'**
  String labCriticalOrderedBy(String doctor);

  /// No description provided for @labAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get labAcknowledge;

  /// No description provided for @labAcknowledgeAsk.
  ///
  /// In en, this message translates to:
  /// **'What was done about this critical value?'**
  String get labAcknowledgeAsk;

  /// No description provided for @labAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Critical value acknowledged.'**
  String get labAcknowledged;

  /// No description provided for @labNotAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Not acknowledged: {reason}'**
  String labNotAcknowledged(String reason);

  /// No description provided for @labRangesFailed.
  ///
  /// In en, this message translates to:
  /// **'Reference ranges could not be loaded, so values will not be flagged: {reason}'**
  String labRangesFailed(String reason);

  /// No description provided for @labParamLabel.
  ///
  /// In en, this message translates to:
  /// **'{parameter} ({unit})'**
  String labParamLabel(String parameter, String unit);

  /// No description provided for @labParamRange.
  ///
  /// In en, this message translates to:
  /// **'Range {low}–{high}; empty if not measured'**
  String labParamRange(String low, String high);

  /// No description provided for @labParamNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'Empty if not measured'**
  String get labParamNotMeasured;

  /// No description provided for @labResultComment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get labResultComment;

  /// No description provided for @labResultOneValue.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one value or a comment.'**
  String get labResultOneValue;

  /// No description provided for @imgIntro.
  ///
  /// In en, this message translates to:
  /// **'Imaging orders, scans and reports at {hospital}.'**
  String imgIntro(String hospital);

  /// No description provided for @imgNew.
  ///
  /// In en, this message translates to:
  /// **'New imaging order'**
  String get imgNew;

  /// No description provided for @imgTabToPerform.
  ///
  /// In en, this message translates to:
  /// **'To perform ({count})'**
  String imgTabToPerform(String count);

  /// No description provided for @imgTabAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting report ({count})'**
  String imgTabAwaiting(String count);

  /// No description provided for @imgTabReported.
  ///
  /// In en, this message translates to:
  /// **'Reported ({count})'**
  String imgTabReported(String count);

  /// No description provided for @imgTabAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String imgTabAll(String count);

  /// No description provided for @imgNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get imgNothing;

  /// No description provided for @imgSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get imgSchedule;

  /// No description provided for @imgPerformed.
  ///
  /// In en, this message translates to:
  /// **'Performed'**
  String get imgPerformed;

  /// No description provided for @imgReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get imgReport;

  /// No description provided for @imgImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get imgImages;

  /// No description provided for @imgCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get imgCancel;

  /// No description provided for @imgPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get imgPlaceOrder;

  /// No description provided for @imgPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get imgPatient;

  /// No description provided for @imgPatientSearch.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or UHID'**
  String get imgPatientSearch;

  /// No description provided for @imgFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get imgFind;

  /// No description provided for @imgChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get imgChange;

  /// No description provided for @imgVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit (optional)'**
  String get imgVisit;

  /// No description provided for @imgNoVisit.
  ///
  /// In en, this message translates to:
  /// **'No visit'**
  String get imgNoVisit;

  /// No description provided for @imgModality.
  ///
  /// In en, this message translates to:
  /// **'Modality'**
  String get imgModality;

  /// No description provided for @imgPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get imgPriority;

  /// No description provided for @imgBodyPart.
  ///
  /// In en, this message translates to:
  /// **'Body part / region'**
  String get imgBodyPart;

  /// No description provided for @imgBodyPartHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chest PA'**
  String get imgBodyPartHint;

  /// No description provided for @imgQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clinical question'**
  String get imgQuestion;

  /// No description provided for @imgOrderMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient and fill in the body part and the clinical question.'**
  String get imgOrderMissing;

  /// No description provided for @imgScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule scan'**
  String get imgScheduleTitle;

  /// No description provided for @imgDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get imgDateTime;

  /// No description provided for @imgPerformTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark scan performed'**
  String get imgPerformTitle;

  /// No description provided for @imgMarkPerformed.
  ///
  /// In en, this message translates to:
  /// **'Mark performed'**
  String get imgMarkPerformed;

  /// No description provided for @imgTechNotes.
  ///
  /// In en, this message translates to:
  /// **'Technician notes'**
  String get imgTechNotes;

  /// No description provided for @imgReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report and sign'**
  String get imgReportTitle;

  /// No description provided for @imgFindings.
  ///
  /// In en, this message translates to:
  /// **'Findings'**
  String get imgFindings;

  /// No description provided for @imgImpression.
  ///
  /// In en, this message translates to:
  /// **'Impression'**
  String get imgImpression;

  /// No description provided for @imgReportLocks.
  ///
  /// In en, this message translates to:
  /// **'Signing locks the report; it cannot be edited afterwards.'**
  String get imgReportLocks;

  /// No description provided for @imgSignReport.
  ///
  /// In en, this message translates to:
  /// **'Sign report'**
  String get imgSignReport;

  /// No description provided for @imgReportMissing.
  ///
  /// In en, this message translates to:
  /// **'Write the findings and the impression.'**
  String get imgReportMissing;

  /// No description provided for @imgTechnicianSaid.
  ///
  /// In en, this message translates to:
  /// **'Technician: {notes}'**
  String imgTechnicianSaid(String notes);

  /// No description provided for @imgCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel imaging order?'**
  String get imgCancelTitle;

  /// No description provided for @imgCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The order stays on record as cancelled.'**
  String get imgCancelBody;

  /// No description provided for @imgCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get imgCancelOrder;

  /// No description provided for @imgImagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Study images'**
  String get imgImagesTitle;

  /// No description provided for @imgNoImages.
  ///
  /// In en, this message translates to:
  /// **'No images attached'**
  String get imgNoImages;

  /// No description provided for @imgImagesWebOnly.
  ///
  /// In en, this message translates to:
  /// **'Images are attached and opened on the web for now.'**
  String get imgImagesWebOnly;

  /// No description provided for @imgOrdered.
  ///
  /// In en, this message translates to:
  /// **'Imaging ordered.'**
  String get imgOrdered;

  /// No description provided for @imgScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scan scheduled.'**
  String get imgScheduled;

  /// No description provided for @imgPerformedDone.
  ///
  /// In en, this message translates to:
  /// **'Scan performed; awaiting report.'**
  String get imgPerformedDone;

  /// No description provided for @imgSigned.
  ///
  /// In en, this message translates to:
  /// **'Report signed.'**
  String get imgSigned;

  /// No description provided for @imgCancelled.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled.'**
  String get imgCancelled;

  /// No description provided for @imgLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Imaging could not be loaded'**
  String get imgLoadFailed;

  /// No description provided for @phRecordsTab.
  ///
  /// In en, this message translates to:
  /// **'Returns & register'**
  String get phRecordsTab;

  /// No description provided for @phReturnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine returns'**
  String get phReturnsTitle;

  /// No description provided for @phReturnsHint.
  ///
  /// In en, this message translates to:
  /// **'Medicine handed back by a patient. Only sealed, unexpired stock goes back on the shelf.'**
  String get phReturnsHint;

  /// No description provided for @phReturnsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search patient, medicine or SALE-number'**
  String get phReturnsSearch;

  /// No description provided for @phNoSales.
  ///
  /// In en, this message translates to:
  /// **'No sales to show'**
  String get phNoSales;

  /// No description provided for @phSaleLine.
  ///
  /// In en, this message translates to:
  /// **'Sold {sold} · Returned {returned}'**
  String phSaleLine(String sold, String returned);

  /// No description provided for @phInsteadOf.
  ///
  /// In en, this message translates to:
  /// **'Instead of {name}'**
  String phInsteadOf(String name);

  /// No description provided for @phReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get phReturn;

  /// No description provided for @phReturnTitle.
  ///
  /// In en, this message translates to:
  /// **'Return medicine'**
  String get phReturnTitle;

  /// No description provided for @phReturnUpTo.
  ///
  /// In en, this message translates to:
  /// **'{medicine} · {patient} · up to {left}'**
  String phReturnUpTo(String medicine, String patient, String left);

  /// No description provided for @phReturnQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity returned'**
  String get phReturnQty;

  /// No description provided for @phReturnReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get phReturnReason;

  /// No description provided for @phReturnReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Course stopped by doctor'**
  String get phReturnReasonHint;

  /// No description provided for @phReturnRestock.
  ///
  /// In en, this message translates to:
  /// **'Sealed and fit to give again: put back in stock'**
  String get phReturnRestock;

  /// No description provided for @phRecordReturn.
  ///
  /// In en, this message translates to:
  /// **'Record return'**
  String get phRecordReturn;

  /// No description provided for @phReturnQtyRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity from 1 to {left}.'**
  String phReturnQtyRange(String left);

  /// No description provided for @phReturnReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Give the reason for the return.'**
  String get phReturnReasonRequired;

  /// No description provided for @phReturnRefund.
  ///
  /// In en, this message translates to:
  /// **'Return recorded. Refund {amount}.'**
  String phReturnRefund(String amount);

  /// No description provided for @phReturnOffBill.
  ///
  /// In en, this message translates to:
  /// **'Return recorded and taken off bill {invoice}.'**
  String phReturnOffBill(String invoice);

  /// No description provided for @phReturnBillRefund.
  ///
  /// In en, this message translates to:
  /// **'Return recorded. {amount} refunded on bill {invoice}.'**
  String phReturnBillRefund(String amount, String invoice);

  /// No description provided for @phH1Title.
  ///
  /// In en, this message translates to:
  /// **'Schedule H1 register'**
  String get phH1Title;

  /// No description provided for @phH1Hint.
  ///
  /// In en, this message translates to:
  /// **'Schedule H1, X and NDPS sales with prescriber, patient, batch and quantity. Keep for three years.'**
  String get phH1Hint;

  /// No description provided for @phH1From.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String phH1From(String date);

  /// No description provided for @phH1To.
  ///
  /// In en, this message translates to:
  /// **'To {date}'**
  String phH1To(String date);

  /// No description provided for @phH1None.
  ///
  /// In en, this message translates to:
  /// **'No scheduled sales in these dates'**
  String get phH1None;

  /// No description provided for @phH1Medicine.
  ///
  /// In en, this message translates to:
  /// **'{medicine} ({schedule})'**
  String phH1Medicine(String medicine, String schedule);

  /// No description provided for @phH1Line.
  ///
  /// In en, this message translates to:
  /// **'{date} · {patient} · {prescriber}'**
  String phH1Line(String date, String patient, String prescriber);

  /// No description provided for @phH1Batch.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} · Qty {quantity} · {sale}'**
  String phH1Batch(String batch, String quantity, String sale);

  /// No description provided for @phTranscribe.
  ///
  /// In en, this message translates to:
  /// **'Transcribe paper prescription'**
  String get phTranscribe;

  /// No description provided for @phTranscribeIntro.
  ///
  /// In en, this message translates to:
  /// **'Copy the signed paper exactly. Another pharmacist or an Admin must verify it before it is dispensed.'**
  String get phTranscribeIntro;

  /// No description provided for @phTranscribeSave.
  ///
  /// In en, this message translates to:
  /// **'Save for verification'**
  String get phTranscribeSave;

  /// No description provided for @phTpPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get phTpPatient;

  /// No description provided for @phTpFindHint.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or UHID (3+ characters)'**
  String get phTpFindHint;

  /// No description provided for @phTpFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get phTpFind;

  /// No description provided for @phTpChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get phTpChange;

  /// No description provided for @phTpMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 3 characters of a name, phone or UHID.'**
  String get phTpMinChars;

  /// No description provided for @phTpSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by'**
  String get phTpSignedBy;

  /// No description provided for @phTpOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside doctor'**
  String get phTpOutside;

  /// No description provided for @phTpStaff.
  ///
  /// In en, this message translates to:
  /// **'Doctor of this hospital'**
  String get phTpStaff;

  /// No description provided for @phTpDoctorName.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s name'**
  String get phTpDoctorName;

  /// No description provided for @phTpRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get phTpRegistration;

  /// No description provided for @phTpDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get phTpDoctor;

  /// No description provided for @phTpChooseDoctor.
  ///
  /// In en, this message translates to:
  /// **'Choose a doctor'**
  String get phTpChooseDoctor;

  /// No description provided for @phTpPaperDate.
  ///
  /// In en, this message translates to:
  /// **'Date on the paper: {date}'**
  String phTpPaperDate(String date);

  /// No description provided for @phTpMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get phTpMedicines;

  /// No description provided for @phTpMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get phTpMedicine;

  /// No description provided for @phTpDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get phTpDose;

  /// No description provided for @phTpFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get phTpFrequency;

  /// No description provided for @phTpDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get phTpDuration;

  /// No description provided for @phTpInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get phTpInstructions;

  /// No description provided for @phTpQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get phTpQty;

  /// No description provided for @phTpAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get phTpAddMedicine;

  /// No description provided for @phTpRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get phTpRemove;

  /// No description provided for @phTpNeedPatient.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient named on the paper prescription.'**
  String get phTpNeedPatient;

  /// No description provided for @phTpNeedMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add at least one medicine.'**
  String get phTpNeedMedicine;

  /// No description provided for @phTpNeedPrescriber.
  ///
  /// In en, this message translates to:
  /// **'Name the doctor who signed it and their registration number.'**
  String get phTpNeedPrescriber;

  /// No description provided for @phTpNeedDoctor.
  ///
  /// In en, this message translates to:
  /// **'Choose the doctor who signed it.'**
  String get phTpNeedDoctor;

  /// No description provided for @phTpNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved: {reason}'**
  String phTpNotSaved(String reason);

  /// No description provided for @phPaperSigned.
  ///
  /// In en, this message translates to:
  /// **'Paper prescription signed by {doctor}, dated {date}. Transcribed by {by}.'**
  String phPaperSigned(String doctor, String date, String by);

  /// No description provided for @phPaperVerifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Verified by {name}.'**
  String phPaperVerifiedBy(String name);

  /// No description provided for @phPaperNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet: it cannot be dispensed until someone else checks it against the paper.'**
  String get phPaperNotVerified;

  /// No description provided for @phVerifyPaper.
  ///
  /// In en, this message translates to:
  /// **'Verify against the paper'**
  String get phVerifyPaper;

  /// No description provided for @phVerifyNotSelf.
  ///
  /// In en, this message translates to:
  /// **'Someone other than the person who transcribed it must verify it.'**
  String get phVerifyNotSelf;

  /// No description provided for @phVerified.
  ///
  /// In en, this message translates to:
  /// **'{rx} verified; it can now be dispensed.'**
  String phVerified(String rx);

  /// No description provided for @invIntro.
  ///
  /// In en, this message translates to:
  /// **'Stock levels for {hospital}.'**
  String invIntro(String hospital);

  /// No description provided for @invTabStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get invTabStock;

  /// No description provided for @invTabSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers ({count})'**
  String invTabSuppliers(String count);

  /// No description provided for @invItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get invItems;

  /// No description provided for @invUnits.
  ///
  /// In en, this message translates to:
  /// **'Units in stock'**
  String get invUnits;

  /// No description provided for @invLow.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get invLow;

  /// No description provided for @invOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get invOut;

  /// No description provided for @invSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by item, category or supplier'**
  String get invSearch;

  /// No description provided for @invNone.
  ///
  /// In en, this message translates to:
  /// **'No items match'**
  String get invNone;

  /// No description provided for @invInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get invInStock;

  /// No description provided for @invLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get invLowStock;

  /// No description provided for @invOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get invOutOfStock;

  /// No description provided for @invItemLine.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {unit} · reorder at {reorder}'**
  String invItemLine(String quantity, String unit, String reorder);

  /// No description provided for @invUpdateStock.
  ///
  /// In en, this message translates to:
  /// **'Update stock'**
  String get invUpdateStock;

  /// No description provided for @invAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get invAddStock;

  /// No description provided for @invRemoveStock.
  ///
  /// In en, this message translates to:
  /// **'Remove stock'**
  String get invRemoveStock;

  /// No description provided for @invQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get invQuantity;

  /// No description provided for @invReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get invReason;

  /// No description provided for @invReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Manual stock update'**
  String get invReasonHint;

  /// No description provided for @invQtyPositive.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0.'**
  String get invQtyPositive;

  /// No description provided for @invOnlyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Only {quantity} {unit} available.'**
  String invOnlyAvailable(String quantity, String unit);

  /// No description provided for @invUpdated.
  ///
  /// In en, this message translates to:
  /// **'{name} stock updated successfully.'**
  String invUpdated(String name);

  /// No description provided for @supAdd.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get supAdd;

  /// No description provided for @supEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String supEditTitle(String name);

  /// No description provided for @supName.
  ///
  /// In en, this message translates to:
  /// **'Supplier name'**
  String get supName;

  /// No description provided for @supContact.
  ///
  /// In en, this message translates to:
  /// **'Contact person'**
  String get supContact;

  /// No description provided for @supEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get supEmail;

  /// No description provided for @supAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get supAddress;

  /// No description provided for @supActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Active (inactive suppliers are not offered for new purchase orders)'**
  String get supActiveHint;

  /// No description provided for @supNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the supplier\'s name.'**
  String get supNameRequired;

  /// No description provided for @supAdded.
  ///
  /// In en, this message translates to:
  /// **'Supplier added.'**
  String get supAdded;

  /// No description provided for @supUpdated.
  ///
  /// In en, this message translates to:
  /// **'Supplier updated.'**
  String get supUpdated;

  /// No description provided for @supNone.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet'**
  String get supNone;

  /// No description provided for @supNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Add the companies you buy from, then raise purchase orders to them.'**
  String get supNoneHint;

  /// No description provided for @supActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get supActive;

  /// No description provided for @supInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get supInactive;

  /// No description provided for @poTab.
  ///
  /// In en, this message translates to:
  /// **'Purchase orders ({count})'**
  String poTab(String count);

  /// No description provided for @poNew.
  ///
  /// In en, this message translates to:
  /// **'New purchase order'**
  String get poNew;

  /// No description provided for @poNone.
  ///
  /// In en, this message translates to:
  /// **'No purchase orders yet'**
  String get poNone;

  /// No description provided for @poNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Raise an order to a supplier, then receive the goods here.'**
  String get poNoneHint;

  /// No description provided for @poAddSupplierFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a supplier first.'**
  String get poAddSupplierFirst;

  /// No description provided for @poReference.
  ///
  /// In en, this message translates to:
  /// **'Order reference'**
  String get poReference;

  /// No description provided for @poReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. PO-2026-014'**
  String get poReferenceHint;

  /// No description provided for @poDate.
  ///
  /// In en, this message translates to:
  /// **'Order date'**
  String get poDate;

  /// No description provided for @poConsignment.
  ///
  /// In en, this message translates to:
  /// **'Consignment'**
  String get poConsignment;

  /// No description provided for @poConsignmentHint.
  ///
  /// In en, this message translates to:
  /// **'Consignment: the supplier is paid only for what is used'**
  String get poConsignmentHint;

  /// No description provided for @poItem.
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String poItem(String number);

  /// No description provided for @poSelectItem.
  ///
  /// In en, this message translates to:
  /// **'Select item'**
  String get poSelectItem;

  /// No description provided for @poUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit cost (₹)'**
  String get poUnitCost;

  /// No description provided for @poAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get poAddItem;

  /// No description provided for @poRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item {number}'**
  String poRemoveItem(String number);

  /// No description provided for @poRaise.
  ///
  /// In en, this message translates to:
  /// **'Raise order'**
  String get poRaise;

  /// No description provided for @poNeedBasics.
  ///
  /// In en, this message translates to:
  /// **'Choose a supplier, enter a reference and add at least one item.'**
  String get poNeedBasics;

  /// No description provided for @poNeedLineValues.
  ///
  /// In en, this message translates to:
  /// **'Every item needs a quantity above 0 and a unit cost.'**
  String get poNeedLineValues;

  /// No description provided for @poRaised.
  ///
  /// In en, this message translates to:
  /// **'Purchase order {reference} raised.'**
  String poRaised(String reference);

  /// No description provided for @poTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {amount}'**
  String poTotal(String amount);

  /// No description provided for @poReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get poReceive;

  /// No description provided for @poReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive goods — {reference}'**
  String poReceiveTitle(String reference);

  /// No description provided for @poInvoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Supplier invoice / delivery note no.'**
  String get poInvoiceNo;

  /// No description provided for @poInvoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Recording the same number twice is refused, so stock is never added twice.'**
  String get poInvoiceHint;

  /// No description provided for @poReceivedBy.
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get poReceivedBy;

  /// No description provided for @poStillToReceive.
  ///
  /// In en, this message translates to:
  /// **'{count} still to receive'**
  String poStillToReceive(String count);

  /// No description provided for @poQtyNow.
  ///
  /// In en, this message translates to:
  /// **'Qty now'**
  String get poQtyNow;

  /// No description provided for @poRecord.
  ///
  /// In en, this message translates to:
  /// **'Record receipt'**
  String get poRecord;

  /// No description provided for @poNeedInvoice.
  ///
  /// In en, this message translates to:
  /// **'Enter the supplier\'s invoice or delivery note number.'**
  String get poNeedInvoice;

  /// No description provided for @poNeedQty.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity for at least one item.'**
  String get poNeedQty;

  /// No description provided for @poOverReceive.
  ///
  /// In en, this message translates to:
  /// **'{name}: only {remaining} still to receive.'**
  String poOverReceive(String name, String remaining);

  /// No description provided for @poReceived.
  ///
  /// In en, this message translates to:
  /// **'Goods received against {reference}. Stock updated.'**
  String poReceived(String reference);

  /// No description provided for @poCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get poCancelOrder;

  /// No description provided for @poCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {reference}'**
  String poCancelTitle(String reference);

  /// No description provided for @poCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase order {reference} cancelled.'**
  String poCancelled(String reference);

  /// No description provided for @reqTab.
  ///
  /// In en, this message translates to:
  /// **'Requisitions'**
  String get reqTab;

  /// No description provided for @reqIntro.
  ///
  /// In en, this message translates to:
  /// **'Requests for stock, approved by an administrator or manager before ordering.'**
  String get reqIntro;

  /// No description provided for @reqNew.
  ///
  /// In en, this message translates to:
  /// **'New requisition'**
  String get reqNew;

  /// No description provided for @reqRaise.
  ///
  /// In en, this message translates to:
  /// **'Raise requisition'**
  String get reqRaise;

  /// No description provided for @reqRaised.
  ///
  /// In en, this message translates to:
  /// **'Requisition raised for approval.'**
  String get reqRaised;

  /// No description provided for @reqStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get reqStore;

  /// No description provided for @reqStoreNone.
  ///
  /// In en, this message translates to:
  /// **'Store (no department)'**
  String get reqStoreNone;

  /// No description provided for @reqReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Monthly ward stock'**
  String get reqReasonHint;

  /// No description provided for @reqNeedLine.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item with a quantity.'**
  String get reqNeedLine;

  /// No description provided for @reqRemoveLine.
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get reqRemoveLine;

  /// No description provided for @reqNone.
  ///
  /// In en, this message translates to:
  /// **'No requisitions yet'**
  String get reqNone;

  /// No description provided for @reqRequestedBy.
  ///
  /// In en, this message translates to:
  /// **'Requested by {name}'**
  String reqRequestedBy(String name);

  /// No description provided for @reqApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get reqApprove;

  /// No description provided for @reqReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reqReject;

  /// No description provided for @reqRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject {reference}'**
  String reqRejectTitle(String reference);

  /// No description provided for @reqApproved.
  ///
  /// In en, this message translates to:
  /// **'Requisition approved.'**
  String get reqApproved;

  /// No description provided for @reqRejected.
  ///
  /// In en, this message translates to:
  /// **'Requisition rejected.'**
  String get reqRejected;

  /// No description provided for @reqOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get reqOrder;

  /// No description provided for @reqOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order {reference}'**
  String reqOrderTitle(String reference);

  /// No description provided for @reqValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get reqValidUntil;

  /// No description provided for @reqValidUntilValue.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String reqValidUntilValue(String date);

  /// No description provided for @reqDirect.
  ///
  /// In en, this message translates to:
  /// **'Order directly'**
  String get reqDirect;

  /// No description provided for @reqQuote.
  ///
  /// In en, this message translates to:
  /// **'Record a quotation'**
  String get reqQuote;

  /// No description provided for @reqQuoteRef.
  ///
  /// In en, this message translates to:
  /// **'Quotation reference'**
  String get reqQuoteRef;

  /// No description provided for @reqLineCost.
  ///
  /// In en, this message translates to:
  /// **'{name} × {quantity}: unit cost (₹)'**
  String reqLineCost(String name, String quantity);

  /// No description provided for @reqPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place purchase order'**
  String get reqPlaceOrder;

  /// No description provided for @reqSaveQuote.
  ///
  /// In en, this message translates to:
  /// **'Save quotation'**
  String get reqSaveQuote;

  /// No description provided for @reqOrdered.
  ///
  /// In en, this message translates to:
  /// **'Purchase order placed.'**
  String get reqOrdered;

  /// No description provided for @reqQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted; purchase order placed.'**
  String get reqQuoteAccepted;

  /// No description provided for @reqAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get reqAccept;

  /// No description provided for @reqChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose…'**
  String get reqChoose;

  /// No description provided for @mvTab.
  ///
  /// In en, this message translates to:
  /// **'Issues & returns'**
  String get mvTab;

  /// No description provided for @mvIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue to a department'**
  String get mvIssueTitle;

  /// No description provided for @mvIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get mvIssue;

  /// No description provided for @mvNeedIssue.
  ///
  /// In en, this message translates to:
  /// **'Choose the department and item and enter a quantity.'**
  String get mvNeedIssue;

  /// No description provided for @mvIssued.
  ///
  /// In en, this message translates to:
  /// **'Stock issued.'**
  String get mvIssued;

  /// No description provided for @mvNoIssues.
  ///
  /// In en, this message translates to:
  /// **'Nothing issued yet'**
  String get mvNoIssues;

  /// No description provided for @mvIssueLine.
  ///
  /// In en, this message translates to:
  /// **'{quantity} {item} → {department}'**
  String mvIssueLine(String quantity, String item, String department);

  /// No description provided for @mvIssuedBy.
  ///
  /// In en, this message translates to:
  /// **'Issued by {name}'**
  String mvIssuedBy(String name);

  /// No description provided for @mvReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Received stock: return or settle'**
  String get mvReceivedTitle;

  /// No description provided for @mvNoReceived.
  ///
  /// In en, this message translates to:
  /// **'No received stock open for return'**
  String get mvNoReceived;

  /// No description provided for @mvOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {open} / {received}'**
  String mvOpen(String open, String received);

  /// No description provided for @mvReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to supplier'**
  String get mvReturn;

  /// No description provided for @mvRecordUse.
  ///
  /// In en, this message translates to:
  /// **'Record use'**
  String get mvRecordUse;

  /// No description provided for @mvSettleTitle.
  ///
  /// In en, this message translates to:
  /// **'Record consignment use'**
  String get mvSettleTitle;

  /// No description provided for @mvUpTo.
  ///
  /// In en, this message translates to:
  /// **'up to {left}'**
  String mvUpTo(String left);

  /// No description provided for @mvEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String mvEach(String amount);

  /// No description provided for @mvReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Damaged packs'**
  String get mvReasonHint;

  /// No description provided for @mvBillRef.
  ///
  /// In en, this message translates to:
  /// **'Supplier bill reference'**
  String get mvBillRef;

  /// No description provided for @mvNeedQty.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity from 1 to {left}.'**
  String mvNeedQty(String left);

  /// No description provided for @mvNeedReason.
  ///
  /// In en, this message translates to:
  /// **'Enter the reason for the return.'**
  String get mvNeedReason;

  /// No description provided for @mvReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned to the supplier.'**
  String get mvReturned;

  /// No description provided for @mvSettled.
  ///
  /// In en, this message translates to:
  /// **'Consignment use recorded.'**
  String get mvSettled;

  /// No description provided for @mvItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get mvItem;

  /// No description provided for @itemAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add inventory item'**
  String get itemAddTitle;

  /// No description provided for @itemEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String itemEditTitle(String name);

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemName;

  /// No description provided for @itemSalt.
  ///
  /// In en, this message translates to:
  /// **'Salt (generic name)'**
  String get itemSalt;

  /// No description provided for @itemSaltHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ibuprofen, or paracetamol, caffeine for a combination. Used by the prescription safety check.'**
  String get itemSaltHint;

  /// No description provided for @itemSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get itemSelectCategory;

  /// No description provided for @catMedicalSupplies.
  ///
  /// In en, this message translates to:
  /// **'Medical Supplies'**
  String get catMedicalSupplies;

  /// No description provided for @catSurgical.
  ///
  /// In en, this message translates to:
  /// **'Surgical'**
  String get catSurgical;

  /// No description provided for @catEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get catEquipment;

  /// No description provided for @catGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get catGeneral;

  /// No description provided for @itemQtyInStock.
  ///
  /// In en, this message translates to:
  /// **'Quantity in stock'**
  String get itemQtyInStock;

  /// No description provided for @itemUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get itemUnit;

  /// No description provided for @itemUnitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tablet, Box, Bottle, Piece'**
  String get itemUnitHint;

  /// No description provided for @itemReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Flagged as low stock at or below this'**
  String get itemReorderHint;

  /// No description provided for @itemUsualSupplier.
  ///
  /// In en, this message translates to:
  /// **'Usual supplier'**
  String get itemUsualSupplier;

  /// No description provided for @itemExpiryMonth.
  ///
  /// In en, this message translates to:
  /// **'Expiry (month)'**
  String get itemExpiryMonth;

  /// No description provided for @itemLedgerNote.
  ///
  /// In en, this message translates to:
  /// **'Use “Adjust” on the list to add or remove stock with a reason, or receive a purchase order; both keep the stock ledger.'**
  String get itemLedgerNote;

  /// No description provided for @itemNeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter the item name.'**
  String get itemNeedName;

  /// No description provided for @itemNeedCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get itemNeedCategory;

  /// No description provided for @itemNeedQty.
  ///
  /// In en, this message translates to:
  /// **'Enter the quantity in stock.'**
  String get itemNeedQty;

  /// No description provided for @itemDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this medicine?'**
  String get itemDeleteConfirm;

  /// No description provided for @itemViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory item'**
  String get itemViewTitle;

  /// No description provided for @itemId.
  ///
  /// In en, this message translates to:
  /// **'Item ID'**
  String get itemId;

  /// No description provided for @itemView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get itemView;

  /// No description provided for @invHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock history'**
  String get invHistoryTitle;

  /// No description provided for @invHistoryNone.
  ///
  /// In en, this message translates to:
  /// **'No stock movements recorded yet'**
  String get invHistoryNone;

  /// No description provided for @invHistoryUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown item'**
  String get invHistoryUnknown;

  /// No description provided for @invAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get invAllCategories;

  /// No description provided for @invAllStock.
  ///
  /// In en, this message translates to:
  /// **'All Stock'**
  String get invAllStock;

  /// No description provided for @invShown.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} items'**
  String invShown(String shown, String total);

  /// No description provided for @invNoItems.
  ///
  /// In en, this message translates to:
  /// **'No inventory items yet'**
  String get invNoItems;

  /// No description provided for @advTitle.
  ///
  /// In en, this message translates to:
  /// **'Advance payments'**
  String get advTitle;

  /// No description provided for @advIntro.
  ///
  /// In en, this message translates to:
  /// **'Deposits held for patients, adjusted against their bills.'**
  String get advIntro;

  /// No description provided for @advReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive advance'**
  String get advReceive;

  /// No description provided for @advNone.
  ///
  /// In en, this message translates to:
  /// **'No advance payments yet'**
  String get advNone;

  /// No description provided for @advBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String advBalance(String amount);

  /// No description provided for @advAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust against bill'**
  String get advAdjust;

  /// No description provided for @advRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get advRefund;

  /// No description provided for @advAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust advance against a bill'**
  String get advAdjustTitle;

  /// No description provided for @advRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund advance'**
  String get advRefundTitle;

  /// No description provided for @advAccountLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · Advance balance: {amount}'**
  String advAccountLine(String name, String amount);

  /// No description provided for @advBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get advBill;

  /// No description provided for @advDueOnBill.
  ///
  /// In en, this message translates to:
  /// **'Due on this bill: {due}'**
  String advDueOnBill(String due);

  /// No description provided for @advNoBills.
  ///
  /// In en, this message translates to:
  /// **'No unpaid bills for this patient'**
  String get advNoBills;

  /// No description provided for @advBillOption.
  ///
  /// In en, this message translates to:
  /// **'{number} · due {amount}'**
  String advBillOption(String number, String amount);

  /// No description provided for @advAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get advAmount;

  /// No description provided for @advPaidBackBy.
  ///
  /// In en, this message translates to:
  /// **'Paid back by'**
  String get advPaidBackBy;

  /// No description provided for @advReceivedBy.
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get advReceivedBy;

  /// No description provided for @advReference.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get advReference;

  /// No description provided for @advReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'UPI or cheque reference'**
  String get advReferenceHint;

  /// No description provided for @advReasonHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Discharged, unused advance'**
  String get advReasonHint;

  /// No description provided for @advNeedAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get advNeedAmount;

  /// No description provided for @advNeedPatient.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient.'**
  String get advNeedPatient;

  /// No description provided for @advNeedBill.
  ///
  /// In en, this message translates to:
  /// **'Choose the bill.'**
  String get advNeedBill;

  /// No description provided for @advNeedReason.
  ///
  /// In en, this message translates to:
  /// **'Enter the reason for the refund.'**
  String get advNeedReason;

  /// No description provided for @advReceived.
  ///
  /// In en, this message translates to:
  /// **'Advance received.'**
  String get advReceived;

  /// No description provided for @advAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Advance adjusted against the bill.'**
  String get advAdjusted;

  /// No description provided for @advRefunded.
  ///
  /// In en, this message translates to:
  /// **'Advance refunded.'**
  String get advRefunded;

  /// No description provided for @advKindDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get advKindDeposit;

  /// No description provided for @advKindApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied to bill'**
  String get advKindApplied;

  /// No description provided for @advKindReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned from bill'**
  String get advKindReturned;

  /// No description provided for @advKindRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunded to patient'**
  String get advKindRefund;

  /// No description provided for @unbTitle.
  ///
  /// In en, this message translates to:
  /// **'Unbilled work ({count})'**
  String unbTitle(String count);

  /// No description provided for @unbIntro.
  ///
  /// In en, this message translates to:
  /// **'Consultations and laboratory tests that could not be billed because they had no price, and charges from cancelled bills.'**
  String get unbIntro;

  /// No description provided for @unbSince.
  ///
  /// In en, this message translates to:
  /// **'Since (at most 90 days back)'**
  String get unbSince;

  /// No description provided for @unbBillPriced.
  ///
  /// In en, this message translates to:
  /// **'Bill priced work ({count})'**
  String unbBillPriced(String count);

  /// No description provided for @unbConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get unbConsultation;

  /// No description provided for @unbImaging.
  ///
  /// In en, this message translates to:
  /// **'Imaging study'**
  String get unbImaging;

  /// No description provided for @unbLab.
  ///
  /// In en, this message translates to:
  /// **'Laboratory test'**
  String get unbLab;

  /// No description provided for @unbOnCancelled.
  ///
  /// In en, this message translates to:
  /// **'On cancelled bill {invoice}: {reason}'**
  String unbOnCancelled(String invoice, String reason);

  /// No description provided for @unbNoReason.
  ///
  /// In en, this message translates to:
  /// **'no reason recorded'**
  String get unbNoReason;

  /// No description provided for @unbPriced.
  ///
  /// In en, this message translates to:
  /// **'Priced'**
  String get unbPriced;

  /// No description provided for @unbNeedsPrice.
  ///
  /// In en, this message translates to:
  /// **'Add a price first'**
  String get unbNeedsPrice;

  /// No description provided for @unbBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get unbBill;

  /// No description provided for @unbBillAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill this again?'**
  String get unbBillAgainTitle;

  /// No description provided for @unbBillAgainMsg.
  ///
  /// In en, this message translates to:
  /// **'It was on bill {invoice}, cancelled because: {reason}'**
  String unbBillAgainMsg(String invoice, String reason);

  /// No description provided for @unbBillIt.
  ///
  /// In en, this message translates to:
  /// **'Bill it'**
  String get unbBillIt;

  /// No description provided for @unbBillAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill {count} services?'**
  String unbBillAllTitle(String count);

  /// No description provided for @unbBillAllMsg.
  ///
  /// In en, this message translates to:
  /// **'Each goes on the patient\'s open bill at today\'s price. Services without a price stay on this list.'**
  String get unbBillAllMsg;

  /// No description provided for @unbBillThem.
  ///
  /// In en, this message translates to:
  /// **'Bill them'**
  String get unbBillThem;

  /// No description provided for @unbBilled.
  ///
  /// In en, this message translates to:
  /// **'{count} services billed.'**
  String unbBilled(String count);

  /// No description provided for @plTitle.
  ///
  /// In en, this message translates to:
  /// **'Price list'**
  String get plTitle;

  /// No description provided for @plIntro.
  ///
  /// In en, this message translates to:
  /// **'Prices in force today. Consultations, laboratory tests and bed days are charged from here automatically.'**
  String get plIntro;

  /// No description provided for @plShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get plShow;

  /// No description provided for @plHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get plHide;

  /// No description provided for @plNone.
  ///
  /// In en, this message translates to:
  /// **'No prices yet. Until a service has a price, its work is recorded as unbilled.'**
  String get plNone;

  /// No description provided for @plForAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get plForAll;

  /// No description provided for @plRowLine.
  ///
  /// In en, this message translates to:
  /// **'{category} · {who} · GST {tax}% · from {from}'**
  String plRowLine(String category, String who, String tax, String from);

  /// No description provided for @plRetire.
  ///
  /// In en, this message translates to:
  /// **'Retire'**
  String get plRetire;

  /// No description provided for @plRetireTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop charging {name}?'**
  String plRetireTitle(String name);

  /// No description provided for @plRetireMsg.
  ///
  /// In en, this message translates to:
  /// **'Its last day is today. Bills already made keep this price.'**
  String get plRetireMsg;

  /// No description provided for @plRetirePrice.
  ///
  /// In en, this message translates to:
  /// **'Retire price'**
  String get plRetirePrice;

  /// No description provided for @plRetired.
  ///
  /// In en, this message translates to:
  /// **'Price retired.'**
  String get plRetired;

  /// No description provided for @plAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a price'**
  String get plAdd;

  /// No description provided for @plCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get plCode;

  /// No description provided for @plName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get plName;

  /// No description provided for @plNameHint.
  ///
  /// In en, this message translates to:
  /// **'OPD consultation'**
  String get plNameHint;

  /// No description provided for @plAppliesTo.
  ///
  /// In en, this message translates to:
  /// **'Applies to'**
  String get plAppliesTo;

  /// No description provided for @plOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get plOptional;

  /// No description provided for @plHintConsultation.
  ///
  /// In en, this message translates to:
  /// **'Visit type, e.g. OPD; empty for every visit'**
  String get plHintConsultation;

  /// No description provided for @plHintLaboratory.
  ///
  /// In en, this message translates to:
  /// **'Test name exactly as ordered, e.g. Lipid Profile'**
  String get plHintLaboratory;

  /// No description provided for @plHintImaging.
  ///
  /// In en, this message translates to:
  /// **'Modality and body part, e.g. X-ray Chest PA; or the modality alone, e.g. X-ray'**
  String get plHintImaging;

  /// No description provided for @plHintBed.
  ///
  /// In en, this message translates to:
  /// **'Bed type, e.g. ICU; empty for every bed'**
  String get plHintBed;

  /// No description provided for @plPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (₹)'**
  String get plPrice;

  /// No description provided for @plGst.
  ///
  /// In en, this message translates to:
  /// **'GST %'**
  String get plGst;

  /// No description provided for @plAddPrice.
  ///
  /// In en, this message translates to:
  /// **'Add price'**
  String get plAddPrice;

  /// No description provided for @plNeed.
  ///
  /// In en, this message translates to:
  /// **'Give a code, a name and a price above ₹0.'**
  String get plNeed;

  /// No description provided for @plGstInvalid.
  ///
  /// In en, this message translates to:
  /// **'GST must be between 0 and 100.'**
  String get plGstInvalid;

  /// No description provided for @plAdded.
  ///
  /// In en, this message translates to:
  /// **'Price added.'**
  String get plAdded;

  /// No description provided for @plCatConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get plCatConsultation;

  /// No description provided for @plCatLaboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory investigation'**
  String get plCatLaboratory;

  /// No description provided for @plCatImaging.
  ///
  /// In en, this message translates to:
  /// **'Imaging / radiology'**
  String get plCatImaging;

  /// No description provided for @plCatBed.
  ///
  /// In en, this message translates to:
  /// **'Bed charge per day'**
  String get plCatBed;

  /// No description provided for @plCatInpatient.
  ///
  /// In en, this message translates to:
  /// **'Inpatient service'**
  String get plCatInpatient;

  /// No description provided for @plCatProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get plCatProcedure;

  /// No description provided for @plCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other service'**
  String get plCatOther;

  /// No description provided for @psTitle.
  ///
  /// In en, this message translates to:
  /// **'Services from the price list'**
  String get psTitle;

  /// No description provided for @psService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get psService;

  /// No description provided for @psAdd.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get psAdd;

  /// No description provided for @psNone.
  ///
  /// In en, this message translates to:
  /// **'No other services are on the price list yet.'**
  String get psNone;

  /// No description provided for @psEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String psEach(String amount);

  /// No description provided for @psGst.
  ///
  /// In en, this message translates to:
  /// **'+ GST {rate}%'**
  String psGst(String rate);

  /// No description provided for @psNeedLine.
  ///
  /// In en, this message translates to:
  /// **'Add a line or a service from the price list.'**
  String get psNeedLine;

  /// No description provided for @bbIntro.
  ///
  /// In en, this message translates to:
  /// **'Stock and requests at {hospital}.'**
  String bbIntro(String hospital);

  /// No description provided for @bbNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get bbNewRequest;

  /// No description provided for @bbStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock by blood group'**
  String get bbStockTitle;

  /// No description provided for @bbStockIntro.
  ///
  /// In en, this message translates to:
  /// **'All components, in units. Groups with stock expiring within 7 days are flagged.'**
  String get bbStockIntro;

  /// No description provided for @bbExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get bbExpiringSoon;

  /// No description provided for @bbNoneInStock.
  ///
  /// In en, this message translates to:
  /// **'None in stock'**
  String get bbNoneInStock;

  /// No description provided for @bbUnits.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get bbUnits;

  /// No description provided for @bbRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get bbRequests;

  /// No description provided for @bbOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String bbOpenCount(String count);

  /// No description provided for @bbNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No blood requests yet'**
  String get bbNoRequests;

  /// No description provided for @bbRequestLine.
  ///
  /// In en, this message translates to:
  /// **'{group} · {component} · {units} units'**
  String bbRequestLine(String group, String component, String units);

  /// No description provided for @bbApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get bbApprove;

  /// No description provided for @bbReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get bbReject;

  /// No description provided for @bbIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get bbIssue;

  /// No description provided for @bbEditRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit request'**
  String get bbEditRequest;

  /// No description provided for @bbDeleteRequest.
  ///
  /// In en, this message translates to:
  /// **'Delete request'**
  String get bbDeleteRequest;

  /// No description provided for @bbLots.
  ///
  /// In en, this message translates to:
  /// **'Inventory lots'**
  String get bbLots;

  /// No description provided for @bbNoLots.
  ///
  /// In en, this message translates to:
  /// **'No inventory recorded'**
  String get bbNoLots;

  /// No description provided for @bbExpired.
  ///
  /// In en, this message translates to:
  /// **' (expired)'**
  String get bbExpired;

  /// No description provided for @bbLotLine.
  ///
  /// In en, this message translates to:
  /// **'{group} · {component} · {units} units · expires {date}'**
  String bbLotLine(String group, String component, String units, String date);

  /// No description provided for @bbNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New blood request'**
  String get bbNewTitle;

  /// No description provided for @bbEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit blood request'**
  String get bbEditTitle;

  /// No description provided for @bbCreate.
  ///
  /// In en, this message translates to:
  /// **'Create request'**
  String get bbCreate;

  /// No description provided for @bbBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get bbBloodGroup;

  /// No description provided for @bbComponent.
  ///
  /// In en, this message translates to:
  /// **'Component'**
  String get bbComponent;

  /// No description provided for @bbUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get bbUnitsLabel;

  /// No description provided for @bbCompWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole Blood'**
  String get bbCompWhole;

  /// No description provided for @bbCompPrbc.
  ///
  /// In en, this message translates to:
  /// **'Packed Red Cells'**
  String get bbCompPrbc;

  /// No description provided for @bbCompPlatelets.
  ///
  /// In en, this message translates to:
  /// **'Platelets'**
  String get bbCompPlatelets;

  /// No description provided for @bbCompFfp.
  ///
  /// In en, this message translates to:
  /// **'Fresh Frozen Plasma'**
  String get bbCompFfp;

  /// No description provided for @bbCompCryo.
  ///
  /// In en, this message translates to:
  /// **'Cryoprecipitate'**
  String get bbCompCryo;

  /// No description provided for @bbNeedFields.
  ///
  /// In en, this message translates to:
  /// **'Choose the patient and blood group and enter at least 1 unit.'**
  String get bbNeedFields;

  /// No description provided for @bbDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete blood request?'**
  String get bbDeleteTitle;

  /// No description provided for @bbDeleteMsg.
  ///
  /// In en, this message translates to:
  /// **'Delete the request for {patient}? This cannot be undone.'**
  String bbDeleteMsg(String patient);

  /// No description provided for @bbApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve request?'**
  String get bbApproveTitle;

  /// No description provided for @bbApproveMsg.
  ///
  /// In en, this message translates to:
  /// **'Approve {units} unit(s) of {bloodGroup} {component} for {patient}? Stock is checked but not yet deducted.'**
  String bbApproveMsg(
    String units,
    String bloodGroup,
    String component,
    String patient,
  );

  /// No description provided for @bbIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Issue blood?'**
  String get bbIssueTitle;

  /// No description provided for @bbIssueMsg.
  ///
  /// In en, this message translates to:
  /// **'Issue {units} unit(s) of {bloodGroup} {component} to {patient}? This deducts the units from stock.'**
  String bbIssueMsg(
    String units,
    String bloodGroup,
    String component,
    String patient,
  );

  /// No description provided for @bbRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject request?'**
  String get bbRejectTitle;

  /// No description provided for @bbRejectMsg.
  ///
  /// In en, this message translates to:
  /// **'Reject the request for {patient}?'**
  String bbRejectMsg(String patient);

  /// No description provided for @bbApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved'**
  String get bbApproved;

  /// No description provided for @bbIssued.
  ///
  /// In en, this message translates to:
  /// **'Blood issued and stock updated'**
  String get bbIssued;

  /// No description provided for @bbRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get bbRejected;

  /// No description provided for @bbCreated.
  ///
  /// In en, this message translates to:
  /// **'Blood request created'**
  String get bbCreated;

  /// No description provided for @bbUpdated.
  ///
  /// In en, this message translates to:
  /// **'Blood request updated'**
  String get bbUpdated;

  /// No description provided for @bbDeleted.
  ///
  /// In en, this message translates to:
  /// **'Blood request deleted'**
  String get bbDeleted;

  /// No description provided for @svTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital services'**
  String get svTitle;

  /// No description provided for @svTabOt.
  ///
  /// In en, this message translates to:
  /// **'Operation theatre'**
  String get svTabOt;

  /// No description provided for @svTabAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get svTabAmbulance;

  /// No description provided for @svTabMortuary.
  ///
  /// In en, this message translates to:
  /// **'Mortuary'**
  String get svTabMortuary;

  /// No description provided for @svTabCssd.
  ///
  /// In en, this message translates to:
  /// **'CSSD'**
  String get svTabCssd;

  /// No description provided for @svTabLaundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get svTabLaundry;

  /// No description provided for @svTabLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get svTabLeave;

  /// No description provided for @svTabFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get svTabFeedback;

  /// No description provided for @svTabTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get svTabTemplates;

  /// No description provided for @svOtIntro.
  ///
  /// In en, this message translates to:
  /// **'Theatre schedule. A theatre cannot be booked twice for the same time.'**
  String get svOtIntro;

  /// No description provided for @svTheatresIntro.
  ///
  /// In en, this message translates to:
  /// **'Theatres and procedure rooms of this hospital.'**
  String get svTheatresIntro;

  /// No description provided for @svTripsIntro.
  ///
  /// In en, this message translates to:
  /// **'Calls for an ambulance. One ambulance goes on one trip at a time.'**
  String get svTripsIntro;

  /// No description provided for @svAmbulancesIntro.
  ///
  /// In en, this message translates to:
  /// **'The hospital\'s ambulances.'**
  String get svAmbulancesIntro;

  /// No description provided for @svMortuaryIntro.
  ///
  /// In en, this message translates to:
  /// **'Bodies in the hospital\'s custody. Release needs a doctor or manager and, in a police case, the clearance reference.'**
  String get svMortuaryIntro;

  /// No description provided for @svCyclesIntro.
  ///
  /// In en, this message translates to:
  /// **'Sterilization cycles. Only sterile, unexpired sets with a passed indicator are issued.'**
  String get svCyclesIntro;

  /// No description provided for @svSetsIntro.
  ///
  /// In en, this message translates to:
  /// **'Instrument sets.'**
  String get svSetsIntro;

  /// No description provided for @svLaundryIntro.
  ///
  /// In en, this message translates to:
  /// **'Linen sent to the laundry and what came back.'**
  String get svLaundryIntro;

  /// No description provided for @svLeaveIntro.
  ///
  /// In en, this message translates to:
  /// **'Your leave requests. Administrators and managers see everyone\'s and decide.'**
  String get svLeaveIntro;

  /// No description provided for @svFeedbackIntro.
  ///
  /// In en, this message translates to:
  /// **'Patients\' feedback, answered by an administrator or manager.'**
  String get svFeedbackIntro;

  /// No description provided for @svBookTheatre.
  ///
  /// In en, this message translates to:
  /// **'Book theatre'**
  String get svBookTheatre;

  /// No description provided for @svAddTheatre.
  ///
  /// In en, this message translates to:
  /// **'Add theatre'**
  String get svAddTheatre;

  /// No description provided for @svNewCall.
  ///
  /// In en, this message translates to:
  /// **'New call'**
  String get svNewCall;

  /// No description provided for @svAddAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Add ambulance'**
  String get svAddAmbulance;

  /// No description provided for @svReceiveBody.
  ///
  /// In en, this message translates to:
  /// **'Receive body'**
  String get svReceiveBody;

  /// No description provided for @svRecordCycle.
  ///
  /// In en, this message translates to:
  /// **'Record cycle'**
  String get svRecordCycle;

  /// No description provided for @svAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get svAddSet;

  /// No description provided for @svSendLinen.
  ///
  /// In en, this message translates to:
  /// **'Send linen'**
  String get svSendLinen;

  /// No description provided for @svApplyLeave.
  ///
  /// In en, this message translates to:
  /// **'Apply for leave'**
  String get svApplyLeave;

  /// No description provided for @svRecordFeedback.
  ///
  /// In en, this message translates to:
  /// **'Record feedback'**
  String get svRecordFeedback;

  /// No description provided for @svNewTemplate.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get svNewTemplate;

  /// No description provided for @svStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get svStarts;

  /// No description provided for @svEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get svEnds;

  /// No description provided for @svTheatre.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get svTheatre;

  /// No description provided for @svPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get svPatient;

  /// No description provided for @svProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get svProcedure;

  /// No description provided for @svSurgeon.
  ///
  /// In en, this message translates to:
  /// **'Surgeon'**
  String get svSurgeon;

  /// No description provided for @svAnaesthesia.
  ///
  /// In en, this message translates to:
  /// **'Anaesthesia'**
  String get svAnaesthesia;

  /// No description provided for @svNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get svNotes;

  /// No description provided for @svInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get svInUse;

  /// No description provided for @svName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get svName;

  /// No description provided for @svCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get svCalled;

  /// No description provided for @svCaller.
  ///
  /// In en, this message translates to:
  /// **'Caller'**
  String get svCaller;

  /// No description provided for @svCallerName.
  ///
  /// In en, this message translates to:
  /// **'Caller name'**
  String get svCallerName;

  /// No description provided for @svCallerPhone.
  ///
  /// In en, this message translates to:
  /// **'Caller phone'**
  String get svCallerPhone;

  /// No description provided for @svPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get svPickup;

  /// No description provided for @svPickupAddress.
  ///
  /// In en, this message translates to:
  /// **'Pickup address'**
  String get svPickupAddress;

  /// No description provided for @svDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get svDestination;

  /// No description provided for @svCrew.
  ///
  /// In en, this message translates to:
  /// **'Crew'**
  String get svCrew;

  /// No description provided for @svVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get svVehicle;

  /// No description provided for @svVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get svVehicleNumber;

  /// No description provided for @svType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get svType;

  /// No description provided for @svDeceasedName.
  ///
  /// In en, this message translates to:
  /// **'Name of the deceased'**
  String get svDeceasedName;

  /// No description provided for @svTimeOfDeath.
  ///
  /// In en, this message translates to:
  /// **'Time of death'**
  String get svTimeOfDeath;

  /// No description provided for @svStorageUnit.
  ///
  /// In en, this message translates to:
  /// **'Storage unit'**
  String get svStorageUnit;

  /// No description provided for @svUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get svUnit;

  /// No description provided for @svCause.
  ///
  /// In en, this message translates to:
  /// **'Cause as certified'**
  String get svCause;

  /// No description provided for @svMedicoLegal.
  ///
  /// In en, this message translates to:
  /// **'Medico-legal (police) case'**
  String get svMedicoLegal;

  /// No description provided for @svPoliceCase.
  ///
  /// In en, this message translates to:
  /// **'Police case'**
  String get svPoliceCase;

  /// No description provided for @svPoliceReference.
  ///
  /// In en, this message translates to:
  /// **'Police reference'**
  String get svPoliceReference;

  /// No description provided for @svReleasedTo.
  ///
  /// In en, this message translates to:
  /// **'Released to'**
  String get svReleasedTo;

  /// No description provided for @svRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get svRelation;

  /// No description provided for @svIdLast4.
  ///
  /// In en, this message translates to:
  /// **'ID last 4 digits'**
  String get svIdLast4;

  /// No description provided for @svPoliceClearance.
  ///
  /// In en, this message translates to:
  /// **'Police clearance reference'**
  String get svPoliceClearance;

  /// No description provided for @svSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get svSet;

  /// No description provided for @svMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get svMethod;

  /// No description provided for @svLoad.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get svLoad;

  /// No description provided for @svLoadNumber.
  ///
  /// In en, this message translates to:
  /// **'Load number'**
  String get svLoadNumber;

  /// No description provided for @svSterilizedAt.
  ///
  /// In en, this message translates to:
  /// **'Sterilized at'**
  String get svSterilizedAt;

  /// No description provided for @svSterileUntil.
  ///
  /// In en, this message translates to:
  /// **'Sterile until'**
  String get svSterileUntil;

  /// No description provided for @svIndicatorPassed.
  ///
  /// In en, this message translates to:
  /// **'Indicator passed'**
  String get svIndicatorPassed;

  /// No description provided for @svIssuedTo.
  ///
  /// In en, this message translates to:
  /// **'Issued to'**
  String get svIssuedTo;

  /// No description provided for @svIssueTo.
  ///
  /// In en, this message translates to:
  /// **'Issue to'**
  String get svIssueTo;

  /// No description provided for @svCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get svCode;

  /// No description provided for @svSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get svSent;

  /// No description provided for @svDepartment.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get svDepartment;

  /// No description provided for @svItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get svItem;

  /// No description provided for @svItemHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bedsheets'**
  String get svItemHint;

  /// No description provided for @svQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get svQuantity;

  /// No description provided for @svReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get svReturned;

  /// No description provided for @svShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get svShort;

  /// No description provided for @svQuantityBack.
  ///
  /// In en, this message translates to:
  /// **'Quantity back'**
  String get svQuantityBack;

  /// No description provided for @svNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get svNote;

  /// No description provided for @svStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get svStaff;

  /// No description provided for @svFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get svFrom;

  /// No description provided for @svTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get svTo;

  /// No description provided for @svReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get svReason;

  /// No description provided for @svWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get svWhen;

  /// No description provided for @svRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get svRating;

  /// No description provided for @svRatingField.
  ///
  /// In en, this message translates to:
  /// **'Rating (1–5)'**
  String get svRatingField;

  /// No description provided for @svAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get svAbout;

  /// No description provided for @svComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get svComments;

  /// No description provided for @svResponse.
  ///
  /// In en, this message translates to:
  /// **'Response'**
  String get svResponse;

  /// No description provided for @svResponseField.
  ///
  /// In en, this message translates to:
  /// **'Response or action taken'**
  String get svResponseField;

  /// No description provided for @svCloseIt.
  ///
  /// In en, this message translates to:
  /// **'Close it'**
  String get svCloseIt;

  /// No description provided for @svKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get svKind;

  /// No description provided for @svText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get svText;

  /// No description provided for @svStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get svStart;

  /// No description provided for @svComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get svComplete;

  /// No description provided for @svCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get svCancel;

  /// No description provided for @svDispatch.
  ///
  /// In en, this message translates to:
  /// **'Dispatch'**
  String get svDispatch;

  /// No description provided for @svRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get svRelease;

  /// No description provided for @svIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get svIssue;

  /// No description provided for @svReceivedBack.
  ///
  /// In en, this message translates to:
  /// **'Received back'**
  String get svReceivedBack;

  /// No description provided for @svApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get svApprove;

  /// No description provided for @svReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get svReject;

  /// No description provided for @svRespond.
  ///
  /// In en, this message translates to:
  /// **'Respond'**
  String get svRespond;

  /// No description provided for @svOptGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get svOptGeneral;

  /// No description provided for @svOptSpinal.
  ///
  /// In en, this message translates to:
  /// **'Spinal'**
  String get svOptSpinal;

  /// No description provided for @svOptRegional.
  ///
  /// In en, this message translates to:
  /// **'Regional'**
  String get svOptRegional;

  /// No description provided for @svOptLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get svOptLocal;

  /// No description provided for @svOptSedation.
  ///
  /// In en, this message translates to:
  /// **'Sedation'**
  String get svOptSedation;

  /// No description provided for @svOptAutoclave.
  ///
  /// In en, this message translates to:
  /// **'Autoclave'**
  String get svOptAutoclave;

  /// No description provided for @svOptPlasma.
  ///
  /// In en, this message translates to:
  /// **'Plasma'**
  String get svOptPlasma;

  /// No description provided for @svOptCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get svOptCasual;

  /// No description provided for @svOptSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get svOptSick;

  /// No description provided for @svOptEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get svOptEarned;

  /// No description provided for @svOptOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get svOptOther;

  /// No description provided for @svOptCare.
  ///
  /// In en, this message translates to:
  /// **'Care'**
  String get svOptCare;

  /// No description provided for @svOptCleanliness.
  ///
  /// In en, this message translates to:
  /// **'Cleanliness'**
  String get svOptCleanliness;

  /// No description provided for @svOptWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting time'**
  String get svOptWaiting;

  /// No description provided for @svOptStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff behaviour'**
  String get svOptStaff;

  /// No description provided for @svOptBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get svOptBilling;

  /// No description provided for @svOptClinicalNote.
  ///
  /// In en, this message translates to:
  /// **'Clinical note'**
  String get svOptClinicalNote;

  /// No description provided for @svOptDischarge.
  ///
  /// In en, this message translates to:
  /// **'Discharge advice'**
  String get svOptDischarge;

  /// No description provided for @svOptLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get svOptLetter;

  /// No description provided for @svOptMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get svOptMessage;

  /// No description provided for @svYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get svYes;

  /// No description provided for @svNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get svNo;

  /// No description provided for @svNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get svNothing;

  /// No description provided for @svNotForRole.
  ///
  /// In en, this message translates to:
  /// **'Not available for your role.'**
  String get svNotForRole;

  /// No description provided for @svSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get svSaved;

  /// No description provided for @svIntro.
  ///
  /// In en, this message translates to:
  /// **'Theatre, ambulance, mortuary, CSSD, laundry, leave, feedback and templates at {hospital}.'**
  String svIntro(String hospital);

  /// No description provided for @svTemplatesIntro.
  ///
  /// In en, this message translates to:
  /// **'Reusable text: notes, discharge advice, letters and messages. {token} are filled in when used.'**
  String svTemplatesIntro(String token);

  /// No description provided for @svNeedField.
  ///
  /// In en, this message translates to:
  /// **'Fill in {field}.'**
  String svNeedField(String field);

  /// No description provided for @rpIntro.
  ///
  /// In en, this message translates to:
  /// **'Operational and financial figures for {hospital}, counted on the server.'**
  String rpIntro(String hospital);

  /// No description provided for @rpToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rpToday;

  /// No description provided for @rpWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get rpWeek;

  /// No description provided for @rpMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get rpMonth;

  /// No description provided for @rpYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get rpYear;

  /// No description provided for @rpLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading report figures…'**
  String get rpLoading;

  /// No description provided for @rpPartial.
  ///
  /// In en, this message translates to:
  /// **'Some report data could not be loaded.'**
  String get rpPartial;

  /// No description provided for @rpOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get rpOverview;

  /// No description provided for @rpPatients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get rpPatients;

  /// No description provided for @rpPatientsSub.
  ///
  /// In en, this message translates to:
  /// **'Registered patients'**
  String get rpPatientsSub;

  /// No description provided for @rpDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get rpDoctors;

  /// No description provided for @rpDoctorsSub.
  ///
  /// In en, this message translates to:
  /// **'Active doctors'**
  String get rpDoctorsSub;

  /// No description provided for @rpAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get rpAppointments;

  /// No description provided for @rpInPeriod.
  ///
  /// In en, this message translates to:
  /// **'In {period}'**
  String rpInPeriod(String period);

  /// No description provided for @rpPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get rpPrescriptions;

  /// No description provided for @rpPrescriptionsSub.
  ///
  /// In en, this message translates to:
  /// **'Doctor prescriptions'**
  String get rpPrescriptionsSub;

  /// No description provided for @rpFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial Report'**
  String get rpFinancial;

  /// No description provided for @rpTotalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get rpTotalRevenue;

  /// No description provided for @rpTotalRevenueSub.
  ///
  /// In en, this message translates to:
  /// **'Overall revenue'**
  String get rpTotalRevenueSub;

  /// No description provided for @rpPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get rpPharmacy;

  /// No description provided for @rpPharmacySub.
  ///
  /// In en, this message translates to:
  /// **'Medicine sales'**
  String get rpPharmacySub;

  /// No description provided for @rpLaboratory.
  ///
  /// In en, this message translates to:
  /// **'Laboratory'**
  String get rpLaboratory;

  /// No description provided for @rpLaboratorySub.
  ///
  /// In en, this message translates to:
  /// **'Laboratory revenue'**
  String get rpLaboratorySub;

  /// No description provided for @rpNotTracked.
  ///
  /// In en, this message translates to:
  /// **'Not tracked'**
  String get rpNotTracked;

  /// No description provided for @rpRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get rpRestricted;

  /// No description provided for @rpBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get rpBills;

  /// No description provided for @rpBillsSub.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid • {pending} pending'**
  String rpBillsSub(String paid, String pending);

  /// No description provided for @rpAppointmentReport.
  ///
  /// In en, this message translates to:
  /// **'Appointment Report'**
  String get rpAppointmentReport;

  /// No description provided for @rpAppointmentIntro.
  ///
  /// In en, this message translates to:
  /// **'Current appointment status.'**
  String get rpAppointmentIntro;

  /// No description provided for @rpCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get rpCompleted;

  /// No description provided for @rpWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get rpWaiting;

  /// No description provided for @rpConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get rpConfirmed;

  /// No description provided for @rpBedReport.
  ///
  /// In en, this message translates to:
  /// **'Bed Report'**
  String get rpBedReport;

  /// No description provided for @rpBedIntro.
  ///
  /// In en, this message translates to:
  /// **'Current hospital bed occupancy.'**
  String get rpBedIntro;

  /// No description provided for @rpTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get rpTotal;

  /// No description provided for @rpAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get rpAvailable;

  /// No description provided for @rpOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get rpOccupied;

  /// No description provided for @rpOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy {percent}%'**
  String rpOccupancy(String percent);

  /// No description provided for @rpDoctorDepartments.
  ///
  /// In en, this message translates to:
  /// **'Doctor Departments'**
  String get rpDoctorDepartments;

  /// No description provided for @rpDoctorDepartmentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Doctors working in this hospital.'**
  String get rpDoctorDepartmentsIntro;

  /// No description provided for @rpLabReport.
  ///
  /// In en, this message translates to:
  /// **'Laboratory Report'**
  String get rpLabReport;

  /// No description provided for @rpLabIntro.
  ///
  /// In en, this message translates to:
  /// **'Laboratory activity for this hospital.'**
  String get rpLabIntro;

  /// No description provided for @rpLabLine.
  ///
  /// In en, this message translates to:
  /// **'LAB-{id} · {patient}'**
  String rpLabLine(String id, String patient);

  /// No description provided for @rpActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Hospital Activity'**
  String get rpActivity;

  /// No description provided for @rpActivityFor.
  ///
  /// In en, this message translates to:
  /// **'Latest activities for {hospital}.'**
  String rpActivityFor(String hospital);

  /// No description provided for @rpPeriod.
  ///
  /// In en, this message translates to:
  /// **'Report Period'**
  String get rpPeriod;

  /// No description provided for @rpIsolated.
  ///
  /// In en, this message translates to:
  /// **'Hospital data is isolated using hospital ID.'**
  String get rpIsolated;

  /// No description provided for @rpNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show'**
  String get rpNone;

  /// No description provided for @ercAddOrder.
  ///
  /// In en, this message translates to:
  /// **'Add order'**
  String get ercAddOrder;

  /// No description provided for @ercOrderType.
  ///
  /// In en, this message translates to:
  /// **'Order type'**
  String get ercOrderType;

  /// No description provided for @ercOrderLab.
  ///
  /// In en, this message translates to:
  /// **'Lab investigation'**
  String get ercOrderLab;

  /// No description provided for @ercOrderImaging.
  ///
  /// In en, this message translates to:
  /// **'Imaging'**
  String get ercOrderImaging;

  /// No description provided for @ercOrderMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication'**
  String get ercOrderMedication;

  /// No description provided for @ercOrderProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure'**
  String get ercOrderProcedure;

  /// No description provided for @ercOrderConsult.
  ///
  /// In en, this message translates to:
  /// **'Specialist consultation'**
  String get ercOrderConsult;

  /// No description provided for @ercDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get ercDescription;

  /// No description provided for @ercOrderedBy.
  ///
  /// In en, this message translates to:
  /// **'Ordered by'**
  String get ercOrderedBy;

  /// No description provided for @ercNotSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get ercNotSpecified;

  /// No description provided for @ercOrderAdded.
  ///
  /// In en, this message translates to:
  /// **'Order added'**
  String get ercOrderAdded;

  /// No description provided for @ercPrescribe.
  ///
  /// In en, this message translates to:
  /// **'Prescribe medicine'**
  String get ercPrescribe;

  /// No description provided for @ercMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get ercMedicine;

  /// No description provided for @ercDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get ercDose;

  /// No description provided for @ercRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get ercRoute;

  /// No description provided for @ercFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get ercFrequency;

  /// No description provided for @ercFrequencyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Q8H, BID'**
  String get ercFrequencyHint;

  /// No description provided for @ercDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get ercDuration;

  /// No description provided for @ercDurationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 5 days'**
  String get ercDurationHint;

  /// No description provided for @ercPrescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by'**
  String get ercPrescribedBy;

  /// No description provided for @ercPrescribeAction.
  ///
  /// In en, this message translates to:
  /// **'Prescribe'**
  String get ercPrescribeAction;

  /// No description provided for @ercMedPrescribed.
  ///
  /// In en, this message translates to:
  /// **'Medication prescribed'**
  String get ercMedPrescribed;

  /// No description provided for @ercNeedOrder.
  ///
  /// In en, this message translates to:
  /// **'Enter the order description.'**
  String get ercNeedOrder;

  /// No description provided for @ercNeedMed.
  ///
  /// In en, this message translates to:
  /// **'Enter the medicine, dose and frequency.'**
  String get ercNeedMed;

  /// No description provided for @ercGive.
  ///
  /// In en, this message translates to:
  /// **'Received and given'**
  String get ercGive;

  /// No description provided for @ercGivenNotice.
  ///
  /// In en, this message translates to:
  /// **'{name} marked as received and given.'**
  String ercGivenNotice(String name);

  /// No description provided for @ercChargeSlip.
  ///
  /// In en, this message translates to:
  /// **'ER charge slip'**
  String get ercChargeSlip;

  /// No description provided for @ercNothingCharged.
  ///
  /// In en, this message translates to:
  /// **'Nothing charged yet'**
  String get ercNothingCharged;

  /// No description provided for @ercPricesNote.
  ///
  /// In en, this message translates to:
  /// **'Prices are applied when the bill is made in Billing.'**
  String get ercPricesNote;

  /// No description provided for @ercOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get ercOrderButton;

  /// No description provided for @ipdReleaseBed.
  ///
  /// In en, this message translates to:
  /// **'Release bed'**
  String get ipdReleaseBed;

  /// No description provided for @ipdReleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Release bed?'**
  String get ipdReleaseTitle;

  /// No description provided for @ipdReleaseMsg.
  ///
  /// In en, this message translates to:
  /// **'Release {bed} held by {patient}?'**
  String ipdReleaseMsg(String bed, String patient);

  /// No description provided for @ipdBedReleasedNotice.
  ///
  /// In en, this message translates to:
  /// **'Bed released'**
  String get ipdBedReleasedNotice;

  /// No description provided for @consultationIntroHospital.
  ///
  /// In en, this message translates to:
  /// **'Visits at this hospital. Open one to see its vitals, notes, diagnoses, prescriptions and orders.'**
  String get consultationIntroHospital;

  /// No description provided for @visitSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Patient or visit #'**
  String get visitSearchHint;

  /// No description provided for @visitsAtHospital.
  ///
  /// In en, this message translates to:
  /// **'{count} at this hospital'**
  String visitsAtHospital(String count);

  /// No description provided for @noVisitMatches.
  ///
  /// In en, this message translates to:
  /// **'No visit matches'**
  String get noVisitMatches;

  /// No description provided for @prescriptionsIntroHospital.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions at this hospital. Doctors write them in a consultation.'**
  String get prescriptionsIntroHospital;

  /// No description provided for @csTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent and sharing'**
  String get csTitle;

  /// No description provided for @csIntro.
  ///
  /// In en, this message translates to:
  /// **'Review and sign consent forms, and control who can see your records.'**
  String get csIntro;

  /// No description provided for @csLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your consent information.'**
  String get csLoadFailed;

  /// No description provided for @csNoForms.
  ///
  /// In en, this message translates to:
  /// **'No consent forms available'**
  String get csNoForms;

  /// No description provided for @csNoFormsHint.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any pending consent forms at the moment.'**
  String get csNoFormsHint;

  /// No description provided for @csVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String csVersion(String version);

  /// No description provided for @csRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get csRequired;

  /// No description provided for @csSignedOn.
  ///
  /// In en, this message translates to:
  /// **'Signed on {date}'**
  String csSignedOn(String date);

  /// No description provided for @csNotSigned.
  ///
  /// In en, this message translates to:
  /// **'Not Signed'**
  String get csNotSigned;

  /// No description provided for @csReviewSign.
  ///
  /// In en, this message translates to:
  /// **'Review & Sign'**
  String get csReviewSign;

  /// No description provided for @csWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get csWithdraw;

  /// No description provided for @csSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {who}'**
  String csSignedBy(String who);

  /// No description provided for @csSignedByPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get csSignedByPatient;

  /// No description provided for @csSignedByProxy.
  ///
  /// In en, this message translates to:
  /// **'proxy ({relationship})'**
  String csSignedByProxy(String relationship);

  /// No description provided for @csSignTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Consent Form: {name}'**
  String csSignTitle(String name);

  /// No description provided for @csWithdrawLater.
  ///
  /// In en, this message translates to:
  /// **'Version {version}. You can withdraw this consent later on this page.'**
  String csWithdrawLater(String version);

  /// No description provided for @csSignatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Type your full name to provide your electronic signature'**
  String get csSignatureLabel;

  /// No description provided for @csSignaturePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get csSignaturePlaceholder;

  /// No description provided for @csAgree.
  ///
  /// In en, this message translates to:
  /// **'I have read and understood this consent form and agree to its terms.'**
  String get csAgree;

  /// No description provided for @csSignDocument.
  ///
  /// In en, this message translates to:
  /// **'Sign Document'**
  String get csSignDocument;

  /// No description provided for @csSignedNotice.
  ///
  /// In en, this message translates to:
  /// **'Signed: {name}'**
  String csSignedNotice(String name);

  /// No description provided for @csWithdrawAsk.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your consent for \"{name}\"?'**
  String csWithdrawAsk(String name);

  /// No description provided for @csWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Consent withdrawn: {name}'**
  String csWithdrawn(String name);

  /// No description provided for @csShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share My Records'**
  String get csShareTitle;

  /// No description provided for @csShareIntro.
  ///
  /// In en, this message translates to:
  /// **'Let another hospital see selected records from this hospital until a date you choose. Every time they open your records it is logged here.'**
  String get csShareIntro;

  /// No description provided for @csShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with hospital'**
  String get csShareWith;

  /// No description provided for @csSelectHospital.
  ///
  /// In en, this message translates to:
  /// **'Select a hospital'**
  String get csSelectHospital;

  /// No description provided for @csAccessEnds.
  ///
  /// In en, this message translates to:
  /// **'Access ends on {date}'**
  String csAccessEnds(String date);

  /// No description provided for @csRecordsToShare.
  ///
  /// In en, this message translates to:
  /// **'Records to share'**
  String get csRecordsToShare;

  /// No description provided for @csScopeVisits.
  ///
  /// In en, this message translates to:
  /// **'Visit history'**
  String get csScopeVisits;

  /// No description provided for @csScopeDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Diagnoses'**
  String get csScopeDiagnoses;

  /// No description provided for @csScopePrescriptions.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get csScopePrescriptions;

  /// No description provided for @csScopeLabResults.
  ///
  /// In en, this message translates to:
  /// **'Released lab results'**
  String get csScopeLabResults;

  /// No description provided for @csScopeDischarge.
  ///
  /// In en, this message translates to:
  /// **'Discharge summaries'**
  String get csScopeDischarge;

  /// No description provided for @csScopeAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get csScopeAllergies;

  /// No description provided for @csReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get csReason;

  /// No description provided for @csReasonPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Second opinion with cardiologist'**
  String get csReasonPlaceholder;

  /// No description provided for @csShareRecords.
  ///
  /// In en, this message translates to:
  /// **'Share Records'**
  String get csShareRecords;

  /// No description provided for @csShareMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a hospital, at least one record type, and the reason for sharing.'**
  String get csShareMissing;

  /// No description provided for @csShared.
  ///
  /// In en, this message translates to:
  /// **'Records shared. You can stop sharing at any time.'**
  String get csShared;

  /// No description provided for @csNoShares.
  ///
  /// In en, this message translates to:
  /// **'You are not sharing records with any hospital.'**
  String get csNoShares;

  /// No description provided for @csShareActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get csShareActive;

  /// No description provided for @csShareStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get csShareStopped;

  /// No description provided for @csShareExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get csShareExpired;

  /// No description provided for @csShareLine.
  ///
  /// In en, this message translates to:
  /// **'{scope} · until {date} · opened {count} time(s)'**
  String csShareLine(String scope, String date, String count);

  /// No description provided for @csStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing'**
  String get csStopSharing;

  /// No description provided for @csStopAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing with {hospital}? They will lose access immediately.'**
  String csStopAsk(String hospital);

  /// No description provided for @csStopped.
  ///
  /// In en, this message translates to:
  /// **'Sharing with {hospital} stopped.'**
  String csStopped(String hospital);

  /// No description provided for @csContactTitle.
  ///
  /// In en, this message translates to:
  /// **'How we may contact you'**
  String get csContactTitle;

  /// No description provided for @csContactIntro.
  ///
  /// In en, this message translates to:
  /// **'Reminders and updates from this hospital. You can change this at any time.'**
  String get csContactIntro;

  /// No description provided for @csContactNote.
  ///
  /// In en, this message translates to:
  /// **'Messages inside this portal are always shown. Text, WhatsApp and calls are sent only once the hospital has them set up.'**
  String get csContactNote;

  /// No description provided for @csChannelSms.
  ///
  /// In en, this message translates to:
  /// **'Text message (SMS)'**
  String get csChannelSms;

  /// No description provided for @csChannelWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get csChannelWhatsapp;

  /// No description provided for @csChannelVoice.
  ///
  /// In en, this message translates to:
  /// **'Automated voice call'**
  String get csChannelVoice;

  /// No description provided for @csChannelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get csChannelEmail;

  /// No description provided for @csContactLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your contact choices.'**
  String get csContactLoadFailed;

  /// No description provided for @csRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data rights'**
  String get csRightsTitle;

  /// No description provided for @csRightsIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask for a summary of your data, a correction or erasure, or raise a complaint.'**
  String get csRightsIntro;

  /// No description provided for @csOfficer.
  ///
  /// In en, this message translates to:
  /// **'Grievance officer: {name}'**
  String csOfficer(String name);

  /// No description provided for @csNoOfficer.
  ///
  /// In en, this message translates to:
  /// **'This hospital has not named a grievance officer yet; ask at the front desk.'**
  String get csNoOfficer;

  /// No description provided for @csAnswersWithin.
  ///
  /// In en, this message translates to:
  /// **'Answers within {days} days.'**
  String csAnswersWithin(String days);

  /// No description provided for @csAskingFor.
  ///
  /// In en, this message translates to:
  /// **'What you are asking for'**
  String get csAskingFor;

  /// No description provided for @csDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get csDetails;

  /// No description provided for @csDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'What should change, or what the complaint is about.'**
  String get csDetailsHint;

  /// No description provided for @csSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get csSendRequest;

  /// No description provided for @csRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The hospital will answer by {date}.'**
  String csRequestSent(String date);

  /// No description provided for @csRightsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your data requests could not be loaded.'**
  String get csRightsLoadFailed;

  /// No description provided for @csRequestNotSent.
  ///
  /// In en, this message translates to:
  /// **'The request was not sent.'**
  String get csRequestNotSent;

  /// No description provided for @csStatusReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get csStatusReceived;

  /// No description provided for @csStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get csStatusInProgress;

  /// No description provided for @csStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get csStatusCompleted;

  /// No description provided for @csStatusRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get csStatusRefused;

  /// No description provided for @csOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get csOverdue;

  /// No description provided for @csFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family access'**
  String get csFamilyTitle;

  /// No description provided for @csFamilyIntro.
  ///
  /// In en, this message translates to:
  /// **'Let a family member or caregiver view your appointments, prescriptions, lab reports and bills. They sign in with an OTP on their own mobile and cannot change anything.'**
  String get csFamilyIntro;

  /// No description provided for @csFamilyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get csFamilyName;

  /// No description provided for @csFamilyRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get csFamilyRelationship;

  /// No description provided for @csFamilyPhone.
  ///
  /// In en, this message translates to:
  /// **'Their mobile number'**
  String get csFamilyPhone;

  /// No description provided for @csFamilyNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ravi Kumar'**
  String get csFamilyNamePlaceholder;

  /// No description provided for @csFamilyRelationshipPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Son'**
  String get csFamilyRelationshipPlaceholder;

  /// No description provided for @csFamilyPhonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'10-digit number'**
  String get csFamilyPhonePlaceholder;

  /// No description provided for @csGiveAccess.
  ///
  /// In en, this message translates to:
  /// **'Give access'**
  String get csGiveAccess;

  /// No description provided for @csNoFamily.
  ///
  /// In en, this message translates to:
  /// **'No family member has access to your records.'**
  String get csNoFamily;

  /// No description provided for @csRemoveAccess.
  ///
  /// In en, this message translates to:
  /// **'Remove access'**
  String get csRemoveAccess;

  /// No description provided for @csFamilyPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the family member\'s 10-digit mobile number.'**
  String get csFamilyPhoneInvalid;

  /// No description provided for @csFamilyGranted.
  ///
  /// In en, this message translates to:
  /// **'{name} can now sign in with +91 {phone} and view your records.'**
  String csFamilyGranted(String name, String phone);

  /// No description provided for @csFamilyRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to your records immediately.'**
  String csFamilyRemoveAsk(String name);

  /// No description provided for @csFamilyRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer has access.'**
  String csFamilyRemoved(String name);

  /// No description provided for @csFamilyViewOnly.
  ///
  /// In en, this message translates to:
  /// **'Family members can view this page but not sign, share or manage access.'**
  String get csFamilyViewOnly;

  /// No description provided for @docPrint.
  ///
  /// In en, this message translates to:
  /// **'Print / Save PDF'**
  String get docPrint;

  /// No description provided for @docPrintFailed.
  ///
  /// In en, this message translates to:
  /// **'The document could not be prepared for printing. Try again.'**
  String get docPrintFailed;

  /// No description provided for @imgAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get imgAttach;

  /// No description provided for @imgAttachHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPEG, DICOM or PDF, up to 50 MB.'**
  String get imgAttachHint;

  /// No description provided for @imgClosedForImages.
  ///
  /// In en, this message translates to:
  /// **'A signed or cancelled study takes no more images.'**
  String get imgClosedForImages;

  /// No description provided for @imgOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get imgOpen;

  /// No description provided for @imgUploaded.
  ///
  /// In en, this message translates to:
  /// **'{name} attached.'**
  String imgUploaded(String name);

  /// No description provided for @imgUploadWrongType.
  ///
  /// In en, this message translates to:
  /// **'Choose a PNG, JPEG, DICOM (.dcm) or PDF file.'**
  String get imgUploadWrongType;

  /// No description provided for @imgUploadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is empty or larger than 50 MB.'**
  String get imgUploadTooLarge;

  /// No description provided for @imgCannotShow.
  ///
  /// In en, this message translates to:
  /// **'This file type cannot be shown on the phone. Open it on the web.'**
  String get imgCannotShow;

  /// No description provided for @chatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open AI assistant'**
  String get chatOpen;

  /// No description provided for @chatClose.
  ///
  /// In en, this message translates to:
  /// **'Close chat'**
  String get chatClose;

  /// No description provided for @chatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Hospital Assistant'**
  String get chatSubtitle;

  /// No description provided for @chatWelcome.
  ///
  /// In en, this message translates to:
  /// **'Hello! Welcome to Hospital Automate.'**
  String get chatWelcome;

  /// No description provided for @chatHowHelp.
  ///
  /// In en, this message translates to:
  /// **'How can I help you today?'**
  String get chatHowHelp;

  /// No description provided for @chatQuickQuestions.
  ///
  /// In en, this message translates to:
  /// **'QUICK QUESTIONS'**
  String get chatQuickQuestions;

  /// No description provided for @chatAskAppointments.
  ///
  /// In en, this message translates to:
  /// **'Show my upcoming appointments.'**
  String get chatAskAppointments;

  /// No description provided for @chatAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find an available doctor.'**
  String get chatAskDoctor;

  /// No description provided for @chatAskBill.
  ///
  /// In en, this message translates to:
  /// **'What is my current billing status?'**
  String get chatAskBill;

  /// No description provided for @chatAskBooking.
  ///
  /// In en, this message translates to:
  /// **'How can I book an appointment?'**
  String get chatAskBooking;

  /// No description provided for @chatAskDepartments.
  ///
  /// In en, this message translates to:
  /// **'What departments are available?'**
  String get chatAskDepartments;

  /// No description provided for @chatHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about your hospital…'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chatSend;

  /// No description provided for @chatNoReply.
  ///
  /// In en, this message translates to:
  /// **'Sorry, I couldn\'t generate a response. Please try again.'**
  String get chatNoReply;

  /// No description provided for @chatHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get chatHistory;

  /// No description provided for @chatNew.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get chatNew;

  /// No description provided for @chatHuman.
  ///
  /// In en, this message translates to:
  /// **'Talk to a person'**
  String get chatHuman;

  /// No description provided for @chatStop.
  ///
  /// In en, this message translates to:
  /// **'Stop reply'**
  String get chatStop;

  /// No description provided for @chatBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the chat'**
  String get chatBack;

  /// No description provided for @chatStopped.
  ///
  /// In en, this message translates to:
  /// **'You stopped this reply.'**
  String get chatStopped;

  /// No description provided for @chatInterrupted.
  ///
  /// In en, this message translates to:
  /// **'This reply was cut off before it was finished.'**
  String get chatInterrupted;

  /// No description provided for @chatEarlier.
  ///
  /// In en, this message translates to:
  /// **'Show earlier messages'**
  String get chatEarlier;

  /// No description provided for @chatSearch.
  ///
  /// In en, this message translates to:
  /// **'Search chats'**
  String get chatSearch;

  /// No description provided for @chatNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No chats match your search.'**
  String get chatNoMatch;

  /// No description provided for @chatNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Your chats will appear here.'**
  String get chatNoHistory;

  /// No description provided for @chatName.
  ///
  /// In en, this message translates to:
  /// **'Chat name'**
  String get chatName;

  /// No description provided for @chatSaveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get chatSaveName;

  /// No description provided for @chatRename.
  ///
  /// In en, this message translates to:
  /// **'Rename chat'**
  String get chatRename;

  /// No description provided for @chatDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get chatDelete;

  /// No description provided for @chatDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get chatDeleteAsk;

  /// No description provided for @chatDeleteYes.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatDeleteYes;

  /// No description provided for @chatKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get chatKeep;

  /// No description provided for @chatMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get chatMore;

  /// No description provided for @chatAskToday.
  ///
  /// In en, this message translates to:
  /// **'Show today\'s appointments'**
  String get chatAskToday;

  /// No description provided for @chatFrontDesk.
  ///
  /// In en, this message translates to:
  /// **'Please ask at the hospital\'s front desk.'**
  String get chatFrontDesk;

  /// No description provided for @chatCopyPhone.
  ///
  /// In en, this message translates to:
  /// **'Copy phone number'**
  String get chatCopyPhone;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get chatCopied;

  /// No description provided for @chatStillAnswering.
  ///
  /// In en, this message translates to:
  /// **'This question is still being answered. Please wait a moment.'**
  String get chatStillAnswering;

  /// No description provided for @chatOff.
  ///
  /// In en, this message translates to:
  /// **'The assistant is switched off. Please contact the front desk.'**
  String get chatOff;

  /// No description provided for @chatTyping.
  ///
  /// In en, this message translates to:
  /// **'AI is typing'**
  String get chatTyping;

  /// No description provided for @rxTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Prescription Pad'**
  String get rxTitle;

  /// No description provided for @rxOpen.
  ///
  /// In en, this message translates to:
  /// **'Open prescription pad'**
  String get rxOpen;

  /// No description provided for @rxHint.
  ///
  /// In en, this message translates to:
  /// **'Write by hand with a stylus. This is a handwritten record, not a pharmacy order.'**
  String get rxHint;

  /// No description provided for @rxPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get rxPage;

  /// No description provided for @rxAddPage.
  ///
  /// In en, this message translates to:
  /// **'Add page'**
  String get rxAddPage;

  /// No description provided for @rxDeletePage.
  ///
  /// In en, this message translates to:
  /// **'Delete page'**
  String get rxDeletePage;

  /// No description provided for @rxDeletePageAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete this page and its handwriting?'**
  String get rxDeletePageAsk;

  /// No description provided for @rxClear.
  ///
  /// In en, this message translates to:
  /// **'Clear page'**
  String get rxClear;

  /// No description provided for @rxClearAsk.
  ///
  /// In en, this message translates to:
  /// **'Clear everything written on this page?'**
  String get rxClearAsk;

  /// No description provided for @rxUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get rxUndo;

  /// No description provided for @rxRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get rxRedo;

  /// No description provided for @rxPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get rxPen;

  /// No description provided for @rxPencil.
  ///
  /// In en, this message translates to:
  /// **'Pencil'**
  String get rxPencil;

  /// No description provided for @rxHighlighter.
  ///
  /// In en, this message translates to:
  /// **'Highlighter'**
  String get rxHighlighter;

  /// No description provided for @rxEraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get rxEraser;

  /// No description provided for @rxThickness.
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get rxThickness;

  /// No description provided for @rxFinger.
  ///
  /// In en, this message translates to:
  /// **'Write with finger'**
  String get rxFinger;

  /// No description provided for @rxStylusOnly.
  ///
  /// In en, this message translates to:
  /// **'Stylus only'**
  String get rxStylusOnly;

  /// No description provided for @rxGuides.
  ///
  /// In en, this message translates to:
  /// **'Guide labels'**
  String get rxGuides;

  /// No description provided for @rxSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get rxSaved;

  /// No description provided for @rxSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get rxSaving;

  /// No description provided for @rxUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get rxUnsaved;

  /// No description provided for @rxOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline – changes stored on this device'**
  String get rxOffline;

  /// No description provided for @rxFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get rxFailed;

  /// No description provided for @rxConflict.
  ///
  /// In en, this message translates to:
  /// **'Changed on another device'**
  String get rxConflict;

  /// No description provided for @rxConflictAsk.
  ///
  /// In en, this message translates to:
  /// **'This page was saved from another device. Keep what you wrote here, or use the saved version?'**
  String get rxConflictAsk;

  /// No description provided for @rxKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get rxKeepMine;

  /// No description provided for @rxUseSaved.
  ///
  /// In en, this message translates to:
  /// **'Use saved'**
  String get rxUseSaved;

  /// No description provided for @rxRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered handwriting that was not saved before the app closed.'**
  String get rxRecovered;

  /// No description provided for @rxFinalize.
  ///
  /// In en, this message translates to:
  /// **'Finalize'**
  String get rxFinalize;

  /// No description provided for @rxFinalizeAsk.
  ///
  /// In en, this message translates to:
  /// **'Finalize this prescription? It can no longer be edited.'**
  String get rxFinalizeAsk;

  /// No description provided for @rxSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get rxSign;

  /// No description provided for @rxSignAsk.
  ///
  /// In en, this message translates to:
  /// **'Sign this prescription as the treating doctor?'**
  String get rxSignAsk;

  /// No description provided for @rxAmend.
  ///
  /// In en, this message translates to:
  /// **'Amend'**
  String get rxAmend;

  /// No description provided for @rxVoid.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get rxVoid;

  /// No description provided for @rxVoidReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for voiding'**
  String get rxVoidReason;

  /// No description provided for @rxPdf.
  ///
  /// In en, this message translates to:
  /// **'View PDF'**
  String get rxPdf;

  /// No description provided for @rxHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get rxHistory;

  /// No description provided for @rxLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The prescription pad could not be loaded.'**
  String get rxLoadFailed;

  /// No description provided for @rxReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get rxReadOnly;

  /// No description provided for @rxZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get rxZoomIn;

  /// No description provided for @rxZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get rxZoomOut;

  /// No description provided for @rxStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get rxStatusDraft;

  /// No description provided for @rxStatusFinalized.
  ///
  /// In en, this message translates to:
  /// **'Finalized'**
  String get rxStatusFinalized;

  /// No description provided for @rxStatusSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get rxStatusSigned;

  /// No description provided for @rxStatusVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get rxStatusVoided;

  /// No description provided for @rxLocked.
  ///
  /// In en, this message translates to:
  /// **'This prescription was finalized or changed elsewhere and can no longer be edited here.'**
  String get rxLocked;

  /// No description provided for @rxReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get rxReload;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
