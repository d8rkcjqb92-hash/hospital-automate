// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accountFamily => 'Family member (view only)';

  @override
  String get accountPatient => 'Patient';

  @override
  String actingAs(String role) {
    return 'Acting as $role';
  }

  @override
  String get actionAiScribe => 'AI scribe';

  @override
  String get actionBloodStock => 'Blood stock and requests';

  @override
  String get actionCompounding => 'Compounding';

  @override
  String get actionCreateInvoice => 'Create invoice';

  @override
  String get actionDispenseMedicines => 'Dispense medicines';

  @override
  String get actionFindPatient => 'Find a patient';

  @override
  String get actionLabResults => 'Lab results';

  @override
  String get actionLabWorklist => 'Lab worklist';

  @override
  String get actionMedicineStock => 'Medicine stock';

  @override
  String get actionNewAppointment => 'New appointment';

  @override
  String get actionOpenQueue => 'Open queue';

  @override
  String get actionPrescriptions => 'Prescriptions';

  @override
  String get actionRegisterPatient => 'Register patient';

  @override
  String get actionStartConsultation => 'Start consultation';

  @override
  String get actionVitalsNursing => 'Vitals and nursing';

  @override
  String get actionWardBeds => 'Ward and beds';

  @override
  String get addDiagnosis => 'Add diagnosis';

  @override
  String get addMedicine => 'Add medicine';

  @override
  String get addOneMedicine => 'Add at least one medicine.';

  @override
  String get admissionAndVisits => 'Admission and visits';

  @override
  String get admissionReason => 'Reason for admission';

  @override
  String get admitAlreadyActive =>
      'This patient already has an active admission here.';

  @override
  String get admitBed => 'Free bed';

  @override
  String get admitConfirm => 'Confirm admission';

  @override
  String get admitIntro =>
      'Admit this patient under your care. Choose a ward to see its free beds.';

  @override
  String get admitNoBedNow => 'No bed now (allocate later)';

  @override
  String get admitNoFreeBeds =>
      'No free bed in this hospital now. You can admit and allocate a bed later.';

  @override
  String get admitPatient => 'Admit patient';

  @override
  String get admitReason => 'Reason for admission';

  @override
  String get admitReasonRequired => 'Enter the reason for admission.';

  @override
  String get admittedOn => 'Admitted on';

  @override
  String get admittingDoctor => 'Admitting doctor';

  @override
  String get admitWard => 'Ward';

  @override
  String get ageLabel => 'Age';

  @override
  String ageYears(String age) {
    return '$age y';
  }

  @override
  String get aiApprove => 'Approve and save';

  @override
  String get aiApproveBody =>
      'You confirm you have read and corrected every section. It is saved as your clinical note for this visit. No prescription is created.';

  @override
  String get aiApproveTitle => 'Save this draft to the medical record?';

  @override
  String get aiAudioUploaded => 'Audio uploaded';

  @override
  String get aiCnnBlocked => 'Blocked';

  @override
  String get aiCnnBlockedBody =>
      'No validated imaging model, dataset or approved medical use case is set up, so the app makes no image predictions. Any future prediction will need review by a qualified clinician and will never be a diagnosis.';

  @override
  String get aiCnnTitle => 'Image prediction (CNN)';

  @override
  String get aiConsentLabel =>
      'The patient agrees to this consultation being recorded';

  @override
  String get aiConsentRecorded => 'Patient consent recorded';

  @override
  String get aiDraftApproved => 'Approved and saved to the record';

  @override
  String get aiDraftFailed =>
      'The last draft attempt failed. Try again or document manually.';

  @override
  String aiDraftPending(int version) {
    return 'AI draft v$version: pending your review';
  }

  @override
  String get aiDraftRejected => 'Rejected: nothing was saved';

  @override
  String get aiDrafting => 'Clinical draft';

  @override
  String get aiEditHint =>
      'One item per line. Leave it empty if it was not discussed.';

  @override
  String get aiEditSection => 'Edit';

  @override
  String get aiEngineNotConfigured => 'Not configured on this server';

  @override
  String get aiGenerateDraft => 'Generate draft';

  @override
  String get aiIntro =>
      'Drafts that a qualified clinician reviews before anything is saved.';

  @override
  String get aiLangAuto => 'Detect';

  @override
  String get aiLangEn => 'English';

  @override
  String get aiLangHi => 'Hindi';

  @override
  String get aiLangHinglish => 'Hinglish';

  @override
  String get aiMicDenied => 'Microphone permission is needed to record.';

  @override
  String get aiMockDraftWarning =>
      'This draft came from the development mock and cannot be approved into a record.';

  @override
  String get aiMockEngine =>
      'Development mock: its text can never be approved into a record';

  @override
  String get aiNoDraftYet => 'Transcribe the audio, then generate a draft.';

  @override
  String get aiNoSessions => 'No scribe sessions yet';

  @override
  String get aiNoSessionsHint =>
      'Open one of your consultations and choose AI scribe.';

  @override
  String get aiNoTranscriptYet => 'Upload the audio, then transcribe it.';

  @override
  String get aiNotConsultingDoctor =>
      'Only the consulting doctor of this visit can use the scribe.';

  @override
  String get aiNotRecorded => 'Not recorded in this consultation';

  @override
  String get aiNothingRecorded => 'Nothing was recorded. Try again.';

  @override
  String get aiOpenConsultations => 'Open consultations';

  @override
  String get aiProviderUnavailable =>
      'The AI service is not available. Document the consultation manually.';

  @override
  String get aiReadOnly =>
      'You can view this scribe session but not change it.';

  @override
  String get aiRecordAgain => 'Record again';

  @override
  String get aiRecordingNow => 'Recording… speak normally.';

  @override
  String get aiRegenerate => 'New draft';

  @override
  String get aiReject => 'Reject draft';

  @override
  String get aiRejectBody => 'Nothing from it is saved to the record.';

  @override
  String get aiRejectTitle => 'Reject this draft?';

  @override
  String get aiSafetyBody =>
      'Every AI suggestion needs review by a qualified doctor. AI never completes a consultation or writes a prescription.';

  @override
  String get aiSafetyTitle => 'AI output is a draft, not a diagnosis';

  @override
  String get aiSaveSection => 'Save section';

  @override
  String get aiScribeCardTitle => 'Medical scribe';

  @override
  String get aiScribeTitle => 'AI scribe';

  @override
  String get aiSecAllergies => 'Allergies';

  @override
  String get aiSecAssessment => 'Assessment';

  @override
  String get aiSecChiefComplaint => 'Chief complaint';

  @override
  String get aiSecExamination => 'Examination';

  @override
  String get aiSecFollowUp => 'Follow-up';

  @override
  String get aiSecHistory => 'History';

  @override
  String get aiSecInvestigations => 'Investigations';

  @override
  String get aiSecMedications => 'Current medications';

  @override
  String get aiSecPlan => 'Plan';

  @override
  String get aiSecSummary => 'Summary';

  @override
  String get aiSecSymptoms => 'Symptoms';

  @override
  String get aiSecVitals => 'Vital signs';

  @override
  String get aiSessionsTitle => 'Your scribe sessions';

  @override
  String get aiSpeechToText => 'Speech to text';

  @override
  String get aiSpokenLanguage => 'Spoken language';

  @override
  String get aiStartRecording => 'Start recording';

  @override
  String get aiStepApprove => '4. Approve and save';

  @override
  String get aiStepDraft => '3. Review and edit the draft';

  @override
  String get aiStepRecord => '1. Record the consultation';

  @override
  String get aiStepTranscript => '2. Review the transcript';

  @override
  String get aiStopRecording => 'Stop and upload';

  @override
  String get aiTitle => 'AI assist';

  @override
  String get aiTranscribe => 'Transcribe';

  @override
  String get aiTranscriptFailed =>
      'Transcription failed. Try again or document manually.';

  @override
  String get aiWorking =>
      'Working on it… this can take up to a minute. You can leave this page; the result is saved.';

  @override
  String get allergiesTitle => 'Allergies';

  @override
  String get allergyAdd => 'Add allergy';

  @override
  String get allergyCategory => 'Type';

  @override
  String get allergyCategoryDrug => 'Drug';

  @override
  String get allergyCategoryEnvironmental => 'Environmental';

  @override
  String get allergyCategoryFood => 'Food';

  @override
  String get allergyCategoryOther => 'Other';

  @override
  String get allergyMarkNone => 'Record: no known allergies';

  @override
  String get allergyMarkUnknown => 'Record: not known';

  @override
  String get allergyName => 'Allergic to (medicine, food…)';

  @override
  String get allergyNameRequired => 'Enter what the patient is allergic to.';

  @override
  String get allergyNoneBlocked =>
      'An allergy is on record, so no known allergies cannot be recorded.';

  @override
  String get allergyReaction => 'Reaction';

  @override
  String get allergySeverity => 'Severity';

  @override
  String get allergyStatusNone => 'No known allergies';

  @override
  String get allergyStatusRecorded => 'Has allergies';

  @override
  String get allergyStatusUnknown => 'Not known (not asked yet)';

  @override
  String get alreadyDispensed =>
      'This prescription has already been dispensed.';

  @override
  String get amountPaid => 'Paid';

  @override
  String get anotherDoctorsVisit =>
      'This is another doctor\'s visit. You can read it but not add to it.';

  @override
  String get appName => 'HMS';

  @override
  String get appSettingsIntro => 'Settings for this device.';

  @override
  String get appSubtitle => 'Hospital Management';

  @override
  String get appointmentChangesAtHospital =>
      'To cancel or change an appointment, please contact the hospital reception.';

  @override
  String get appointmentDetails => 'Appointment details';

  @override
  String get appointmentId => 'Appointment ID';

  @override
  String get appointmentStatus => 'Appointment status';

  @override
  String get appointmentsIntro => 'Your bookings at the selected hospital.';

  @override
  String assignedForShift(String shift) {
    return 'Assigned to you · $shift';
  }

  @override
  String get assignedToMe => 'Assigned to me';

  @override
  String get atLeast8Characters => 'At least 8 characters.';

  @override
  String atMost(int count) {
    return 'At most $count';
  }

  @override
  String attentionBilling(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invoices awaiting payment',
      one: '1 invoice awaiting payment',
    );
    return '$_temp0';
  }

  @override
  String attentionEmergency(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active emergency cases',
      one: '1 active emergency case',
    );
    return '$_temp0';
  }

  @override
  String attentionLabPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lab tests pending',
      one: '1 lab test pending',
    );
    return '$_temp0';
  }

  @override
  String attentionQueue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients waiting in the queue',
      one: '1 patient waiting in the queue',
    );
    return '$_temp0';
  }

  @override
  String attentionUrgentLab(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count urgent lab tests',
      one: '1 urgent lab test',
    );
    return '$_temp0';
  }

  @override
  String get authAccountDisabled =>
      'This account is disabled. Contact your hospital administrator.';

  @override
  String get authChallengeExpired =>
      'Your sign-in step expired. Enter your password again.';

  @override
  String get authDobRequired => 'Enter your date of birth.';

  @override
  String get authHospitalRequired =>
      'Choose the hospital you want to register at.';

  @override
  String get authRegistrationUnavailable =>
      'We could not create an account with these details. If you already have an account, sign in or reset your password.';

  @override
  String get authEmailNotVerified =>
      'Your email is not verified yet. Send an email OTP to verify it.';

  @override
  String get authEmailSendFailed =>
      'The verification email could not be sent. Try again later.';

  @override
  String get authFamilyNotAvailable =>
      'This family access is not available for your mobile number.';

  @override
  String get authFamilyTicketExpired =>
      'Your sign-in has expired. Request a new code.';

  @override
  String get authFieldsRequired => 'Enter your username or email and password.';

  @override
  String get authGoogleFailed =>
      'Google sign-in failed. Try again, or use another sign-in method.';

  @override
  String get authGoogleNotSetUp =>
      'Google sign-in is not set up for this app yet. Use another sign-in method.';

  @override
  String get authInvalidCredentials =>
      'The username, email or password is not correct.';

  @override
  String get authInvalidDob => 'The date of birth is not valid.';

  @override
  String get authInvalidEmail => 'Enter a valid email address.';

  @override
  String get authInvalidOtp => 'The code is not correct.';

  @override
  String get authInvalidPhone => 'Enter a valid 10-digit mobile number.';

  @override
  String get authLockedOut =>
      'Too many failed sign-in attempts. Try again in 15 minutes or reset your password.';

  @override
  String get authNameRequired => 'Enter your full name.';

  @override
  String get authNotAllowed => 'This sign-in is not allowed for this account.';

  @override
  String get authNotStaff =>
      'This account is not an active staff account. Patients sign in on the patient portal.';

  @override
  String get authOtpCooldown =>
      'Please wait a minute before asking for another code.';

  @override
  String get authOtpExpired => 'The code has expired. Ask for a new one.';

  @override
  String get authOtpLocked =>
      'Too many wrong codes. Sign in again in 15 minutes.';

  @override
  String get authOtpRequiredUnavailable =>
      'This server requires an SMS code, but SMS is not set up. Contact your hospital administrator.';

  @override
  String get authPasswordMismatch =>
      'Password and confirm password do not match.';

  @override
  String get authPasswordRejected =>
      'This password was not accepted. Choose a longer, less common password.';

  @override
  String get authPasswordTooShort => 'Password must be at least 8 characters.';

  @override
  String get authResetCodeInvalid => 'The code is not correct or has expired.';

  @override
  String get authResetUnavailable =>
      'Password reset is not set up on this server. Contact your hospital administrator.';

  @override
  String get authSmsUnavailable =>
      'SMS codes are not set up on this server. Use another sign-in method or contact the hospital.';

  @override
  String get authStaffInviteOnly =>
      'Staff accounts are created by your hospital. Ask its administrator for an invitation.';

  @override
  String get authStaffUseStaffLogin =>
      'Staff accounts sign in on the staff portal.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Please try again later.';

  @override
  String get authUnsupportedAccount =>
      'This account cannot use the mobile app. Use the web app.';

  @override
  String get authorNotRecorded => 'Author not recorded';

  @override
  String get availabilityDone => 'Fully issued';

  @override
  String get availabilityInStock => 'In stock';

  @override
  String get availabilityNone => 'Not in stock';

  @override
  String get availabilityShort => 'Not enough stock';

  @override
  String get availabilitySplit => 'Needs several batches';

  @override
  String get awaitingBed => 'Awaiting bed';

  @override
  String get awaitingVerification => 'Awaiting verification';

  @override
  String get back => 'Back';

  @override
  String get backToEmailLogin => 'Back to email login';

  @override
  String get backToHome => 'Back to home';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get backend => 'Backend';

  @override
  String get balanceDue => 'Balance due';

  @override
  String get batch => 'Batch';

  @override
  String batchCode(String batch) {
    return 'Batch $batch';
  }

  @override
  String get bedAvailable => 'Available';

  @override
  String get bedCleaning => 'Cleaning';

  @override
  String get bedMaintenance => 'Maintenance';

  @override
  String bedNumber(String bed) {
    return 'Bed $bed';
  }

  @override
  String get bedOccupied => 'Occupied';

  @override
  String get bedReserved => 'Reserved';

  @override
  String bedsOccupiedOf(String occupied, String total) {
    return '$occupied occupied of $total';
  }

  @override
  String get billDate => 'Bill date';

  @override
  String get billTotal => 'Total';

  @override
  String get billingAmount => 'Amount';

  @override
  String get billingAmountInvalid =>
      'Enter an amount in rupees, like 500 or 499.50.';

  @override
  String get billingAmountRefused =>
      'The hospital system did not accept this amount. Check the balance and try again.';

  @override
  String billingAmountTooHigh(String limit) {
    return 'The amount is more than the balance due ($limit).';
  }

  @override
  String get billingAnyDate => 'Any date';

  @override
  String get billingBackToDesk => 'Back to billing';

  @override
  String get billingBackToInvoice => 'Back to invoice';

  @override
  String get billingChargeConsultation => 'Consultation';

  @override
  String get billingChargeLaboratory => 'Laboratory';

  @override
  String get billingChargeOther => 'Other charge';

  @override
  String get billingChargePharmacy => 'Pharmacy';

  @override
  String get billingChoosePatient =>
      'Choose the patient by searching their name, phone or UHID.';

  @override
  String get billingClearDates => 'Clear dates';

  @override
  String billingConfirmPayment(
    String amount,
    String method,
    String invoice,
    String patient,
  ) {
    return 'Record $amount received by $method for invoice $invoice ($patient)? This records money already received at the desk; it does not charge anyone.';
  }

  @override
  String get billingConfirmPaymentTitle => 'Record this payment?';

  @override
  String billingConfirmRefund(String amount, String method, String invoice) {
    return 'Record a refund of $amount by $method on invoice $invoice? A refund cannot be edited or deleted later.';
  }

  @override
  String get billingConfirmRefundTitle => 'Record this refund?';

  @override
  String get billingCountsUnavailable => 'Billing figures could not be loaded';

  @override
  String get billingCreateInvoice => 'Create invoice';

  @override
  String get billingCreateNotAllowed =>
      'Your role at this hospital cannot create invoices.';

  @override
  String get billingDeskIntro =>
      'Invoices and payments of the selected hospital. Totals and balances come from the hospital system.';

  @override
  String get billingDiscount => 'Discount';

  @override
  String get billingDiscountHint =>
      'Taken off before GST, as the hospital system calculates it.';

  @override
  String get billingDiscountRefused =>
      'The discount cannot be negative or more than the bill before tax.';

  @override
  String billingDue(String amount) {
    return 'Due $amount';
  }

  @override
  String get billingFromPharmacy => 'from pharmacy';

  @override
  String get billingGstPercent => 'GST %';

  @override
  String billingGstRate(String rate) {
    return 'GST $rate%';
  }

  @override
  String get billingInvoiceClosed =>
      'This invoice is cancelled or closed, so no money can be recorded on it.';

  @override
  String get billingInvoiceMaybeCreated =>
      'No answer came from the hospital system, so the invoice may have been created. Check the invoice list before creating it again.';

  @override
  String get billingInvoiceTitle => 'Invoice';

  @override
  String get billingInvoices => 'Invoices';

  @override
  String get billingItems => 'Items';

  @override
  String get billingKeyReused =>
      'This request was already used for another record. Go back to the invoice and start again.';

  @override
  String billingLatestRecords(int count) {
    return 'Latest $count records';
  }

  @override
  String get billingLineDescription => 'Description';

  @override
  String get billingLineDescriptionRequired => 'Describe the charge.';

  @override
  String billingLineNumber(int number) {
    return 'Item $number';
  }

  @override
  String get billingNetOfRefunds => 'After refunds';

  @override
  String get billingNewInvoice => 'New invoice';

  @override
  String get billingNewInvoiceIntro =>
      'Choose the patient and add the charges. The hospital system works out tax, the total and the invoice number.';

  @override
  String get billingNoGateway => 'Payments are recorded at the desk';

  @override
  String get billingNoGatewayBody =>
      'There is no online payment gateway. Record cash, UPI, card or bank transfer only after the money has been received. Nothing here is pending or failed: every record is a confirmed receipt.';

  @override
  String get billingNoInvoicesMatch => 'No invoices match these filters';

  @override
  String get billingNoItems => 'This invoice has no items.';

  @override
  String get billingOpenInvoiceList => 'Open invoice list';

  @override
  String get billingPatientSearchHint =>
      'Search patient by name, phone or UHID';

  @override
  String get billingPaymentIntro =>
      'Money received at the desk against this invoice.';

  @override
  String get billingPaymentKind => 'Payment';

  @override
  String get billingPaymentMethod => 'Payment method';

  @override
  String get billingPaymentNotAllowed =>
      'A payment cannot be recorded on this invoice by your role.';

  @override
  String get billingPaymentRecorded =>
      'Payment recorded by the hospital system';

  @override
  String get billingPayments => 'Payments';

  @override
  String get billingPaymentsRecorded => 'Payments recorded';

  @override
  String get billingPharmacyAutomatic =>
      'Medicines sold by the pharmacy are billed automatically, so they are not added here.';

  @override
  String get billingPrintOnWeb =>
      'Printed bills and PDFs are made from the web app; the hospital system has no invoice PDF for the phone.';

  @override
  String get billingQuantityInvalid =>
      'Quantity must be a whole number of at least 1.';

  @override
  String get billingReceipt => 'Receipt number';

  @override
  String get billingRecordPayment => 'Record payment';

  @override
  String get billingRecordRefund => 'Record refund';

  @override
  String get billingReference => 'Transaction reference';

  @override
  String get billingReferenceHint =>
      'UPI transaction ID, card slip or transfer number. Never a card number, CVV or PIN.';

  @override
  String get billingRefundIntro =>
      'Money paid back to the patient on this invoice.';

  @override
  String get billingRefundNotAllowed =>
      'A refund cannot be recorded on this invoice by your role.';

  @override
  String get billingRefundReason => 'Reason for the refund';

  @override
  String get billingRefundReasonRequired => 'Give the reason for the refund.';

  @override
  String get billingRefundRecorded => 'Refund recorded by the hospital system';

  @override
  String billingRefundTooHigh(String limit) {
    return 'A refund cannot be more than the amount received ($limit).';
  }

  @override
  String get billingRefunds => 'Refunds';

  @override
  String get billingRefused =>
      'The hospital system did not accept this. Refresh and try again.';

  @override
  String get billingRemoveLine => 'Remove item';

  @override
  String get billingSearchHint => 'Search invoice number, patient or UHID';

  @override
  String get billingServerTotals =>
      'Tax, the total and the invoice number are calculated by the hospital system when you create the invoice.';

  @override
  String get billingSubtotal => 'Subtotal';

  @override
  String get billingTax => 'Tax (GST)';

  @override
  String get billingTaxRateInvalid => 'GST must be between 0 and 100 percent.';

  @override
  String get billingTotalInvoices => 'Invoices';

  @override
  String get billingUnitPrice => 'Unit price';

  @override
  String get billsIntro => 'Invoices and the payments recorded against them.';

  @override
  String get billsWithBalance => 'Bills with balance due';

  @override
  String get bmi => 'BMI';

  @override
  String get bmiByServer =>
      'BMI is calculated by the hospital system from weight (kg) and height (cm): kg ÷ m².';

  @override
  String get bookAppointment => 'Book appointment';

  @override
  String get bookAppointmentIntro => 'Choose a doctor, a date and a free time.';

  @override
  String get bookingConfirmed => 'Appointment booked';

  @override
  String get bookingConfirmedBody =>
      'The hospital has recorded your booking. Please arrive a little before your time.';

  @override
  String get bookingDateInvalid =>
      'This date cannot be booked. Choose a date within the booking window.';

  @override
  String get bookingDoctorUnavailable =>
      'This doctor is not taking online bookings. Choose another doctor.';

  @override
  String get bookingLimitReached =>
      'You already have the most upcoming appointments allowed. Attend or cancel one at the hospital first.';

  @override
  String get bookingNoHospital =>
      'You are not registered at any hospital yet. Please register at the reception first.';

  @override
  String get bookingRejected =>
      'The hospital could not accept this booking. Check the details and try again.';

  @override
  String get bookingSlotTaken =>
      'This time was just booked by someone else. Please choose another time.';

  @override
  String get bookingSlotUnavailable =>
      'This time is no longer available. Please choose another time.';

  @override
  String get bpNeedsBoth =>
      'Enter both systolic and diastolic blood pressure, or neither.';

  @override
  String get calledPatients => 'Called';

  @override
  String get cancel => 'Cancel';

  @override
  String get careTasks => 'Care tasks';

  @override
  String get category => 'Category';

  @override
  String get changeNumber => 'Change number';

  @override
  String chargedOnBill(String invoice, String total) {
    return 'Charged on bill $invoice ($total).';
  }

  @override
  String get checkAgain => 'Check again';

  @override
  String get checkAndSavePrescription => 'Check safety and save prescription';

  @override
  String get checkDispenseLines => 'Check these lines before dispensing';

  @override
  String get checkPatientBeforeDose =>
      'Check the patient\'s name and ID, the medicine, dose and route against the patient before you confirm.';

  @override
  String checkTheseFields(String fields) {
    return 'Please check: $fields';
  }

  @override
  String get checking => 'Checking…';

  @override
  String get checkingConnection => 'Checking connection…';

  @override
  String get chooseDateOfBirth => 'Choose date of birth';

  @override
  String get chooseDoctorFirst => 'Choose a doctor to see free times.';

  @override
  String get clinicalHistory => 'Clinical history';

  @override
  String get clinicalNotes => 'Clinical notes';

  @override
  String get close => 'Close';

  @override
  String get closeNavigation => 'Close navigation';

  @override
  String get codeFromSms => 'Code from SMS';

  @override
  String get codeResent => 'A new code was sent.';

  @override
  String codeSentToMobile(String maskedPhone) {
    return 'We sent a 6-digit code to your mobile ($maskedPhone).';
  }

  @override
  String get collapseSidebar => 'Collapse sidebar';

  @override
  String get comments => 'Comments';

  @override
  String get completeConsultation => 'Complete consultation';

  @override
  String get completeConsultationBody =>
      'The visit will be marked Completed. Records already saved stay as they are.';

  @override
  String get completeConsultationTitle => 'Complete this consultation?';

  @override
  String get completeTask => 'Complete';

  @override
  String get completeTaskTitle => 'Mark this task complete?';

  @override
  String get completedToday => 'Completed today';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get confirmDispenseTitle => 'Dispense these medicines?';

  @override
  String get confirmGiveTitle => 'Record this dose as given?';

  @override
  String get confirmHoldTitle => 'Hold this dose?';

  @override
  String get confirmMissedTitle => 'Record this dose as missed?';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmRefuseTitle => 'Record that the patient refused this dose?';

  @override
  String get consultationIntro =>
      'Your visits. Open one to record vitals, notes, diagnoses, prescriptions and lab orders.';

  @override
  String get consultationQueueHint =>
      'Queue tokens are moved on the Queue page.';

  @override
  String get continueAction => 'Continue';

  @override
  String get continueSaving => 'Continue and save';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String countPending(String count) {
    return '$count pending';
  }

  @override
  String get createAccount => 'Create Account';

  @override
  String get currentPrescriptions => 'Current prescriptions';

  @override
  String get dashboardLoadFailed => 'Dashboard figures could not be loaded';

  @override
  String get date => 'Date';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get department => 'Department';

  @override
  String get departments => 'Departments';

  @override
  String get departmentsIntro =>
      'Work in each department opens after the right staff member signs in.';

  @override
  String get deptAppointmentsText => 'Bookings and the daily schedule.';

  @override
  String get deptBillingText => 'Invoices and payments.';

  @override
  String get deptBloodBank => 'Blood bank';

  @override
  String get deptBloodBankText => 'Blood stock and requests.';

  @override
  String get deptConsultationText => 'Doctors\' clinical work.';

  @override
  String get deptDescription => 'Description';

  @override
  String get deptEmergencyText => 'Triage and emergency care.';

  @override
  String get deptHead => 'Head of department';

  @override
  String get deptIntro => 'Departments of this hospital.';

  @override
  String get deptInventoryText => 'Store, suppliers and purchase orders.';

  @override
  String get deptLaboratoryText => 'Samples, results and reports.';

  @override
  String get deptNone => 'No departments set up yet.';

  @override
  String get deptNursing => 'Nursing';

  @override
  String get deptNursingText => 'Vitals, nursing notes and medication rounds.';

  @override
  String get deptPatientsText => 'Registration and patient records.';

  @override
  String get deptPharmacyText => 'Dispensing and medicine stock.';

  @override
  String get deptQueue => 'OPD queue';

  @override
  String get deptQueueText => 'Tokens and consultation flow.';

  @override
  String get deptReportsText => 'Hospital statistics.';

  @override
  String get deptWards => 'Wards and beds';

  @override
  String get deptWardsText => 'Admissions, beds and discharge.';

  @override
  String get diagnoses => 'Diagnoses';

  @override
  String get diagnosisName => 'Diagnosis';

  @override
  String get diagnosisNameRequired => 'Enter the diagnosis.';

  @override
  String get diagnosisType => 'Type';

  @override
  String get dischargeCondition => 'Condition at discharge';

  @override
  String get dischargeFinalDiagnosis => 'Final diagnosis';

  @override
  String get dischargeFinalize => 'Finalise summary';

  @override
  String get dischargeFinalizeBody =>
      'After this the summary cannot be changed, and the patient sees it in their history.';

  @override
  String get dischargeFinalizeTitle => 'Finalise the discharge summary?';

  @override
  String get dischargeFollowUp => 'Follow-up instructions';

  @override
  String get dischargeMedications => 'Discharge medications';

  @override
  String get dischargeNotes => 'Hospital course and other notes';

  @override
  String get dischargePlanTitle => 'Discharge plan';

  @override
  String get dischargeSaved => 'Saved by the hospital system.';

  @override
  String get dischargeSavePlan => 'Save plan';

  @override
  String get dischargeSaveSummary => 'Save summary draft';

  @override
  String get dischargeSummaryFinalized =>
      'Finalised by a doctor. It can no longer be changed.';

  @override
  String get dischargeSummaryRequired =>
      'Enter the final diagnosis and the condition at discharge.';

  @override
  String get dischargeSummaryTitle => 'Write the discharge summary';

  @override
  String get dispense => 'Dispense';

  @override
  String dispenseNoBatch(String medicine) {
    return '$medicine: choose a stock batch';
  }

  @override
  String dispenseNoReason(String medicine) {
    return '$medicine: give the reason for the substitute';
  }

  @override
  String get dispenseNothingChosen =>
      'Enter a quantity for at least one medicine.';

  @override
  String get dispenseOutcomeUnknown =>
      'The hospital system could not be reached, so it is not known whether the medicines were issued. The prescription has been reloaded: check the dispensing history before trying again.';

  @override
  String get dispenseRefused =>
      'The hospital system refused this dispense (stock, quantity, expiry or substitute check). Nothing was issued; the stock has been reloaded.';

  @override
  String dispenseTooMany(String medicine, int count) {
    return '$medicine: at most $count can still be issued';
  }

  @override
  String get dispensedInFull =>
      'Dispensed in full. Stock was updated by the hospital system.';

  @override
  String get dispensedInPart =>
      'Part of the prescription was dispensed; the rest can be given later.';

  @override
  String get dispensingHistory => 'Dispensing history';

  @override
  String get doctor => 'Doctor';

  @override
  String get doctorAppointmentsIntro =>
      'Bookings with you at the selected hospital.';

  @override
  String get doctorLabIntro =>
      'Lab tests of patients in your care. Values appear once the laboratory releases them.';

  @override
  String get doctorPatientsIntro =>
      'Find a patient in your care by name, mobile number or UHID.';

  @override
  String get doctorPrescriptionsIntro =>
      'Prescriptions of patients in your care.';

  @override
  String get doctorProfileMissing =>
      'No doctor profile is linked to your account at this hospital. Ask the hospital Admin.';

  @override
  String get doctorQueueIntro =>
      'Today\'s patients for you. This page checks again every 30 seconds while it is open.';

  @override
  String get documentsIntro => 'Documents the hospital has shared with you.';

  @override
  String get documentsViewOnWeb =>
      'Opening files in the app is not available yet. Use the patient portal on the web to open them.';

  @override
  String get dosage => 'Dosage';

  @override
  String get doseDue => 'Due';

  @override
  String doseDueAt(String time) {
    return 'Due $time';
  }

  @override
  String get doseExcluded => 'Excluded by doctor';

  @override
  String get doseGiven => 'Given';

  @override
  String get doseHeld => 'Held';

  @override
  String get doseMissed => 'Missed';

  @override
  String get doseNotRecorded =>
      'This dose was not recorded: it was already recorded (perhaps by another nurse) or the doctor\'s order is no longer in force. The list has been refreshed.';

  @override
  String get doseOutcomeUnknown =>
      'The hospital system could not be reached, so it is not known whether the dose was recorded. The list has been refreshed: check it before trying again.';

  @override
  String doseOverdueAt(String time) {
    return 'Overdue since $time';
  }

  @override
  String doseRecorded(String medicine, String status, String time) {
    return '$medicine: $status at $time, confirmed by the hospital system.';
  }

  @override
  String get doseRefused => 'Refused';

  @override
  String get doseVomited => 'Vomited';

  @override
  String get dosesDue => 'Doses due';

  @override
  String get dosesOverdue => 'Overdue';

  @override
  String get draft => 'Draft';

  @override
  String get drugSchedule => 'Drug schedule';

  @override
  String get duration => 'Duration';

  @override
  String get email => 'Email';

  @override
  String get emailCodeNotSent =>
      'The verification email could not be sent. Ask the hospital to check its email settings.';

  @override
  String get emailCodeSent =>
      'If this email has a patient account, a verification code was sent to it.';

  @override
  String get emailLoginIntro =>
      'Use the email and password from your patient account.';

  @override
  String get emailNotVerifiedSendOtp => 'Email not verified? Send email OTP';

  @override
  String get emailOtpIntro =>
      'We will send a verification code to your registered email.';

  @override
  String get emailVerifiedSignIn =>
      'Email verified. You can now sign in with your email and password.';

  @override
  String get emergencyContact => 'Emergency contact';

  @override
  String get emergencyVisitsToday => 'Emergency visits today';

  @override
  String get enter10DigitNumber => 'Enter 10-digit number';

  @override
  String get enterAtLeastOneVital => 'Enter at least one reading.';

  @override
  String get enterTheCode => 'Enter the code';

  @override
  String get erActiveNow => 'In the ER now';

  @override
  String get erAddNote => 'Add note';

  @override
  String get erAdmitHint =>
      'The server allocates the bed and closes the ER visit as Admitted.';

  @override
  String get erAdmitToIpd => 'Admit to IPD';

  @override
  String get erAdmitted => 'Admission created by the hospital system.';

  @override
  String get erAlreadyAdmitted => 'This patient already has an open admission:';

  @override
  String get erArrival => 'Arrival';

  @override
  String get erAttendingDoctor => 'Attending doctor';

  @override
  String get erBp => 'BP';

  @override
  String get erChiefComplaint => 'Chief complaint';

  @override
  String get erChiefComplaintRequired => 'Enter the chief complaint.';

  @override
  String get erCompleteTriage => 'Complete triage';

  @override
  String get erConsultationStarted => 'Consultation started';

  @override
  String get erDetails => 'Visit details';

  @override
  String get erDischarge => 'Discharge from ER';

  @override
  String get erDischargeDiagnosis => 'Discharge diagnosis';

  @override
  String get erDischargeWarning =>
      'The visit is closed after discharge and cannot be reopened here.';

  @override
  String get erDischarged => 'Discharge saved by the hospital system.';

  @override
  String get erFilterActive => 'Active';

  @override
  String get erFilterClosed => 'Closed';

  @override
  String get erFollowUp => 'Follow-up instructions';

  @override
  String get erGcs => 'Glasgow Coma Scale';

  @override
  String get erGiven => 'Given';

  @override
  String get erIntro =>
      'Patients in the emergency department, most urgent first.';

  @override
  String erKeepDoctor(String name) {
    return 'Keep $name';
  }

  @override
  String get erLeftEr => 'Left the ER';

  @override
  String get erMedicationsSection => 'Medicines';

  @override
  String get erNextSteps => 'Next steps';

  @override
  String get erNoActiveVisits => 'No patients in the emergency department now.';

  @override
  String get erNoDoctorYet => 'No doctor assigned';

  @override
  String get erNoMedications => 'No medicines recorded.';

  @override
  String get erNoNotes => 'No notes yet.';

  @override
  String get erNoOrders => 'No orders.';

  @override
  String get erNoPatientMatch => 'No patient found at this hospital.';

  @override
  String get erNoVisits => 'No emergency visits.';

  @override
  String get erNoVitals => 'No vitals recorded.';

  @override
  String get erNotGiven => 'Not given yet';

  @override
  String get erNotTriaged => 'Not triaged yet.';

  @override
  String get erNote => 'Note';

  @override
  String get erNoteHint => 'Notes are kept permanently and cannot be edited.';

  @override
  String get erNoteRequired => 'Write the note.';

  @override
  String get erNoteSaved => 'Note saved by the hospital system.';

  @override
  String get erNotes => 'Notes';

  @override
  String get erOpenAdmission => 'Open the admission';

  @override
  String get erOrdersSection => 'Orders';

  @override
  String get erPainScore => 'Pain score';

  @override
  String get erReadOnly =>
      'You can view emergency visits. Changes need a doctor or nurse role at this hospital.';

  @override
  String get erRecordVitals => 'Record vitals';

  @override
  String get erRefer => 'Refer out';

  @override
  String get erReferWarning =>
      'The visit is closed after referral and cannot be reopened here.';

  @override
  String get erReferred => 'Referral saved by the hospital system.';

  @override
  String get erReferredTo => 'Referred to (facility)';

  @override
  String get erReferredToRequired => 'Enter where the patient is referred.';

  @override
  String get erRegister => 'Register';

  @override
  String get erRegisterHint =>
      'Only patients already registered at this hospital can be chosen.';

  @override
  String get erRegisterPatient => 'Register ER patient';

  @override
  String get erRegistered =>
      'Emergency visit registered by the hospital system.';

  @override
  String get erRemarks => 'Remarks';

  @override
  String get erRr => 'Resp.';

  @override
  String get erSearchPatient => 'Name, UHID or phone';

  @override
  String get erStartConsultation => 'Start consultation';

  @override
  String get erStartTriage => 'Start triage';

  @override
  String get erStartTriageConfirm => 'Move this patient to triage?';

  @override
  String get erStatusAdmitted => 'Admitted to IPD';

  @override
  String get erStatusDischarged => 'Discharged';

  @override
  String get erStatusExpired => 'Expired';

  @override
  String get erStatusInvestigations => 'Investigations';

  @override
  String get erStatusLeftAgainstAdvice => 'Left against advice';

  @override
  String get erStatusObservation => 'Observation';

  @override
  String get erStatusReferred => 'Referred';

  @override
  String get erStatusRegistered => 'Registered';

  @override
  String get erStatusTreatment => 'Treatment';

  @override
  String get erStatusTriage => 'In triage';

  @override
  String get erStatusUnderConsultation => 'Under consultation';

  @override
  String get erSugar => 'Sugar';

  @override
  String get erTriageLevel => 'Triage level';

  @override
  String get erTriageNotes => 'Triage notes';

  @override
  String get erTriageSection => 'Triage';

  @override
  String get erTriageStarted => 'Triage started';

  @override
  String get erTriagedBy => 'Triaged by';

  @override
  String get erVisitClosed => 'This visit is closed; only notes can be added.';

  @override
  String get erVitalsEmpty => 'Enter at least one reading.';

  @override
  String get erVitalsSection => 'Vitals';

  @override
  String get errorConflict =>
      'This record changed or already exists. Refresh and try again.';

  @override
  String get errorForbidden =>
      'Your role does not have access to this in the selected hospital.';

  @override
  String get errorNetwork =>
      'Cannot reach the server. Check the connection and try again.';

  @override
  String get errorNotFound =>
      'This record was not found in the selected hospital.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get errorServer => 'The server had a problem. Try again shortly.';

  @override
  String get errorTimeout => 'The server did not answer in time. Try again.';

  @override
  String get errorUnauthorized =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorUnavailable => 'This service is not set up on the server.';

  @override
  String get errorUnknown => 'Something went wrong. Try again.';

  @override
  String get errorValidation =>
      'Some details are not valid. Check the form and try again.';

  @override
  String get estimatedWait => 'Estimated wait';

  @override
  String estimatedWaitShort(String minutes) {
    return 'about $minutes min (estimate)';
  }

  @override
  String get estimatesAreApproximate =>
      'Wait times are estimates, not appointment times. Please stay nearby so you don\'t miss your call.';

  @override
  String get expandSidebar => 'Expand sidebar';

  @override
  String get expectedAround => 'Expected around';

  @override
  String get expiredInStock => 'Expired';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String expiringSoonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count batches in stock expire within 30 days',
      one: '1 batch in stock expires within 30 days',
    );
    return '$_temp0';
  }

  @override
  String get expiryDate => 'Expiry date';

  @override
  String get familyChoosePatient => 'Whose records do you want to view?';

  @override
  String familyCodeSentIfAccess(String phone) {
    return 'If $phone has family access, a 6-digit code was sent to it.';
  }

  @override
  String get familyIntro =>
      'View a relative\'s records with the access they gave you. Use your own mobile number. View only: you cannot change anything.';

  @override
  String get familyNoAccessHint =>
      'No access yet? Ask the patient to add you under Consent & Sharing → Family access in their portal.';

  @override
  String get familyTitle => 'Family member or caregiver';

  @override
  String familyYouAre(String relationship) {
    return 'You: $relationship';
  }

  @override
  String get fieldRequired => 'Required';

  @override
  String get filterAll => 'All';

  @override
  String get filterCancelled => 'Cancelled';

  @override
  String get filterPast => 'Past';

  @override
  String get filterToday => 'Today';

  @override
  String get filterUpcoming => 'Upcoming';

  @override
  String finalBillBedCharges(String amount) {
    return 'Bed charges from the price list: $amount';
  }

  @override
  String get finalBillCreate => 'Create final bill';

  @override
  String finalBillDays(String days) {
    return 'Days in hospital: $days';
  }

  @override
  String get finalBillDone => 'Final bill created.';

  @override
  String get finalBillNoBedPrice => 'Bed days cannot be priced yet';

  @override
  String get finalBillNone => 'No stay is waiting for its final bill.';

  @override
  String get finalBillTitle => 'Stays awaiting the final bill';

  @override
  String get fixHighlightedFields => 'Fix the highlighted readings.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get frequency => 'Frequency';

  @override
  String get fullName => 'Full name';

  @override
  String get gender => 'Gender';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMale => 'Male';

  @override
  String get genderOther => 'Other';

  @override
  String get goBack => 'Go back';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get goodMorning => 'Good morning';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get groupAdministration => 'Administration';

  @override
  String get groupClinical => 'Clinical care';

  @override
  String get groupDiagnostics => 'Diagnostics & pharmacy';

  @override
  String get groupFrontDesk => 'Front desk';

  @override
  String get groupOperations => 'Finance & operations';

  @override
  String get groupOverview => 'Overview';

  @override
  String get groupPatientPortal => 'My health';

  @override
  String get groupStaff => 'Staff';

  @override
  String get groupSystem => 'System';

  @override
  String get guestBody =>
      'Book an appointment, then sign in to follow your visits, prescriptions, reports and bills.';

  @override
  String get guestEyebrow => 'Hospital services';

  @override
  String get guestTitle => 'Your care, organised in one place';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get historyAll => 'All';

  @override
  String get historyEmpty => 'Nothing in your history yet.';

  @override
  String get historyIntro =>
      'Visits, diagnoses, prescriptions, reports, vitals, admissions and discharges at your hospitals, newest first.';

  @override
  String get historyTitle => 'My health history';

  @override
  String get hospActive => 'Active';

  @override
  String get hospAddress => 'Address';

  @override
  String get hospCode => 'Code';

  @override
  String get hospCurrent => 'Current';

  @override
  String get hospDepartments => 'Departments';

  @override
  String get hospDoctors => 'Doctors';

  @override
  String get hospEmail => 'Email';

  @override
  String get hospGrievanceOfficer => 'Grievance officer';

  @override
  String get hospInactive => 'Inactive';

  @override
  String get hospIntro => 'The hospital you are working in now.';

  @override
  String get hospitalsUnavailable =>
      'The list of hospitals could not be loaded. Try again.';

  @override
  String get hospNoWards => 'No wards set up yet.';

  @override
  String get hospNurses => 'Nurses';

  @override
  String get hospPhone => 'Phone';

  @override
  String get hospSwitch => 'Switch';

  @override
  String get hospType => 'Type';

  @override
  String get hospWards => 'Wards';

  @override
  String get hospYourHospitals => 'Your hospitals';

  @override
  String get hospital => 'Hospital';

  @override
  String get howBookingWorks => 'How booking works';

  @override
  String get howBookingWorksIntro => 'You can see the steps before signing in.';

  @override
  String get icd10Search => 'Search ICD-10 (optional)';

  @override
  String get inStock => 'In stock';

  @override
  String inStockCount(int count, String unit) {
    return '$count $unit in stock';
  }

  @override
  String get inStockMedicines => 'In stock';

  @override
  String get instructions => 'Instructions';

  @override
  String get interfaceLanguage => 'Interface language';

  @override
  String get invoicesPaidTotal => 'Invoices paid / total';

  @override
  String get ipdAdmitted => 'Admitted';

  @override
  String get ipdAdmittedOn => 'Admitted on';

  @override
  String get ipdAdmittingDoctor => 'Admitting doctor';

  @override
  String get ipdAllocateBed => 'Allocate bed';

  @override
  String get ipdAvailableBeds => 'Free beds';

  @override
  String ipdBedReleased(String bed, String day) {
    return 'Bed $bed · released $day';
  }

  @override
  String get ipdAwaitingBed => 'Waiting for a bed';

  @override
  String get ipdBalanceDue => 'Balance due';

  @override
  String get ipdBedHistory => 'Bed history';

  @override
  String get ipdBedSaved => 'Bed saved by the hospital system.';

  @override
  String get ipdBedTaken =>
      'That bed is no longer free. The list has been refreshed.';

  @override
  String ipdBedsPartial(int count) {
    return 'Showing the first $count beds; the counts may be incomplete.';
  }

  @override
  String get ipdBillDue => 'The final bill still has money due.';

  @override
  String get ipdBillTotal => 'Total';

  @override
  String get ipdCheckCounselled => 'Patient and family counselled';

  @override
  String get ipdCheckDocuments => 'Documents handed over';

  @override
  String get ipdCheckFollowUp => 'Follow-up arranged';

  @override
  String get ipdCheckMedications => 'Medications reconciled';

  @override
  String get ipdChecklist => 'Discharge checklist';

  @override
  String get ipdChooseBed => 'Choose a free bed:';

  @override
  String get ipdCompleteDischarge => 'Complete discharge';

  @override
  String get ipdConfirmComplete =>
      'Complete the discharge? The bed is released and the stay is closed.';

  @override
  String get ipdConfirmInitiate =>
      'Start the discharge? The checklist, summary and final bill must still be finished.';

  @override
  String get ipdCurrentBed => 'Bed';

  @override
  String get ipdDaysBilled => 'Days billed';

  @override
  String get ipdDischarge => 'Discharge';

  @override
  String get ipdDischargeDone => 'Discharge completed by the hospital system.';

  @override
  String get ipdDischargeInitiated => 'Discharge started';

  @override
  String get ipdDischargeReady => 'Ready: every discharge step is done.';

  @override
  String get ipdDischargeStepsOnWeb =>
      'The doctor writes the plan and the summary here; the billing desk creates the final bill.';

  @override
  String get ipdDischarged => 'Discharged';

  @override
  String get ipdDischargedOn => 'Discharged on';

  @override
  String get ipdFilterCurrent => 'In hospital';

  @override
  String get ipdFinalBill => 'Final bill';

  @override
  String get ipdInitiateDischarge => 'Start discharge';

  @override
  String get ipdIntro => 'Admitted patients, their beds and discharges.';

  @override
  String get ipdNoAdmissions => 'No admissions.';

  @override
  String get ipdNoBedHistory => 'No bed allocated yet.';

  @override
  String get ipdNoBeds => 'No beds set up at this hospital.';

  @override
  String get ipdNoFinalBill => 'The final bill has not been created.';

  @override
  String get ipdNoFreeBeds => 'No free beds at this hospital right now.';

  @override
  String get ipdNoPlan => 'No discharge plan written yet.';

  @override
  String get ipdNoSummary => 'No discharge summary written yet.';

  @override
  String get ipdNotStarted => 'Discharge has not been started.';

  @override
  String get ipdReadOnly =>
      'You can view admissions. Bed and discharge changes need a doctor or nurse role at this hospital.';

  @override
  String get ipdReason => 'Reason for admission';

  @override
  String get ipdSince => 'Since';

  @override
  String get ipdStay => 'Stay';

  @override
  String get ipdStillToDo => 'Still to do before discharge';

  @override
  String get ipdSummary => 'Discharge summary';

  @override
  String get ipdSummaryDoctorsOnly =>
      'Only doctors and hospital managers can read discharge summaries.';

  @override
  String get ipdSummaryDraft => 'Draft, not finalised';

  @override
  String get ipdSummaryFinalized => 'Finalised by a doctor';

  @override
  String get ipdSummaryNotFinalized =>
      'A doctor must finalise the discharge summary.';

  @override
  String get ipdTabAdmissions => 'Admissions';

  @override
  String get ipdTabBeds => 'Beds';

  @override
  String get ipdTransferBed => 'Transfer bed';

  @override
  String get ipdTransferred => 'Transferred';

  @override
  String get joinHospital => 'Register at this hospital';

  @override
  String get joinHospitalIntro =>
      'Choose a hospital to register at. It gives you a patient ID (UHID) there, then you can book.';

  @override
  String get jumpTo => 'Jump to…';

  @override
  String get jumpToPage => 'Jump to a page';

  @override
  String get knownCondition => 'Known condition';

  @override
  String get labBackToWorklist => 'Back to worklist';

  @override
  String labCancelConfirm(String test) {
    return 'Cancel the order for $test? It stays in the record as cancelled.';
  }

  @override
  String get labCancelOrder => 'Cancel order';

  @override
  String get labChoosePatient => 'Choose the patient first.';

  @override
  String get labCollectedAt => 'Collected at';

  @override
  String get labCollectedBy => 'Collected by';

  @override
  String get labCollectionNotes => 'Collection notes';

  @override
  String get labCommonTestsNote =>
      'Common tests (names only; the hospital system has no test catalogue with prices):';

  @override
  String get labContainerType => 'Container';

  @override
  String get labCountsUnavailable => 'Laboratory counts could not be loaded';

  @override
  String get labDeskIntro =>
      'Orders of the selected hospital, from sample collection to released result.';

  @override
  String get labDispatchNotes => 'Dispatch notes';

  @override
  String get labDispatchedBy => 'Dispatched by';

  @override
  String get labEnteredAt => 'Entered at';

  @override
  String get labEnteredBy => 'Entered by';

  @override
  String get labExternalLab => 'External laboratory';

  @override
  String get labExternalLabHint =>
      'Leave empty when the sample goes to this hospital\'s laboratory.';

  @override
  String get labFindSample => 'Find a sample';

  @override
  String get labFindSampleHint =>
      'Scan or type a sample number, then press enter';

  @override
  String get labIntro => 'Results released by the laboratory.';

  @override
  String get labNewOrder => 'New lab order';

  @override
  String get labNewOrderIntro =>
      'A walk-in order from the laboratory desk. Doctors order from the consultation, linked to the visit.';

  @override
  String labNextStepByOthers(String step) {
    return 'Next step: $step. Your role at this hospital cannot do it.';
  }

  @override
  String get labNoOrdersMatch => 'No orders match these filters';

  @override
  String get labNoOrdersYet => 'No laboratory orders yet';

  @override
  String get labNoResultYet => 'No result has been entered yet.';

  @override
  String get labNotADiagnosis =>
      'Values are shown as the laboratory entered them. Please discuss them with your doctor.';

  @override
  String get labOpenWorklist => 'Open worklist';

  @override
  String get labOrderCancelled => 'Order cancelled by the hospital system.';

  @override
  String get labOrderMaybeCreated =>
      'No answer came from the hospital system, so the order may have been placed. Check the worklist before ordering again.';

  @override
  String get labOrderNotAllowed =>
      'Your role at this hospital cannot place laboratory orders.';

  @override
  String get labOrderTitle => 'Laboratory order';

  @override
  String get labOrders => 'Lab orders';

  @override
  String get labPatientSearchHint =>
      'Type at least 3 letters of the name, phone or UHID';

  @override
  String get labPlaceOrder => 'Place order';

  @override
  String get labPriorityNormal => 'Normal';

  @override
  String labProgressLabel(int stage, int total) {
    return 'Stage $stage of $total';
  }

  @override
  String get labQueueAwaitingCollection => 'To collect';

  @override
  String get labQueueAwaitingRelease => 'To release';

  @override
  String get labQueueCancelled => 'Cancelled';

  @override
  String get labQueueInProgress => 'In progress';

  @override
  String get labQueueReleased => 'Released';

  @override
  String get labQueueSampleCollected => 'Sample collected';

  @override
  String get labReceivedBy => 'Received by';

  @override
  String labReleaseConfirm(String test) {
    return 'Release the verified result of $test? The doctor and the patient will then see it.';
  }

  @override
  String get labReleasedOnly =>
      'Reports appear here after the laboratory has checked and released them.';

  @override
  String get labResultAwaitingVerification => 'Awaiting verification';

  @override
  String get labResultNotVerifiedYet =>
      'Type the result as the laboratory reports it. It stays unverified until it is verified as a separate step.';

  @override
  String get labResultRequired => 'Enter the result.';

  @override
  String get labResultText => 'Result';

  @override
  String get labResultVerified => 'Verified';

  @override
  String get labReviewOrder => 'Review order';

  @override
  String get labReviewOrderHint =>
      'Check the patient and the test. The order is placed only when the hospital system confirms it.';

  @override
  String get labSample => 'Sample';

  @override
  String get labSampleNumber => 'Sample number';

  @override
  String get labSampleNumberHint =>
      'Scan the label, or leave empty and the hospital system numbers the sample.';

  @override
  String get labSampleType => 'Sample type';

  @override
  String get labSearchHint => 'Search test, patient or sample number';

  @override
  String get labStatusCollected => 'Sample collected';

  @override
  String get labStatusDispatched => 'Dispatched';

  @override
  String get labStatusOrdered => 'Ordered';

  @override
  String get labStatusProcessing => 'Processing';

  @override
  String get labStatusReceived => 'Received in lab';

  @override
  String get labStatusResultEntered => 'Result entered';

  @override
  String get labStatusSamplePending => 'Sample pending';

  @override
  String get labStatusVerified => 'Verified';

  @override
  String get labStepCollect => 'Collect sample';

  @override
  String labStepConfirm(String step, String test) {
    return '$step for $test?';
  }

  @override
  String get labStepDispatch => 'Dispatch sample';

  @override
  String labStepDone(String step) {
    return '$step: saved by the hospital system.';
  }

  @override
  String get labStepEnterResult => 'Enter result';

  @override
  String get labStepReceive => 'Receive in lab';

  @override
  String get labStepRefused =>
      'The hospital system refused this step: the order has probably moved on. It has been reloaded.';

  @override
  String get labStepRelease => 'Release result';

  @override
  String get labStepStartProcessing => 'Start processing';

  @override
  String get labStepVerify => 'Verify result';

  @override
  String get labTestName => 'Test name';

  @override
  String get labTestNameRequired => 'Enter the test name.';

  @override
  String labTestNameTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get labTestStatus => 'Lab test status';

  @override
  String get labTimeline => 'Timeline';

  @override
  String get labTotalOrders => 'Lab orders';

  @override
  String get labVerifiedBy => 'Verified by';

  @override
  String get labVerifySameUser =>
      'You entered this result, so a different authorised person must verify it.';

  @override
  String labVerifyConfirm(String test) {
    return 'Verify the result of $test? Verify only after checking the entered result against the sample and the instrument report.';
  }

  @override
  String get labWorklist => 'Worklist';

  @override
  String get labWorklistNewestFirst => 'Newest orders first';

  @override
  String get laboratory => 'Laboratory';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String lastActive(String time) {
    return 'Last active $time';
  }

  @override
  String lastChecked(String time) {
    return 'Last checked at $time';
  }

  @override
  String get liveCounts => 'Live counts for the selected hospital.';

  @override
  String get loading => 'Loading…';

  @override
  String get loginWithEmail => 'Login with Email';

  @override
  String get loginWithMobile => 'Login with Mobile';

  @override
  String get loginWithTokenId => 'Login with Token / ID';

  @override
  String get logout => 'Logout';

  @override
  String get lookupAndLogin => 'Lookup & Login';

  @override
  String get lowStock => 'Low stock';

  @override
  String get manufacturer => 'Manufacturer';

  @override
  String get markGiven => 'Given';

  @override
  String get markHeld => 'Hold';

  @override
  String get markMissed => 'Missed';

  @override
  String get markReadFailed => 'Could not mark as read';

  @override
  String get markRefused => 'Refused';

  @override
  String get medicationAdministration => 'Medication administration';

  @override
  String get medicationOrdersByDoctor =>
      'Medication orders are written by the doctor. Nurses record the doses given under them.';

  @override
  String get medicationSafetyAlerts => 'Medication safety alerts';

  @override
  String medicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicines',
      one: '1 medicine',
    );
    return '$_temp0';
  }

  @override
  String get medicineName => 'Medicine';

  @override
  String medicineNameRequired(int number) {
    return 'Medicine $number: enter the name.';
  }

  @override
  String medicineNumber(int number) {
    return 'Medicine $number';
  }

  @override
  String medicineQuantityInvalid(int number) {
    return 'Medicine $number: quantity must be at least 1.';
  }

  @override
  String get medicineStock => 'Medicines';

  @override
  String get medicines => 'Medicines';

  @override
  String minutesShort(String minutes) {
    return '$minutes min';
  }

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get moduleNotOnMobileBody =>
      'This module will be added in a later app update. Use the web app for this work until then.';

  @override
  String moduleNotOnMobileTitle(String module) {
    return '$module is not in the mobile app yet';
  }

  @override
  String get mrp => 'MRP';

  @override
  String get myDoctorProfile => 'My doctor profile';

  @override
  String get myHospitals => 'My hospitals';

  @override
  String get myNurseProfile => 'My nurse profile';

  @override
  String get myProfile => 'My profile';

  @override
  String get name => 'Name';

  @override
  String get navAdminDashboard => 'Admin Dashboard';

  @override
  String get navAiScribe => 'AI Scribe';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navAuditLog => 'Audit log';

  @override
  String get navBilling => 'Billing';

  @override
  String get navBloodBank => 'Blood Bank';

  @override
  String get navCompounder => 'Compounder';

  @override
  String get navConsultation => 'Consultation';

  @override
  String get navDepartments => 'Departments';

  @override
  String get navDoctors => 'Doctors';

  @override
  String get navEmergency => 'Emergency';

  @override
  String get navEmergencyAccess => 'Emergency access';

  @override
  String get navHome => 'Home';

  @override
  String get navHospitalServices => 'Hospital services';

  @override
  String get navHospitals => 'Hospitals';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navIpd => 'IPD / Ward / Beds';

  @override
  String get navLaboratory => 'Laboratory';

  @override
  String get navMain => 'Main';

  @override
  String get navNurseDuty => 'Nurse duty';

  @override
  String get navNurses => 'Nurses / Vitals';

  @override
  String get navPatients => 'Patients';

  @override
  String get navPermissions => 'Permissions';

  @override
  String get navPharmacy => 'Pharmacy';

  @override
  String get navPrescription => 'Prescription';

  @override
  String get navQueue => 'Queue';

  @override
  String get navRadiology => 'Radiology';

  @override
  String get navReports => 'Reports';

  @override
  String get navRoles => 'Roles';

  @override
  String get navSecuritySettings => 'Security settings';

  @override
  String get navUsers => 'Users';

  @override
  String get navigation => 'Navigation';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get newPassword => 'New password';

  @override
  String get newToHms => 'New to the Hospital Management System?';

  @override
  String get noAccessTitle => 'You don\'t have access';

  @override
  String get noActiveStay => 'No current admission or open visit';

  @override
  String get noActiveToken => 'No active token';

  @override
  String get noActiveTokenHint =>
      'You don\'t have a consultation waiting at the moment.';

  @override
  String get noAppointmentsMatch => 'No appointments match this filter';

  @override
  String get noAppointmentsToday => 'No appointments today';

  @override
  String get noAppointmentsYet => 'No appointments yet';

  @override
  String get noAppointmentsYetHint =>
      'Use Book appointment to choose a doctor and a time.';

  @override
  String get noBedsAvailable => 'No beds available';

  @override
  String get noBillsYet => 'No bills yet';

  @override
  String get noConsultationsYet => 'No completed consultations yet';

  @override
  String get noDiagnosesYet => 'No diagnoses yet';

  @override
  String get noDispensingYet => 'Nothing dispensed yet';

  @override
  String get noDoctorInbox =>
      'Doctor notifications are not available: the hospital system has no inbox for staff yet.';

  @override
  String get noDocumentsYet => 'No documents yet';

  @override
  String get noDosesDue => 'No doses due';

  @override
  String get noDutyToday => 'No duty assigned for today';

  @override
  String get noEncounterForVitals =>
      'Vitals are recorded on an admission or an open OPD visit; this patient has neither.';

  @override
  String get noFreeSlots => 'No free time on this day. Try another date.';

  @override
  String get noHistoryYet => 'No history recorded';

  @override
  String get noHospitalAccess =>
      'Your account is not active in any hospital yet. Ask your hospital administrator.';

  @override
  String get noHospitalMatches => 'No hospital matches your search.';

  @override
  String get noLabOrdersForVisit => 'No lab tests ordered on this visit';

  @override
  String get noLabReportsYet => 'No lab reports yet';

  @override
  String get noLabReportsYetHint =>
      'Reports for tests in progress appear once they are released.';

  @override
  String get noMedicationOrders => 'No active medication orders';

  @override
  String get noMedicinesFound => 'No medicines found';

  @override
  String get noMedicinesListed => 'No medicines listed';

  @override
  String get noNotesYet => 'No notes yet';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get noOpenTasks => 'No open tasks';

  @override
  String get noOtherDevices => 'No signed-in devices.';

  @override
  String noPageMatches(String query) {
    return 'No page matches “$query”.';
  }

  @override
  String get noPatientsFound => 'No patient found';

  @override
  String get noPatientsFoundHint => 'Only patients in your care are shown.';

  @override
  String get noPatientsYet => 'No patients registered yet';

  @override
  String get noPaymentsYet => 'No payments recorded';

  @override
  String get noPrescriptionsForVisit => 'No prescription on this visit yet';

  @override
  String get noPrescriptionsInQueue => 'No prescriptions here';

  @override
  String get noPrescriptionsYet => 'No prescriptions yet';

  @override
  String get noPrescriptionsYetHint =>
      'Prescriptions from your visits will appear here.';

  @override
  String get noReadingsYet => 'No readings recorded yet';

  @override
  String get noResultValues => 'No values in this report';

  @override
  String get noShowTitle => 'Mark as no-show?';

  @override
  String get noStaffInbox =>
      'Notifications are not available: the hospital system has no inbox for staff yet.';

  @override
  String get noStockMovements => 'No stock movements yet';

  @override
  String get noTokenServed => 'No token being served';

  @override
  String get noUpcomingAppointments => 'No upcoming appointments';

  @override
  String get noUsableBatch =>
      'No unexpired batch of this medicine is in stock.';

  @override
  String get noVisitsToShow => 'No visits to show';

  @override
  String get noVisitsToShowHint =>
      'Visits are created at the reception when a patient arrives.';

  @override
  String get noVisitsYet => 'No visits yet';

  @override
  String get noVitalsYet => 'No vitals recorded on this visit';

  @override
  String get noWardPatients => 'No patients on your duty';

  @override
  String get noWardPatientsHint =>
      'Patients appear here when they are in a ward you are on duty in, or assigned to you for today\'s shift.';

  @override
  String get opdTriage => 'OPD triage';

  @override
  String get opdTriageIntro =>
      'Today\'s OPD patients waiting for the doctor. Open one to record vitals before the consultation.';

  @override
  String get noOpdTriage => 'No OPD patient is waiting for the doctor.';

  @override
  String get nobodyCalled => 'Nobody called';

  @override
  String get nobodyInConsultation => 'Nobody in consultation';

  @override
  String get nobodyWaiting => 'Nobody waiting';

  @override
  String get none => 'None';

  @override
  String get notAvailableNow => 'Not available right now';

  @override
  String notEligibleBody(String department, String roles) {
    return '$department work is only for $roles. Please sign in with an account that has one of these roles.';
  }

  @override
  String get notEligibleForPage => 'You are not eligible for that page';

  @override
  String notEligibleForPageBody(String module) {
    return '$module is not open to your role in this hospital.';
  }

  @override
  String get notEligibleTitle => 'You are not eligible for this work';

  @override
  String get notMemberOfAnyHospital =>
      'You are not a member of any hospital yet.';

  @override
  String get notScheduled => 'Not scheduled';

  @override
  String get notSignedInSignIn => 'Not signed in · Sign in';

  @override
  String get notVerified => 'Not verified';

  @override
  String get noteAssessment => 'Assessment';

  @override
  String get noteChiefComplaint => 'Chief complaint';

  @override
  String get noteCurrentMedications => 'Current medications';

  @override
  String get noteExamination => 'Examination';

  @override
  String get noteNeedsOneSection => 'Write at least one part of the note.';

  @override
  String get noteOther => 'Other notes';

  @override
  String get notePastHistory => 'Past history';

  @override
  String get notePlan => 'Plan';

  @override
  String get notePresentIllness => 'History of present illness';

  @override
  String get noteSaved => 'Note saved by the hospital system.';

  @override
  String get noteText => 'Note';

  @override
  String get noteTextRequired => 'Write the note first.';

  @override
  String noteTooLong(int count) {
    return 'Keep the note under $count characters.';
  }

  @override
  String get noteType => 'Note type';

  @override
  String get noteTypeCommunication => 'Communication';

  @override
  String get noteTypeEducation => 'Patient education';

  @override
  String get noteTypeHandoff => 'Shift handoff';

  @override
  String get noteTypeIncident => 'Incident report';

  @override
  String get noteTypeProgress => 'Progress note';

  @override
  String get notesAreFinal =>
      'Saved notes cannot be edited. To correct one, add a new note.';

  @override
  String get nothingLeftToDispense =>
      'Nothing is left to dispense on this prescription.';

  @override
  String get nothingNeedsAttention => 'Nothing needs attention';

  @override
  String get nothingNeedsAttentionText =>
      'No waiting patients, urgent tests or active emergencies right now.';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsIntro =>
      'Messages from your hospital. Open one to see the page it is about.';

  @override
  String get nowServing => 'Now serving';

  @override
  String nowServingToken(String token) {
    return 'Now serving token $token';
  }

  @override
  String get nurseProfileMissing =>
      'No nurse profile is linked to your login at this hospital. Ask the hospital Admin to link it.';

  @override
  String get nursingNotes => 'Nursing notes';

  @override
  String get onThisStay => 'This admission';

  @override
  String opdVisitOn(String date) {
    return 'OPD visit · $date';
  }

  @override
  String get open => 'Open';

  @override
  String get openConsultation => 'Open consultation';

  @override
  String get openNavigation => 'Open navigation';

  @override
  String get openPatientRecord => 'Open patient record';

  @override
  String get openTasks => 'Open tasks';

  @override
  String get openVisits => 'Open visits';

  @override
  String get operations => 'Operations';

  @override
  String get opsBackToList => 'Back to list';

  @override
  String get opsSaved => 'Saved by the hospital system.';

  @override
  String get opsSearch => 'Search';

  @override
  String get opsStepRefused =>
      'The hospital system did not allow this step for the record as it is now. Refresh to see its current state.';

  @override
  String get orDivider => 'OR';

  @override
  String get orderLabTest => 'Order lab test';

  @override
  String get orderedBy => 'Ordered by';

  @override
  String get otpLabel => 'OTP';

  @override
  String get otpPrintedOnServer =>
      'Development server: the code is printed in the server log, not sent by SMS.';

  @override
  String otpSentTo(String phone) {
    return 'Enter the 6-digit OTP sent to $phone';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get outstandingBalance => 'Outstanding balance';

  @override
  String get overrideReason => 'Reason to prescribe anyway';

  @override
  String overrideReasonHint(int count) {
    return 'At least $count characters. It is recorded with the prescription.';
  }

  @override
  String get password => 'Password';

  @override
  String get passwordUpdated =>
      'Password updated. Sign in with your new password.';

  @override
  String get pastVisits => 'Past visits';

  @override
  String get patientDataUnavailable =>
      'Your records could not be loaded. Check your connection and try again.';

  @override
  String get patientHomeIntro =>
      'Your queue token, appointments, prescriptions, reports and bills in one place.';

  @override
  String get patientId => 'Patient ID';

  @override
  String get patientLabel => 'Patient';

  @override
  String get patientNavAppointments => 'My Appointments';

  @override
  String get patientNavBills => 'My Bills';

  @override
  String get patientNavConsent => 'Notifications / Consent';

  @override
  String get patientNavHome => 'Home';

  @override
  String get patientNavLab => 'My Lab Reports';

  @override
  String get patientNavNotifications => 'Notifications';

  @override
  String get patientNavPrescriptions => 'My Prescriptions';

  @override
  String get patientNavQueue => 'My Queue / Token';

  @override
  String get patientNavRecords => 'My Medical Records';

  @override
  String get patientNotInCare => 'You cannot open this record';

  @override
  String get patientNotInCareHint =>
      'The hospital system shows a doctor only the patients in their care at this hospital.';

  @override
  String get patientPortal => 'Patient portal';

  @override
  String get patientProfile => 'Patient profile';

  @override
  String get patientSignIn => 'Patient sign in';

  @override
  String get patientSignInIntro =>
      'Patients see their own appointments, prescriptions, reports and bills.';

  @override
  String get patientsInCare => 'Patients in care';

  @override
  String get payAtHospital => 'Bills are paid at the hospital';

  @override
  String get payAtHospitalBody =>
      'Online payment is not available yet. Payments made at the billing desk appear here.';

  @override
  String get paymentBankTransfer => 'Bank transfer';

  @override
  String get paymentCard => 'Card';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentHistory => 'Payment history';

  @override
  String get paymentUpi => 'UPI';

  @override
  String get pendingPrescriptions => 'Prescriptions to dispense';

  @override
  String get pendingTasks => 'Pending tasks';

  @override
  String get pharmacyActivity => 'Activity';

  @override
  String get pharmacyIntro =>
      'Prescriptions to dispense, medicine stock and recent activity at this hospital.';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get pickerChange => 'Change';

  @override
  String pickerTypeMore(int count) {
    return 'Type at least $count characters.';
  }

  @override
  String get platformAndroid => 'Android';

  @override
  String get platformIos => 'iPhone / iPad';

  @override
  String get platformOther => 'Other device';

  @override
  String get platformWeb => 'Web browser';

  @override
  String positionShort(String position) {
    return 'position $position';
  }

  @override
  String get prescribeAnyway => 'Prescribe anyway';

  @override
  String prescribedIssuedLeft(int prescribed, int issued, int left) {
    return 'Prescribed $prescribed · Issued $issued · Left $left';
  }

  @override
  String get prescription => 'Prescription';

  @override
  String get prescriptionCancelledNoDispense =>
      'This prescription was cancelled; it cannot be dispensed.';

  @override
  String prescriptionCode(int id) {
    return 'RX-$id';
  }

  @override
  String get prescriptionFreeTextNote =>
      'Write each medicine as on the web form. Medicines the hospital keeps are suggested as you type; any other name can still be written.';

  @override
  String get prescriptionMaybeSaved =>
      'This prescription may already be saved. Check the list below before saving again.';

  @override
  String get prescriptionNeedsVerification =>
      'This paper prescription must be verified by a second pharmacist or an Admin before it is dispensed.';

  @override
  String get prescriptionQueue => 'Prescriptions';

  @override
  String prescriptionSaved(String id) {
    return 'Prescription #$id saved by the hospital system.';
  }

  @override
  String get prescriptionsIntro => 'Medicines your doctors have prescribed.';

  @override
  String get priority => 'Priority';

  @override
  String get priorityRoutine => 'Routine';

  @override
  String get priorityStat => 'STAT';

  @override
  String get profileChangesAtHospital =>
      'To change your details, please contact the hospital reception.';

  @override
  String get profileIntro => 'Your details as the hospital has recorded them.';

  @override
  String profileMenuFor(String name) {
    return 'Profile menu for $name';
  }

  @override
  String get qualification => 'Qualification';

  @override
  String get quantity => 'Quantity';

  @override
  String get quantityNow => 'Quantity to issue now';

  @override
  String get queueCall => 'Call';

  @override
  String get queueComplete => 'Complete';

  @override
  String get queueDoctorBusy =>
      'This doctor already has a patient in consultation. Complete that one first.';

  @override
  String queueFinishedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tokens finished today',
      one: '1 token finished today',
      zero: 'No token finished today',
    );
    return '$_temp0';
  }

  @override
  String get queueIntro =>
      'Your place in today\'s consultation queue. This page checks again every 30 seconds while it is open.';

  @override
  String queueMoveConfirm(String token) {
    return 'Token #$token will leave the queue. The patient may be notified by the hospital system.';
  }

  @override
  String get queueMoveFailed => 'The queue could not be updated';

  @override
  String get queueNoShow => 'No-show';

  @override
  String get queuePosition => 'Position in queue';

  @override
  String get queueSkip => 'Skip';

  @override
  String get queueStartConsultation => 'Start consultation';

  @override
  String get queueStatus => 'Queue status';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get reasonForVisit => 'Reason for visit';

  @override
  String get reasonRequired => 'Reason (required)';

  @override
  String get recentConsultations => 'Recent consultations';

  @override
  String get recentDispensing => 'Recent dispensing';

  @override
  String get recentLabReports => 'Recent lab reports';

  @override
  String get recentNursingActivity => 'Recent nursing activity';

  @override
  String get recentPrescriptions => 'Recent prescriptions';

  @override
  String get recentStockMovements => 'Recent stock movements';

  @override
  String get recentlyRegistered => 'Recently registered patients';

  @override
  String get receptionAppointmentsIntro =>
      'Bookings at this hospital. Check patients in to give them a queue token.';

  @override
  String receptionCheckedIn(String name, String token) {
    return '$name is checked in. Token #$token.';
  }

  @override
  String get receptionCheckIn => 'Check in';

  @override
  String get receptionLink => 'Register at this hospital';

  @override
  String receptionLinked(String name, String uhid) {
    return '$name is now registered here. Patient ID: $uhid';
  }

  @override
  String get receptionLinkIntro =>
      'For a patient who already has an account, for example from the patient app. Ask for their mobile number and date of birth.';

  @override
  String get receptionLinkTitle => 'Register an existing patient here';

  @override
  String get receptionMultipleMatch =>
      'More than one patient has this mobile number and date of birth. Ask the patient to join from the patient app.';

  @override
  String get receptionNoAppointments => 'No bookings on this day.';

  @override
  String get receptionNoMatch =>
      'No patient has this mobile number and date of birth. Register them as new.';

  @override
  String get receptionNoResults => 'No patient found.';

  @override
  String get receptionPatientsIntro =>
      'Find a patient, register a new one, or register an existing patient at this hospital.';

  @override
  String get receptionPhoneInvalid => 'Enter the 10-digit mobile number.';

  @override
  String get receptionPortalAccount =>
      'This mobile number already has a patient app account. Register that patient here with their date of birth below.';

  @override
  String get receptionPossibleDuplicate =>
      'A patient with this mobile number is already registered here. Check the list, or register anyway if this is a different person.';

  @override
  String get receptionQueueIntro =>
      'Today\'s queue at this hospital. Doctors call and see patients from their own queue.';

  @override
  String get receptionRegister => 'Register patient';

  @override
  String get receptionRegisterAnyway => 'Register anyway';

  @override
  String receptionRegistered(String name, String uhid) {
    return '$name is registered. Patient ID: $uhid';
  }

  @override
  String get receptionRegisterTitle => 'Register a new patient';

  @override
  String get receptionSearch => 'Search';

  @override
  String get receptionSearchHint => 'Name, mobile number or patient ID';

  @override
  String get recordOn => 'Record on';

  @override
  String get recordSignedNoChange =>
      'This record is signed and cannot be changed. Add a new record instead.';

  @override
  String get referenceRange => 'Reference range';

  @override
  String get refresh => 'Refresh';

  @override
  String get refreshFailed => 'Could not refresh';

  @override
  String get refund => 'Refund';

  @override
  String get registerAtHospital => 'Hospital to register at';

  @override
  String get registerIntro =>
      'Staff accounts are created by invitation from your hospital.';

  @override
  String get registerTitle => 'Create your patient account';

  @override
  String registeredInTotal(String count) {
    return '$count registered in total';
  }

  @override
  String get registration => 'Registration';

  @override
  String get releasedOn => 'Released on';

  @override
  String get releasedResults => 'Released results';

  @override
  String get remarks => 'Remarks';

  @override
  String get removeMedicine => 'Remove medicine';

  @override
  String get reorderLevel => 'Reorder level';

  @override
  String get reportNotes => 'Report notes';

  @override
  String get resendCode => 'Resend code';

  @override
  String get resetCodeSent =>
      'If an active staff account matches, a code was sent to its registered mobile number or email address.';

  @override
  String get resetConfirmIntro =>
      'Enter the code from the SMS and choose a new password.';

  @override
  String get resetPasswordTitle => 'Reset your password';

  @override
  String get resetRequestIntro =>
      'A code is sent to the mobile number registered on your staff account.';

  @override
  String get restoreFailedBody =>
      'Your sign-in is kept on this device. Check the connection and try again, or sign out.';

  @override
  String get restoreFailedTitle => 'Could not reach the hospital server';

  @override
  String get restoringSession => 'Opening your session…';

  @override
  String get resultNotReleased => 'Result not released yet';

  @override
  String get results => 'Results';

  @override
  String get retry => 'Retry';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleBillingStaff => 'Billing Staff';

  @override
  String get roleBloodBankStaff => 'Blood Bank Staff';

  @override
  String get roleCompounder => 'Compounder';

  @override
  String get roleDoctor => 'Doctor';

  @override
  String get roleHomeBilling => 'Billing today';

  @override
  String get roleHomeBloodBank => 'Blood bank today';

  @override
  String get roleHomeDoctor => 'Your clinic today';

  @override
  String get roleHomeLaboratory => 'Laboratory today';

  @override
  String get roleHomeNurse => 'Your ward today';

  @override
  String get roleHomePharmacy => 'Pharmacy today';

  @override
  String get roleHomeReceptionist => 'Front desk today';

  @override
  String get roleHomeStore => 'Store today';

  @override
  String get roleHospitalManager => 'Hospital Manager';

  @override
  String get roleInventoryStaff => 'Inventory Staff';

  @override
  String get roleLabStaff => 'Lab Staff';

  @override
  String get roleNurse => 'Nurse';

  @override
  String get rolePharmacist => 'Pharmacist';

  @override
  String get roleReceptionist => 'Receptionist';

  @override
  String roomNumber(String room) {
    return 'Room $room';
  }

  @override
  String get route => 'Route';

  @override
  String get saveNote => 'Save note';

  @override
  String get saveNoteDraft => 'Save note as draft';

  @override
  String get saveVitals => 'Save vitals';

  @override
  String get scheduledFor => 'Scheduled for';

  @override
  String get searchByNameOrCity => 'Search by name or city';

  @override
  String get searchHospitals => 'Search hospitals';

  @override
  String get searchMedicinesHint => 'Search medicines by name';

  @override
  String get searchPages => 'Search pages';

  @override
  String get searchPatientName => 'Search by patient name';

  @override
  String get searchPatientsHint => 'Name, mobile number or UHID';

  @override
  String get searchPrescriptionsHint => 'RX number, patient name or UHID';

  @override
  String get searchWardPatients => 'Search by name, ward or bed';

  @override
  String get selectDoctor => 'Select doctor';

  @override
  String get selectHospital => 'Select hospital';

  @override
  String get selectHospitalForDashboard =>
      'Select a hospital from the header to see its dashboard.';

  @override
  String get selectHospitalTitle => 'Select Hospital';

  @override
  String get selectedHospital => 'Selected hospital';

  @override
  String get sendEmailOtp => 'Send Email OTP';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get sendResetCode => 'Send reset code';

  @override
  String get serverConnection => 'Server connection';

  @override
  String get serverConnectionText =>
      'Check that this device can reach the hospital server.';

  @override
  String get sessionEndedNotice =>
      'Your session has ended. Please sign in again.';

  @override
  String get setNewPassword => 'Set new password';

  @override
  String get settings => 'Settings';

  @override
  String get shiftEvening => 'Evening';

  @override
  String get shiftMorning => 'Morning';

  @override
  String get shiftNight => 'Night';

  @override
  String showingFirstOf(int shown, int total) {
    return 'Showing the first $shown of $total. Search to narrow the list.';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get signInMethod => 'Sign-in method';

  @override
  String get signInRequired => 'Sign-in required';

  @override
  String get signInTitle => 'Sign in';

  @override
  String signInToOpen(String module) {
    return 'Sign in with a staff account that may open $module.';
  }

  @override
  String get signInToSee => 'Sign in to see';

  @override
  String get signInUnavailableBody =>
      'Staff and patient sign-in come with the next app update. Until then, use the web app to sign in.';

  @override
  String get signInUnavailableTitle => 'Sign-in is not in this app version yet';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutDevice => 'Sign out';

  @override
  String get signOutDeviceConfirm => 'Sign this device out?';

  @override
  String get signOutEverywhere => 'Sign out everywhere';

  @override
  String get signOutEverywhereConfirm =>
      'Sign out of every device, including this one?';

  @override
  String get signRecord => 'Sign';

  @override
  String get signRecordBody =>
      'A signed record is final. Corrections are added as new records.';

  @override
  String get signRecordTitle => 'Sign this record?';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get signedInDevices => 'Signed-in devices';

  @override
  String get signedInDevicesIntro =>
      'Devices where your account is signed in. Sign out any you don\'t recognise.';

  @override
  String signedOn(String date) {
    return 'Signed $date';
  }

  @override
  String get sixDigitCode => '6-digit code';

  @override
  String get skipTokenTitle => 'Skip this token?';

  @override
  String get somePatientDataUnavailable =>
      'Some of your records could not be loaded.';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get specialization => 'Specialisation';

  @override
  String get staffAccessEnded => 'Access ended';

  @override
  String get staffIntro => 'Staff with access to this hospital.';

  @override
  String get staffInvitePending => 'Invite pending';

  @override
  String get staffManagersOnly =>
      'Only this hospital\'s Admin or Hospital Manager can see the staff list.';

  @override
  String get staffNone => 'No staff found.';

  @override
  String get staffPortal => 'Staff portal';

  @override
  String get staffSearch => 'Search staff by name or employee ID';

  @override
  String get staffSignIn => 'Staff sign in';

  @override
  String get staffSignInIntro => 'Use your hospital staff account.';

  @override
  String get startConsultation => 'Start consultation';

  @override
  String get startTask => 'Start';

  @override
  String get status => 'Status';

  @override
  String get statusAcknowledged => 'Acknowledged';

  @override
  String get statusAdmitted => 'Admitted';

  @override
  String get statusCalled => 'Called';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusCheckedIn => 'Checked in';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusDeferred => 'Deferred';

  @override
  String get statusDischargeInitiated => 'Discharge initiated';

  @override
  String get statusDischarged => 'Discharged';

  @override
  String get statusDispensed => 'Dispensed';

  @override
  String get statusInConsultation => 'In consultation';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusNoShow => 'No show';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPartiallyDispensed => 'Partly dispensed';

  @override
  String get statusPartiallyPaid => 'Partly paid';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusReleased => 'Released';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String get statusUrgent => 'Urgent';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get stepChooseSlot => 'Choose a slot';

  @override
  String get stepChooseSlotText => 'Pick a date and an available time.';

  @override
  String get stepConfirm => 'Confirm';

  @override
  String get stepConfirmText => 'Sign in to confirm the booking.';

  @override
  String get stepSelectDoctor => 'Select doctor';

  @override
  String get stepSelectDoctorText => 'Choose a department and doctor.';

  @override
  String get stepSelectHospitalText => 'Pick where you want to be seen.';

  @override
  String get stockAdjust => 'Adjusted';

  @override
  String get stockBatch => 'Stock batch';

  @override
  String get stockChangedByStore =>
      'Stock is read-only here. It changes only when medicines are dispensed or received, or when the store (Admin, Hospital Manager or Inventory Staff) corrects it.';

  @override
  String get stockIn => 'In';

  @override
  String get stockMovements => 'Stock movements';

  @override
  String get stockOut => 'Out';

  @override
  String get substitute => 'Substitute';

  @override
  String substituteFor(String medicine) {
    return 'instead of $medicine';
  }

  @override
  String get substituteReason => 'Why is a substitute given?';

  @override
  String get supplier => 'Supplier';

  @override
  String get switchingHospitalNote =>
      'Switching hospital changes every list you see to that hospital\'s records.';

  @override
  String get tabEmail => 'Email';

  @override
  String get tabFamily => 'Family';

  @override
  String get tabMobileOtp => 'Mobile OTP';

  @override
  String get tabTokenId => 'Token / ID';

  @override
  String get testDate => 'Test date';

  @override
  String get thisDevice => 'This device';

  @override
  String get tileAppointmentsToday => 'Appointments today';

  @override
  String get tileBedsAvailable => 'Beds available';

  @override
  String get tileBillingPending => 'Invoices awaiting payment';

  @override
  String get tileCollectedToday => 'Collected today';

  @override
  String get tileCurrentAdmissions => 'Current admissions';

  @override
  String get tileLabCompleted => 'Lab tests completed';

  @override
  String get tileLabPending => 'Lab tests pending';

  @override
  String get tileLabUrgent => 'Urgent lab tests';

  @override
  String get tilePatientsToday => 'Patients registered today';

  @override
  String get tileWaitingInQueue => 'Waiting in queue';

  @override
  String get timeLabel => 'Time';

  @override
  String get toDispense => 'To dispense';

  @override
  String get todayAtAGlance => 'Today at a glance';

  @override
  String get todaysAppointments => 'Today\'s appointments';

  @override
  String get todaysPatientFlow => 'Today\'s patient flow';

  @override
  String get todaysShift => 'Today\'s duty';

  @override
  String get tokenCalled => 'Your token has been called';

  @override
  String get tokenCalledBody => 'Please go to the consultation area now.';

  @override
  String get tokenIdHint =>
      'Use the patient ID from registration together with your account password.';

  @override
  String get tokenIdIntro => 'Enter your token number or hospital patient ID';

  @override
  String get tokenInConsultation =>
      'You are with the doctor now. Your consultation is in progress.';

  @override
  String get tokenLabel => 'Token';

  @override
  String get tokenNext => 'You are next. The doctor will see you shortly.';

  @override
  String tokenNumber(String number) {
    return 'Token $number';
  }

  @override
  String get tokenOrPatientId => 'Token Number / Patient ID';

  @override
  String get totalMedicines => 'Medicine batches';

  @override
  String get triageCritical => 'Critical';

  @override
  String get triageEmergency => 'Emergency';

  @override
  String get triageNonUrgent => 'Non-urgent';

  @override
  String get triageSemiUrgent => 'Semi-urgent';

  @override
  String get triageUrgent => 'Urgent';

  @override
  String get tryAgain => 'Try again';

  @override
  String get typeModuleName => 'Type a module name…';

  @override
  String typeToSearch(int count) {
    return 'Type at least $count letters to search';
  }

  @override
  String get unitPrice => 'Unit price';

  @override
  String get unread => 'Unread';

  @override
  String unreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count unread notifications',
      one: 'You have 1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String get upcomingAppointments => 'Upcoming appointments';

  @override
  String get useDifferentNumber => 'Use a different number';

  @override
  String get usernameOrEmail => 'Username or email';

  @override
  String get verified => 'Verified';

  @override
  String get verifyAndContinue => 'Verify and continue';

  @override
  String get verifyAndContinueShort => 'Verify & Continue';

  @override
  String verifyEmailIntro(String email) {
    return 'Enter the code sent to $email. Then sign in with your email and password.';
  }

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get verifyUsingEmail => 'Verify using Email';

  @override
  String get verifyYourEmail => 'Verify your email';

  @override
  String get viewAll => 'View all';

  @override
  String get viewMyAppointments => 'View my appointments';

  @override
  String get viewProfile => 'View profile';

  @override
  String viewingHospital(String name) {
    return 'Showing records at $name';
  }

  @override
  String get visitClosedReadOnly =>
      'This visit is closed. Its records are shown read-only.';

  @override
  String get visitNotYourPatient =>
      'Only this visit\'s doctor can start or complete the consultation.';

  @override
  String get visitPatientNotCalled =>
      'This patient has not been called yet. Call them from the Queue first.';

  @override
  String get visits => 'Visits';

  @override
  String get visitStatusMovedOn =>
      'This visit has already moved on, so its status was not changed. The page now shows its current status.';

  @override
  String get vitalBloodPressure => 'Blood pressure';

  @override
  String get vitalBloodSugar => 'Blood sugar';

  @override
  String get vitalDiastolic => 'Diastolic BP';

  @override
  String get vitalHeight => 'Height';

  @override
  String get vitalNegative => 'Cannot be negative.';

  @override
  String get vitalNotANumber => 'Enter a number.';

  @override
  String get vitalPainScore => 'Pain score';

  @override
  String get vitalPulse => 'Pulse';

  @override
  String get vitalRespiratoryRate => 'Respiratory rate';

  @override
  String get vitalSpo2 => 'SpO₂';

  @override
  String get vitalSystolic => 'Systolic BP';

  @override
  String get vitalTemperature => 'Temperature';

  @override
  String get vitalUnitNotRecorded => 'unit not recorded';

  @override
  String get vitalTooHigh => 'Above the allowed maximum.';

  @override
  String get vitalTooPrecise => 'Use at most 2 decimal places.';

  @override
  String get vitalWeight => 'Weight';

  @override
  String get vitalWholeNumber => 'Enter a whole number.';

  @override
  String get vitals => 'Vitals';

  @override
  String get vitalsSaved => 'Vitals saved by the hospital system.';

  @override
  String get waitingPatients => 'Waiting';

  @override
  String get wardAndBed => 'Ward and bed';

  @override
  String get wardAttention => 'Needs attention on the ward';

  @override
  String get wardOrderAdd => 'Order medicine';

  @override
  String get wardOrderDose => 'Dose (with strength)';

  @override
  String get wardOrderEndDate => 'Last day (optional)';

  @override
  String get wardOrderFieldsRequired =>
      'Choose a medicine and fill in dose, route and frequency.';

  @override
  String get wardOrderMedicine =>
      'Medicine (from the patient\'s prescriptions)';

  @override
  String get wardOrderNoMedicines =>
      'No prescribed medicine to order. Write a prescription in the consultation first.';

  @override
  String get wardOrderNone => 'No medication orders yet.';

  @override
  String get wardOrdersIntro =>
      'Orders for the nurses. A dose counts as given only when a nurse records it.';

  @override
  String get wardOrdersTitle => 'Ward medication orders';

  @override
  String get wardOrderStop => 'Stop';

  @override
  String get wardOrderStopped => 'Stopped';

  @override
  String get wardPatients => 'Ward patients';

  @override
  String get wardPatientsIntro =>
      'Patients of your duty today: in your wards, or assigned to you.';

  @override
  String get weWillSendCode => 'We\'ll send a 6-digit verification code';

  @override
  String get welcome => 'Welcome';

  @override
  String get writeInConsultation => 'Write in a consultation';

  @override
  String get yourMobileNumber => 'Your mobile number';

  @override
  String get firstDoseLabel => 'First dose';

  @override
  String get firstDoseNextRound => 'Next medication round';

  @override
  String get firstDoseNow => 'Start now';

  @override
  String get firstDoseAt => 'Specific time';

  @override
  String get firstDosePickTime => 'Choose the date and time of the first dose';

  @override
  String get firstDoseReviewTitle => 'Review the dose schedule';

  @override
  String firstDoseReviewFirst(String when) {
    return 'First dose: $when';
  }

  @override
  String firstDoseReviewNext(String times) {
    return 'Then: $times';
  }

  @override
  String firstDoseReviewCount(int count) {
    return '$count doses scheduled';
  }

  @override
  String get firstDosePrn =>
      'As needed (PRN): no doses are scheduled. Nurses record each dose when it is given.';

  @override
  String get firstDoseChoose =>
      'The first dose cannot be set automatically: this hospital has no medication rounds for this order. Choose Start now or a specific time.';

  @override
  String get firstDoseRefused =>
      'This first-dose time cannot be used: it is in the past or outside the order\'s dates. Choose another time.';

  @override
  String finalBillConfirmTitle(String patient) {
    return 'Create the final bill for $patient?';
  }

  @override
  String get finalBillConfirmBody =>
      'The final bill brings together the bed days above and the charges already captured for this stay. Once created it can be cancelled only by an Admin or Hospital Manager, with a reason.';

  @override
  String get prnGiveDose => 'Give dose';

  @override
  String get prnAsNeededHint =>
      'As needed (PRN): give when the patient needs it, within the doctor\'s limits.';

  @override
  String prnLimitInterval(String hours) {
    return 'At least $hours h between doses';
  }

  @override
  String prnLimitDaily(int count) {
    return 'At most $count doses in 24 h';
  }

  @override
  String get prnNoLimits => 'No dose limits set by the doctor';

  @override
  String get prnConfirmTitle => 'Give this as-needed dose now?';

  @override
  String get prnNoteLabel => 'Reason or note (optional)';

  @override
  String prnTooSoon(String hours) {
    return 'Not recorded: too soon after the last dose. This order allows one dose every $hours h. Ask the doctor if the patient needs it sooner.';
  }

  @override
  String prnDailyLimitReached(int count) {
    return 'Not recorded: this order allows at most $count doses in 24 hours, and that many have been given. Ask the doctor before giving more.';
  }

  @override
  String get prnIntervalField => 'Minimum hours between doses (optional)';

  @override
  String get prnMaxDosesField => 'Most doses in 24 hours (optional)';

  @override
  String get prnLimitsInvalid =>
      'Enter the dose limits as numbers (hours above 0, doses 1 to 48), or leave them empty.';

  @override
  String get labStepReject => 'Reject result';

  @override
  String get labRejectReason => 'Why is the result wrong?';

  @override
  String get labRejectHelp =>
      'The test goes back to processing and the result is entered again, then verified by someone else. The rejected result is kept.';

  @override
  String get labRejectReasonRequired =>
      'Say why the result is wrong (at least 5 characters).';

  @override
  String get devSignInTitle => 'Development sign-in (temporary)';

  @override
  String get devSignInIntro =>
      'Shared mobile number or email and password for every role. Replaced by OTP sign-in later.';

  @override
  String get devSignInIdentifier => 'Mobile number or email';

  @override
  String get devSignInPassword => 'Demo password';

  @override
  String get devSignInRole => 'Sign in as';

  @override
  String devSignInAs(String role) {
    return 'Sign in as $role';
  }

  @override
  String adminIntro(String hospital) {
    return 'Staff, structure and activity for $hospital.';
  }

  @override
  String get adminSelectHospital => 'Select a hospital to administer.';

  @override
  String get adminSelectHospitalTitle => 'Select a hospital';

  @override
  String get adminSelectHospitalBody => 'Choose a hospital in the header.';

  @override
  String get adminSomeFigures => 'Some figures could not be loaded';

  @override
  String get adminActiveStaff => 'Active staff';

  @override
  String adminInTotal(String count) {
    return '$count in total';
  }

  @override
  String get adminInvitePending => 'Invite pending';

  @override
  String get adminInviteHint => 'Invited, password not set yet';

  @override
  String adminPatientsRegistered(String total) {
    return '$total patients registered';
  }

  @override
  String get adminAreas => 'Administration areas';

  @override
  String get adminAreaSetup => 'Hospital setup';

  @override
  String get adminAreaSetupText => 'New hospital, wards, beds and staff';

  @override
  String get adminAreaUsersText => 'Invite staff and set roles';

  @override
  String get adminAreaRolesText => 'What each role is for';

  @override
  String get adminAreaPermissionsText => 'Module access per role';

  @override
  String get adminAreaDepartmentsText => 'Clinics and their heads';

  @override
  String get adminAreaHospitalsText => 'Hospital details';

  @override
  String get adminAreaDoctorsText => 'Directory and availability';

  @override
  String get adminAreaNursing => 'Nursing';

  @override
  String get adminAreaNursingText => 'Nurses and ward work';

  @override
  String get adminAreaCompounders => 'Compounders';

  @override
  String get adminAreaCompoundersText => 'Compounder workspace';

  @override
  String get adminRecentActivity => 'Recent activity';

  @override
  String get adminFromAudit => 'From the audit trail';

  @override
  String get adminOpenAudit => 'Open audit log';

  @override
  String get adminAuditUnavailable => 'Audit trail not available';

  @override
  String get adminAuditUnavailableBody =>
      'Only hospital administrators can read the audit trail.';

  @override
  String get adminNoActivity => 'No recorded activity yet';

  @override
  String get adminJustNow => 'just now';

  @override
  String adminMinutesAgo(String count) {
    return '$count min ago';
  }

  @override
  String adminHoursAgo(String count) {
    return '$count h ago';
  }

  @override
  String adminUserId(String id) {
    return 'user $id';
  }

  @override
  String get adminDeliveryTitle => 'Message delivery';

  @override
  String get adminDeliveryIntro =>
      'Each attempt to send a notification, with its result.';

  @override
  String get adminNotForRole => 'Not available for your role';

  @override
  String get adminDeliveryFailed => 'Could not load deliveries';

  @override
  String get adminNoDeliveries => 'No messages sent yet';

  @override
  String get adminVoiceTitle => 'Voice call fallback';

  @override
  String get adminVoiceIntro =>
      'Automated calls queued when a text message could not be delivered.';

  @override
  String get adminVoiceFailed => 'Could not load voice calls';

  @override
  String get adminNoVoice => 'No voice calls queued';

  @override
  String get adminRightsTitle => 'Patients\' data requests';

  @override
  String get adminRightsIntro =>
      'Requests and complaints under the DPDP Act, answered by their due date.';

  @override
  String get adminNoRights => 'No open data requests';

  @override
  String get adminRightsFailed => 'Data requests could not be loaded.';

  @override
  String get adminOverdue => 'Overdue';

  @override
  String adminDue(String date) {
    return 'Due $date';
  }

  @override
  String get adminAnswer => 'Answer';

  @override
  String get adminAnswerTitle => 'Answer the request';

  @override
  String get adminOutcome => 'Outcome';

  @override
  String get adminInProgress => 'In progress';

  @override
  String get adminCompleted => 'Completed';

  @override
  String get adminRefused => 'Refused';

  @override
  String get adminAnswerToPatient => 'Answer to the patient';

  @override
  String get adminAnswerHint =>
      'What was done, or why not (for example a record that must be kept by law).';

  @override
  String get adminSave => 'Save';

  @override
  String get adminAnswerRecorded => 'Answer recorded.';

  @override
  String get adminAnswerFailed => 'The answer was not saved.';

  @override
  String adminChannelStatus(String channel, String when) {
    return '$channel · $when';
  }

  @override
  String get usersTotal => 'Total Staff';

  @override
  String get usersActive => 'Active';

  @override
  String get usersInactive => 'Inactive';

  @override
  String get usersAllRoles => 'All roles';

  @override
  String get usersAllStatus => 'All status';

  @override
  String get usersInvite => 'Invite staff';

  @override
  String get usersInviteIntro =>
      'They get a link to set their password, then sign in with the role you choose.';

  @override
  String get usersFullName => 'Full name';

  @override
  String get usersMobile => 'Mobile number';

  @override
  String get usersMobileHint => 'Receives the sign-in code';

  @override
  String get usersEmail => 'Email';

  @override
  String get usersEmailHint =>
      'The invitation is emailed here when email is set up';

  @override
  String get usersRole => 'Role';

  @override
  String get usersSpeciality => 'Speciality';

  @override
  String get usersSpecialityHint =>
      'Shown when booking; the department is used if left empty';

  @override
  String get usersDepartment => 'Department';

  @override
  String get usersDepartmentHint =>
      'Leave empty to work across all departments';

  @override
  String get usersAllDepartments => 'All departments';

  @override
  String get usersSend => 'Send invitation';

  @override
  String get usersPhoneInvalid =>
      'Enter a 10-digit mobile number. The sign-in code is sent to it.';

  @override
  String get usersNameRequired => 'Enter the person\'s full name.';

  @override
  String usersInviteFor(String name) {
    return 'Invitation for $name';
  }

  @override
  String usersInviteUsername(String username) {
    return 'Username $username.';
  }

  @override
  String get usersEmailed => 'The link was emailed to them.';

  @override
  String get usersNotEmailed =>
      'Email is not set up, so send them this link yourself.';

  @override
  String get usersLinkOnce => 'It works once and expires in a few days.';

  @override
  String get usersCopyLink => 'Copy link';

  @override
  String get usersCopied => 'Copied';

  @override
  String usersAlreadyStaff(String name, String role) {
    return '$name already has a staff account and was added to this hospital as $role. They sign in with their existing password.';
  }

  @override
  String get usersManage => 'Manage';

  @override
  String usersRoleChanged(String name, String role) {
    return '$name is now $role.';
  }

  @override
  String usersDeptChanged(String name, String department) {
    return '$name now works in $department.';
  }

  @override
  String usersAllDeptChanged(String name) {
    return '$name now works across all departments.';
  }

  @override
  String get usersRemoveAccess => 'Remove access';

  @override
  String get usersRestoreAccess => 'Restore access';

  @override
  String usersRemoveConfirm(String name) {
    return 'Remove $name\'s access to this hospital?';
  }

  @override
  String usersRestored(String name) {
    return '$name can sign in to this hospital again.';
  }

  @override
  String usersRemoved(String name) {
    return '$name\'s access was removed.';
  }

  @override
  String get usersNewLink => 'New link';

  @override
  String usersNewLinkNotice(String name) {
    return 'New invitation link for $name is below.';
  }

  @override
  String get usersNotSaved => 'The change was not saved.';

  @override
  String get usersInviteFailed => 'The invitation was not sent.';

  @override
  String get usersInvitePendingTotal => 'Invite Pending';

  @override
  String get roleDescAdmin =>
      'Full administration of this hospital, including staff and settings';

  @override
  String get roleDescHospitalManager =>
      'Hospital operations, staff (except Admins), billing and reports';

  @override
  String get roleDescDoctor =>
      'Consultations, diagnoses, prescriptions, orders, AI notes, discharge summaries';

  @override
  String get roleDescNurse =>
      'Vitals, nursing notes and assessments, MAR, sample collection, IPD and ER care';

  @override
  String get roleDescReceptionist =>
      'Patient registration, appointments, queue and OPD billing';

  @override
  String get roleDescPharmacist =>
      'Medicines, stock, dispensing and pharmacy sales';

  @override
  String get roleDescCompounder =>
      'Medicine preparation and dispensing support';

  @override
  String get roleDescLabStaff =>
      'Sample handling, result entry, verification and release';

  @override
  String get roleDescRadiologyStaff =>
      'Imaging schedule, studies performed and images attached';

  @override
  String get roleDescBillingStaff =>
      'Invoices, payments, refunds and insurance claims';

  @override
  String get roleDescInventoryStaff =>
      'Suppliers, purchase orders, goods receipt and stock';

  @override
  String get roleDescBloodBankStaff => 'Blood inventory, requests and issue';

  @override
  String get permDescAdmin =>
      'Full system access to all modules and administration';

  @override
  String get permDescDoctor =>
      'Access to patients, consultations, appointments, lab results and prescriptions';

  @override
  String get permDescNurse =>
      'Manage patient vitals, queue triage, and view appointments';

  @override
  String get permDescCompounder =>
      'Dispense medicines, manage stock and pharmacy orders';

  @override
  String get permDescReceptionist =>
      'Patient registration, token generation, appointments, and billing';

  @override
  String get permDescPharmacist =>
      'Manage pharmacy inventory, sales, and dispensing';

  @override
  String get permDescLabStaff => 'Manage laboratory tests and results';

  @override
  String get permDescRadiologyStaff =>
      'Schedule and perform imaging studies and attach images';

  @override
  String get permDescBloodBankStaff =>
      'Manage blood inventory, requests, and transactions';

  @override
  String get permDescBillingStaff =>
      'Manage invoices, payments, and insurance claims';

  @override
  String get permDescInventoryStaff => 'Manage procurement and stock';

  @override
  String get permDescHospitalManager =>
      'Hospital-level administration and oversight';

  @override
  String get roleRadiologyStaff => 'Radiology Staff';

  @override
  String get rolesIntro =>
      'The server enforces these roles for each hospital membership. Assign roles to people on the Users page.';

  @override
  String rolesActive(String count) {
    return '$count active';
  }

  @override
  String get rolesCountsFailed => 'Staff counts unavailable.';

  @override
  String get rolesMatrix => 'Access Matrix';

  @override
  String get rolesMatrixHint =>
      'R = read, RW = read and write. Patients see only their own released records.';

  @override
  String get rolesModule => 'Module';

  @override
  String get permIntro =>
      'What each role can see and do in this hospital system.';

  @override
  String get permBuiltInTitle => 'Roles are built in';

  @override
  String get permBuiltInAdmin =>
      'These rules are part of the application, and the server checks every request against them. At this hospital you can make a module view only or turn it off for a role; you cannot give a role more than it has. To change what one person can do, give them a different role under Users.';

  @override
  String get permBuiltInReadOnly =>
      'These rules are part of the application, and the server checks every request against them. They cannot be edited here. To change what a person can do, give them a different role for that hospital under Users.';

  @override
  String get permAtHospital => 'At this hospital';

  @override
  String get permBuiltIn => 'Built-in';

  @override
  String get permViewOnly => 'View only';

  @override
  String get permNoAccess => 'No access';

  @override
  String get permAllowed => 'Allowed';

  @override
  String get permNotAllowed => 'Not allowed';

  @override
  String get permAdminFull =>
      'Admin has full access to every module of their hospital.';

  @override
  String permNotListed(String name) {
    return 'Modules not listed are not available to $name.';
  }

  @override
  String permSaved(String role, String module) {
    return 'Saved for $role: $module.';
  }

  @override
  String get permSaveFailed => 'Could not save the restriction.';

  @override
  String deptIntroHospital(String hospital) {
    return 'Departments and clinics of $hospital.';
  }

  @override
  String get deptAdd => 'Add department';

  @override
  String get deptAddTitle => 'Add Department';

  @override
  String get deptEditTitle => 'Edit Department';

  @override
  String get deptUpdate => 'Update Department';

  @override
  String get deptEdit => 'Edit';

  @override
  String get deptName => 'Department Name';

  @override
  String get deptCode => 'Code';

  @override
  String get deptHeadOf => 'Head of Department';

  @override
  String get deptNotAssigned => 'Not assigned';

  @override
  String get deptDescriptionField => 'Description';

  @override
  String get deptStatus => 'Status';

  @override
  String get deptTotal => 'Total Departments';

  @override
  String get deptDoctorsAssigned => 'Doctors Assigned';

  @override
  String get deptSearch => 'Search by name, code or head';

  @override
  String get deptAllStatus => 'All Status';

  @override
  String get deptNameRequired => 'Please enter department name';

  @override
  String get deptSaveFailed => 'Department was not saved.';

  @override
  String get deptStatusFailed => 'Status was not changed.';

  @override
  String get deptNoneYet => 'No departments yet.';

  @override
  String get hospListAdd => 'Add hospital';

  @override
  String get hospAddTitle => 'Add Hospital';

  @override
  String get hospEditTitle => 'Edit Hospital';

  @override
  String get hospUpdate => 'Update Hospital';

  @override
  String get hospFormIntro => 'Enter hospital information';

  @override
  String get hospTotal => 'Total Hospitals';

  @override
  String get hospActiveTotal => 'Active Hospitals';

  @override
  String get hospGovernment => 'Government';

  @override
  String get hospPrivate => 'Private';

  @override
  String get hospSearch => 'Search hospital...';

  @override
  String get hospAllTypes => 'All Types';

  @override
  String get hospNoneFound => 'No hospitals found';

  @override
  String get hospDelete => 'Delete';

  @override
  String get hospDeleteConfirm =>
      'Are you sure you want to delete this hospital?';

  @override
  String get hospNameLabel => 'Hospital Name';

  @override
  String get hospCodeLabel => 'Hospital Code';

  @override
  String get hospCodeHint => 'Example: CHB001';

  @override
  String get hospUhidPrefix => 'UHID prefix';

  @override
  String hospUhidHint(String example) {
    return 'Letters and digits. New patients get UHIDs like $example. Blank uses the hospital code.';
  }

  @override
  String get hospGrievanceTitle => 'Grievance officer (data protection)';

  @override
  String get hospGrievanceName => 'Grievance officer name';

  @override
  String get hospGrievanceEmail => 'Grievance officer email';

  @override
  String get hospGrievancePhone => 'Grievance officer phone';

  @override
  String get hospAddressLabel => 'Address';

  @override
  String get hospContactNumber => 'Contact Number';

  @override
  String get hospEmailLabel => 'Email';

  @override
  String get hospTypeLabel => 'Hospital Type';

  @override
  String get hospNameRequired => 'Please enter hospital name';

  @override
  String get hospCodeRequired => 'Please enter hospital code';

  @override
  String get hospPhoneInvalid => 'Please enter valid 10 digit phone number';

  @override
  String get hospSaveFailed => 'Could not save the hospital.';

  @override
  String get hospDeleteFailed => 'Could not delete the hospital.';

  @override
  String get hospStatusFailed => 'Could not change the hospital status.';

  @override
  String hospCounts(String departments, String doctors, String nurses) {
    return '$departments departments · $doctors doctors · $nurses nurses';
  }

  @override
  String dutyIntro(String hospital) {
    return 'Ward and shift duty of $hospital. A nurse sees the patients of their own duty.';
  }

  @override
  String dutyUnlinked(String names) {
    return 'Not linked to a staff login, so they see no ward patients yet: $names. Set each nurse\'s email to their login email on the Nursing page.';
  }

  @override
  String get dutyAssignTitle => 'Assign duty';

  @override
  String get dutyAssignIntro =>
      'One nurse, one ward, one shift of the chosen day.';

  @override
  String get dutyDate => 'Date';

  @override
  String get dutyNurse => 'Nurse';

  @override
  String get dutyWard => 'Ward';

  @override
  String get dutyShift => 'Shift';

  @override
  String get dutyMorning => 'Morning';

  @override
  String get dutyEvening => 'Evening';

  @override
  String get dutyNight => 'Night';

  @override
  String get dutyAssign => 'Assign';

  @override
  String dutyOn(String day) {
    return 'Duty on $day';
  }

  @override
  String get dutyNone => 'No duty assigned for this day.';

  @override
  String get dutyOnDuty => 'On duty';

  @override
  String get dutyCancelled => 'Cancelled';

  @override
  String get dutyCancel => 'Cancel';

  @override
  String get dutyRestore => 'Restore';

  @override
  String get dutyAssigned => 'Duty assigned.';

  @override
  String get dutyLoadFailed => 'Could not load the duty roster.';

  @override
  String get dutyAssignFailed => 'Could not assign the duty.';

  @override
  String get dutyChangeFailed => 'Could not change the duty.';

  @override
  String get dutyNoWards => 'No wards yet. Add wards under Hospital setup.';

  @override
  String auditIntroHospital(String hospital) {
    return 'Every recorded change at $hospital, newest first. Read only.';
  }

  @override
  String get auditIntro => 'Every recorded change, newest first. Read only.';

  @override
  String get auditAction => 'Action';

  @override
  String get auditRecordType => 'Record type';

  @override
  String get auditUser => 'User';

  @override
  String get auditFrom => 'From';

  @override
  String get auditTo => 'To';

  @override
  String get auditActionHint => 'e.g. delete';

  @override
  String get auditModelHint => 'e.g. Patient';

  @override
  String get auditUserHint => 'username';

  @override
  String get auditClear => 'Clear';

  @override
  String get auditRemoved => 'Removed records';

  @override
  String get auditApply => 'Apply filters';

  @override
  String get auditNoMatch => 'No matching activity';

  @override
  String get auditForbidden =>
      'Only this hospital\'s administrators can read the audit trail.';

  @override
  String get auditSystem => 'system';

  @override
  String get auditReason => 'Reason';

  @override
  String get auditValuesBefore => 'Values before';

  @override
  String auditPageOf(String page, String pages, String count) {
    return 'Page $page of $pages · $count records';
  }

  @override
  String get auditNext => 'Next';

  @override
  String get auditPrevious => 'Previous';

  @override
  String get auditAnyDate => 'Any date';

  @override
  String auditIp(String ip) {
    return 'IP $ip';
  }

  @override
  String get secTitle => 'Security settings';

  @override
  String get secIntro =>
      'Sessions, sign-ins, permissions and alerts for this hospital. Read only.';

  @override
  String secAlertCount(String count) {
    return '$count security alert(s)';
  }

  @override
  String get secNoAlerts => 'No security alerts';

  @override
  String get secVerifiedRequired =>
      'Doctors sign only after their registration is verified.';

  @override
  String secUnverified(String count) {
    return '$count doctor(s) not yet verified; verification is not required yet.';
  }

  @override
  String get secAlerts => 'Security alerts';

  @override
  String get secAlertsEmpty => 'Nothing needs attention.';

  @override
  String get secSessions => 'Active sessions';

  @override
  String get secSessionsEmpty => 'No staff member is signed in.';

  @override
  String get secSignIns => 'Sign-in history (30 days)';

  @override
  String get secSignInsEmpty => 'No sign-ins recorded.';

  @override
  String get secStaff => 'Staff permissions';

  @override
  String get secStaffEmpty => 'No staff.';

  @override
  String secSignedInLast(String signedIn, String lastUsed) {
    return 'Signed in $signedIn · last used $lastUsed';
  }

  @override
  String get secServer => 'Server configuration (platform staff)';

  @override
  String secWeak(String weak) {
    return '$weak setting(s) are not suitable for production';
  }

  @override
  String get secAllGood =>
      'All checked settings are at their recommended values';

  @override
  String get secRecommended => 'Recommended';

  @override
  String get secNotProduction => 'Not for production';

  @override
  String get secInformation => 'Information';

  @override
  String get secOn => 'On';

  @override
  String get secOff => 'Off';

  @override
  String get secForbidden =>
      'Only this hospital\'s Admin can see its security overview.';

  @override
  String get secUnavailable => 'Security settings not available';

  @override
  String get setupTitle => 'Hospital setup';

  @override
  String get setupIntro =>
      'Add a hospital, its departments, wards and beds, and invite its staff with their roles.';

  @override
  String get setupStepHospital => 'Hospital';

  @override
  String get setupStepDepartments => 'Departments';

  @override
  String get setupStepWards => 'Wards & beds';

  @override
  String get setupStepStaff => 'Staff';

  @override
  String setupStepLabel(String number, String title) {
    return '$number. $title';
  }

  @override
  String setupSettingUp(String hospital) {
    return 'Setting up $hospital. Continue to add its departments, wards and staff.';
  }

  @override
  String get setupAddNew => 'Add a new hospital instead';

  @override
  String get setupOnlyAdmin => 'Only an Admin can add a hospital';

  @override
  String get setupOnlyAdminBody =>
      'Ask your platform administrator for an Admin account, or for a hospital to be added for you.';

  @override
  String get setupBecomeAdmin => 'You become the Admin of the new hospital.';

  @override
  String get setupHospitalName => 'Hospital name';

  @override
  String get setupRegCode => 'Registration code';

  @override
  String get setupRegCodeHint => 'Short code shown in lists, e.g. CCH01';

  @override
  String get setupType => 'Type';

  @override
  String get setupTrust => 'Trust';

  @override
  String get setupPhone => 'Phone';

  @override
  String get setupCity => 'City';

  @override
  String get setupState => 'State';

  @override
  String get setupPhoneInvalid =>
      'Enter a 10-digit phone number, or leave it empty.';

  @override
  String get setupCreateHospital => 'Create hospital';

  @override
  String get setupCreateFailed => 'The hospital was not created.';

  @override
  String get setupDeptName => 'Department name';

  @override
  String get setupDeptHint => 'e.g. General Medicine';

  @override
  String get setupAdd => 'Add';

  @override
  String get setupDeptFailed => 'The department was not added.';

  @override
  String get setupNoDepts => 'No departments yet.';

  @override
  String get setupNoWards => 'No wards yet.';

  @override
  String setupWardCreated(String name, String rooms, String beds) {
    return '$name was created with $rooms rooms and $beds beds.';
  }

  @override
  String get setupWardName => 'Ward name';

  @override
  String get setupWardHint => 'e.g. General Ward A';

  @override
  String get setupWardType => 'Ward type';

  @override
  String get setupRoomsBeds => 'Rooms and beds';

  @override
  String setupRoom(String number) {
    return 'Room $number';
  }

  @override
  String get setupBeds => 'Beds';

  @override
  String get setupAddRoom => 'Add room';

  @override
  String setupRemoveRoom(String number) {
    return 'Remove room $number';
  }

  @override
  String get setupRoomRequired => 'Give every room a number or name.';

  @override
  String setupCreateWard(String count) {
    return 'Create ward with $count beds';
  }

  @override
  String get setupWardFailed => 'The ward was not saved.';

  @override
  String get setupBedsLater =>
      'Beds can be renamed or put under maintenance later on the IPD page.';

  @override
  String get setupInvitedOne =>
      '1 person was invited. Manage everyone\'s roles on the Users page.';

  @override
  String setupInvitedMany(String count) {
    return '$count people were invited. Manage everyone\'s roles on the Users page.';
  }

  @override
  String get setupBack => 'Back';

  @override
  String get setupNext => 'Next';

  @override
  String get setupFinish => 'Finish';

  @override
  String setupSwitchFailed(String hospital) {
    return 'The app could not switch to $hospital.';
  }

  @override
  String setupSwitchFailedBody(String hospital) {
    return 'Departments, wards and invitations on these steps are still saved to $hospital. Try again to finish switching.';
  }

  @override
  String setupNotMember(String hospital) {
    return 'You are not a member of $hospital';
  }

  @override
  String get setupNotMemberBody =>
      'Its departments, wards and staff are added by its Admin. Ask your platform administrator to add you to it.';

  @override
  String get bgTitle => 'Emergency access';

  @override
  String get bgIntro =>
      'Break-glass access to patients outside a clinician\'s care, with the reason and review.';

  @override
  String get bgSelectHospital => 'Select a hospital';

  @override
  String get bgNotForRoleBody =>
      'Doctors and Nurses open emergency access; Admins and Hospital Managers review it.';

  @override
  String get bgOpenTitle => 'Open emergency access';

  @override
  String get bgOpenIntro =>
      'For a patient outside your care who needs you now. Access is time-limited, every record you open is logged, and an administrator reviews it.';

  @override
  String get bgPatientNumber => 'Patient number';

  @override
  String get bgReason => 'Reason';

  @override
  String bgReasonHint(String count) {
    return 'At least $count characters.';
  }

  @override
  String get bgPatientInvalid => 'Enter the patient number, for example P012.';

  @override
  String bgReasonShort(String count) {
    return 'Describe the emergency in at least $count characters.';
  }

  @override
  String get bgOpen => 'Open access';

  @override
  String get bgYours => 'Your emergency access';

  @override
  String bgGrantsAt(String hospital) {
    return 'Grants at $hospital';
  }

  @override
  String get bgAwaiting => 'Awaiting review';

  @override
  String get bgAll => 'All';

  @override
  String get bgNothingAwaiting => 'Nothing awaiting review';

  @override
  String get bgNone => 'No emergency access yet';

  @override
  String get bgActive => 'Active';

  @override
  String get bgEnded => 'Ended';

  @override
  String get bgExpired => 'Expired';

  @override
  String bgUntil(String opened, String until) {
    return '$opened until $until';
  }

  @override
  String get bgEndNow => 'End now';

  @override
  String get bgReview => 'Review';

  @override
  String get bgReviewTitle => 'Review emergency access';

  @override
  String get bgReviewNote => 'Review note (what you checked)';

  @override
  String get bgSignOff => 'Sign off';

  @override
  String bgReviewedBy(String name) {
    return 'Reviewed by $name';
  }

  @override
  String get queueRequeue => 'Back to queue';

  @override
  String get queueMissedGroup => 'Skipped or no-show';

  @override
  String get queueSearchHint => 'Patient, doctor or token';

  @override
  String get queueAllDepartments => 'All Departments';

  @override
  String get queueTileWaiting => 'Waiting';

  @override
  String get queueTileCalled => 'Called';

  @override
  String get queueTileInConsultation => 'In consultation';

  @override
  String get queueTileCompleted => 'Completed';

  @override
  String get queueNoMatch => 'No tokens match these filters';

  @override
  String deskQueueIntro(String hospital) {
    return 'Tokens and consultation flow at $hospital.';
  }

  @override
  String get queueCallNext => 'Call next patient';

  @override
  String get queueIssueToken => 'Issue token';

  @override
  String queueIssueTokenCount(String count) {
    return 'Issue token ($count)';
  }

  @override
  String get queueIssueTitle => 'Check in a booked appointment';

  @override
  String get queueIssueIntro =>
      'Choose the patient at the desk. Each appointment gets one token.';

  @override
  String queueIssueFor(String patient) {
    return 'Issue token for $patient';
  }

  @override
  String get queueNoBooked => 'No booked appointment is waiting for a token.';

  @override
  String queueTokenIssued(String tokenNumber, String patient) {
    return 'Token #$tokenNumber generated for $patient.';
  }

  @override
  String queueCalledNext(String token) {
    return 'Called token #$token. Start the consultation when the patient comes in.';
  }

  @override
  String get queueBookedFailed =>
      'Booked appointments could not be loaded, so tokens cannot be issued now.';

  @override
  String get queueNobodyToCall => 'No patient is waiting in the queue.';

  @override
  String get apptNew => 'New appointment';

  @override
  String apptIntro(String hospital) {
    return 'Bookings at $hospital.';
  }

  @override
  String get apptSearchHint => 'Patient, phone or appointment ID';

  @override
  String get apptAllDoctors => 'All Doctors';

  @override
  String get apptAllDates => 'All dates';

  @override
  String apptStatusCount(String status, String count) {
    return '$status ($count)';
  }

  @override
  String get apptNoMatch => 'No appointments match these filters';

  @override
  String get apptNoMatchHint => 'Change the status, doctor or date filter.';

  @override
  String apptShowing(String shown, String total) {
    return 'Showing $shown of $total appointments';
  }

  @override
  String apptEditTitle(String appointmentId) {
    return 'Edit appointment $appointmentId';
  }

  @override
  String get apptSaveChanges => 'Save changes';

  @override
  String get apptBook => 'Book appointment';

  @override
  String get apptNotSaved => 'Not saved';

  @override
  String get apptNoDoctors => 'No doctors registered';

  @override
  String get apptNoDoctorsHint =>
      'Add a doctor for this hospital before booking.';

  @override
  String get apptDoctorsFailed =>
      'The hospital\'s doctors could not be loaded. Close this form and try again.';

  @override
  String get apptPatientHint =>
      'Start typing to pick an existing patient; a new record is created only if none matches.';

  @override
  String get apptPatientName => 'Patient name';

  @override
  String get apptTenDigits => '10 digits';

  @override
  String get apptVillage => 'Village / locality';

  @override
  String get apptVisitSection => 'Visit';

  @override
  String get apptTimeHint => 'HH:MM, 24-hour';

  @override
  String get apptPickTime => 'Choose a time';

  @override
  String get apptDetails => 'Appointment details';

  @override
  String get apptDelete => 'Delete';

  @override
  String get apptCancel => 'Cancel appointment';

  @override
  String get apptEdit => 'Edit';

  @override
  String get apptMobile => 'Mobile';

  @override
  String get apptDeleteTitle => 'Delete appointment?';

  @override
  String get apptCancelTitle => 'Cancel appointment?';

  @override
  String get apptKeep => 'Keep';

  @override
  String apptDeleteMessage(String patient, String date, String time) {
    return 'This permanently removes the appointment for $patient on $date at $time. It cannot be undone.';
  }

  @override
  String apptCancelMessage(String patient, String date, String time) {
    return 'This cancels the appointment for $patient on $date at $time.';
  }

  @override
  String get apptBooked => 'Appointment booked.';

  @override
  String get apptUpdated => 'Appointment updated.';

  @override
  String get apptDeleted => 'Appointment deleted.';

  @override
  String get apptCancelled => 'Appointment cancelled.';

  @override
  String apptNotDeleted(String reason) {
    return 'Not deleted: $reason';
  }

  @override
  String apptNotCancelled(String reason) {
    return 'Not cancelled: $reason';
  }

  @override
  String get apptContactInvalid =>
      'Please enter a valid 10 digit contact number.';

  @override
  String get apptFillRequired => 'Fill in every field marked *.';

  @override
  String get apptTimeInvalid => 'Enter the time as HH:MM (24-hour).';

  @override
  String get apptPastDate => 'A new booking cannot be on a past date.';

  @override
  String get ptListTitle => 'Patients at this hospital';

  @override
  String ptPageOf(String page, String pages, String count) {
    return 'Page $page of $pages · $count patients';
  }

  @override
  String get ptNoneYet => 'No patients registered yet';

  @override
  String get ptNoneYetHint =>
      'Registered patients for this hospital will appear here.';

  @override
  String get ptClearSearch => 'Clear search';

  @override
  String get ptDetails => 'Patient details';

  @override
  String get ptEditTitle => 'Edit patient';

  @override
  String get ptEdit => 'Edit';

  @override
  String get ptRemove => 'Remove';

  @override
  String get ptUpdated => 'Patient updated successfully.';

  @override
  String get ptNotIssued => 'Not issued';

  @override
  String get ptMaritalStatus => 'Marital status';

  @override
  String get ptIdLabel => 'ID';

  @override
  String ptIdEnding(String type, String last4) {
    return '$type ending $last4';
  }

  @override
  String get ptPayer => 'Payer';

  @override
  String get ptRemoveTitle => 'Remove patient?';

  @override
  String ptRemoveMessage(String patient, String uhid) {
    return 'Deleting $patient ($uhid) removes them from patient lists and search. Use it only for a registration made in error.';
  }

  @override
  String get ptRemoveKept =>
      'The record is hidden, not erased. Your name, the time and the reason are kept.';

  @override
  String get ptRemoveReason => 'Why was this entered in error?';

  @override
  String get ptRemoveReasonHint => 'e.g. Recorded for the wrong patient';

  @override
  String get ptRemoveTypeName => 'Type the patient\'s name to confirm';

  @override
  String get ptRemoved =>
      'Patient removed. The record is kept with your name and the reason.';

  @override
  String ptNotRemoved(String reason) {
    return 'Not removed: $reason';
  }

  @override
  String ptNotSaved(String reason) {
    return 'Not saved: $reason';
  }

  @override
  String get ptNameHint => 'As on ID document';

  @override
  String get ptPhoneHint =>
      '10-digit number; used for appointment and token updates.';

  @override
  String get ptConditionHint => 'e.g. fever for 3 days';

  @override
  String get ptEmergencySection => 'Emergency contact (optional)';

  @override
  String get ptRelation => 'Relation';

  @override
  String get ptRelationHint => 'e.g. spouse';

  @override
  String get ptPhone => 'Phone';

  @override
  String get ptMoreDetails => 'More details (optional)';

  @override
  String get ptNotRecorded => 'Not recorded';

  @override
  String get ptAddressHint => 'House, street, locality';

  @override
  String get ptCityVillage => 'City / village';

  @override
  String get ptDistrict => 'District';

  @override
  String get ptState => 'State';

  @override
  String get ptPincode => 'PIN code';

  @override
  String get ptIdType => 'ID type';

  @override
  String get ptIdLast4 => 'Last 4 of ID';

  @override
  String get ptIdLast4Hint =>
      'Only the last 4 characters are kept, never the full number.';

  @override
  String get ptWhoPays => 'Who pays';

  @override
  String get ptPayerName => 'Insurer / scheme / company';

  @override
  String get ptPolicy => 'Policy / card number';

  @override
  String get ptErrName => 'Patient name is required.';

  @override
  String get ptErrAge => 'Enter an age between 0 and 130.';

  @override
  String get ptErrGender => 'Please select a gender.';

  @override
  String get ptErrPhone => 'Phone number must have at least 10 digits.';

  @override
  String get ptErrEmergencyPhone =>
      'Add a phone number for the emergency contact.';

  @override
  String get ptErrPincode => 'A PIN code has 6 digits.';

  @override
  String get ptErrIdLast4 => 'Enter only the last 4 characters.';

  @override
  String get ptErrIdType => 'Choose the type of ID.';

  @override
  String get ptErrPayerName => 'Name the insurer, scheme or company.';

  @override
  String drIntro(String hospital) {
    return 'Doctors, specialities and availability at $hospital.';
  }

  @override
  String get drWritePrescription => 'Write prescription';

  @override
  String get drAdd => 'Add doctor';

  @override
  String get drSearchHint => 'Name, speciality or ID';

  @override
  String drAllCount(String count) {
    return 'All ($count)';
  }

  @override
  String drAvailableCount(String count) {
    return 'Available ($count)';
  }

  @override
  String drOnLeaveCount(String count) {
    return 'On leave ($count)';
  }

  @override
  String get drNoneYet => 'No doctors yet';

  @override
  String get drNoneYetHint => 'Add the doctors who practise at this hospital.';

  @override
  String get drNoMatch => 'No doctors match';

  @override
  String get drNoMatchHint => 'Try a different name, speciality or filter.';

  @override
  String get drSpecialityNotSet => 'Speciality not set';

  @override
  String get drHoursNotSet => 'Hours not set';

  @override
  String get drDetails => 'Doctor details';

  @override
  String get drId => 'Doctor ID';

  @override
  String get drExperience => 'Experience';

  @override
  String get drExperienceHint => 'e.g. 8 years';

  @override
  String get drOpdHours => 'OPD hours';

  @override
  String get drOpdHoursHint => 'e.g. Mon–Sat, 10:00–14:00';

  @override
  String get drDeleteTitle => 'Delete doctor?';

  @override
  String get drDeleteConfirm => 'Delete doctor';

  @override
  String drDeleteMessage(String name) {
    return 'Deleting $name also permanently deletes all of their appointments and schedules. This cannot be undone. To stop new bookings while keeping history, edit the doctor and set the status to On Leave instead.';
  }

  @override
  String get drAdded => 'Doctor added.';

  @override
  String get drUpdated => 'Doctor updated.';

  @override
  String get drDeleted => 'Doctor deleted.';

  @override
  String drNotDeleted(String reason) {
    return 'Not deleted: $reason';
  }

  @override
  String drEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String drAt(String hospital) {
    return 'At $hospital';
  }

  @override
  String get drNameHint => 'Dr. …';

  @override
  String get drSpeciality => 'Speciality';

  @override
  String get drRegistration => 'Registration number';

  @override
  String get drRegistrationHint =>
      'Medical council registration; printed in the Schedule H1 register';

  @override
  String get drLoginEmail => 'Login email';

  @override
  String get drLoginLinked => 'Linked to this doctor\'s staff login.';

  @override
  String get drLoginHint =>
      'The doctor\'s staff login email. Links the login so the doctor sees their own patients.';

  @override
  String get drStatusAvailable => 'Available';

  @override
  String get drStatusOnLeave => 'On Leave';

  @override
  String get docTitle => 'Certificates & referrals';

  @override
  String docListHint(String patient) {
    return 'All of $patient\'s, newest first';
  }

  @override
  String get docNoneYet => 'None yet';

  @override
  String get docNoneYetHint => 'Issued certificates and referrals appear here.';

  @override
  String get docCertTitle => 'Issue medical certificate';

  @override
  String docCertIntro(String patient) {
    return 'For $patient. Signed by you; cannot be edited later.';
  }

  @override
  String get docType => 'Type';

  @override
  String get docKindSickLeave => 'Sick leave';

  @override
  String get docKindFitness => 'Fitness';

  @override
  String get docKindOther => 'Other';

  @override
  String get docDiagnosis => 'Diagnosis';

  @override
  String get docFrom => 'From';

  @override
  String get docTo => 'To';

  @override
  String get docNotSet => 'Not set';

  @override
  String get docRemarks => 'Remarks';

  @override
  String get docIssue => 'Issue certificate';

  @override
  String get docEndRequired => 'A sick-leave certificate needs an end date.';

  @override
  String get docEndBeforeStart =>
      'The end date cannot be before the start date.';

  @override
  String get docIssued => 'Certificate issued.';

  @override
  String docCertificateRow(String kind) {
    return 'Certificate: $kind';
  }

  @override
  String get docReferTitle => 'Refer patient';

  @override
  String get docReferIntro =>
      'To a colleague here, or to an outside doctor or facility.';

  @override
  String get docReferTo => 'Refer to';

  @override
  String get docInternal => 'A doctor at this hospital';

  @override
  String get docExternal => 'Outside doctor or facility';

  @override
  String get docChooseDoctor => 'Choose a doctor';

  @override
  String get docFacility => 'Doctor or facility';

  @override
  String get docSpecialty => 'Specialty';

  @override
  String get docUrgency => 'Urgency';

  @override
  String get docUrgencyRoutine => 'Routine';

  @override
  String get docUrgencyUrgent => 'Urgent';

  @override
  String get docUrgencyEmergency => 'Emergency';

  @override
  String get docReason => 'Reason';

  @override
  String get docSend => 'Send referral';

  @override
  String get docSent => 'Referral sent.';

  @override
  String docReferralRow(String to) {
    return 'Referral to $to';
  }

  @override
  String get docStatusPending => 'Pending';

  @override
  String get docStatusAccepted => 'Accepted';

  @override
  String get docStatusDeclined => 'Declined';

  @override
  String get docStatusCompleted => 'Completed';

  @override
  String docStatusMarked(String status) {
    return 'Referral marked $status.';
  }

  @override
  String docStatusOf(String id) {
    return 'Status of referral $id';
  }

  @override
  String get vacTitle => 'Vaccination history';

  @override
  String vacListHint(String patient) {
    return 'All of $patient\'s doses, newest first';
  }

  @override
  String get vacNone => 'No vaccinations recorded yet';

  @override
  String get vacRecordTitle => 'Record vaccination';

  @override
  String get vacCorrectTitle => 'Correct dose';

  @override
  String vacFor(String patient) {
    return 'For $patient.';
  }

  @override
  String get vacCorrectIntro => 'Corrections are kept in the audit log.';

  @override
  String get vacVaccine => 'Vaccine';

  @override
  String get vacVaccineHint => 'e.g. Hepatitis B';

  @override
  String get vacDoseNo => 'Dose no.';

  @override
  String get vacGivenOn => 'Given on';

  @override
  String get vacRoute => 'Route';

  @override
  String get vacSite => 'Site';

  @override
  String get vacSiteHint => 'e.g. Left deltoid';

  @override
  String get vacBatch => 'Batch no.';

  @override
  String get vacManufacturer => 'Manufacturer';

  @override
  String get vacNextDue => 'Next dose due';

  @override
  String get vacNotes => 'Notes';

  @override
  String get vacClear => 'Clear';

  @override
  String get vacSaveCorrection => 'Save correction';

  @override
  String get vacRecordDose => 'Record dose';

  @override
  String get vacCorrect => 'Correct';

  @override
  String vacDoseLine(String number, String date) {
    return 'Dose $number · $date';
  }

  @override
  String vacBatchLine(String batch) {
    return 'Batch $batch';
  }

  @override
  String vacNextLine(String date) {
    return 'Next due $date';
  }

  @override
  String get vacRouteIM => 'Intramuscular';

  @override
  String get vacRouteSC => 'Subcutaneous';

  @override
  String get vacRouteID => 'Intradermal';

  @override
  String get vacRouteOral => 'Oral';

  @override
  String get vacRouteNasal => 'Intranasal';

  @override
  String get vacNameRequired => 'Name the vaccine.';

  @override
  String get vacDoseInvalid => 'The dose number is at least 1.';

  @override
  String get vacNextAfter => 'The next dose must be due after this one.';

  @override
  String get vacRecorded => 'Dose recorded.';

  @override
  String get vacCorrected => 'Dose corrected.';

  @override
  String get vacDue => 'Due';

  @override
  String get vacOverdue => 'Overdue';

  @override
  String get soTitle => 'Service orders';

  @override
  String get soNone => 'No service orders for this visit';

  @override
  String get soAddTitle => 'Add service order';

  @override
  String get soEditTitle => 'Edit service order';

  @override
  String get soService => 'Service';

  @override
  String get soServiceHint => 'e.g. CBC blood test';

  @override
  String get soQuantity => 'Quantity';

  @override
  String get soRemarks => 'Remarks';

  @override
  String get soAdd => 'Add order';

  @override
  String soQtyLine(String quantity) {
    return 'Qty $quantity';
  }

  @override
  String get soNameRequired => 'Service name is required.';

  @override
  String get soQuantityInvalid => 'Quantity must be at least 1.';

  @override
  String get soAdded => 'Service order added.';

  @override
  String get soUpdated => 'Service order updated.';

  @override
  String get soDeleted => 'Service order deleted.';

  @override
  String get soRemoveTitle => 'Remove this service order?';

  @override
  String get soRemoveMessage =>
      'This removes the record from the patient\'s visit.';

  @override
  String get soStatusPending => 'Pending';

  @override
  String get soStatusCompleted => 'Completed';

  @override
  String get soStatusCancelled => 'Cancelled';

  @override
  String get aiAcceptSection => 'Accept';

  @override
  String get aiRejectSection => 'Reject';

  @override
  String get aiSectionAccepted => 'Accepted';

  @override
  String get aiSectionRejected => 'Rejected';

  @override
  String get aiSectionEdited => 'Edited by Doctor';

  @override
  String get aiReviewHistory => 'Review History';

  @override
  String get aiNoReviews => 'No review actions recorded yet.';

  @override
  String aiReviewLine(String section, String doctor) {
    return '$section · by $doctor';
  }

  @override
  String aiReviewAiValue(String value) {
    return 'AI value: $value';
  }

  @override
  String aiReviewDoctorValue(String value) {
    return 'Doctor value: $value';
  }

  @override
  String get aiReviewRecorded => 'Review recorded';

  @override
  String get wardAssessTitle => 'Patient Assessment';

  @override
  String get wardAssessHint => 'Nursing assessments';

  @override
  String get wardAssessNew => 'New assessment';

  @override
  String get wardAssessNewTitle => 'New Patient Assessment';

  @override
  String get wardAssessField => 'Assessment and plan of care';

  @override
  String get wardAssessRequired => 'Enter the assessment.';

  @override
  String get wardAssessNone => 'No shift assessments yet';

  @override
  String get wardAssessSaved => 'Assessment saved.';

  @override
  String wardAssessNotSaved(String reason) {
    return 'Assessment was not saved: $reason';
  }

  @override
  String get wardStartDischarge => 'Start Discharge';

  @override
  String wardStartDischargeAsk(String patient) {
    return 'Start discharge process for $patient?';
  }

  @override
  String get wardDischargeStarted => 'Discharge started.';

  @override
  String wardDischargeNotStarted(String reason) {
    return 'Discharge was not started: $reason';
  }

  @override
  String rosterNursesIntro(String hospital) {
    return 'The nurses of $hospital.';
  }

  @override
  String rosterCompoundersIntro(String hospital) {
    return 'The compounders of $hospital.';
  }

  @override
  String get rosterSearchHint => 'Name, department or phone';

  @override
  String rosterOnDutyCount(String onDuty, String total) {
    return 'On duty: $onDuty of $total';
  }

  @override
  String get rosterNone => 'Nobody is listed yet';

  @override
  String get rosterNoMatch => 'Nobody matches this search';

  @override
  String get rosterAddNurse => 'Add Nurse';

  @override
  String rosterAddNurseTo(String hospital) {
    return 'Add nurse to $hospital';
  }

  @override
  String get rosterNurseName => 'Nurse Name';

  @override
  String get rosterDepartment => 'Department';

  @override
  String get rosterShift => 'Shift';

  @override
  String get rosterQualification => 'Qualification';

  @override
  String get rosterJoiningDate => 'Joining Date';

  @override
  String get rosterNameRequired => 'Enter the nurse\'s name.';

  @override
  String get rosterAdded => 'Nurse added.';

  @override
  String rosterNotAdded(String reason) {
    return 'Could not add nurse: $reason';
  }

  @override
  String get rosterOnDuty => 'On Duty';

  @override
  String get rosterOffDuty => 'Off Duty';

  @override
  String get rosterMorning => 'Morning';

  @override
  String get rosterEvening => 'Evening';

  @override
  String get rosterNight => 'Night';

  @override
  String labCriticalTitle(String count) {
    return 'Critical results awaiting a doctor ($count)';
  }

  @override
  String labCriticalLoadFailed(String reason) {
    return 'Critical results could not be loaded: $reason';
  }

  @override
  String labCriticalOrderedBy(String doctor) {
    return 'Ordered by $doctor';
  }

  @override
  String get labAcknowledge => 'Acknowledge';

  @override
  String get labAcknowledgeAsk => 'What was done about this critical value?';

  @override
  String get labAcknowledged => 'Critical value acknowledged.';

  @override
  String labNotAcknowledged(String reason) {
    return 'Not acknowledged: $reason';
  }

  @override
  String labRangesFailed(String reason) {
    return 'Reference ranges could not be loaded, so values will not be flagged: $reason';
  }

  @override
  String labParamLabel(String parameter, String unit) {
    return '$parameter ($unit)';
  }

  @override
  String labParamRange(String low, String high) {
    return 'Range $low–$high; empty if not measured';
  }

  @override
  String get labParamNotMeasured => 'Empty if not measured';

  @override
  String get labResultComment => 'Comment (optional)';

  @override
  String get labResultOneValue => 'Enter at least one value or a comment.';

  @override
  String imgIntro(String hospital) {
    return 'Imaging orders, scans and reports at $hospital.';
  }

  @override
  String get imgNew => 'New imaging order';

  @override
  String imgTabToPerform(String count) {
    return 'To perform ($count)';
  }

  @override
  String imgTabAwaiting(String count) {
    return 'Awaiting report ($count)';
  }

  @override
  String imgTabReported(String count) {
    return 'Reported ($count)';
  }

  @override
  String imgTabAll(String count) {
    return 'All ($count)';
  }

  @override
  String get imgNothing => 'Nothing here';

  @override
  String get imgSchedule => 'Schedule';

  @override
  String get imgPerformed => 'Performed';

  @override
  String get imgReport => 'Report';

  @override
  String get imgImages => 'Images';

  @override
  String get imgCancel => 'Cancel';

  @override
  String get imgPlaceOrder => 'Place order';

  @override
  String get imgPatient => 'Patient';

  @override
  String get imgPatientSearch => 'Name, phone or UHID';

  @override
  String get imgFind => 'Find';

  @override
  String get imgChange => 'Change';

  @override
  String get imgVisit => 'Visit (optional)';

  @override
  String get imgNoVisit => 'No visit';

  @override
  String get imgModality => 'Modality';

  @override
  String get imgPriority => 'Priority';

  @override
  String get imgBodyPart => 'Body part / region';

  @override
  String get imgBodyPartHint => 'e.g. Chest PA';

  @override
  String get imgQuestion => 'Clinical question';

  @override
  String get imgOrderMissing =>
      'Choose the patient and fill in the body part and the clinical question.';

  @override
  String get imgScheduleTitle => 'Schedule scan';

  @override
  String get imgDateTime => 'Date and time';

  @override
  String get imgPerformTitle => 'Mark scan performed';

  @override
  String get imgMarkPerformed => 'Mark performed';

  @override
  String get imgTechNotes => 'Technician notes';

  @override
  String get imgReportTitle => 'Report and sign';

  @override
  String get imgFindings => 'Findings';

  @override
  String get imgImpression => 'Impression';

  @override
  String get imgReportLocks =>
      'Signing locks the report; it cannot be edited afterwards.';

  @override
  String get imgSignReport => 'Sign report';

  @override
  String get imgReportMissing => 'Write the findings and the impression.';

  @override
  String imgTechnicianSaid(String notes) {
    return 'Technician: $notes';
  }

  @override
  String get imgCancelTitle => 'Cancel imaging order?';

  @override
  String get imgCancelBody => 'The order stays on record as cancelled.';

  @override
  String get imgCancelOrder => 'Cancel order';

  @override
  String get imgImagesTitle => 'Study images';

  @override
  String get imgNoImages => 'No images attached';

  @override
  String get imgImagesWebOnly =>
      'Images are attached and opened on the web for now.';

  @override
  String get imgOrdered => 'Imaging ordered.';

  @override
  String get imgScheduled => 'Scan scheduled.';

  @override
  String get imgPerformedDone => 'Scan performed; awaiting report.';

  @override
  String get imgSigned => 'Report signed.';

  @override
  String get imgCancelled => 'Order cancelled.';

  @override
  String get imgLoadFailed => 'Imaging could not be loaded';

  @override
  String get phRecordsTab => 'Returns & register';

  @override
  String get phReturnsTitle => 'Medicine returns';

  @override
  String get phReturnsHint =>
      'Medicine handed back by a patient. Only sealed, unexpired stock goes back on the shelf.';

  @override
  String get phReturnsSearch => 'Search patient, medicine or SALE-number';

  @override
  String get phNoSales => 'No sales to show';

  @override
  String phSaleLine(String sold, String returned) {
    return 'Sold $sold · Returned $returned';
  }

  @override
  String phInsteadOf(String name) {
    return 'Instead of $name';
  }

  @override
  String get phReturn => 'Return';

  @override
  String get phReturnTitle => 'Return medicine';

  @override
  String phReturnUpTo(String medicine, String patient, String left) {
    return '$medicine · $patient · up to $left';
  }

  @override
  String get phReturnQty => 'Quantity returned';

  @override
  String get phReturnReason => 'Reason';

  @override
  String get phReturnReasonHint => 'e.g. Course stopped by doctor';

  @override
  String get phReturnRestock =>
      'Sealed and fit to give again: put back in stock';

  @override
  String get phRecordReturn => 'Record return';

  @override
  String phReturnQtyRange(String left) {
    return 'Enter a quantity from 1 to $left.';
  }

  @override
  String get phReturnReasonRequired => 'Give the reason for the return.';

  @override
  String phReturnRefund(String amount) {
    return 'Return recorded. Refund $amount.';
  }

  @override
  String phReturnOffBill(String invoice) {
    return 'Return recorded and taken off bill $invoice.';
  }

  @override
  String phReturnBillRefund(String amount, String invoice) {
    return 'Return recorded. $amount refunded on bill $invoice.';
  }

  @override
  String get phH1Title => 'Schedule H1 register';

  @override
  String get phH1Hint =>
      'Schedule H1, X and NDPS sales with prescriber, patient, batch and quantity. Keep for three years.';

  @override
  String phH1From(String date) {
    return 'From $date';
  }

  @override
  String phH1To(String date) {
    return 'To $date';
  }

  @override
  String get phH1None => 'No scheduled sales in these dates';

  @override
  String phH1Medicine(String medicine, String schedule) {
    return '$medicine ($schedule)';
  }

  @override
  String phH1Line(String date, String patient, String prescriber) {
    return '$date · $patient · $prescriber';
  }

  @override
  String phH1Batch(String batch, String quantity, String sale) {
    return 'Batch $batch · Qty $quantity · $sale';
  }

  @override
  String get phTranscribe => 'Transcribe paper prescription';

  @override
  String get phTranscribeIntro =>
      'Copy the signed paper exactly. Another pharmacist or an Admin must verify it before it is dispensed.';

  @override
  String get phTranscribeSave => 'Save for verification';

  @override
  String get phTpPatient => 'Patient';

  @override
  String get phTpFindHint => 'Name, phone or UHID (3+ characters)';

  @override
  String get phTpFind => 'Find';

  @override
  String get phTpChange => 'Change';

  @override
  String get phTpMinChars =>
      'Type at least 3 characters of a name, phone or UHID.';

  @override
  String get phTpSignedBy => 'Signed by';

  @override
  String get phTpOutside => 'Outside doctor';

  @override
  String get phTpStaff => 'Doctor of this hospital';

  @override
  String get phTpDoctorName => 'Doctor\'s name';

  @override
  String get phTpRegistration => 'Registration number';

  @override
  String get phTpDoctor => 'Doctor';

  @override
  String get phTpChooseDoctor => 'Choose a doctor';

  @override
  String phTpPaperDate(String date) {
    return 'Date on the paper: $date';
  }

  @override
  String get phTpMedicines => 'Medicines';

  @override
  String get phTpMedicine => 'Medicine';

  @override
  String get phTpDose => 'Dose';

  @override
  String get phTpFrequency => 'Frequency';

  @override
  String get phTpDuration => 'Duration';

  @override
  String get phTpInstructions => 'Instructions';

  @override
  String get phTpQty => 'Qty';

  @override
  String get phTpAddMedicine => 'Add medicine';

  @override
  String get phTpRemove => 'Remove';

  @override
  String get phTpNeedPatient =>
      'Choose the patient named on the paper prescription.';

  @override
  String get phTpNeedMedicine => 'Add at least one medicine.';

  @override
  String get phTpNeedPrescriber =>
      'Name the doctor who signed it and their registration number.';

  @override
  String get phTpNeedDoctor => 'Choose the doctor who signed it.';

  @override
  String phTpNotSaved(String reason) {
    return 'Not saved: $reason';
  }

  @override
  String phPaperSigned(String doctor, String date, String by) {
    return 'Paper prescription signed by $doctor, dated $date. Transcribed by $by.';
  }

  @override
  String phPaperVerifiedBy(String name) {
    return 'Verified by $name.';
  }

  @override
  String get phPaperNotVerified =>
      'Not verified yet: it cannot be dispensed until someone else checks it against the paper.';

  @override
  String get phVerifyPaper => 'Verify against the paper';

  @override
  String get phVerifyNotSelf =>
      'Someone other than the person who transcribed it must verify it.';

  @override
  String phVerified(String rx) {
    return '$rx verified; it can now be dispensed.';
  }

  @override
  String invIntro(String hospital) {
    return 'Stock levels for $hospital.';
  }

  @override
  String get invTabStock => 'Stock';

  @override
  String invTabSuppliers(String count) {
    return 'Suppliers ($count)';
  }

  @override
  String get invItems => 'Items';

  @override
  String get invUnits => 'Units in stock';

  @override
  String get invLow => 'Low stock';

  @override
  String get invOut => 'Out of stock';

  @override
  String get invSearch => 'Search by item, category or supplier';

  @override
  String get invNone => 'No items match';

  @override
  String get invInStock => 'In Stock';

  @override
  String get invLowStock => 'Low Stock';

  @override
  String get invOutOfStock => 'Out of Stock';

  @override
  String invItemLine(String quantity, String unit, String reorder) {
    return '$quantity $unit · reorder at $reorder';
  }

  @override
  String get invUpdateStock => 'Update stock';

  @override
  String get invAddStock => 'Add stock';

  @override
  String get invRemoveStock => 'Remove stock';

  @override
  String get invQuantity => 'Quantity';

  @override
  String get invReason => 'Reason';

  @override
  String get invReasonHint => 'Manual stock update';

  @override
  String get invQtyPositive => 'Quantity must be greater than 0.';

  @override
  String invOnlyAvailable(String quantity, String unit) {
    return 'Only $quantity $unit available.';
  }

  @override
  String invUpdated(String name) {
    return '$name stock updated successfully.';
  }

  @override
  String get supAdd => 'Add supplier';

  @override
  String supEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get supName => 'Supplier name';

  @override
  String get supContact => 'Contact person';

  @override
  String get supEmail => 'Email';

  @override
  String get supAddress => 'Address';

  @override
  String get supActiveHint =>
      'Active (inactive suppliers are not offered for new purchase orders)';

  @override
  String get supNameRequired => 'Enter the supplier\'s name.';

  @override
  String get supAdded => 'Supplier added.';

  @override
  String get supUpdated => 'Supplier updated.';

  @override
  String get supNone => 'No suppliers yet';

  @override
  String get supNoneHint =>
      'Add the companies you buy from, then raise purchase orders to them.';

  @override
  String get supActive => 'Active';

  @override
  String get supInactive => 'Inactive';

  @override
  String poTab(String count) {
    return 'Purchase orders ($count)';
  }

  @override
  String get poNew => 'New purchase order';

  @override
  String get poNone => 'No purchase orders yet';

  @override
  String get poNoneHint =>
      'Raise an order to a supplier, then receive the goods here.';

  @override
  String get poAddSupplierFirst => 'Add a supplier first.';

  @override
  String get poReference => 'Order reference';

  @override
  String get poReferenceHint => 'e.g. PO-2026-014';

  @override
  String get poDate => 'Order date';

  @override
  String get poConsignment => 'Consignment';

  @override
  String get poConsignmentHint =>
      'Consignment: the supplier is paid only for what is used';

  @override
  String poItem(String number) {
    return 'Item $number';
  }

  @override
  String get poSelectItem => 'Select item';

  @override
  String get poUnitCost => 'Unit cost (₹)';

  @override
  String get poAddItem => 'Add item';

  @override
  String poRemoveItem(String number) {
    return 'Remove item $number';
  }

  @override
  String get poRaise => 'Raise order';

  @override
  String get poNeedBasics =>
      'Choose a supplier, enter a reference and add at least one item.';

  @override
  String get poNeedLineValues =>
      'Every item needs a quantity above 0 and a unit cost.';

  @override
  String poRaised(String reference) {
    return 'Purchase order $reference raised.';
  }

  @override
  String poTotal(String amount) {
    return 'Total $amount';
  }

  @override
  String get poReceive => 'Receive';

  @override
  String poReceiveTitle(String reference) {
    return 'Receive goods — $reference';
  }

  @override
  String get poInvoiceNo => 'Supplier invoice / delivery note no.';

  @override
  String get poInvoiceHint =>
      'Recording the same number twice is refused, so stock is never added twice.';

  @override
  String get poReceivedBy => 'Received by';

  @override
  String poStillToReceive(String count) {
    return '$count still to receive';
  }

  @override
  String get poQtyNow => 'Qty now';

  @override
  String get poRecord => 'Record receipt';

  @override
  String get poNeedInvoice =>
      'Enter the supplier\'s invoice or delivery note number.';

  @override
  String get poNeedQty => 'Enter a quantity for at least one item.';

  @override
  String poOverReceive(String name, String remaining) {
    return '$name: only $remaining still to receive.';
  }

  @override
  String poReceived(String reference) {
    return 'Goods received against $reference. Stock updated.';
  }

  @override
  String get poCancelOrder => 'Cancel order';

  @override
  String poCancelTitle(String reference) {
    return 'Cancel $reference';
  }

  @override
  String poCancelled(String reference) {
    return 'Purchase order $reference cancelled.';
  }

  @override
  String get reqTab => 'Requisitions';

  @override
  String get reqIntro =>
      'Requests for stock, approved by an administrator or manager before ordering.';

  @override
  String get reqNew => 'New requisition';

  @override
  String get reqRaise => 'Raise requisition';

  @override
  String get reqRaised => 'Requisition raised for approval.';

  @override
  String get reqStore => 'Store';

  @override
  String get reqStoreNone => 'Store (no department)';

  @override
  String get reqReasonHint => 'e.g. Monthly ward stock';

  @override
  String get reqNeedLine => 'Add at least one item with a quantity.';

  @override
  String get reqRemoveLine => 'Remove line';

  @override
  String get reqNone => 'No requisitions yet';

  @override
  String reqRequestedBy(String name) {
    return 'Requested by $name';
  }

  @override
  String get reqApprove => 'Approve';

  @override
  String get reqReject => 'Reject';

  @override
  String reqRejectTitle(String reference) {
    return 'Reject $reference';
  }

  @override
  String get reqApproved => 'Requisition approved.';

  @override
  String get reqRejected => 'Requisition rejected.';

  @override
  String get reqOrder => 'Order';

  @override
  String reqOrderTitle(String reference) {
    return 'Order $reference';
  }

  @override
  String get reqValidUntil => 'Valid until';

  @override
  String reqValidUntilValue(String date) {
    return 'Valid until $date';
  }

  @override
  String get reqDirect => 'Order directly';

  @override
  String get reqQuote => 'Record a quotation';

  @override
  String get reqQuoteRef => 'Quotation reference';

  @override
  String reqLineCost(String name, String quantity) {
    return '$name × $quantity: unit cost (₹)';
  }

  @override
  String get reqPlaceOrder => 'Place purchase order';

  @override
  String get reqSaveQuote => 'Save quotation';

  @override
  String get reqOrdered => 'Purchase order placed.';

  @override
  String get reqQuoteAccepted => 'Quotation accepted; purchase order placed.';

  @override
  String get reqAccept => 'Accept';

  @override
  String get reqChoose => 'Choose…';

  @override
  String get mvTab => 'Issues & returns';

  @override
  String get mvIssueTitle => 'Issue to a department';

  @override
  String get mvIssue => 'Issue';

  @override
  String get mvNeedIssue =>
      'Choose the department and item and enter a quantity.';

  @override
  String get mvIssued => 'Stock issued.';

  @override
  String get mvNoIssues => 'Nothing issued yet';

  @override
  String mvIssueLine(String quantity, String item, String department) {
    return '$quantity $item → $department';
  }

  @override
  String mvIssuedBy(String name) {
    return 'Issued by $name';
  }

  @override
  String get mvReceivedTitle => 'Received stock: return or settle';

  @override
  String get mvNoReceived => 'No received stock open for return';

  @override
  String mvOpen(String open, String received) {
    return 'Open $open / $received';
  }

  @override
  String get mvReturn => 'Return to supplier';

  @override
  String get mvRecordUse => 'Record use';

  @override
  String get mvSettleTitle => 'Record consignment use';

  @override
  String mvUpTo(String left) {
    return 'up to $left';
  }

  @override
  String mvEach(String amount) {
    return '$amount each';
  }

  @override
  String get mvReasonHint => 'e.g. Damaged packs';

  @override
  String get mvBillRef => 'Supplier bill reference';

  @override
  String mvNeedQty(String left) {
    return 'Enter a quantity from 1 to $left.';
  }

  @override
  String get mvNeedReason => 'Enter the reason for the return.';

  @override
  String get mvReturned => 'Returned to the supplier.';

  @override
  String get mvSettled => 'Consignment use recorded.';

  @override
  String get mvItem => 'Item';

  @override
  String get itemAddTitle => 'Add inventory item';

  @override
  String itemEditTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get itemName => 'Item name';

  @override
  String get itemSalt => 'Salt (generic name)';

  @override
  String get itemSaltHint =>
      'e.g. ibuprofen, or paracetamol, caffeine for a combination. Used by the prescription safety check.';

  @override
  String get itemSelectCategory => 'Select category';

  @override
  String get catMedicalSupplies => 'Medical Supplies';

  @override
  String get catSurgical => 'Surgical';

  @override
  String get catEquipment => 'Equipment';

  @override
  String get catGeneral => 'General';

  @override
  String get itemQtyInStock => 'Quantity in stock';

  @override
  String get itemUnit => 'Unit';

  @override
  String get itemUnitHint => 'e.g. Tablet, Box, Bottle, Piece';

  @override
  String get itemReorderHint => 'Flagged as low stock at or below this';

  @override
  String get itemUsualSupplier => 'Usual supplier';

  @override
  String get itemExpiryMonth => 'Expiry (month)';

  @override
  String get itemLedgerNote =>
      'Use “Adjust” on the list to add or remove stock with a reason, or receive a purchase order; both keep the stock ledger.';

  @override
  String get itemNeedName => 'Enter the item name.';

  @override
  String get itemNeedCategory => 'Choose a category.';

  @override
  String get itemNeedQty => 'Enter the quantity in stock.';

  @override
  String get itemDeleteConfirm =>
      'Are you sure you want to delete this medicine?';

  @override
  String get itemViewTitle => 'Inventory item';

  @override
  String get itemId => 'Item ID';

  @override
  String get itemView => 'View';

  @override
  String get invHistoryTitle => 'Stock history';

  @override
  String get invHistoryNone => 'No stock movements recorded yet';

  @override
  String get invHistoryUnknown => 'Unknown item';

  @override
  String get invAllCategories => 'All Categories';

  @override
  String get invAllStock => 'All Stock';

  @override
  String invShown(String shown, String total) {
    return '$shown of $total items';
  }

  @override
  String get invNoItems => 'No inventory items yet';

  @override
  String get advTitle => 'Advance payments';

  @override
  String get advIntro =>
      'Deposits held for patients, adjusted against their bills.';

  @override
  String get advReceive => 'Receive advance';

  @override
  String get advNone => 'No advance payments yet';

  @override
  String advBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String get advAdjust => 'Adjust against bill';

  @override
  String get advRefund => 'Refund';

  @override
  String get advAdjustTitle => 'Adjust advance against a bill';

  @override
  String get advRefundTitle => 'Refund advance';

  @override
  String advAccountLine(String name, String amount) {
    return '$name · Advance balance: $amount';
  }

  @override
  String get advBill => 'Bill';

  @override
  String advDueOnBill(String due) {
    return 'Due on this bill: $due';
  }

  @override
  String get advNoBills => 'No unpaid bills for this patient';

  @override
  String advBillOption(String number, String amount) {
    return '$number · due $amount';
  }

  @override
  String get advAmount => 'Amount (₹)';

  @override
  String get advPaidBackBy => 'Paid back by';

  @override
  String get advReceivedBy => 'Received by';

  @override
  String get advReference => 'Reference (optional)';

  @override
  String get advReferenceHint => 'UPI or cheque reference';

  @override
  String get advReasonHint => 'e.g. Discharged, unused advance';

  @override
  String get advNeedAmount => 'Enter an amount greater than zero.';

  @override
  String get advNeedPatient => 'Choose the patient.';

  @override
  String get advNeedBill => 'Choose the bill.';

  @override
  String get advNeedReason => 'Enter the reason for the refund.';

  @override
  String get advReceived => 'Advance received.';

  @override
  String get advAdjusted => 'Advance adjusted against the bill.';

  @override
  String get advRefunded => 'Advance refunded.';

  @override
  String get advKindDeposit => 'Deposit';

  @override
  String get advKindApplied => 'Applied to bill';

  @override
  String get advKindReturned => 'Returned from bill';

  @override
  String get advKindRefund => 'Refunded to patient';

  @override
  String unbTitle(String count) {
    return 'Unbilled work ($count)';
  }

  @override
  String get unbIntro =>
      'Consultations and laboratory tests that could not be billed because they had no price, and charges from cancelled bills.';

  @override
  String get unbSince => 'Since (at most 90 days back)';

  @override
  String unbBillPriced(String count) {
    return 'Bill priced work ($count)';
  }

  @override
  String get unbConsultation => 'Consultation';

  @override
  String get unbImaging => 'Imaging study';

  @override
  String get unbLab => 'Laboratory test';

  @override
  String unbOnCancelled(String invoice, String reason) {
    return 'On cancelled bill $invoice: $reason';
  }

  @override
  String get unbNoReason => 'no reason recorded';

  @override
  String get unbPriced => 'Priced';

  @override
  String get unbNeedsPrice => 'Add a price first';

  @override
  String get unbBill => 'Bill';

  @override
  String get unbBillAgainTitle => 'Bill this again?';

  @override
  String unbBillAgainMsg(String invoice, String reason) {
    return 'It was on bill $invoice, cancelled because: $reason';
  }

  @override
  String get unbBillIt => 'Bill it';

  @override
  String unbBillAllTitle(String count) {
    return 'Bill $count services?';
  }

  @override
  String get unbBillAllMsg =>
      'Each goes on the patient\'s open bill at today\'s price. Services without a price stay on this list.';

  @override
  String get unbBillThem => 'Bill them';

  @override
  String unbBilled(String count) {
    return '$count services billed.';
  }

  @override
  String get plTitle => 'Price list';

  @override
  String get plIntro =>
      'Prices in force today. Consultations, laboratory tests and bed days are charged from here automatically.';

  @override
  String get plShow => 'Show';

  @override
  String get plHide => 'Hide';

  @override
  String get plNone =>
      'No prices yet. Until a service has a price, its work is recorded as unbilled.';

  @override
  String get plForAll => 'All';

  @override
  String plRowLine(String category, String who, String tax, String from) {
    return '$category · $who · GST $tax% · from $from';
  }

  @override
  String get plRetire => 'Retire';

  @override
  String plRetireTitle(String name) {
    return 'Stop charging $name?';
  }

  @override
  String get plRetireMsg =>
      'Its last day is today. Bills already made keep this price.';

  @override
  String get plRetirePrice => 'Retire price';

  @override
  String get plRetired => 'Price retired.';

  @override
  String get plAdd => 'Add a price';

  @override
  String get plCode => 'Code';

  @override
  String get plName => 'Name';

  @override
  String get plNameHint => 'OPD consultation';

  @override
  String get plAppliesTo => 'Applies to';

  @override
  String get plOptional => 'Optional';

  @override
  String get plHintConsultation =>
      'Visit type, e.g. OPD; empty for every visit';

  @override
  String get plHintLaboratory =>
      'Test name exactly as ordered, e.g. Lipid Profile';

  @override
  String get plHintImaging =>
      'Modality and body part, e.g. X-ray Chest PA; or the modality alone, e.g. X-ray';

  @override
  String get plHintBed => 'Bed type, e.g. ICU; empty for every bed';

  @override
  String get plPrice => 'Price (₹)';

  @override
  String get plGst => 'GST %';

  @override
  String get plAddPrice => 'Add price';

  @override
  String get plNeed => 'Give a code, a name and a price above ₹0.';

  @override
  String get plGstInvalid => 'GST must be between 0 and 100.';

  @override
  String get plAdded => 'Price added.';

  @override
  String get plCatConsultation => 'Consultation';

  @override
  String get plCatLaboratory => 'Laboratory investigation';

  @override
  String get plCatImaging => 'Imaging / radiology';

  @override
  String get plCatBed => 'Bed charge per day';

  @override
  String get plCatInpatient => 'Inpatient service';

  @override
  String get plCatProcedure => 'Procedure';

  @override
  String get plCatOther => 'Other service';

  @override
  String get psTitle => 'Services from the price list';

  @override
  String get psService => 'Service';

  @override
  String get psAdd => 'Add service';

  @override
  String get psNone => 'No other services are on the price list yet.';

  @override
  String psEach(String amount) {
    return '$amount each';
  }

  @override
  String psGst(String rate) {
    return '+ GST $rate%';
  }

  @override
  String get psNeedLine => 'Add a line or a service from the price list.';

  @override
  String bbIntro(String hospital) {
    return 'Stock and requests at $hospital.';
  }

  @override
  String get bbNewRequest => 'New request';

  @override
  String get bbStockTitle => 'Stock by blood group';

  @override
  String get bbStockIntro =>
      'All components, in units. Groups with stock expiring within 7 days are flagged.';

  @override
  String get bbExpiringSoon => 'Expiring soon';

  @override
  String get bbNoneInStock => 'None in stock';

  @override
  String get bbUnits => 'units';

  @override
  String get bbRequests => 'Requests';

  @override
  String bbOpenCount(String count) {
    return '$count open';
  }

  @override
  String get bbNoRequests => 'No blood requests yet';

  @override
  String bbRequestLine(String group, String component, String units) {
    return '$group · $component · $units units';
  }

  @override
  String get bbApprove => 'Approve';

  @override
  String get bbReject => 'Reject';

  @override
  String get bbIssue => 'Issue';

  @override
  String get bbEditRequest => 'Edit request';

  @override
  String get bbDeleteRequest => 'Delete request';

  @override
  String get bbLots => 'Inventory lots';

  @override
  String get bbNoLots => 'No inventory recorded';

  @override
  String get bbExpired => ' (expired)';

  @override
  String bbLotLine(String group, String component, String units, String date) {
    return '$group · $component · $units units · expires $date';
  }

  @override
  String get bbNewTitle => 'New blood request';

  @override
  String get bbEditTitle => 'Edit blood request';

  @override
  String get bbCreate => 'Create request';

  @override
  String get bbBloodGroup => 'Blood group';

  @override
  String get bbComponent => 'Component';

  @override
  String get bbUnitsLabel => 'Units';

  @override
  String get bbCompWhole => 'Whole Blood';

  @override
  String get bbCompPrbc => 'Packed Red Cells';

  @override
  String get bbCompPlatelets => 'Platelets';

  @override
  String get bbCompFfp => 'Fresh Frozen Plasma';

  @override
  String get bbCompCryo => 'Cryoprecipitate';

  @override
  String get bbNeedFields =>
      'Choose the patient and blood group and enter at least 1 unit.';

  @override
  String get bbDeleteTitle => 'Delete blood request?';

  @override
  String bbDeleteMsg(String patient) {
    return 'Delete the request for $patient? This cannot be undone.';
  }

  @override
  String get bbApproveTitle => 'Approve request?';

  @override
  String bbApproveMsg(
    String units,
    String bloodGroup,
    String component,
    String patient,
  ) {
    return 'Approve $units unit(s) of $bloodGroup $component for $patient? Stock is checked but not yet deducted.';
  }

  @override
  String get bbIssueTitle => 'Issue blood?';

  @override
  String bbIssueMsg(
    String units,
    String bloodGroup,
    String component,
    String patient,
  ) {
    return 'Issue $units unit(s) of $bloodGroup $component to $patient? This deducts the units from stock.';
  }

  @override
  String get bbRejectTitle => 'Reject request?';

  @override
  String bbRejectMsg(String patient) {
    return 'Reject the request for $patient?';
  }

  @override
  String get bbApproved => 'Request approved';

  @override
  String get bbIssued => 'Blood issued and stock updated';

  @override
  String get bbRejected => 'Request rejected';

  @override
  String get bbCreated => 'Blood request created';

  @override
  String get bbUpdated => 'Blood request updated';

  @override
  String get bbDeleted => 'Blood request deleted';

  @override
  String get svTitle => 'Hospital services';

  @override
  String get svTabOt => 'Operation theatre';

  @override
  String get svTabAmbulance => 'Ambulance';

  @override
  String get svTabMortuary => 'Mortuary';

  @override
  String get svTabCssd => 'CSSD';

  @override
  String get svTabLaundry => 'Laundry';

  @override
  String get svTabLeave => 'Leave';

  @override
  String get svTabFeedback => 'Feedback';

  @override
  String get svTabTemplates => 'Templates';

  @override
  String get svOtIntro =>
      'Theatre schedule. A theatre cannot be booked twice for the same time.';

  @override
  String get svTheatresIntro =>
      'Theatres and procedure rooms of this hospital.';

  @override
  String get svTripsIntro =>
      'Calls for an ambulance. One ambulance goes on one trip at a time.';

  @override
  String get svAmbulancesIntro => 'The hospital\'s ambulances.';

  @override
  String get svMortuaryIntro =>
      'Bodies in the hospital\'s custody. Release needs a doctor or manager and, in a police case, the clearance reference.';

  @override
  String get svCyclesIntro =>
      'Sterilization cycles. Only sterile, unexpired sets with a passed indicator are issued.';

  @override
  String get svSetsIntro => 'Instrument sets.';

  @override
  String get svLaundryIntro => 'Linen sent to the laundry and what came back.';

  @override
  String get svLeaveIntro =>
      'Your leave requests. Administrators and managers see everyone\'s and decide.';

  @override
  String get svFeedbackIntro =>
      'Patients\' feedback, answered by an administrator or manager.';

  @override
  String get svBookTheatre => 'Book theatre';

  @override
  String get svAddTheatre => 'Add theatre';

  @override
  String get svNewCall => 'New call';

  @override
  String get svAddAmbulance => 'Add ambulance';

  @override
  String get svReceiveBody => 'Receive body';

  @override
  String get svRecordCycle => 'Record cycle';

  @override
  String get svAddSet => 'Add set';

  @override
  String get svSendLinen => 'Send linen';

  @override
  String get svApplyLeave => 'Apply for leave';

  @override
  String get svRecordFeedback => 'Record feedback';

  @override
  String get svNewTemplate => 'New template';

  @override
  String get svStarts => 'Starts';

  @override
  String get svEnds => 'Ends';

  @override
  String get svTheatre => 'Theatre';

  @override
  String get svPatient => 'Patient';

  @override
  String get svProcedure => 'Procedure';

  @override
  String get svSurgeon => 'Surgeon';

  @override
  String get svAnaesthesia => 'Anaesthesia';

  @override
  String get svNotes => 'Notes';

  @override
  String get svInUse => 'In use';

  @override
  String get svName => 'Name';

  @override
  String get svCalled => 'Called';

  @override
  String get svCaller => 'Caller';

  @override
  String get svCallerName => 'Caller name';

  @override
  String get svCallerPhone => 'Caller phone';

  @override
  String get svPickup => 'Pickup';

  @override
  String get svPickupAddress => 'Pickup address';

  @override
  String get svDestination => 'Destination';

  @override
  String get svCrew => 'Crew';

  @override
  String get svVehicle => 'Vehicle';

  @override
  String get svVehicleNumber => 'Vehicle number';

  @override
  String get svType => 'Type';

  @override
  String get svDeceasedName => 'Name of the deceased';

  @override
  String get svTimeOfDeath => 'Time of death';

  @override
  String get svStorageUnit => 'Storage unit';

  @override
  String get svUnit => 'Unit';

  @override
  String get svCause => 'Cause as certified';

  @override
  String get svMedicoLegal => 'Medico-legal (police) case';

  @override
  String get svPoliceCase => 'Police case';

  @override
  String get svPoliceReference => 'Police reference';

  @override
  String get svReleasedTo => 'Released to';

  @override
  String get svRelation => 'Relation';

  @override
  String get svIdLast4 => 'ID last 4 digits';

  @override
  String get svPoliceClearance => 'Police clearance reference';

  @override
  String get svSet => 'Set';

  @override
  String get svMethod => 'Method';

  @override
  String get svLoad => 'Load';

  @override
  String get svLoadNumber => 'Load number';

  @override
  String get svSterilizedAt => 'Sterilized at';

  @override
  String get svSterileUntil => 'Sterile until';

  @override
  String get svIndicatorPassed => 'Indicator passed';

  @override
  String get svIssuedTo => 'Issued to';

  @override
  String get svIssueTo => 'Issue to';

  @override
  String get svCode => 'Code';

  @override
  String get svSent => 'Sent';

  @override
  String get svDepartment => 'Department';

  @override
  String get svItem => 'Item';

  @override
  String get svItemHint => 'e.g. Bedsheets';

  @override
  String get svQuantity => 'Quantity';

  @override
  String get svReturned => 'Returned';

  @override
  String get svShort => 'Short';

  @override
  String get svQuantityBack => 'Quantity back';

  @override
  String get svNote => 'Note';

  @override
  String get svStaff => 'Staff';

  @override
  String get svFrom => 'From';

  @override
  String get svTo => 'To';

  @override
  String get svReason => 'Reason';

  @override
  String get svWhen => 'When';

  @override
  String get svRating => 'Rating';

  @override
  String get svRatingField => 'Rating (1–5)';

  @override
  String get svAbout => 'About';

  @override
  String get svComments => 'Comments';

  @override
  String get svResponse => 'Response';

  @override
  String get svResponseField => 'Response or action taken';

  @override
  String get svCloseIt => 'Close it';

  @override
  String get svKind => 'Kind';

  @override
  String get svText => 'Text';

  @override
  String get svStart => 'Start';

  @override
  String get svComplete => 'Complete';

  @override
  String get svCancel => 'Cancel';

  @override
  String get svDispatch => 'Dispatch';

  @override
  String get svRelease => 'Release';

  @override
  String get svIssue => 'Issue';

  @override
  String get svReceivedBack => 'Received back';

  @override
  String get svApprove => 'Approve';

  @override
  String get svReject => 'Reject';

  @override
  String get svRespond => 'Respond';

  @override
  String get svOptGeneral => 'General';

  @override
  String get svOptSpinal => 'Spinal';

  @override
  String get svOptRegional => 'Regional';

  @override
  String get svOptLocal => 'Local';

  @override
  String get svOptSedation => 'Sedation';

  @override
  String get svOptAutoclave => 'Autoclave';

  @override
  String get svOptPlasma => 'Plasma';

  @override
  String get svOptCasual => 'Casual';

  @override
  String get svOptSick => 'Sick';

  @override
  String get svOptEarned => 'Earned';

  @override
  String get svOptOther => 'Other';

  @override
  String get svOptCare => 'Care';

  @override
  String get svOptCleanliness => 'Cleanliness';

  @override
  String get svOptWaiting => 'Waiting time';

  @override
  String get svOptStaff => 'Staff behaviour';

  @override
  String get svOptBilling => 'Billing';

  @override
  String get svOptClinicalNote => 'Clinical note';

  @override
  String get svOptDischarge => 'Discharge advice';

  @override
  String get svOptLetter => 'Letter';

  @override
  String get svOptMessage => 'Message';

  @override
  String get svYes => 'Yes';

  @override
  String get svNo => 'No';

  @override
  String get svNothing => 'Nothing recorded yet';

  @override
  String get svNotForRole => 'Not available for your role.';

  @override
  String get svSaved => 'Saved.';

  @override
  String svIntro(String hospital) {
    return 'Theatre, ambulance, mortuary, CSSD, laundry, leave, feedback and templates at $hospital.';
  }

  @override
  String svTemplatesIntro(String token) {
    return 'Reusable text: notes, discharge advice, letters and messages. $token are filled in when used.';
  }

  @override
  String svNeedField(String field) {
    return 'Fill in $field.';
  }

  @override
  String rpIntro(String hospital) {
    return 'Operational and financial figures for $hospital, counted on the server.';
  }

  @override
  String get rpToday => 'Today';

  @override
  String get rpWeek => 'This Week';

  @override
  String get rpMonth => 'This Month';

  @override
  String get rpYear => 'This Year';

  @override
  String get rpLoading => 'Loading report figures…';

  @override
  String get rpPartial => 'Some report data could not be loaded.';

  @override
  String get rpOverview => 'Overview';

  @override
  String get rpPatients => 'Patients';

  @override
  String get rpPatientsSub => 'Registered patients';

  @override
  String get rpDoctors => 'Doctors';

  @override
  String get rpDoctorsSub => 'Active doctors';

  @override
  String get rpAppointments => 'Appointments';

  @override
  String rpInPeriod(String period) {
    return 'In $period';
  }

  @override
  String get rpPrescriptions => 'Prescriptions';

  @override
  String get rpPrescriptionsSub => 'Doctor prescriptions';

  @override
  String get rpFinancial => 'Financial Report';

  @override
  String get rpTotalRevenue => 'Total Revenue';

  @override
  String get rpTotalRevenueSub => 'Overall revenue';

  @override
  String get rpPharmacy => 'Pharmacy';

  @override
  String get rpPharmacySub => 'Medicine sales';

  @override
  String get rpLaboratory => 'Laboratory';

  @override
  String get rpLaboratorySub => 'Laboratory revenue';

  @override
  String get rpNotTracked => 'Not tracked';

  @override
  String get rpRestricted => 'Restricted';

  @override
  String get rpBills => 'Bills';

  @override
  String rpBillsSub(String paid, String pending) {
    return '$paid paid • $pending pending';
  }

  @override
  String get rpAppointmentReport => 'Appointment Report';

  @override
  String get rpAppointmentIntro => 'Current appointment status.';

  @override
  String get rpCompleted => 'Completed';

  @override
  String get rpWaiting => 'Waiting';

  @override
  String get rpConfirmed => 'Confirmed';

  @override
  String get rpBedReport => 'Bed Report';

  @override
  String get rpBedIntro => 'Current hospital bed occupancy.';

  @override
  String get rpTotal => 'Total';

  @override
  String get rpAvailable => 'Available';

  @override
  String get rpOccupied => 'Occupied';

  @override
  String rpOccupancy(String percent) {
    return 'Occupancy $percent%';
  }

  @override
  String get rpDoctorDepartments => 'Doctor Departments';

  @override
  String get rpDoctorDepartmentsIntro => 'Doctors working in this hospital.';

  @override
  String get rpLabReport => 'Laboratory Report';

  @override
  String get rpLabIntro => 'Laboratory activity for this hospital.';

  @override
  String rpLabLine(String id, String patient) {
    return 'LAB-$id · $patient';
  }

  @override
  String get rpActivity => 'Recent Hospital Activity';

  @override
  String rpActivityFor(String hospital) {
    return 'Latest activities for $hospital.';
  }

  @override
  String get rpPeriod => 'Report Period';

  @override
  String get rpIsolated => 'Hospital data is isolated using hospital ID.';

  @override
  String get rpNone => 'Nothing to show';

  @override
  String get ercAddOrder => 'Add order';

  @override
  String get ercOrderType => 'Order type';

  @override
  String get ercOrderLab => 'Lab investigation';

  @override
  String get ercOrderImaging => 'Imaging';

  @override
  String get ercOrderMedication => 'Medication';

  @override
  String get ercOrderProcedure => 'Procedure';

  @override
  String get ercOrderConsult => 'Specialist consultation';

  @override
  String get ercDescription => 'Description';

  @override
  String get ercOrderedBy => 'Ordered by';

  @override
  String get ercNotSpecified => 'Not specified';

  @override
  String get ercOrderAdded => 'Order added';

  @override
  String get ercPrescribe => 'Prescribe medicine';

  @override
  String get ercMedicine => 'Medicine';

  @override
  String get ercDose => 'Dose';

  @override
  String get ercRoute => 'Route';

  @override
  String get ercFrequency => 'Frequency';

  @override
  String get ercFrequencyHint => 'e.g. Q8H, BID';

  @override
  String get ercDuration => 'Duration';

  @override
  String get ercDurationHint => 'e.g. 5 days';

  @override
  String get ercPrescribedBy => 'Prescribed by';

  @override
  String get ercPrescribeAction => 'Prescribe';

  @override
  String get ercMedPrescribed => 'Medication prescribed';

  @override
  String get ercNeedOrder => 'Enter the order description.';

  @override
  String get ercNeedMed => 'Enter the medicine, dose and frequency.';

  @override
  String get ercGive => 'Received and given';

  @override
  String ercGivenNotice(String name) {
    return '$name marked as received and given.';
  }

  @override
  String get ercChargeSlip => 'ER charge slip';

  @override
  String get ercNothingCharged => 'Nothing charged yet';

  @override
  String get ercPricesNote =>
      'Prices are applied when the bill is made in Billing.';

  @override
  String get ercOrderButton => 'Order';

  @override
  String get ipdReleaseBed => 'Release bed';

  @override
  String get ipdReleaseTitle => 'Release bed?';

  @override
  String ipdReleaseMsg(String bed, String patient) {
    return 'Release $bed held by $patient?';
  }

  @override
  String get ipdBedReleasedNotice => 'Bed released';

  @override
  String get consultationIntroHospital =>
      'Visits at this hospital. Open one to see its vitals, notes, diagnoses, prescriptions and orders.';

  @override
  String get visitSearchHint => 'Patient or visit #';

  @override
  String visitsAtHospital(String count) {
    return '$count at this hospital';
  }

  @override
  String get noVisitMatches => 'No visit matches';

  @override
  String get prescriptionsIntroHospital =>
      'Prescriptions at this hospital. Doctors write them in a consultation.';

  @override
  String get csTitle => 'Consent and sharing';

  @override
  String get csIntro =>
      'Review and sign consent forms, and control who can see your records.';

  @override
  String get csLoadFailed => 'Could not load your consent information.';

  @override
  String get csNoForms => 'No consent forms available';

  @override
  String get csNoFormsHint =>
      'You don\'t have any pending consent forms at the moment.';

  @override
  String csVersion(String version) {
    return 'Version $version';
  }

  @override
  String get csRequired => 'Required';

  @override
  String csSignedOn(String date) {
    return 'Signed on $date';
  }

  @override
  String get csNotSigned => 'Not Signed';

  @override
  String get csReviewSign => 'Review & Sign';

  @override
  String get csWithdraw => 'Withdraw';

  @override
  String csSignedBy(String who) {
    return 'Signed by $who';
  }

  @override
  String get csSignedByPatient => 'Patient';

  @override
  String csSignedByProxy(String relationship) {
    return 'proxy ($relationship)';
  }

  @override
  String csSignTitle(String name) {
    return 'Sign Consent Form: $name';
  }

  @override
  String csWithdrawLater(String version) {
    return 'Version $version. You can withdraw this consent later on this page.';
  }

  @override
  String get csSignatureLabel =>
      'Type your full name to provide your electronic signature';

  @override
  String get csSignaturePlaceholder => 'Enter your full name';

  @override
  String get csAgree =>
      'I have read and understood this consent form and agree to its terms.';

  @override
  String get csSignDocument => 'Sign Document';

  @override
  String csSignedNotice(String name) {
    return 'Signed: $name';
  }

  @override
  String csWithdrawAsk(String name) {
    return 'Withdraw your consent for \"$name\"?';
  }

  @override
  String csWithdrawn(String name) {
    return 'Consent withdrawn: $name';
  }

  @override
  String get csShareTitle => 'Share My Records';

  @override
  String get csShareIntro =>
      'Let another hospital see selected records from this hospital until a date you choose. Every time they open your records it is logged here.';

  @override
  String get csShareWith => 'Share with hospital';

  @override
  String get csSelectHospital => 'Select a hospital';

  @override
  String csAccessEnds(String date) {
    return 'Access ends on $date';
  }

  @override
  String get csRecordsToShare => 'Records to share';

  @override
  String get csScopeVisits => 'Visit history';

  @override
  String get csScopeDiagnoses => 'Diagnoses';

  @override
  String get csScopePrescriptions => 'Prescriptions';

  @override
  String get csScopeLabResults => 'Released lab results';

  @override
  String get csScopeDischarge => 'Discharge summaries';

  @override
  String get csScopeAllergies => 'Allergies';

  @override
  String get csReason => 'Reason';

  @override
  String get csReasonPlaceholder => 'e.g. Second opinion with cardiologist';

  @override
  String get csShareRecords => 'Share Records';

  @override
  String get csShareMissing =>
      'Choose a hospital, at least one record type, and the reason for sharing.';

  @override
  String get csShared => 'Records shared. You can stop sharing at any time.';

  @override
  String get csNoShares => 'You are not sharing records with any hospital.';

  @override
  String get csShareActive => 'Active';

  @override
  String get csShareStopped => 'Stopped';

  @override
  String get csShareExpired => 'Expired';

  @override
  String csShareLine(String scope, String date, String count) {
    return '$scope · until $date · opened $count time(s)';
  }

  @override
  String get csStopSharing => 'Stop Sharing';

  @override
  String csStopAsk(String hospital) {
    return 'Stop sharing with $hospital? They will lose access immediately.';
  }

  @override
  String csStopped(String hospital) {
    return 'Sharing with $hospital stopped.';
  }

  @override
  String get csContactTitle => 'How we may contact you';

  @override
  String get csContactIntro =>
      'Reminders and updates from this hospital. You can change this at any time.';

  @override
  String get csContactNote =>
      'Messages inside this portal are always shown. Text, WhatsApp and calls are sent only once the hospital has them set up.';

  @override
  String get csChannelSms => 'Text message (SMS)';

  @override
  String get csChannelWhatsapp => 'WhatsApp';

  @override
  String get csChannelVoice => 'Automated voice call';

  @override
  String get csChannelEmail => 'Email';

  @override
  String get csContactLoadFailed => 'Could not load your contact choices.';

  @override
  String get csRightsTitle => 'Your data rights';

  @override
  String get csRightsIntro =>
      'Ask for a summary of your data, a correction or erasure, or raise a complaint.';

  @override
  String csOfficer(String name) {
    return 'Grievance officer: $name';
  }

  @override
  String get csNoOfficer =>
      'This hospital has not named a grievance officer yet; ask at the front desk.';

  @override
  String csAnswersWithin(String days) {
    return 'Answers within $days days.';
  }

  @override
  String get csAskingFor => 'What you are asking for';

  @override
  String get csDetails => 'Details';

  @override
  String get csDetailsHint =>
      'What should change, or what the complaint is about.';

  @override
  String get csSendRequest => 'Send request';

  @override
  String csRequestSent(String date) {
    return 'Request sent. The hospital will answer by $date.';
  }

  @override
  String get csRightsLoadFailed => 'Your data requests could not be loaded.';

  @override
  String get csRequestNotSent => 'The request was not sent.';

  @override
  String get csStatusReceived => 'Received';

  @override
  String get csStatusInProgress => 'In progress';

  @override
  String get csStatusCompleted => 'Completed';

  @override
  String get csStatusRefused => 'Refused';

  @override
  String get csOverdue => 'Overdue';

  @override
  String get csFamilyTitle => 'Family access';

  @override
  String get csFamilyIntro =>
      'Let a family member or caregiver view your appointments, prescriptions, lab reports and bills. They sign in with an OTP on their own mobile and cannot change anything.';

  @override
  String get csFamilyName => 'Name';

  @override
  String get csFamilyRelationship => 'Relationship';

  @override
  String get csFamilyPhone => 'Their mobile number';

  @override
  String get csFamilyNamePlaceholder => 'e.g. Ravi Kumar';

  @override
  String get csFamilyRelationshipPlaceholder => 'e.g. Son';

  @override
  String get csFamilyPhonePlaceholder => '10-digit number';

  @override
  String get csGiveAccess => 'Give access';

  @override
  String get csNoFamily => 'No family member has access to your records.';

  @override
  String get csRemoveAccess => 'Remove access';

  @override
  String get csFamilyPhoneInvalid =>
      'Enter the family member\'s 10-digit mobile number.';

  @override
  String csFamilyGranted(String name, String phone) {
    return '$name can now sign in with +91 $phone and view your records.';
  }

  @override
  String csFamilyRemoveAsk(String name) {
    return '$name will lose access to your records immediately.';
  }

  @override
  String csFamilyRemoved(String name) {
    return '$name no longer has access.';
  }

  @override
  String get csFamilyViewOnly =>
      'Family members can view this page but not sign, share or manage access.';

  @override
  String get docPrint => 'Print / Save PDF';

  @override
  String get docPrintFailed =>
      'The document could not be prepared for printing. Try again.';

  @override
  String get imgAttach => 'Attach image';

  @override
  String get imgAttachHint => 'PNG, JPEG, DICOM or PDF, up to 50 MB.';

  @override
  String get imgClosedForImages =>
      'A signed or cancelled study takes no more images.';

  @override
  String get imgOpen => 'Open';

  @override
  String imgUploaded(String name) {
    return '$name attached.';
  }

  @override
  String get imgUploadWrongType =>
      'Choose a PNG, JPEG, DICOM (.dcm) or PDF file.';

  @override
  String get imgUploadTooLarge => 'The file is empty or larger than 50 MB.';

  @override
  String get imgCannotShow =>
      'This file type cannot be shown on the phone. Open it on the web.';

  @override
  String get chatOpen => 'Open AI assistant';

  @override
  String get chatClose => 'Close chat';

  @override
  String get chatSubtitle => 'Your Hospital Assistant';

  @override
  String get chatWelcome => 'Hello! Welcome to Hospital Automate.';

  @override
  String get chatHowHelp => 'How can I help you today?';

  @override
  String get chatQuickQuestions => 'QUICK QUESTIONS';

  @override
  String get chatAskAppointments => 'Show my upcoming appointments.';

  @override
  String get chatAskDoctor => 'Find an available doctor.';

  @override
  String get chatAskBill => 'What is my current billing status?';

  @override
  String get chatAskBooking => 'How can I book an appointment?';

  @override
  String get chatAskDepartments => 'What departments are available?';

  @override
  String get chatHint => 'Ask anything about your hospital…';

  @override
  String get chatSend => 'Send message';

  @override
  String get chatNoReply =>
      'Sorry, I couldn\'t generate a response. Please try again.';

  @override
  String get chatHistory => 'Chat history';

  @override
  String get chatNew => 'New chat';

  @override
  String get chatHuman => 'Talk to a person';

  @override
  String get chatStop => 'Stop reply';

  @override
  String get chatBack => 'Back to the chat';

  @override
  String get chatStopped => 'You stopped this reply.';

  @override
  String get chatInterrupted =>
      'This reply was cut off before it was finished.';

  @override
  String get chatEarlier => 'Show earlier messages';

  @override
  String get chatSearch => 'Search chats';

  @override
  String get chatNoMatch => 'No chats match your search.';

  @override
  String get chatNoHistory => 'Your chats will appear here.';

  @override
  String get chatName => 'Chat name';

  @override
  String get chatSaveName => 'Save name';

  @override
  String get chatRename => 'Rename chat';

  @override
  String get chatDelete => 'Delete chat';

  @override
  String get chatDeleteAsk => 'Delete this chat?';

  @override
  String get chatDeleteYes => 'Delete';

  @override
  String get chatKeep => 'Keep';

  @override
  String get chatMore => 'Show more';

  @override
  String get chatAskToday => 'Show today\'s appointments';

  @override
  String get chatFrontDesk => 'Please ask at the hospital\'s front desk.';

  @override
  String get chatCopyPhone => 'Copy phone number';

  @override
  String get chatCopied => 'Copied';

  @override
  String get chatStillAnswering =>
      'This question is still being answered. Please wait a moment.';

  @override
  String get chatOff =>
      'The assistant is switched off. Please contact the front desk.';

  @override
  String get chatTyping => 'AI is typing';

  @override
  String get rxTitle => 'Digital Prescription Pad';

  @override
  String get rxOpen => 'Open prescription pad';

  @override
  String get rxHint =>
      'Write by hand with a stylus. This is a handwritten record, not a pharmacy order.';

  @override
  String get rxPage => 'Page';

  @override
  String get rxAddPage => 'Add page';

  @override
  String get rxDeletePage => 'Delete page';

  @override
  String get rxDeletePageAsk => 'Delete this page and its handwriting?';

  @override
  String get rxClear => 'Clear page';

  @override
  String get rxClearAsk => 'Clear everything written on this page?';

  @override
  String get rxUndo => 'Undo';

  @override
  String get rxRedo => 'Redo';

  @override
  String get rxPen => 'Pen';

  @override
  String get rxPencil => 'Pencil';

  @override
  String get rxHighlighter => 'Highlighter';

  @override
  String get rxEraser => 'Eraser';

  @override
  String get rxThickness => 'Thickness';

  @override
  String get rxFinger => 'Write with finger';

  @override
  String get rxStylusOnly => 'Stylus only';

  @override
  String get rxGuides => 'Guide labels';

  @override
  String get rxSaved => 'Saved';

  @override
  String get rxSaving => 'Saving…';

  @override
  String get rxUnsaved => 'Unsaved changes';

  @override
  String get rxOffline => 'Offline – changes stored on this device';

  @override
  String get rxFailed => 'Save failed';

  @override
  String get rxConflict => 'Changed on another device';

  @override
  String get rxConflictAsk =>
      'This page was saved from another device. Keep what you wrote here, or use the saved version?';

  @override
  String get rxKeepMine => 'Keep mine';

  @override
  String get rxUseSaved => 'Use saved';

  @override
  String get rxRecovered =>
      'Recovered handwriting that was not saved before the app closed.';

  @override
  String get rxFinalize => 'Finalize';

  @override
  String get rxFinalizeAsk =>
      'Finalize this prescription? It can no longer be edited.';

  @override
  String get rxSign => 'Sign';

  @override
  String get rxSignAsk => 'Sign this prescription as the treating doctor?';

  @override
  String get rxAmend => 'Amend';

  @override
  String get rxVoid => 'Void';

  @override
  String get rxVoidReason => 'Reason for voiding';

  @override
  String get rxPdf => 'View PDF';

  @override
  String get rxHistory => 'History';

  @override
  String get rxLoadFailed => 'The prescription pad could not be loaded.';

  @override
  String get rxReadOnly => 'Read only';

  @override
  String get rxZoomIn => 'Zoom in';

  @override
  String get rxZoomOut => 'Zoom out';

  @override
  String get rxStatusDraft => 'Draft';

  @override
  String get rxStatusFinalized => 'Finalized';

  @override
  String get rxStatusSigned => 'Signed';

  @override
  String get rxStatusVoided => 'Voided';

  @override
  String get rxLocked =>
      'This prescription was finalized or changed elsewhere and can no longer be edited here.';

  @override
  String get rxReload => 'Reload';
}
