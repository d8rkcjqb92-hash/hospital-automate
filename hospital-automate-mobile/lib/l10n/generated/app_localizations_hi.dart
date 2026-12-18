// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get accountFamily => 'परिवार सदस्य (केवल देखें)';

  @override
  String get accountPatient => 'मरीज़';

  @override
  String actingAs(String role) {
    return '$role के रूप में काम कर रहे हैं';
  }

  @override
  String get actionAiScribe => 'एआई स्क्राइब';

  @override
  String get actionBloodStock => 'रक्त स्टॉक और अनुरोध';

  @override
  String get actionCompounding => 'कंपाउंडिंग';

  @override
  String get actionCreateInvoice => 'बिल बनाएँ';

  @override
  String get actionDispenseMedicines => 'दवा दें';

  @override
  String get actionFindPatient => 'मरीज़ खोजें';

  @override
  String get actionLabResults => 'लैब रिपोर्ट';

  @override
  String get actionLabWorklist => 'लैब कार्यसूची';

  @override
  String get actionMedicineStock => 'दवा स्टॉक';

  @override
  String get actionNewAppointment => 'नया अपॉइंटमेंट';

  @override
  String get actionOpenQueue => 'कतार खोलें';

  @override
  String get actionPrescriptions => 'पर्चे';

  @override
  String get actionRegisterPatient => 'मरीज़ पंजीकृत करें';

  @override
  String get actionStartConsultation => 'परामर्श शुरू करें';

  @override
  String get actionVitalsNursing => 'वाइटल्स और नर्सिंग';

  @override
  String get actionWardBeds => 'वार्ड और बेड';

  @override
  String get addDiagnosis => 'निदान जोड़ें';

  @override
  String get addMedicine => 'दवा जोड़ें';

  @override
  String get addOneMedicine => 'कम से कम एक दवा जोड़ें।';

  @override
  String get admissionAndVisits => 'भर्ती और विज़िट';

  @override
  String get admissionReason => 'भर्ती का कारण';

  @override
  String get admitAlreadyActive =>
      'इस मरीज़ का यहाँ पहले से एक सक्रिय भर्ती है।';

  @override
  String get admitBed => 'खाली बिस्तर';

  @override
  String get admitConfirm => 'भर्ती की पुष्टि करें';

  @override
  String get admitIntro =>
      'इस मरीज़ को अपनी देखरेख में भर्ती करें। खाली बिस्तर देखने के लिए वार्ड चुनें।';

  @override
  String get admitNoBedNow => 'अभी बिस्तर नहीं (बाद में दें)';

  @override
  String get admitNoFreeBeds =>
      'अभी इस अस्पताल में कोई खाली बिस्तर नहीं। आप भर्ती करके बाद में बिस्तर दे सकते हैं।';

  @override
  String get admitPatient => 'मरीज़ को भर्ती करें';

  @override
  String get admitReason => 'भर्ती का कारण';

  @override
  String get admitReasonRequired => 'भर्ती का कारण दर्ज करें।';

  @override
  String get admittedOn => 'भर्ती की तारीख';

  @override
  String get admittingDoctor => 'भर्ती करने वाले डॉक्टर';

  @override
  String get admitWard => 'वार्ड';

  @override
  String get ageLabel => 'आयु';

  @override
  String ageYears(String age) {
    return '$age y';
  }

  @override
  String get aiApprove => 'स्वीकृत करें और सहेजें';

  @override
  String get aiApproveBody =>
      'आप पुष्टि करते हैं कि आपने हर सेक्शन पढ़कर सुधारा है। यह इस विज़िट के आपके क्लिनिकल नोट के रूप में सहेजा जाएगा। कोई पर्चा नहीं बनेगा।';

  @override
  String get aiApproveTitle => 'यह ड्राफ्ट मेडिकल रिकॉर्ड में सहेजें?';

  @override
  String get aiAudioUploaded => 'ऑडियो अपलोड हो गया';

  @override
  String get aiCnnBlocked => 'रुका हुआ';

  @override
  String get aiCnnBlockedBody =>
      'कोई प्रमाणित इमेजिंग मॉडल, डेटासेट या स्वीकृत चिकित्सा उपयोग तय नहीं है, इसलिए ऐप कोई इमेज अनुमान नहीं देता। भविष्य का हर अनुमान योग्य चिकित्सक द्वारा जाँचा जाएगा और कभी निदान नहीं होगा।';

  @override
  String get aiCnnTitle => 'इमेज अनुमान (CNN)';

  @override
  String get aiConsentLabel => 'मरीज़ इस परामर्श की रिकॉर्डिंग के लिए सहमत है';

  @override
  String get aiConsentRecorded => 'मरीज़ की सहमति दर्ज है';

  @override
  String get aiDraftApproved => 'स्वीकृत और रिकॉर्ड में सहेजा गया';

  @override
  String get aiDraftFailed =>
      'पिछला ड्राफ्ट प्रयास विफल रहा। फिर से कोशिश करें या खुद लिखें।';

  @override
  String aiDraftPending(int version) {
    return 'एआई ड्राफ्ट v$version: आपकी जाँच बाकी';
  }

  @override
  String get aiDraftRejected => 'अस्वीकृत: कुछ भी सहेजा नहीं गया';

  @override
  String get aiDrafting => 'क्लिनिकल ड्राफ्ट';

  @override
  String get aiEditHint =>
      'हर पंक्ति में एक बात। अगर चर्चा नहीं हुई तो खाली छोड़ दें।';

  @override
  String get aiEditSection => 'बदलें';

  @override
  String get aiEngineNotConfigured => 'इस सर्वर पर कॉन्फ़िगर नहीं है';

  @override
  String get aiGenerateDraft => 'ड्राफ्ट बनाएँ';

  @override
  String get aiIntro =>
      'ऐसे ड्राफ्ट जिन्हें कुछ भी सहेजने से पहले योग्य चिकित्सक जाँचते हैं।';

  @override
  String get aiLangAuto => 'पहचानें';

  @override
  String get aiLangEn => 'अंग्रेज़ी';

  @override
  String get aiLangHi => 'हिंदी';

  @override
  String get aiLangHinglish => 'हिंग्लिश';

  @override
  String get aiMicDenied => 'रिकॉर्ड करने के लिए माइक्रोफ़ोन की अनुमति चाहिए।';

  @override
  String get aiMockDraftWarning =>
      'यह ड्राफ्ट डेवलपमेंट मॉक से बना है और रिकॉर्ड में स्वीकृत नहीं हो सकता।';

  @override
  String get aiMockEngine =>
      'डेवलपमेंट मॉक: इसका टेक्स्ट कभी रिकॉर्ड में स्वीकृत नहीं हो सकता';

  @override
  String get aiNoDraftYet => 'ऑडियो ट्रांसक्राइब करें, फिर ड्राफ्ट बनाएँ।';

  @override
  String get aiNoSessions => 'अभी कोई स्क्राइब सत्र नहीं';

  @override
  String get aiNoSessionsHint =>
      'अपना कोई परामर्श खोलें और एआई स्क्राइब चुनें।';

  @override
  String get aiNoTranscriptYet =>
      'ऑडियो अपलोड करें, फिर उसे ट्रांसक्राइब करें।';

  @override
  String get aiNotConsultingDoctor =>
      'केवल इस विज़िट के परामर्श डॉक्टर ही स्क्राइब का उपयोग कर सकते हैं।';

  @override
  String get aiNotRecorded => 'इस परामर्श में दर्ज नहीं';

  @override
  String get aiNothingRecorded => 'कुछ भी रिकॉर्ड नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get aiOpenConsultations => 'परामर्श खोलें';

  @override
  String get aiProviderUnavailable =>
      'एआई सेवा उपलब्ध नहीं है। परामर्श खुद लिखें।';

  @override
  String get aiReadOnly =>
      'आप यह स्क्राइब सत्र देख सकते हैं, पर बदल नहीं सकते।';

  @override
  String get aiRecordAgain => 'फिर से रिकॉर्ड करें';

  @override
  String get aiRecordingNow => 'रिकॉर्डिंग चल रही है… सामान्य रूप से बोलें।';

  @override
  String get aiRegenerate => 'नया ड्राफ्ट';

  @override
  String get aiReject => 'ड्राफ्ट अस्वीकार करें';

  @override
  String get aiRejectBody => 'इसमें से कुछ भी रिकॉर्ड में नहीं सहेजा जाएगा।';

  @override
  String get aiRejectTitle => 'यह ड्राफ्ट अस्वीकार करें?';

  @override
  String get aiSafetyBody =>
      'हर एआई सुझाव की योग्य डॉक्टर द्वारा जाँच ज़रूरी है। एआई कभी परामर्श पूरा नहीं करता और न ही पर्चा लिखता है।';

  @override
  String get aiSafetyTitle => 'एआई का आउटपुट ड्राफ्ट है, निदान नहीं';

  @override
  String get aiSaveSection => 'सेक्शन सहेजें';

  @override
  String get aiScribeCardTitle => 'मेडिकल स्क्राइब';

  @override
  String get aiScribeTitle => 'एआई स्क्राइब';

  @override
  String get aiSecAllergies => 'एलर्जी';

  @override
  String get aiSecAssessment => 'आकलन';

  @override
  String get aiSecChiefComplaint => 'मुख्य शिकायत';

  @override
  String get aiSecExamination => 'जाँच';

  @override
  String get aiSecFollowUp => 'फ़ॉलो-अप';

  @override
  String get aiSecHistory => 'इतिहास';

  @override
  String get aiSecInvestigations => 'जाँचें (इन्वेस्टिगेशन)';

  @override
  String get aiSecMedications => 'वर्तमान दवाएँ';

  @override
  String get aiSecPlan => 'योजना';

  @override
  String get aiSecSummary => 'सारांश';

  @override
  String get aiSecSymptoms => 'लक्षण';

  @override
  String get aiSecVitals => 'वाइटल साइन';

  @override
  String get aiSessionsTitle => 'आपके स्क्राइब सत्र';

  @override
  String get aiSpeechToText => 'आवाज़ से टेक्स्ट';

  @override
  String get aiSpokenLanguage => 'बोली गई भाषा';

  @override
  String get aiStartRecording => 'रिकॉर्डिंग शुरू करें';

  @override
  String get aiStepApprove => '4. स्वीकृत करें और सहेजें';

  @override
  String get aiStepDraft => '3. ड्राफ्ट जाँचें और बदलें';

  @override
  String get aiStepRecord => '1. परामर्श रिकॉर्ड करें';

  @override
  String get aiStepTranscript => '2. ट्रांसक्रिप्ट जाँचें';

  @override
  String get aiStopRecording => 'रोकें और अपलोड करें';

  @override
  String get aiTitle => 'एआई सहायता';

  @override
  String get aiTranscribe => 'ट्रांसक्राइब करें';

  @override
  String get aiTranscriptFailed =>
      'ट्रांसक्रिप्शन विफल रहा। फिर से कोशिश करें या खुद लिखें।';

  @override
  String get aiWorking =>
      'काम चल रहा है… इसमें एक मिनट तक लग सकता है। आप यह पेज छोड़ सकते हैं; परिणाम सहेजा जाएगा।';

  @override
  String get allergiesTitle => 'एलर्जी';

  @override
  String get allergyAdd => 'एलर्जी जोड़ें';

  @override
  String get allergyCategory => 'प्रकार';

  @override
  String get allergyCategoryDrug => 'दवा';

  @override
  String get allergyCategoryEnvironmental => 'पर्यावरणीय';

  @override
  String get allergyCategoryFood => 'भोजन';

  @override
  String get allergyCategoryOther => 'अन्य';

  @override
  String get allergyMarkNone => 'दर्ज करें: कोई ज्ञात एलर्जी नहीं';

  @override
  String get allergyMarkUnknown => 'दर्ज करें: पता नहीं';

  @override
  String get allergyName => 'किससे एलर्जी (दवा, भोजन…)';

  @override
  String get allergyNameRequired => 'मरीज़ को किससे एलर्जी है, दर्ज करें।';

  @override
  String get allergyNoneBlocked =>
      'एक एलर्जी दर्ज है, इसलिए \'कोई ज्ञात एलर्जी नहीं\' दर्ज नहीं हो सकता।';

  @override
  String get allergyReaction => 'प्रतिक्रिया';

  @override
  String get allergySeverity => 'गंभीरता';

  @override
  String get allergyStatusNone => 'कोई ज्ञात एलर्जी नहीं';

  @override
  String get allergyStatusRecorded => 'एलर्जी है';

  @override
  String get allergyStatusUnknown => 'पता नहीं (अभी पूछा नहीं)';

  @override
  String get alreadyDispensed => 'यह पर्चा पहले ही दिया जा चुका है।';

  @override
  String get amountPaid => 'भुगतान किया';

  @override
  String get anotherDoctorsVisit =>
      'यह किसी दूसरे डॉक्टर की विज़िट है। आप इसे पढ़ सकते हैं, पर इसमें जोड़ नहीं सकते।';

  @override
  String get appName => 'HMS';

  @override
  String get appSettingsIntro => 'इस डिवाइस की सेटिंग्स।';

  @override
  String get appSubtitle => 'अस्पताल प्रबंधन';

  @override
  String get appointmentChangesAtHospital =>
      'अपॉइंटमेंट रद्द करने या बदलने के लिए कृपया अस्पताल के रिसेप्शन से संपर्क करें।';

  @override
  String get appointmentDetails => 'अपॉइंटमेंट विवरण';

  @override
  String get appointmentId => 'अपॉइंटमेंट आईडी';

  @override
  String get appointmentStatus => 'अपॉइंटमेंट की स्थिति';

  @override
  String get appointmentsIntro => 'चुने गए अस्पताल में आपकी बुकिंग।';

  @override
  String assignedForShift(String shift) {
    return 'आपको सौंपा गया · $shift';
  }

  @override
  String get assignedToMe => 'मुझे सौंपे गए';

  @override
  String get atLeast8Characters => 'कम से कम 8 अक्षर।';

  @override
  String atMost(int count) {
    return 'अधिकतम $count';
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
      'यह खाता बंद है। अपने अस्पताल प्रशासक से संपर्क करें।';

  @override
  String get authChallengeExpired =>
      'साइन इन का चरण समाप्त हो गया। फिर से पासवर्ड दर्ज करें।';

  @override
  String get authDobRequired => 'अपनी जन्म तिथि दर्ज करें।';

  @override
  String get authHospitalRequired =>
      'वह अस्पताल चुनें जहाँ आप पंजीकरण करना चाहते हैं।';

  @override
  String get authRegistrationUnavailable =>
      'इन विवरणों से खाता नहीं बन सका। यदि आपका खाता पहले से है, तो साइन इन करें या पासवर्ड रीसेट करें।';

  @override
  String get authEmailNotVerified =>
      'आपका ईमेल अभी सत्यापित नहीं है। सत्यापन के लिए ईमेल OTP भेजें।';

  @override
  String get authEmailSendFailed =>
      'सत्यापन ईमेल नहीं भेजा जा सका। बाद में फिर कोशिश करें।';

  @override
  String get authFamilyNotAvailable =>
      'आपके मोबाइल नंबर के लिए यह परिवार की पहुँच उपलब्ध नहीं है।';

  @override
  String get authFamilyTicketExpired =>
      'आपका साइन-इन समाप्त हो गया है। नया कोड मँगाएँ।';

  @override
  String get authFieldsRequired =>
      'अपना यूज़रनेम या ईमेल और पासवर्ड दर्ज करें।';

  @override
  String get authGoogleFailed =>
      'Google से साइन-इन नहीं हुआ। फिर से कोशिश करें, या साइन-इन का दूसरा तरीका अपनाएँ।';

  @override
  String get authGoogleNotSetUp =>
      'इस ऐप में Google साइन-इन अभी सेट नहीं है। साइन-इन का दूसरा तरीका अपनाएँ।';

  @override
  String get authInvalidCredentials => 'यूज़रनेम, ईमेल या पासवर्ड सही नहीं है।';

  @override
  String get authInvalidDob => 'जन्म तिथि सही नहीं है।';

  @override
  String get authInvalidEmail => 'सही ईमेल पता दर्ज करें।';

  @override
  String get authInvalidOtp => 'कोड सही नहीं है।';

  @override
  String get authInvalidPhone => 'सही 10 अंकों का मोबाइल नंबर दर्ज करें।';

  @override
  String get authLockedOut =>
      'बहुत अधिक असफल प्रयास। 15 मिनट बाद फिर कोशिश करें या पासवर्ड रीसेट करें।';

  @override
  String get authNameRequired => 'अपना पूरा नाम दर्ज करें।';

  @override
  String get authNotAllowed => 'इस खाते के लिए यह साइन इन मान्य नहीं है।';

  @override
  String get authNotStaff =>
      'यह सक्रिय स्टाफ़ खाता नहीं है। मरीज़ मरीज़ पोर्टल पर साइन इन करते हैं।';

  @override
  String get authOtpCooldown => 'नया कोड मँगाने से पहले एक मिनट रुकें।';

  @override
  String get authOtpExpired => 'कोड की समय-सीमा खत्म हो गई। नया कोड मँगाएँ।';

  @override
  String get authOtpLocked =>
      'बहुत अधिक गलत कोड। 15 मिनट बाद फिर से साइन इन करें।';

  @override
  String get authOtpRequiredUnavailable =>
      'इस सर्वर पर एसएमएस कोड ज़रूरी है, पर एसएमएस सेट नहीं है। अपने अस्पताल प्रशासक से संपर्क करें।';

  @override
  String get authPasswordMismatch => 'पासवर्ड और पुष्टि पासवर्ड मेल नहीं खाते।';

  @override
  String get authPasswordRejected =>
      'यह पासवर्ड स्वीकार नहीं हुआ। लंबा और कम सामान्य पासवर्ड चुनें।';

  @override
  String get authPasswordTooShort =>
      'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए।';

  @override
  String get authResetCodeInvalid =>
      'कोड सही नहीं है या उसकी समय-सीमा खत्म हो गई है।';

  @override
  String get authResetUnavailable =>
      'इस सर्वर पर पासवर्ड रीसेट सेट नहीं है। अपने अस्पताल प्रशासक से संपर्क करें।';

  @override
  String get authSmsUnavailable =>
      'इस सर्वर पर एसएमएस कोड सेट नहीं है। साइन इन का दूसरा तरीका अपनाएँ या अस्पताल से संपर्क करें।';

  @override
  String get authStaffInviteOnly =>
      'स्टाफ़ खाते आपका अस्पताल बनाता है। उसके प्रशासक से निमंत्रण माँगें।';

  @override
  String get authStaffUseStaffLogin =>
      'स्टाफ़ खाते स्टाफ़ पोर्टल पर साइन इन करते हैं।';

  @override
  String get authTooManyRequests =>
      'बहुत अधिक प्रयास। कृपया बाद में फिर कोशिश करें।';

  @override
  String get authUnsupportedAccount =>
      'यह खाता मोबाइल ऐप में नहीं चल सकता। वेब ऐप का उपयोग करें।';

  @override
  String get authorNotRecorded => 'लेखक दर्ज नहीं';

  @override
  String get availabilityDone => 'पूरा दिया गया';

  @override
  String get availabilityInStock => 'स्टॉक में';

  @override
  String get availabilityNone => 'स्टॉक में नहीं';

  @override
  String get availabilityShort => 'पर्याप्त स्टॉक नहीं';

  @override
  String get availabilitySplit => 'कई बैच चाहिए';

  @override
  String get awaitingBed => 'बेड की प्रतीक्षा';

  @override
  String get awaitingVerification => 'सत्यापन बाकी';

  @override
  String get back => 'वापस';

  @override
  String get backToEmailLogin => 'ईमेल लॉगिन पर वापस';

  @override
  String get backToHome => 'होम पर वापस जाएँ';

  @override
  String get backToSignIn => 'साइन इन पर वापस';

  @override
  String get backend => 'बैकएंड';

  @override
  String get balanceDue => 'बकाया';

  @override
  String get batch => 'बैच';

  @override
  String batchCode(String batch) {
    return 'बैच $batch';
  }

  @override
  String get bedAvailable => 'उपलब्ध';

  @override
  String get bedCleaning => 'सफ़ाई हो रही है';

  @override
  String get bedMaintenance => 'रखरखाव में';

  @override
  String bedNumber(String bed) {
    return 'बेड $bed';
  }

  @override
  String get bedOccupied => 'भरा हुआ';

  @override
  String get bedReserved => 'आरक्षित';

  @override
  String bedsOccupiedOf(String occupied, String total) {
    return '$total में से $occupied भरे';
  }

  @override
  String get billDate => 'बिल की तारीख';

  @override
  String get billTotal => 'कुल';

  @override
  String get billingAmount => 'राशि';

  @override
  String get billingAmountInvalid =>
      'रुपये में राशि लिखें, जैसे 500 या 499.50।';

  @override
  String get billingAmountRefused =>
      'अस्पताल प्रणाली ने यह राशि स्वीकार नहीं की। बकाया जाँचें और फिर कोशिश करें।';

  @override
  String billingAmountTooHigh(String limit) {
    return 'राशि बकाया ($limit) से अधिक है।';
  }

  @override
  String get billingAnyDate => 'कोई भी तारीख';

  @override
  String get billingBackToDesk => 'बिलिंग पर वापस';

  @override
  String get billingBackToInvoice => 'बिल पर वापस';

  @override
  String get billingChargeConsultation => 'परामर्श';

  @override
  String get billingChargeLaboratory => 'प्रयोगशाला';

  @override
  String get billingChargeOther => 'अन्य शुल्क';

  @override
  String get billingChargePharmacy => 'फार्मेसी';

  @override
  String get billingChoosePatient => 'नाम, फ़ोन या UHID से खोजकर मरीज़ चुनें।';

  @override
  String get billingClearDates => 'तारीखें हटाएँ';

  @override
  String billingConfirmPayment(
    String amount,
    String method,
    String invoice,
    String patient,
  ) {
    return 'बिल $invoice ($patient) के लिए $method से प्राप्त $amount दर्ज करें? यह काउंटर पर पहले से मिली राशि दर्ज करता है; इससे किसी से पैसा नहीं लिया जाता।';
  }

  @override
  String get billingConfirmPaymentTitle => 'यह भुगतान दर्ज करें?';

  @override
  String billingConfirmRefund(String amount, String method, String invoice) {
    return 'बिल $invoice पर $method से $amount की वापसी दर्ज करें? वापसी बाद में बदली या हटाई नहीं जा सकती।';
  }

  @override
  String get billingConfirmRefundTitle => 'यह वापसी दर्ज करें?';

  @override
  String get billingCountsUnavailable => 'बिलिंग आँकड़े लोड नहीं हो सके';

  @override
  String get billingCreateInvoice => 'बिल बनाएँ';

  @override
  String get billingCreateNotAllowed =>
      'इस अस्पताल में आपकी भूमिका बिल नहीं बना सकती।';

  @override
  String get billingDeskIntro =>
      'चुने गए अस्पताल के बिल और भुगतान। कुल और बकाया अस्पताल प्रणाली से आते हैं।';

  @override
  String get billingDiscount => 'छूट';

  @override
  String get billingDiscountHint =>
      'GST से पहले घटाई जाती है, जैसा अस्पताल प्रणाली गणना करती है।';

  @override
  String get billingDiscountRefused =>
      'छूट ऋणात्मक या कर से पहले के बिल से अधिक नहीं हो सकती।';

  @override
  String billingDue(String amount) {
    return 'बकाया $amount';
  }

  @override
  String get billingFromPharmacy => 'फार्मेसी से';

  @override
  String get billingGstPercent => 'GST %';

  @override
  String billingGstRate(String rate) {
    return 'GST $rate%';
  }

  @override
  String get billingInvoiceClosed =>
      'यह बिल रद्द या बंद है, इसलिए इस पर कोई राशि दर्ज नहीं हो सकती।';

  @override
  String get billingInvoiceMaybeCreated =>
      'अस्पताल प्रणाली से जवाब नहीं आया, इसलिए बिल शायद बन गया हो। दोबारा बनाने से पहले बिल सूची देखें।';

  @override
  String get billingInvoiceTitle => 'बिल';

  @override
  String get billingInvoices => 'बिल';

  @override
  String get billingItems => 'मदें';

  @override
  String get billingKeyReused =>
      'यह अनुरोध पहले ही किसी और रिकॉर्ड के लिए उपयोग हो चुका है। बिल पर वापस जाकर फिर से शुरू करें।';

  @override
  String billingLatestRecords(int count) {
    return 'नवीनतम $count रिकॉर्ड';
  }

  @override
  String get billingLineDescription => 'विवरण';

  @override
  String get billingLineDescriptionRequired => 'शुल्क का विवरण लिखें।';

  @override
  String billingLineNumber(int number) {
    return 'मद $number';
  }

  @override
  String get billingNetOfRefunds => 'वापसी के बाद';

  @override
  String get billingNewInvoice => 'नया बिल';

  @override
  String get billingNewInvoiceIntro =>
      'मरीज़ चुनें और शुल्क जोड़ें। कर, कुल और बिल संख्या अस्पताल प्रणाली तय करती है।';

  @override
  String get billingNoGateway => 'भुगतान काउंटर पर दर्ज होते हैं';

  @override
  String get billingNoGatewayBody =>
      'कोई ऑनलाइन भुगतान गेटवे नहीं है। नकद, UPI, कार्ड या बैंक ट्रांसफ़र राशि मिलने के बाद ही दर्ज करें। यहाँ कुछ भी लंबित या विफल नहीं है: हर रिकॉर्ड एक पुष्ट रसीद है।';

  @override
  String get billingNoInvoicesMatch => 'इन फ़िल्टर से कोई बिल मेल नहीं खाता';

  @override
  String get billingNoItems => 'इस बिल में कोई मद नहीं है।';

  @override
  String get billingOpenInvoiceList => 'बिल सूची खोलें';

  @override
  String get billingPatientSearchHint => 'नाम, फ़ोन या UHID से मरीज़ खोजें';

  @override
  String get billingPaymentIntro => 'इस बिल के लिए काउंटर पर प्राप्त राशि।';

  @override
  String get billingPaymentKind => 'भुगतान';

  @override
  String get billingPaymentMethod => 'भुगतान का तरीका';

  @override
  String get billingPaymentNotAllowed =>
      'आपकी भूमिका इस बिल पर भुगतान दर्ज नहीं कर सकती।';

  @override
  String get billingPaymentRecorded => 'अस्पताल प्रणाली ने भुगतान दर्ज किया';

  @override
  String get billingPayments => 'भुगतान';

  @override
  String get billingPaymentsRecorded => 'दर्ज भुगतान';

  @override
  String get billingPharmacyAutomatic =>
      'फार्मेसी द्वारा बेची गई दवाओं का बिल अपने आप बनता है, इसलिए वे यहाँ नहीं जोड़ी जातीं।';

  @override
  String get billingPrintOnWeb =>
      'छपे बिल और PDF वेब ऐप से बनते हैं; फ़ोन के लिए अस्पताल प्रणाली में बिल PDF नहीं है।';

  @override
  String get billingQuantityInvalid =>
      'मात्रा कम से कम 1 की पूर्ण संख्या होनी चाहिए।';

  @override
  String get billingReceipt => 'रसीद संख्या';

  @override
  String get billingRecordPayment => 'भुगतान दर्ज करें';

  @override
  String get billingRecordRefund => 'वापसी दर्ज करें';

  @override
  String get billingReference => 'लेन-देन संदर्भ';

  @override
  String get billingReferenceHint =>
      'UPI लेन-देन ID, कार्ड पर्ची या ट्रांसफ़र संख्या। कभी कार्ड नंबर, CVV या PIN नहीं।';

  @override
  String get billingRefundIntro => 'इस बिल पर मरीज़ को लौटाई गई राशि।';

  @override
  String get billingRefundNotAllowed =>
      'आपकी भूमिका इस बिल पर वापसी दर्ज नहीं कर सकती।';

  @override
  String get billingRefundReason => 'वापसी का कारण';

  @override
  String get billingRefundReasonRequired => 'वापसी का कारण लिखें।';

  @override
  String get billingRefundRecorded => 'अस्पताल प्रणाली ने वापसी दर्ज की';

  @override
  String billingRefundTooHigh(String limit) {
    return 'वापसी प्राप्त राशि ($limit) से अधिक नहीं हो सकती।';
  }

  @override
  String get billingRefunds => 'वापसियाँ';

  @override
  String get billingRefused =>
      'अस्पताल प्रणाली ने इसे स्वीकार नहीं किया। रीफ़्रेश करके फिर कोशिश करें।';

  @override
  String get billingRemoveLine => 'मद हटाएँ';

  @override
  String get billingSearchHint => 'बिल संख्या, मरीज़ या UHID खोजें';

  @override
  String get billingServerTotals =>
      'बिल बनाते समय कर, कुल और बिल संख्या अस्पताल प्रणाली गणना करती है।';

  @override
  String get billingSubtotal => 'उप-योग';

  @override
  String get billingTax => 'कर (GST)';

  @override
  String get billingTaxRateInvalid => 'GST 0 से 100 प्रतिशत के बीच होना चाहिए।';

  @override
  String get billingTotalInvoices => 'बिल';

  @override
  String get billingUnitPrice => 'इकाई मूल्य';

  @override
  String get billsIntro => 'बिल और उन पर दर्ज भुगतान।';

  @override
  String get billsWithBalance => 'बकाया वाले बिल';

  @override
  String get bmi => 'बीएमआई';

  @override
  String get bmiByServer =>
      'बीएमआई अस्पताल प्रणाली वज़न (किग्रा) और ऊँचाई (सेमी) से निकालती है: किग्रा ÷ मी²।';

  @override
  String get bookAppointment => 'अपॉइंटमेंट बुक करें';

  @override
  String get bookAppointmentIntro => 'डॉक्टर, तारीख और खाली समय चुनें।';

  @override
  String get bookingConfirmed => 'अपॉइंटमेंट बुक हो गया';

  @override
  String get bookingConfirmedBody =>
      'अस्पताल ने आपकी बुकिंग दर्ज कर ली है। कृपया अपने समय से थोड़ा पहले पहुँचें।';

  @override
  String get bookingDateInvalid =>
      'यह तारीख बुक नहीं हो सकती। बुकिंग अवधि के भीतर की तारीख चुनें।';

  @override
  String get bookingDoctorUnavailable =>
      'यह डॉक्टर ऑनलाइन बुकिंग नहीं ले रहे। दूसरे डॉक्टर चुनें।';

  @override
  String get bookingLimitReached =>
      'आपके पास पहले से अधिकतम आगामी अपॉइंटमेंट हैं। पहले अस्पताल में किसी एक में जाएँ या रद्द कराएँ।';

  @override
  String get bookingNoHospital =>
      'आप अभी किसी अस्पताल में पंजीकृत नहीं हैं। पहले रिसेप्शन पर पंजीकरण कराएँ।';

  @override
  String get bookingRejected =>
      'अस्पताल यह बुकिंग स्वीकार नहीं कर सका। विवरण जाँचकर फिर कोशिश करें।';

  @override
  String get bookingSlotTaken =>
      'यह समय अभी किसी और ने बुक कर लिया। कृपया दूसरा समय चुनें।';

  @override
  String get bookingSlotUnavailable =>
      'यह समय अब उपलब्ध नहीं है। कृपया दूसरा समय चुनें।';

  @override
  String get bpNeedsBoth =>
      'सिस्टोलिक और डायस्टोलिक दोनों रक्तचाप भरें, या कोई नहीं।';

  @override
  String get calledPatients => 'बुलाए गए';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get careTasks => 'देखभाल कार्य';

  @override
  String get category => 'श्रेणी';

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String chargedOnBill(String invoice, String total) {
    return 'बिल $invoice में जोड़ा गया ($total)।';
  }

  @override
  String get checkAgain => 'फिर से जाँचें';

  @override
  String get checkAndSavePrescription => 'सुरक्षा जाँचें और पर्चा सहेजें';

  @override
  String get checkDispenseLines => 'देने से पहले ये पंक्तियाँ जाँचें';

  @override
  String get checkPatientBeforeDose =>
      'पुष्टि से पहले मरीज़ का नाम और आईडी, दवा, खुराक और मार्ग मरीज़ से मिलाएँ।';

  @override
  String checkTheseFields(String fields) {
    return 'कृपया जाँचें: $fields';
  }

  @override
  String get checking => 'जाँच हो रही है…';

  @override
  String get checkingConnection => 'कनेक्शन जाँचा जा रहा है…';

  @override
  String get chooseDateOfBirth => 'जन्म तिथि चुनें';

  @override
  String get chooseDoctorFirst => 'खाली समय देखने के लिए डॉक्टर चुनें।';

  @override
  String get clinicalHistory => 'नैदानिक इतिहास';

  @override
  String get clinicalNotes => 'नैदानिक नोट्स';

  @override
  String get close => 'बंद करें';

  @override
  String get closeNavigation => 'मेन्यू बंद करें';

  @override
  String get codeFromSms => 'एसएमएस से आया कोड';

  @override
  String get codeResent => 'नया कोड भेजा गया।';

  @override
  String codeSentToMobile(String maskedPhone) {
    return 'हमने आपके मोबाइल ($maskedPhone) पर 6 अंकों का कोड भेजा है।';
  }

  @override
  String get collapseSidebar => 'साइडबार छोटा करें';

  @override
  String get comments => 'टिप्पणी';

  @override
  String get completeConsultation => 'परामर्श पूरा करें';

  @override
  String get completeConsultationBody =>
      'विज़िट पूरी के रूप में दर्ज होगी। सहेजे गए रिकॉर्ड वैसे ही रहेंगे।';

  @override
  String get completeConsultationTitle => 'यह परामर्श पूरा करें?';

  @override
  String get completeTask => 'पूरा करें';

  @override
  String get completeTaskTitle => 'क्या यह कार्य पूरा चिह्नित करें?';

  @override
  String get completedToday => 'आज पूरे हुए';

  @override
  String get confirm => 'पुष्टि करें';

  @override
  String get confirmBooking => 'बुकिंग पक्की करें';

  @override
  String get confirmDispenseTitle => 'क्या ये दवाएँ दें?';

  @override
  String get confirmGiveTitle => 'क्या यह खुराक दी गई दर्ज करें?';

  @override
  String get confirmHoldTitle => 'क्या यह खुराक रोकें?';

  @override
  String get confirmMissedTitle => 'क्या यह खुराक छूटी दर्ज करें?';

  @override
  String get confirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get confirmRefuseTitle =>
      'क्या दर्ज करें कि मरीज़ ने यह खुराक मना की?';

  @override
  String get consultationIntro =>
      'आपकी विज़िट। वाइटल्स, नोट्स, निदान, पर्चे और लैब ऑर्डर दर्ज करने के लिए कोई विज़िट खोलें।';

  @override
  String get consultationQueueHint =>
      'कतार टोकन कतार पेज पर आगे बढ़ाए जाते हैं।';

  @override
  String get continueAction => 'आगे बढ़ें';

  @override
  String get continueSaving => 'जारी रखें और सहेजें';

  @override
  String get continueWithGoogle => 'Google से जारी रखें';

  @override
  String countPending(String count) {
    return '$count बाकी';
  }

  @override
  String get createAccount => 'खाता बनाएँ';

  @override
  String get currentPrescriptions => 'चालू पर्चे';

  @override
  String get dashboardLoadFailed => 'डैशबोर्ड के आँकड़े लोड नहीं हो सके';

  @override
  String get date => 'तारीख';

  @override
  String get dateOfBirth => 'जन्म तिथि';

  @override
  String get department => 'विभाग';

  @override
  String get departments => 'विभाग';

  @override
  String get departmentsIntro =>
      'हर विभाग का काम सही स्टाफ़ सदस्य के साइन इन करने पर खुलता है।';

  @override
  String get deptAppointmentsText => 'Bookings and the daily schedule.';

  @override
  String get deptBillingText => 'Invoices and payments.';

  @override
  String get deptBloodBank => 'ब्लड बैंक';

  @override
  String get deptBloodBankText => 'Blood stock and requests.';

  @override
  String get deptConsultationText => 'Doctors\' clinical work.';

  @override
  String get deptDescription => 'विवरण';

  @override
  String get deptEmergencyText => 'Triage and emergency care.';

  @override
  String get deptHead => 'विभागाध्यक्ष';

  @override
  String get deptIntro => 'इस अस्पताल के विभाग।';

  @override
  String get deptInventoryText => 'Store, suppliers and purchase orders.';

  @override
  String get deptLaboratoryText => 'Samples, results and reports.';

  @override
  String get deptNone => 'अभी कोई विभाग नहीं बनाया गया है।';

  @override
  String get deptNursing => 'नर्सिंग';

  @override
  String get deptNursingText => 'Vitals, nursing notes and medication rounds.';

  @override
  String get deptPatientsText => 'Registration and patient records.';

  @override
  String get deptPharmacyText => 'Dispensing and medicine stock.';

  @override
  String get deptQueue => 'ओपीडी कतार';

  @override
  String get deptQueueText => 'Tokens and consultation flow.';

  @override
  String get deptReportsText => 'Hospital statistics.';

  @override
  String get deptWards => 'Wards and beds';

  @override
  String get deptWardsText => 'Admissions, beds and discharge.';

  @override
  String get diagnoses => 'निदान';

  @override
  String get diagnosisName => 'निदान';

  @override
  String get diagnosisNameRequired => 'निदान दर्ज करें।';

  @override
  String get diagnosisType => 'प्रकार';

  @override
  String get dischargeCondition => 'छुट्टी के समय स्थिति';

  @override
  String get dischargeFinalDiagnosis => 'अंतिम निदान';

  @override
  String get dischargeFinalize => 'सारांश अंतिम करें';

  @override
  String get dischargeFinalizeBody =>
      'इसके बाद सारांश बदला नहीं जा सकता, और मरीज़ इसे अपने इतिहास में देखेंगे।';

  @override
  String get dischargeFinalizeTitle => 'छुट्टी सारांश अंतिम करें?';

  @override
  String get dischargeFollowUp => 'फ़ॉलो-अप निर्देश';

  @override
  String get dischargeMedications => 'छुट्टी की दवाएँ';

  @override
  String get dischargeNotes => 'अस्पताल में उपचार और अन्य टिप्पणियाँ';

  @override
  String get dischargePlanTitle => 'छुट्टी योजना';

  @override
  String get dischargeSaved => 'अस्पताल प्रणाली ने सहेज लिया।';

  @override
  String get dischargeSavePlan => 'योजना सहेजें';

  @override
  String get dischargeSaveSummary => 'सारांश ड्राफ़्ट सहेजें';

  @override
  String get dischargeSummaryFinalized =>
      'डॉक्टर ने अंतिम कर दिया। अब बदला नहीं जा सकता।';

  @override
  String get dischargeSummaryRequired =>
      'अंतिम निदान और छुट्टी के समय स्थिति दर्ज करें।';

  @override
  String get dischargeSummaryTitle => 'छुट्टी सारांश लिखें';

  @override
  String get dispense => 'दवा दें';

  @override
  String dispenseNoBatch(String medicine) {
    return '$medicine: स्टॉक बैच चुनें';
  }

  @override
  String dispenseNoReason(String medicine) {
    return '$medicine: विकल्प देने का कारण लिखें';
  }

  @override
  String get dispenseNothingChosen => 'कम से कम एक दवा की मात्रा भरें।';

  @override
  String get dispenseOutcomeUnknown =>
      'अस्पताल सिस्टम से संपर्क नहीं हुआ, इसलिए पता नहीं कि दवाएँ दी गईं या नहीं। पर्चा फिर से लोड किया गया है: दोबारा कोशिश से पहले वितरण इतिहास देखें।';

  @override
  String get dispenseRefused =>
      'अस्पताल सिस्टम ने यह वितरण अस्वीकार किया (स्टॉक, मात्रा, समाप्ति या विकल्प जाँच)। कुछ नहीं दिया गया; स्टॉक फिर से लोड किया गया है।';

  @override
  String dispenseTooMany(String medicine, int count) {
    return '$medicine: अधिकतम $count ही दी जा सकती है';
  }

  @override
  String get dispensedInFull =>
      'पूरा दिया गया। स्टॉक अस्पताल सिस्टम ने अपडेट किया।';

  @override
  String get dispensedInPart =>
      'पर्चे का कुछ हिस्सा दिया गया; बाकी बाद में दिया जा सकता है।';

  @override
  String get dispensingHistory => 'वितरण इतिहास';

  @override
  String get doctor => 'डॉक्टर';

  @override
  String get doctorAppointmentsIntro =>
      'चुने गए अस्पताल में आपके साथ की बुकिंग।';

  @override
  String get doctorLabIntro =>
      'आपकी देखरेख वाले मरीज़ों की लैब जाँचें। मान प्रयोगशाला के जारी करने के बाद दिखते हैं।';

  @override
  String get doctorPatientsIntro =>
      'नाम, मोबाइल नंबर या यूएचआईडी से अपनी देखरेख वाले मरीज़ को खोजें।';

  @override
  String get doctorPrescriptionsIntro => 'आपकी देखरेख वाले मरीज़ों के पर्चे।';

  @override
  String get doctorProfileMissing =>
      'इस अस्पताल में आपके खाते से कोई डॉक्टर प्रोफ़ाइल जुड़ी नहीं है। अस्पताल प्रशासक से पूछें।';

  @override
  String get doctorQueueIntro =>
      'आज आपके मरीज़। यह पेज खुला रहने पर हर 30 सेकंड में फिर जाँचता है।';

  @override
  String get documentsIntro => 'अस्पताल द्वारा आपके साथ साझा किए गए दस्तावेज़।';

  @override
  String get documentsViewOnWeb =>
      'ऐप में फ़ाइल खोलना अभी उपलब्ध नहीं है। उन्हें खोलने के लिए वेब पर मरीज़ पोर्टल का उपयोग करें।';

  @override
  String get dosage => 'खुराक';

  @override
  String get doseDue => 'बाकी';

  @override
  String doseDueAt(String time) {
    return 'देय $time';
  }

  @override
  String get doseExcluded => 'डॉक्टर ने हटाई';

  @override
  String get doseGiven => 'दी गई';

  @override
  String get doseHeld => 'रोकी गई';

  @override
  String get doseMissed => 'छूटी';

  @override
  String get doseNotRecorded =>
      'यह खुराक दर्ज नहीं हुई: यह पहले ही दर्ज थी (शायद किसी और नर्स ने) या डॉक्टर का आदेश अब लागू नहीं है। सूची ताज़ा की गई है।';

  @override
  String get doseOutcomeUnknown =>
      'अस्पताल सिस्टम से संपर्क नहीं हुआ, इसलिए पता नहीं कि खुराक दर्ज हुई या नहीं। सूची ताज़ा की गई है: दोबारा कोशिश से पहले जाँचें।';

  @override
  String doseOverdueAt(String time) {
    return '$time से देर';
  }

  @override
  String doseRecorded(String medicine, String status, String time) {
    return '$medicine: $time पर $status, अस्पताल सिस्टम ने पुष्टि की।';
  }

  @override
  String get doseRefused => 'मना की';

  @override
  String get doseVomited => 'उल्टी हुई';

  @override
  String get dosesDue => 'बाकी खुराकें';

  @override
  String get dosesOverdue => 'देर से';

  @override
  String get draft => 'मसौदा';

  @override
  String get drugSchedule => 'दवा अनुसूची';

  @override
  String get duration => 'अवधि';

  @override
  String get email => 'ईमेल';

  @override
  String get emailCodeNotSent =>
      'सत्यापन ईमेल नहीं भेजा जा सका। अस्पताल से ईमेल सेटिंग जाँचने को कहें।';

  @override
  String get emailCodeSent =>
      'अगर इस ईमेल से मरीज़ खाता है, तो उस पर सत्यापन कोड भेजा गया है।';

  @override
  String get emailLoginIntro =>
      'अपने मरीज़ खाते का ईमेल और पासवर्ड उपयोग करें।';

  @override
  String get emailNotVerifiedSendOtp => 'ईमेल सत्यापित नहीं? ईमेल OTP भेजें';

  @override
  String get emailOtpIntro => 'हम आपके पंजीकृत ईमेल पर सत्यापन कोड भेजेंगे।';

  @override
  String get emailVerifiedSignIn =>
      'ईमेल सत्यापित हो गया। अब अपने ईमेल और पासवर्ड से साइन इन करें।';

  @override
  String get emergencyContact => 'आपातकालीन संपर्क';

  @override
  String get emergencyVisitsToday => 'आज की आपातकालीन विज़िट';

  @override
  String get enter10DigitNumber => '10 अंकों का नंबर लिखें';

  @override
  String get enterAtLeastOneVital => 'कम से कम एक माप दर्ज करें।';

  @override
  String get enterTheCode => 'कोड दर्ज करें';

  @override
  String get erActiveNow => 'अभी आपातकालीन विभाग में';

  @override
  String get erAddNote => 'नोट जोड़ें';

  @override
  String get erAdmitHint =>
      'सर्वर बिस्तर देगा और आपातकालीन विज़िट को भर्ती के रूप में बंद करेगा।';

  @override
  String get erAdmitToIpd => 'आईपीडी में भर्ती करें';

  @override
  String get erAdmitted => 'अस्पताल प्रणाली ने भर्ती बना दी।';

  @override
  String get erAlreadyAdmitted => 'इस मरीज़ की पहले से एक खुली भर्ती है:';

  @override
  String get erArrival => 'आगमन';

  @override
  String get erAttendingDoctor => 'उपचार करने वाले डॉक्टर';

  @override
  String get erBp => 'बीपी';

  @override
  String get erChiefComplaint => 'मुख्य शिकायत';

  @override
  String get erChiefComplaintRequired => 'मुख्य शिकायत लिखें।';

  @override
  String get erCompleteTriage => 'ट्राइएज पूरा करें';

  @override
  String get erConsultationStarted => 'परामर्श शुरू हुआ';

  @override
  String get erDetails => 'विज़िट का विवरण';

  @override
  String get erDischarge => 'आपातकालीन विभाग से छुट्टी';

  @override
  String get erDischargeDiagnosis => 'छुट्टी के समय निदान';

  @override
  String get erDischargeWarning =>
      'छुट्टी के बाद विज़िट बंद हो जाती है और यहाँ दोबारा नहीं खोली जा सकती।';

  @override
  String get erDischarged => 'छुट्टी अस्पताल प्रणाली में सहेजी गई।';

  @override
  String get erFilterActive => 'सक्रिय';

  @override
  String get erFilterClosed => 'बंद';

  @override
  String get erFollowUp => 'फ़ॉलो-अप निर्देश';

  @override
  String get erGcs => 'ग्लासगो कोमा स्केल';

  @override
  String get erGiven => 'दी गई';

  @override
  String get erIntro => 'आपातकालीन विभाग के मरीज़, सबसे ज़रूरी पहले।';

  @override
  String erKeepDoctor(String name) {
    return '$name को ही रखें';
  }

  @override
  String get erLeftEr => 'आपातकालीन विभाग से गए';

  @override
  String get erMedicationsSection => 'दवाइयाँ';

  @override
  String get erNextSteps => 'अगले कदम';

  @override
  String get erNoActiveVisits => 'अभी आपातकालीन विभाग में कोई मरीज़ नहीं है।';

  @override
  String get erNoDoctorYet => 'कोई डॉक्टर तय नहीं';

  @override
  String get erNoMedications => 'कोई दवा दर्ज नहीं।';

  @override
  String get erNoNotes => 'अभी कोई नोट नहीं।';

  @override
  String get erNoOrders => 'कोई ऑर्डर नहीं।';

  @override
  String get erNoPatientMatch => 'इस अस्पताल में कोई मरीज़ नहीं मिला।';

  @override
  String get erNoVisits => 'कोई आपातकालीन विज़िट नहीं।';

  @override
  String get erNoVitals => 'कोई वाइटल्स दर्ज नहीं।';

  @override
  String get erNotGiven => 'अभी नहीं दी गई';

  @override
  String get erNotTriaged => 'अभी ट्राइएज नहीं हुआ।';

  @override
  String get erNote => 'नोट';

  @override
  String get erNoteHint =>
      'नोट स्थायी रूप से रखे जाते हैं और बदले नहीं जा सकते।';

  @override
  String get erNoteRequired => 'नोट लिखें।';

  @override
  String get erNoteSaved => 'नोट अस्पताल प्रणाली में सहेजा गया।';

  @override
  String get erNotes => 'नोट';

  @override
  String get erOpenAdmission => 'भर्ती खोलें';

  @override
  String get erOrdersSection => 'ऑर्डर';

  @override
  String get erPainScore => 'दर्द स्कोर';

  @override
  String get erReadOnly =>
      'आप आपातकालीन विज़िट देख सकते हैं। बदलाव के लिए इस अस्पताल में डॉक्टर या नर्स की भूमिका चाहिए।';

  @override
  String get erRecordVitals => 'वाइटल्स दर्ज करें';

  @override
  String get erRefer => 'दूसरी जगह रेफ़र करें';

  @override
  String get erReferWarning =>
      'रेफ़रल के बाद विज़िट बंद हो जाती है और यहाँ दोबारा नहीं खोली जा सकती।';

  @override
  String get erReferred => 'रेफ़रल अस्पताल प्रणाली में सहेजा गया।';

  @override
  String get erReferredTo => 'किस अस्पताल/केंद्र में रेफ़र';

  @override
  String get erReferredToRequired =>
      'लिखें कि मरीज़ को कहाँ रेफ़र किया गया है।';

  @override
  String get erRegister => 'पंजीकरण करें';

  @override
  String get erRegisterHint =>
      'केवल इस अस्पताल में पहले से पंजीकृत मरीज़ चुने जा सकते हैं।';

  @override
  String get erRegisterPatient => 'आपातकालीन मरीज़ दर्ज करें';

  @override
  String get erRegistered => 'आपातकालीन विज़िट अस्पताल प्रणाली में दर्ज हुई।';

  @override
  String get erRemarks => 'टिप्पणी';

  @override
  String get erRr => 'श्वसन';

  @override
  String get erSearchPatient => 'नाम, UHID या फ़ोन';

  @override
  String get erStartConsultation => 'परामर्श शुरू करें';

  @override
  String get erStartTriage => 'ट्राइएज शुरू करें';

  @override
  String get erStartTriageConfirm => 'इस मरीज़ को ट्राइएज में ले जाएँ?';

  @override
  String get erStatusAdmitted => 'आईपीडी में भर्ती';

  @override
  String get erStatusDischarged => 'छुट्टी दी गई';

  @override
  String get erStatusExpired => 'मृत्यु';

  @override
  String get erStatusInvestigations => 'जाँच';

  @override
  String get erStatusLeftAgainstAdvice => 'सलाह के विरुद्ध गए';

  @override
  String get erStatusObservation => 'निगरानी में';

  @override
  String get erStatusReferred => 'रेफ़र किया गया';

  @override
  String get erStatusRegistered => 'दर्ज';

  @override
  String get erStatusTreatment => 'उपचार';

  @override
  String get erStatusTriage => 'ट्राइएज में';

  @override
  String get erStatusUnderConsultation => 'परामर्श में';

  @override
  String get erSugar => 'शुगर';

  @override
  String get erTriageLevel => 'ट्राइएज स्तर';

  @override
  String get erTriageNotes => 'ट्राइएज नोट';

  @override
  String get erTriageSection => 'ट्राइएज';

  @override
  String get erTriageStarted => 'ट्राइएज शुरू हुआ';

  @override
  String get erTriagedBy => 'ट्राइएज किसने किया';

  @override
  String get erVisitClosed => 'यह विज़िट बंद है; केवल नोट जोड़े जा सकते हैं।';

  @override
  String get erVitalsEmpty => 'कम से कम एक माप दर्ज करें।';

  @override
  String get erVitalsSection => 'वाइटल्स';

  @override
  String get errorConflict =>
      'यह रिकॉर्ड बदल गया है या पहले से मौजूद है। रीफ़्रेश करके फिर कोशिश करें।';

  @override
  String get errorForbidden =>
      'चुने गए अस्पताल में आपकी भूमिका को इसकी पहुँच नहीं है।';

  @override
  String get errorNetwork =>
      'सर्वर तक नहीं पहुँच सके। कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get errorNotFound => 'चुने गए अस्पताल में यह रिकॉर्ड नहीं मिला।';

  @override
  String get errorRateLimited =>
      'बहुत अधिक प्रयास। कुछ मिनट रुककर फिर कोशिश करें।';

  @override
  String get errorServer =>
      'सर्वर में समस्या है। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get errorTimeout => 'सर्वर ने समय पर जवाब नहीं दिया। फिर कोशिश करें।';

  @override
  String get errorUnauthorized =>
      'आपका सत्र समाप्त हो गया। कृपया फिर से साइन इन करें।';

  @override
  String get errorUnavailable => 'यह सेवा सर्वर पर सेट नहीं है।';

  @override
  String get errorUnknown => 'कुछ गलत हो गया। फिर कोशिश करें।';

  @override
  String get errorValidation =>
      'कुछ जानकारी सही नहीं है। फ़ॉर्म जाँचकर फिर कोशिश करें।';

  @override
  String get estimatedWait => 'अनुमानित प्रतीक्षा';

  @override
  String estimatedWaitShort(String minutes) {
    return 'लगभग $minutes मिनट (अनुमान)';
  }

  @override
  String get estimatesAreApproximate =>
      'प्रतीक्षा समय अनुमान है, अपॉइंटमेंट का समय नहीं। कृपया पास ही रहें ताकि आपकी बारी न छूटे।';

  @override
  String get expandSidebar => 'साइडबार बड़ा करें';

  @override
  String get expectedAround => 'लगभग समय';

  @override
  String get expiredInStock => 'समाप्त';

  @override
  String expiresOn(String date) {
    return 'समाप्ति $date';
  }

  @override
  String expiringSoonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'स्टॉक के $count बैच 30 दिन में समाप्त होंगे',
      one: 'स्टॉक का 1 बैच 30 दिन में समाप्त होगा',
    );
    return '$_temp0';
  }

  @override
  String get expiryDate => 'समाप्ति तिथि';

  @override
  String get familyChoosePatient => 'आप किसके रिकॉर्ड देखना चाहते हैं?';

  @override
  String familyCodeSentIfAccess(String phone) {
    return 'अगर $phone को परिवार की पहुँच मिली है, तो उस पर 6 अंकों का कोड भेजा गया है।';
  }

  @override
  String get familyIntro =>
      'मरीज़ द्वारा दी गई अनुमति से अपने रिश्तेदार के रिकॉर्ड देखें। अपना मोबाइल नंबर इस्तेमाल करें। केवल देखने की अनुमति: आप कुछ बदल नहीं सकते।';

  @override
  String get familyNoAccessHint =>
      'अभी अनुमति नहीं है? मरीज़ से कहें कि वे अपने पोर्टल में सहमति और साझाकरण → परिवार की पहुँच में आपको जोड़ें।';

  @override
  String get familyTitle => 'परिवार का सदस्य या देखभालकर्ता';

  @override
  String familyYouAre(String relationship) {
    return 'आप: $relationship';
  }

  @override
  String get fieldRequired => 'ज़रूरी';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterCancelled => 'रद्द';

  @override
  String get filterPast => 'पिछले';

  @override
  String get filterToday => 'आज';

  @override
  String get filterUpcoming => 'आगामी';

  @override
  String finalBillBedCharges(String amount) {
    return 'मूल्य सूची से बिस्तर शुल्क: $amount';
  }

  @override
  String get finalBillCreate => 'अंतिम बिल बनाएँ';

  @override
  String finalBillDays(String days) {
    return 'अस्पताल में दिन: $days';
  }

  @override
  String get finalBillDone => 'अंतिम बिल बन गया।';

  @override
  String get finalBillNoBedPrice =>
      'बिस्तर के दिनों का मूल्य अभी तय नहीं हो सकता';

  @override
  String get finalBillNone => 'किसी भर्ती का अंतिम बिल बाकी नहीं है।';

  @override
  String get finalBillTitle => 'अंतिम बिल की प्रतीक्षा में भर्तियाँ';

  @override
  String get fixHighlightedFields => 'चिह्नित मापों को ठीक करें।';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get frequency => 'कितनी बार';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get gender => 'लिंग';

  @override
  String get genderFemale => 'महिला';

  @override
  String get genderMale => 'पुरुष';

  @override
  String get genderOther => 'अन्य';

  @override
  String get goBack => 'वापस जाएँ';

  @override
  String get goodAfternoon => 'नमस्कार';

  @override
  String get goodEvening => 'शुभ संध्या';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get groupAdministration => 'प्रशासन';

  @override
  String get groupClinical => 'क्लिनिकल देखभाल';

  @override
  String get groupDiagnostics => 'जाँच और फ़ार्मेसी';

  @override
  String get groupFrontDesk => 'रिसेप्शन';

  @override
  String get groupOperations => 'वित्त और संचालन';

  @override
  String get groupOverview => 'सारांश';

  @override
  String get groupPatientPortal => 'मेरा स्वास्थ्य';

  @override
  String get groupStaff => 'स्टाफ़';

  @override
  String get groupSystem => 'सिस्टम';

  @override
  String get guestBody =>
      'अपॉइंटमेंट बुक करें, फिर साइन इन करके अपनी विज़िट, पर्चे, रिपोर्ट और बिल देखें।';

  @override
  String get guestEyebrow => 'अस्पताल सेवाएँ';

  @override
  String get guestTitle => 'आपकी देखभाल, एक ही जगह व्यवस्थित';

  @override
  String get haveAccountSignIn => 'पहले से खाता है? साइन इन करें';

  @override
  String get historyAll => 'सभी';

  @override
  String get historyEmpty => 'आपके इतिहास में अभी कुछ नहीं।';

  @override
  String get historyIntro =>
      'आपके अस्पतालों की विज़िट, निदान, पर्चे, रिपोर्ट, वाइटल्स, भर्ती और छुट्टी, नवीनतम पहले।';

  @override
  String get historyTitle => 'मेरा स्वास्थ्य इतिहास';

  @override
  String get hospActive => 'सक्रिय';

  @override
  String get hospAddress => 'पता';

  @override
  String get hospCode => 'कोड';

  @override
  String get hospCurrent => 'वर्तमान';

  @override
  String get hospDepartments => 'विभाग';

  @override
  String get hospDoctors => 'डॉक्टर';

  @override
  String get hospEmail => 'ईमेल';

  @override
  String get hospGrievanceOfficer => 'शिकायत अधिकारी';

  @override
  String get hospInactive => 'निष्क्रिय';

  @override
  String get hospIntro => 'वह अस्पताल जिसमें आप अभी काम कर रहे हैं।';

  @override
  String get hospitalsUnavailable =>
      'अस्पतालों की सूची लोड नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get hospNoWards => 'अभी कोई वार्ड नहीं बनाया गया है।';

  @override
  String get hospNurses => 'नर्सें';

  @override
  String get hospPhone => 'फ़ोन';

  @override
  String get hospSwitch => 'बदलें';

  @override
  String get hospType => 'प्रकार';

  @override
  String get hospWards => 'वार्ड';

  @override
  String get hospYourHospitals => 'आपके अस्पताल';

  @override
  String get hospital => 'अस्पताल';

  @override
  String get howBookingWorks => 'बुकिंग कैसे होती है';

  @override
  String get howBookingWorksIntro => 'साइन इन से पहले आप चरण देख सकते हैं।';

  @override
  String get icd10Search => 'आईसीडी-10 खोजें (वैकल्पिक)';

  @override
  String get inStock => 'स्टॉक में';

  @override
  String inStockCount(int count, String unit) {
    return 'स्टॉक में $count $unit';
  }

  @override
  String get inStockMedicines => 'स्टॉक में';

  @override
  String get instructions => 'निर्देश';

  @override
  String get interfaceLanguage => 'इंटरफ़ेस की भाषा';

  @override
  String get invoicesPaidTotal => 'भुगतान किए / कुल बिल';

  @override
  String get ipdAdmitted => 'भर्ती';

  @override
  String get ipdAdmittedOn => 'भर्ती की तारीख';

  @override
  String get ipdAdmittingDoctor => 'भर्ती करने वाले डॉक्टर';

  @override
  String get ipdAllocateBed => 'बिस्तर दें';

  @override
  String get ipdAvailableBeds => 'खाली बिस्तर';

  @override
  String ipdBedReleased(String bed, String day) {
    return 'बिस्तर $bed · $day को खाली हुआ';
  }

  @override
  String get ipdAwaitingBed => 'बिस्तर का इंतज़ार';

  @override
  String get ipdBalanceDue => 'बकाया राशि';

  @override
  String get ipdBedHistory => 'बिस्तर का इतिहास';

  @override
  String get ipdBedSaved => 'बिस्तर अस्पताल प्रणाली में सहेजा गया।';

  @override
  String get ipdBedTaken =>
      'वह बिस्तर अब खाली नहीं है। सूची ताज़ा कर दी गई है।';

  @override
  String ipdBedsPartial(int count) {
    return 'पहले $count बिस्तर दिखाए जा रहे हैं; गिनती अधूरी हो सकती है।';
  }

  @override
  String get ipdBillDue => 'अंतिम बिल में अभी राशि बकाया है।';

  @override
  String get ipdBillTotal => 'कुल';

  @override
  String get ipdCheckCounselled => 'मरीज़ और परिवार को परामर्श दिया गया';

  @override
  String get ipdCheckDocuments => 'दस्तावेज़ सौंपे गए';

  @override
  String get ipdCheckFollowUp => 'फ़ॉलो-अप तय किया गया';

  @override
  String get ipdCheckMedications => 'दवाइयों का मिलान किया गया';

  @override
  String get ipdChecklist => 'छुट्टी की जाँच-सूची';

  @override
  String get ipdChooseBed => 'एक खाली बिस्तर चुनें:';

  @override
  String get ipdCompleteDischarge => 'छुट्टी पूरी करें';

  @override
  String get ipdConfirmComplete =>
      'छुट्टी पूरी करें? बिस्तर खाली होगा और भर्ती बंद हो जाएगी।';

  @override
  String get ipdConfirmInitiate =>
      'छुट्टी शुरू करें? जाँच-सूची, सारांश और अंतिम बिल अभी पूरे करने होंगे।';

  @override
  String get ipdCurrentBed => 'बिस्तर';

  @override
  String get ipdDaysBilled => 'बिल किए गए दिन';

  @override
  String get ipdDischarge => 'छुट्टी';

  @override
  String get ipdDischargeDone => 'अस्पताल प्रणाली ने छुट्टी पूरी कर दी।';

  @override
  String get ipdDischargeInitiated => 'छुट्टी शुरू';

  @override
  String get ipdDischargeReady => 'तैयार: छुट्टी के सभी कदम पूरे हैं।';

  @override
  String get ipdDischargeStepsOnWeb =>
      'डॉक्टर योजना और सारांश यहीं लिखते हैं; बिलिंग डेस्क अंतिम बिल बनाता है।';

  @override
  String get ipdDischarged => 'छुट्टी दी गई';

  @override
  String get ipdDischargedOn => 'छुट्टी की तारीख';

  @override
  String get ipdFilterCurrent => 'अस्पताल में';

  @override
  String get ipdFinalBill => 'अंतिम बिल';

  @override
  String get ipdInitiateDischarge => 'छुट्टी शुरू करें';

  @override
  String get ipdIntro => 'भर्ती मरीज़, उनके बिस्तर और छुट्टी।';

  @override
  String get ipdNoAdmissions => 'कोई भर्ती नहीं।';

  @override
  String get ipdNoBedHistory => 'अभी कोई बिस्तर नहीं दिया गया।';

  @override
  String get ipdNoBeds => 'इस अस्पताल में कोई बिस्तर नहीं बनाया गया है।';

  @override
  String get ipdNoFinalBill => 'अंतिम बिल अभी नहीं बना है।';

  @override
  String get ipdNoFreeBeds => 'इस अस्पताल में अभी कोई खाली बिस्तर नहीं है।';

  @override
  String get ipdNoPlan => 'अभी छुट्टी की योजना नहीं लिखी गई।';

  @override
  String get ipdNoSummary => 'अभी छुट्टी का सारांश नहीं लिखा गया।';

  @override
  String get ipdNotStarted => 'छुट्टी अभी शुरू नहीं हुई।';

  @override
  String get ipdReadOnly =>
      'आप भर्ती देख सकते हैं। बिस्तर और छुट्टी के बदलाव के लिए इस अस्पताल में डॉक्टर या नर्स की भूमिका चाहिए।';

  @override
  String get ipdReason => 'भर्ती का कारण';

  @override
  String get ipdSince => 'से';

  @override
  String get ipdStay => 'भर्ती';

  @override
  String get ipdStillToDo => 'छुट्टी से पहले अभी बाकी';

  @override
  String get ipdSummary => 'छुट्टी का सारांश';

  @override
  String get ipdSummaryDoctorsOnly =>
      'छुट्टी का सारांश केवल डॉक्टर और अस्पताल प्रबंधक पढ़ सकते हैं।';

  @override
  String get ipdSummaryDraft => 'मसौदा, अंतिम नहीं';

  @override
  String get ipdSummaryFinalized => 'डॉक्टर द्वारा अंतिम किया गया';

  @override
  String get ipdSummaryNotFinalized =>
      'डॉक्टर को छुट्टी का सारांश अंतिम करना होगा।';

  @override
  String get ipdTabAdmissions => 'भर्ती';

  @override
  String get ipdTabBeds => 'बिस्तर';

  @override
  String get ipdTransferBed => 'बिस्तर बदलें';

  @override
  String get ipdTransferred => 'स्थानांतरित';

  @override
  String get joinHospital => 'इस अस्पताल में पंजीकरण करें';

  @override
  String get joinHospitalIntro =>
      'पंजीकरण के लिए अस्पताल चुनें। वहाँ आपको मरीज़ आईडी (UHID) मिलेगी, फिर आप अपॉइंटमेंट बुक कर सकते हैं।';

  @override
  String get jumpTo => 'पेज पर जाएँ…';

  @override
  String get jumpToPage => 'किसी पेज पर जाएँ';

  @override
  String get knownCondition => 'ज्ञात स्थिति';

  @override
  String get labBackToWorklist => 'कार्यसूची पर वापस';

  @override
  String labCancelConfirm(String test) {
    return '$test का ऑर्डर रद्द करें? यह रिकॉर्ड में रद्द के रूप में रहेगा।';
  }

  @override
  String get labCancelOrder => 'ऑर्डर रद्द करें';

  @override
  String get labChoosePatient => 'पहले मरीज़ चुनें।';

  @override
  String get labCollectedAt => 'संग्रह का समय';

  @override
  String get labCollectedBy => 'संग्रह किया';

  @override
  String get labCollectionNotes => 'संग्रह टिप्पणी';

  @override
  String get labCommonTestsNote =>
      'सामान्य जाँचें (केवल नाम; अस्पताल प्रणाली में कीमतों वाली जाँच सूची नहीं है):';

  @override
  String get labContainerType => 'पात्र';

  @override
  String get labCountsUnavailable => 'प्रयोगशाला गिनती लोड नहीं हो सकी';

  @override
  String get labDeskIntro =>
      'चुने गए अस्पताल के ऑर्डर, नमूना संग्रह से जारी परिणाम तक।';

  @override
  String get labDispatchNotes => 'भेजने की टिप्पणी';

  @override
  String get labDispatchedBy => 'भेजा';

  @override
  String get labEnteredAt => 'दर्ज करने का समय';

  @override
  String get labEnteredBy => 'दर्ज किया';

  @override
  String get labExternalLab => 'बाहरी प्रयोगशाला';

  @override
  String get labExternalLabHint =>
      'नमूना इसी अस्पताल की प्रयोगशाला जाए तो खाली छोड़ें।';

  @override
  String get labFindSample => 'नमूना खोजें';

  @override
  String get labFindSampleHint =>
      'नमूना संख्या स्कैन करें या लिखें, फिर एंटर दबाएँ';

  @override
  String get labIntro => 'प्रयोगशाला द्वारा जारी परिणाम।';

  @override
  String get labNewOrder => 'नया लैब ऑर्डर';

  @override
  String get labNewOrderIntro =>
      'प्रयोगशाला काउंटर से वॉक-इन ऑर्डर। डॉक्टर परामर्श से, विज़िट से जुड़ा ऑर्डर देते हैं।';

  @override
  String labNextStepByOthers(String step) {
    return 'अगला चरण: $step। इस अस्पताल में आपकी भूमिका यह नहीं कर सकती।';
  }

  @override
  String get labNoOrdersMatch => 'इन फ़िल्टर से कोई ऑर्डर मेल नहीं खाता';

  @override
  String get labNoOrdersYet => 'अभी कोई प्रयोगशाला ऑर्डर नहीं';

  @override
  String get labNoResultYet => 'अभी कोई परिणाम दर्ज नहीं हुआ।';

  @override
  String get labNotADiagnosis =>
      'मान वैसे ही दिखाए गए हैं जैसे प्रयोगशाला ने दर्ज किए। कृपया अपने डॉक्टर से इन पर बात करें।';

  @override
  String get labOpenWorklist => 'कार्यसूची खोलें';

  @override
  String get labOrderCancelled => 'अस्पताल प्रणाली ने ऑर्डर रद्द किया।';

  @override
  String get labOrderMaybeCreated =>
      'अस्पताल प्रणाली से जवाब नहीं आया, इसलिए ऑर्डर शायद हो गया हो। दोबारा ऑर्डर करने से पहले कार्यसूची देखें।';

  @override
  String get labOrderNotAllowed =>
      'इस अस्पताल में आपकी भूमिका प्रयोगशाला ऑर्डर नहीं दे सकती।';

  @override
  String get labOrderTitle => 'प्रयोगशाला ऑर्डर';

  @override
  String get labOrders => 'लैब ऑर्डर';

  @override
  String get labPatientSearchHint =>
      'नाम, फ़ोन या UHID के कम से कम 3 अक्षर लिखें';

  @override
  String get labPlaceOrder => 'ऑर्डर दें';

  @override
  String get labPriorityNormal => 'सामान्य';

  @override
  String labProgressLabel(int stage, int total) {
    return 'चरण $stage / $total';
  }

  @override
  String get labQueueAwaitingCollection => 'संग्रह बाकी';

  @override
  String get labQueueAwaitingRelease => 'जारी करना बाकी';

  @override
  String get labQueueCancelled => 'रद्द';

  @override
  String get labQueueInProgress => 'प्रगति में';

  @override
  String get labQueueReleased => 'जारी';

  @override
  String get labQueueSampleCollected => 'नमूना लिया गया';

  @override
  String get labReceivedBy => 'प्राप्त किया';

  @override
  String labReleaseConfirm(String test) {
    return '$test का सत्यापित परिणाम जारी करें? इसके बाद डॉक्टर और मरीज़ इसे देखेंगे।';
  }

  @override
  String get labReleasedOnly =>
      'प्रयोगशाला की जाँच और जारी करने के बाद रिपोर्ट यहाँ दिखती हैं।';

  @override
  String get labResultAwaitingVerification => 'सत्यापन बाकी';

  @override
  String get labResultNotVerifiedYet =>
      'परिणाम वैसे लिखें जैसे प्रयोगशाला बताती है। अलग सत्यापन चरण तक यह असत्यापित रहेगा।';

  @override
  String get labResultRequired => 'परिणाम दर्ज करें।';

  @override
  String get labResultText => 'परिणाम';

  @override
  String get labResultVerified => 'सत्यापित';

  @override
  String get labReviewOrder => 'ऑर्डर जाँचें';

  @override
  String get labReviewOrderHint =>
      'मरीज़ और जाँच की पुष्टि करें। ऑर्डर तभी होगा जब अस्पताल प्रणाली पुष्टि करेगी।';

  @override
  String get labSample => 'नमूना';

  @override
  String get labSampleNumber => 'नमूना संख्या';

  @override
  String get labSampleNumberHint =>
      'लेबल स्कैन करें, या खाली छोड़ें और अस्पताल प्रणाली नमूने को संख्या देगी।';

  @override
  String get labSampleType => 'नमूने का प्रकार';

  @override
  String get labSearchHint => 'जाँच, मरीज़ या नमूना संख्या खोजें';

  @override
  String get labStatusCollected => 'नमूना लिया गया';

  @override
  String get labStatusDispatched => 'भेजा गया';

  @override
  String get labStatusOrdered => 'ऑर्डर किया';

  @override
  String get labStatusProcessing => 'जाँच जारी';

  @override
  String get labStatusReceived => 'लैब में प्राप्त';

  @override
  String get labStatusResultEntered => 'परिणाम दर्ज';

  @override
  String get labStatusSamplePending => 'नमूना बाकी';

  @override
  String get labStatusVerified => 'सत्यापित';

  @override
  String get labStepCollect => 'नमूना लें';

  @override
  String labStepConfirm(String step, String test) {
    return '$test के लिए $step?';
  }

  @override
  String get labStepDispatch => 'नमूना भेजें';

  @override
  String labStepDone(String step) {
    return '$step: अस्पताल प्रणाली ने सहेजा।';
  }

  @override
  String get labStepEnterResult => 'परिणाम दर्ज करें';

  @override
  String get labStepReceive => 'लैब में प्राप्त करें';

  @override
  String get labStepRefused =>
      'अस्पताल प्रणाली ने यह चरण अस्वीकार किया: ऑर्डर शायद आगे बढ़ चुका है। इसे फिर से लोड किया गया।';

  @override
  String get labStepRelease => 'परिणाम जारी करें';

  @override
  String get labStepStartProcessing => 'जाँच शुरू करें';

  @override
  String get labStepVerify => 'परिणाम सत्यापित करें';

  @override
  String get labTestName => 'जाँच का नाम';

  @override
  String get labTestNameRequired => 'जाँच का नाम दर्ज करें।';

  @override
  String labTestNameTooLong(int max) {
    return 'अधिकतम $max अक्षर लिखें।';
  }

  @override
  String get labTestStatus => 'लैब जाँच की स्थिति';

  @override
  String get labTimeline => 'समयरेखा';

  @override
  String get labTotalOrders => 'लैब ऑर्डर';

  @override
  String get labVerifiedBy => 'सत्यापित किया';

  @override
  String get labVerifySameUser =>
      'यह परिणाम आपने दर्ज किया है, इसलिए इसे कोई दूसरा अधिकृत व्यक्ति सत्यापित करेगा।';

  @override
  String labVerifyConfirm(String test) {
    return '$test का परिणाम सत्यापित करें? दर्ज परिणाम को नमूने और उपकरण रिपोर्ट से मिलाने के बाद ही सत्यापित करें।';
  }

  @override
  String get labWorklist => 'कार्यसूची';

  @override
  String get labWorklistNewestFirst => 'नए ऑर्डर पहले';

  @override
  String get laboratory => 'प्रयोगशाला';

  @override
  String get language => 'भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिंदी';

  @override
  String lastActive(String time) {
    return 'अंतिम बार सक्रिय $time';
  }

  @override
  String lastChecked(String time) {
    return 'अंतिम जाँच $time बजे';
  }

  @override
  String get liveCounts => 'चुने गए अस्पताल की ताज़ा गिनती।';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get loginWithEmail => 'ईमेल से लॉगिन करें';

  @override
  String get loginWithMobile => 'मोबाइल से लॉगिन';

  @override
  String get loginWithTokenId => 'टोकन / ID से लॉगिन';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get lookupAndLogin => 'खोजें और लॉगिन करें';

  @override
  String get lowStock => 'कम स्टॉक';

  @override
  String get manufacturer => 'निर्माता';

  @override
  String get markGiven => 'दी गई';

  @override
  String get markHeld => 'रोकें';

  @override
  String get markMissed => 'छूटी';

  @override
  String get markReadFailed => 'पढ़ा हुआ चिह्नित नहीं हो सका';

  @override
  String get markRefused => 'मना की';

  @override
  String get medicationAdministration => 'दवा देना';

  @override
  String get medicationOrdersByDoctor =>
      'दवा के आदेश डॉक्टर लिखते हैं। नर्स उनके तहत दी गई खुराकें दर्ज करती हैं।';

  @override
  String get medicationSafetyAlerts => 'दवा सुरक्षा चेतावनियाँ';

  @override
  String medicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाएँ',
      one: '1 दवा',
    );
    return '$_temp0';
  }

  @override
  String get medicineName => 'दवा';

  @override
  String medicineNameRequired(int number) {
    return 'दवा $number: नाम दर्ज करें।';
  }

  @override
  String medicineNumber(int number) {
    return 'दवा $number';
  }

  @override
  String medicineQuantityInvalid(int number) {
    return 'दवा $number: मात्रा कम से कम 1 हो।';
  }

  @override
  String get medicineStock => 'दवाएँ';

  @override
  String get medicines => 'दवाएँ';

  @override
  String minutesShort(String minutes) {
    return '$minutes मिनट';
  }

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get moduleNotOnMobileBody =>
      'यह मॉड्यूल बाद के ऐप अपडेट में जोड़ा जाएगा। तब तक यह काम वेब ऐप पर करें।';

  @override
  String moduleNotOnMobileTitle(String module) {
    return '$module अभी मोबाइल ऐप में नहीं है';
  }

  @override
  String get mrp => 'एमआरपी';

  @override
  String get myDoctorProfile => 'मेरी डॉक्टर प्रोफ़ाइल';

  @override
  String get myHospitals => 'मेरे अस्पताल';

  @override
  String get myNurseProfile => 'मेरी नर्स प्रोफ़ाइल';

  @override
  String get myProfile => 'मेरी प्रोफ़ाइल';

  @override
  String get name => 'नाम';

  @override
  String get navAdminDashboard => 'एडमिन डैशबोर्ड';

  @override
  String get navAiScribe => 'एआई स्क्राइब';

  @override
  String get navAppointments => 'अपॉइंटमेंट';

  @override
  String get navAuditLog => 'ऑडिट लॉग';

  @override
  String get navBilling => 'बिलिंग';

  @override
  String get navBloodBank => 'ब्लड बैंक';

  @override
  String get navCompounder => 'कंपाउंडर';

  @override
  String get navConsultation => 'परामर्श';

  @override
  String get navDepartments => 'विभाग';

  @override
  String get navDoctors => 'डॉक्टर';

  @override
  String get navEmergency => 'आपातकाल';

  @override
  String get navEmergencyAccess => 'आपातकालीन पहुँच';

  @override
  String get navHome => 'होम';

  @override
  String get navHospitalServices => 'अस्पताल सेवाएँ';

  @override
  String get navHospitals => 'अस्पताल';

  @override
  String get navInventory => 'भंडार';

  @override
  String get navIpd => 'आईपीडी / वार्ड / बेड';

  @override
  String get navLaboratory => 'प्रयोगशाला';

  @override
  String get navMain => 'मुख्य';

  @override
  String get navNurseDuty => 'नर्स ड्यूटी';

  @override
  String get navNurses => 'नर्स / वाइटल्स';

  @override
  String get navPatients => 'मरीज़';

  @override
  String get navPermissions => 'अनुमतियाँ';

  @override
  String get navPharmacy => 'फ़ार्मेसी';

  @override
  String get navPrescription => 'पर्चा';

  @override
  String get navQueue => 'कतार';

  @override
  String get navRadiology => 'रेडियोलॉजी';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get navRoles => 'भूमिकाएँ';

  @override
  String get navSecuritySettings => 'सुरक्षा सेटिंग्स';

  @override
  String get navUsers => 'उपयोगकर्ता';

  @override
  String get navigation => 'मेन्यू';

  @override
  String get needsAttention => 'ध्यान दें';

  @override
  String get newPassword => 'नया पासवर्ड';

  @override
  String get newToHms => 'अस्पताल प्रबंधन प्रणाली में नए हैं?';

  @override
  String get noAccessTitle => 'आपको पहुँच नहीं है';

  @override
  String get noActiveStay => 'कोई मौजूदा भर्ती या खुली विज़िट नहीं';

  @override
  String get noActiveToken => 'कोई सक्रिय टोकन नहीं';

  @override
  String get noActiveTokenHint => 'अभी आपका कोई परामर्श प्रतीक्षा में नहीं है।';

  @override
  String get noAppointmentsMatch =>
      'इस फ़िल्टर से कोई अपॉइंटमेंट मेल नहीं खाता';

  @override
  String get noAppointmentsToday => 'आज कोई अपॉइंटमेंट नहीं';

  @override
  String get noAppointmentsYet => 'अभी कोई अपॉइंटमेंट नहीं';

  @override
  String get noAppointmentsYetHint =>
      'डॉक्टर और समय चुनने के लिए अपॉइंटमेंट बुक करें दबाएँ।';

  @override
  String get noBedsAvailable => 'कोई बिस्तर उपलब्ध नहीं';

  @override
  String get noBillsYet => 'अभी कोई बिल नहीं';

  @override
  String get noConsultationsYet => 'अभी कोई पूरा परामर्श नहीं';

  @override
  String get noDiagnosesYet => 'अभी कोई निदान नहीं';

  @override
  String get noDispensingYet => 'अभी कुछ नहीं दिया गया';

  @override
  String get noDoctorInbox =>
      'डॉक्टर सूचनाएँ उपलब्ध नहीं हैं: अस्पताल प्रणाली में अभी स्टाफ़ के लिए इनबॉक्स नहीं है।';

  @override
  String get noDocumentsYet => 'अभी कोई दस्तावेज़ नहीं';

  @override
  String get noDosesDue => 'कोई खुराक बाकी नहीं';

  @override
  String get noDutyToday => 'आज कोई ड्यूटी नहीं सौंपी गई';

  @override
  String get noEncounterForVitals =>
      'वाइटल्स भर्ती या खुली ओपीडी विज़िट पर दर्ज होते हैं; इस मरीज़ के पास कोई नहीं है।';

  @override
  String get noFreeSlots => 'इस दिन कोई खाली समय नहीं। दूसरी तारीख आज़माएँ।';

  @override
  String get noHistoryYet => 'कोई इतिहास दर्ज नहीं';

  @override
  String get noHospitalAccess =>
      'आपका खाता अभी किसी अस्पताल में सक्रिय नहीं है। अपने अस्पताल प्रशासक से पूछें।';

  @override
  String get noHospitalMatches => 'आपकी खोज से कोई अस्पताल मेल नहीं खाता।';

  @override
  String get noLabOrdersForVisit => 'इस विज़िट पर कोई लैब जाँच नहीं लिखी गई';

  @override
  String get noLabReportsYet => 'अभी कोई लैब रिपोर्ट नहीं';

  @override
  String get noLabReportsYetHint =>
      'जाँच जारी होने के बाद उनकी रिपोर्ट यहाँ दिखेगी।';

  @override
  String get noMedicationOrders => 'कोई सक्रिय दवा आदेश नहीं';

  @override
  String get noMedicinesFound => 'कोई दवा नहीं मिली';

  @override
  String get noMedicinesListed => 'कोई दवा दर्ज नहीं';

  @override
  String get noNotesYet => 'अभी कोई नोट नहीं';

  @override
  String get noNotifications => 'कोई सूचना नहीं';

  @override
  String get noOpenTasks => 'कोई खुला कार्य नहीं';

  @override
  String get noOtherDevices => 'कोई साइन-इन डिवाइस नहीं।';

  @override
  String noPageMatches(String query) {
    return '“$query” से कोई पेज मेल नहीं खाता।';
  }

  @override
  String get noPatientsFound => 'कोई मरीज़ नहीं मिला';

  @override
  String get noPatientsFoundHint => 'केवल आपकी देखरेख वाले मरीज़ दिखते हैं।';

  @override
  String get noPatientsYet => 'अभी तक कोई मरीज़ पंजीकृत नहीं';

  @override
  String get noPaymentsYet => 'कोई भुगतान दर्ज नहीं';

  @override
  String get noPrescriptionsForVisit => 'इस विज़िट पर अभी कोई पर्चा नहीं';

  @override
  String get noPrescriptionsInQueue => 'यहाँ कोई पर्चा नहीं';

  @override
  String get noPrescriptionsYet => 'अभी कोई पर्चा नहीं';

  @override
  String get noPrescriptionsYetHint => 'आपकी विज़िट के पर्चे यहाँ दिखेंगे।';

  @override
  String get noReadingsYet => 'अभी कोई रीडिंग दर्ज नहीं';

  @override
  String get noResultValues => 'इस रिपोर्ट में कोई मान नहीं';

  @override
  String get noShowTitle => 'नहीं आए के रूप में दर्ज करें?';

  @override
  String get noStaffInbox =>
      'सूचनाएँ उपलब्ध नहीं हैं: अस्पताल सिस्टम में अभी स्टाफ़ के लिए इनबॉक्स नहीं है।';

  @override
  String get noStockMovements => 'अभी कोई स्टॉक गतिविधि नहीं';

  @override
  String get noTokenServed => 'अभी कोई टोकन नहीं चल रहा';

  @override
  String get noUpcomingAppointments => 'कोई आगामी अपॉइंटमेंट नहीं';

  @override
  String get noUsableBatch => 'इस दवा का कोई अनसमाप्त बैच स्टॉक में नहीं है।';

  @override
  String get noVisitsToShow => 'दिखाने के लिए कोई विज़िट नहीं';

  @override
  String get noVisitsToShowHint =>
      'मरीज़ के आने पर रिसेप्शन पर विज़िट बनती है।';

  @override
  String get noVisitsYet => 'अभी कोई विज़िट नहीं';

  @override
  String get noVitalsYet => 'इस विज़िट पर कोई वाइटल्स दर्ज नहीं';

  @override
  String get noWardPatients => 'आपकी ड्यूटी में कोई मरीज़ नहीं';

  @override
  String get noWardPatientsHint =>
      'मरीज़ यहाँ तब दिखते हैं जब वे आपकी ड्यूटी वाले वार्ड में हों, या आज की शिफ़्ट के लिए आपको सौंपे गए हों।';

  @override
  String get opdTriage => 'OPD ट्राइएज';

  @override
  String get opdTriageIntro =>
      'आज के OPD मरीज़ जो डॉक्टर का इंतज़ार कर रहे हैं। परामर्श से पहले वाइटल्स दर्ज करने के लिए किसी को खोलें।';

  @override
  String get noOpdTriage => 'कोई OPD मरीज़ डॉक्टर का इंतज़ार नहीं कर रहा।';

  @override
  String get nobodyCalled => 'कोई नहीं बुलाया गया';

  @override
  String get nobodyInConsultation => 'परामर्श में कोई नहीं';

  @override
  String get nobodyWaiting => 'कोई प्रतीक्षा में नहीं';

  @override
  String get none => 'कोई नहीं';

  @override
  String get notAvailableNow => 'अभी उपलब्ध नहीं';

  @override
  String notEligibleBody(String department, String roles) {
    return '$department का काम केवल इनके लिए है: $roles। कृपया इनमें से किसी भूमिका वाले खाते से साइन इन करें।';
  }

  @override
  String get notEligibleForPage => 'आप उस पेज के योग्य नहीं हैं';

  @override
  String notEligibleForPageBody(String module) {
    return 'इस अस्पताल में आपकी भूमिका के लिए $module खुला नहीं है।';
  }

  @override
  String get notEligibleTitle => 'आप यह काम नहीं कर सकते';

  @override
  String get notMemberOfAnyHospital => 'आप अभी किसी अस्पताल के सदस्य नहीं हैं।';

  @override
  String get notScheduled => 'अनुसूचित नहीं';

  @override
  String get notSignedInSignIn => 'साइन इन नहीं · साइन इन करें';

  @override
  String get notVerified => 'सत्यापित नहीं';

  @override
  String get noteAssessment => 'आकलन';

  @override
  String get noteChiefComplaint => 'मुख्य शिकायत';

  @override
  String get noteCurrentMedications => 'वर्तमान दवाएँ';

  @override
  String get noteExamination => 'जाँच (परीक्षण)';

  @override
  String get noteNeedsOneSection => 'नोट का कम से कम एक भाग लिखें।';

  @override
  String get noteOther => 'अन्य नोट्स';

  @override
  String get notePastHistory => 'पिछला इतिहास';

  @override
  String get notePlan => 'योजना';

  @override
  String get notePresentIllness => 'वर्तमान बीमारी का इतिहास';

  @override
  String get noteSaved => 'नोट अस्पताल सिस्टम ने सहेजा।';

  @override
  String get noteText => 'नोट';

  @override
  String get noteTextRequired => 'पहले नोट लिखें।';

  @override
  String noteTooLong(int count) {
    return 'नोट $count अक्षरों से कम रखें।';
  }

  @override
  String get noteType => 'नोट का प्रकार';

  @override
  String get noteTypeCommunication => 'संवाद';

  @override
  String get noteTypeEducation => 'मरीज़ शिक्षा';

  @override
  String get noteTypeHandoff => 'शिफ़्ट हैंडओवर';

  @override
  String get noteTypeIncident => 'घटना रिपोर्ट';

  @override
  String get noteTypeProgress => 'प्रगति नोट';

  @override
  String get notesAreFinal =>
      'सहेजे गए नोट बदले नहीं जा सकते। सुधार के लिए नया नोट जोड़ें।';

  @override
  String get nothingLeftToDispense => 'इस पर्चे पर देने को कुछ बाकी नहीं है।';

  @override
  String get nothingNeedsAttention => 'अभी कुछ ध्यान देने योग्य नहीं';

  @override
  String get nothingNeedsAttentionText =>
      'अभी न कोई प्रतीक्षारत मरीज़, न अर्जेंट जाँच, न सक्रिय आपातकाल।';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get notificationsIntro =>
      'आपके अस्पताल के संदेश। संबंधित पेज देखने के लिए किसी को खोलें।';

  @override
  String get nowServing => 'अभी देख रहे हैं';

  @override
  String nowServingToken(String token) {
    return 'अभी टोकन $token चल रहा है';
  }

  @override
  String get nurseProfileMissing =>
      'इस अस्पताल में आपके लॉगिन से कोई नर्स प्रोफ़ाइल जुड़ी नहीं है। अस्पताल एडमिन से जोड़ने को कहें।';

  @override
  String get nursingNotes => 'नर्सिंग नोट्स';

  @override
  String get onThisStay => 'यह भर्ती';

  @override
  String opdVisitOn(String date) {
    return 'ओपीडी विज़िट · $date';
  }

  @override
  String get open => 'खोलें';

  @override
  String get openConsultation => 'परामर्श खोलें';

  @override
  String get openNavigation => 'मेन्यू खोलें';

  @override
  String get openPatientRecord => 'मरीज़ का रिकॉर्ड खोलें';

  @override
  String get openTasks => 'खुले कार्य';

  @override
  String get openVisits => 'खुली विज़िट';

  @override
  String get operations => 'संचालन';

  @override
  String get opsBackToList => 'सूची पर वापस';

  @override
  String get opsSaved => 'अस्पताल प्रणाली में सहेजा गया।';

  @override
  String get opsSearch => 'खोजें';

  @override
  String get opsStepRefused =>
      'अस्पताल प्रणाली ने रिकॉर्ड की मौजूदा स्थिति में यह कदम नहीं होने दिया। मौजूदा स्थिति देखने के लिए ताज़ा करें।';

  @override
  String get orDivider => 'या';

  @override
  String get orderLabTest => 'लैब जाँच लिखें';

  @override
  String get orderedBy => 'किसने लिखी';

  @override
  String get otpLabel => 'OTP';

  @override
  String get otpPrintedOnServer =>
      'डेवलपमेंट सर्वर: कोड एसएमएस से नहीं भेजा जाता, सर्वर लॉग में दिखता है।';

  @override
  String otpSentTo(String phone) {
    return '$phone पर भेजा गया 6 अंकों का OTP दर्ज करें';
  }

  @override
  String get outOfStock => 'स्टॉक खत्म';

  @override
  String get outstandingBalance => 'बकाया राशि';

  @override
  String get overrideReason => 'फिर भी लिखने का कारण';

  @override
  String overrideReasonHint(int count) {
    return 'कम से कम $count अक्षर। यह पर्चे के साथ दर्ज होता है।';
  }

  @override
  String get password => 'पासवर्ड';

  @override
  String get passwordUpdated => 'पासवर्ड बदल गया। नए पासवर्ड से साइन इन करें।';

  @override
  String get pastVisits => 'पिछली विज़िट';

  @override
  String get patientDataUnavailable =>
      'आपके रिकॉर्ड लोड नहीं हो सके। कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get patientHomeIntro =>
      'आपका कतार टोकन, अपॉइंटमेंट, पर्चे, रिपोर्ट और बिल एक ही जगह।';

  @override
  String get patientId => 'मरीज़ आईडी';

  @override
  String get patientLabel => 'मरीज़';

  @override
  String get patientNavAppointments => 'मेरे अपॉइंटमेंट';

  @override
  String get patientNavBills => 'मेरे बिल';

  @override
  String get patientNavConsent => 'सूचनाएँ / सहमति';

  @override
  String get patientNavHome => 'होम';

  @override
  String get patientNavLab => 'मेरी लैब रिपोर्ट';

  @override
  String get patientNavNotifications => 'सूचनाएँ';

  @override
  String get patientNavPrescriptions => 'मेरे पर्चे';

  @override
  String get patientNavQueue => 'मेरा टोकन / कतार';

  @override
  String get patientNavRecords => 'मेरे मेडिकल रिकॉर्ड';

  @override
  String get patientNotInCare => 'आप यह रिकॉर्ड नहीं खोल सकते';

  @override
  String get patientNotInCareHint =>
      'अस्पताल प्रणाली डॉक्टर को केवल इस अस्पताल में उनकी देखरेख वाले मरीज़ दिखाती है।';

  @override
  String get patientPortal => 'मरीज़ पोर्टल';

  @override
  String get patientProfile => 'मरीज़ प्रोफ़ाइल';

  @override
  String get patientSignIn => 'मरीज़ साइन इन';

  @override
  String get patientSignInIntro =>
      'मरीज़ अपनी अपॉइंटमेंट, पर्चे, रिपोर्ट और बिल देखते हैं।';

  @override
  String get patientsInCare => 'देखभाल में मरीज़';

  @override
  String get payAtHospital => 'बिल का भुगतान अस्पताल में होता है';

  @override
  String get payAtHospitalBody =>
      'ऑनलाइन भुगतान अभी उपलब्ध नहीं है। बिलिंग काउंटर पर किए गए भुगतान यहाँ दिखते हैं।';

  @override
  String get paymentBankTransfer => 'बैंक ट्रांसफ़र';

  @override
  String get paymentCard => 'कार्ड';

  @override
  String get paymentCash => 'नकद';

  @override
  String get paymentHistory => 'भुगतान इतिहास';

  @override
  String get paymentUpi => 'UPI';

  @override
  String get pendingPrescriptions => 'देने वाले पर्चे';

  @override
  String get pendingTasks => 'बाकी कार्य';

  @override
  String get pharmacyActivity => 'गतिविधि';

  @override
  String get pharmacyIntro =>
      'इस अस्पताल के देने वाले पर्चे, दवा स्टॉक और हाल की गतिविधि।';

  @override
  String get pickDate => 'तारीख चुनें';

  @override
  String get pickerChange => 'बदलें';

  @override
  String pickerTypeMore(int count) {
    return 'कम से कम $count अक्षर लिखें।';
  }

  @override
  String get platformAndroid => 'Android';

  @override
  String get platformIos => 'iPhone / iPad';

  @override
  String get platformOther => 'अन्य डिवाइस';

  @override
  String get platformWeb => 'वेब ब्राउज़र';

  @override
  String positionShort(String position) {
    return 'स्थान $position';
  }

  @override
  String get prescribeAnyway => 'फिर भी लिखें';

  @override
  String prescribedIssuedLeft(int prescribed, int issued, int left) {
    return 'लिखी $prescribed · दी $issued · बाकी $left';
  }

  @override
  String get prescription => 'पर्चा';

  @override
  String get prescriptionCancelledNoDispense =>
      'यह पर्चा रद्द किया गया; इसे नहीं दिया जा सकता।';

  @override
  String prescriptionCode(int id) {
    return 'RX-$id';
  }

  @override
  String get prescriptionFreeTextNote =>
      'हर दवा वेब फ़ॉर्म की तरह लिखें। लिखते समय अस्पताल में रखी दवाएँ सुझाई जाती हैं; कोई और नाम भी लिखा जा सकता है।';

  @override
  String get prescriptionMaybeSaved =>
      'यह पर्चा शायद पहले ही सहेजा जा चुका है। दोबारा सहेजने से पहले नीचे की सूची देखें।';

  @override
  String get prescriptionNeedsVerification =>
      'यह कागज़ी पर्चा देने से पहले दूसरे फ़ार्मासिस्ट या एडमिन द्वारा सत्यापित होना चाहिए।';

  @override
  String get prescriptionQueue => 'पर्चे';

  @override
  String prescriptionSaved(String id) {
    return 'पर्चा #$id अस्पताल प्रणाली में सहेजा गया।';
  }

  @override
  String get prescriptionsIntro => 'आपके डॉक्टरों द्वारा लिखी गई दवाएँ।';

  @override
  String get priority => 'प्राथमिकता';

  @override
  String get priorityRoutine => 'सामान्य';

  @override
  String get priorityStat => 'तुरंत';

  @override
  String get profileChangesAtHospital =>
      'अपना विवरण बदलने के लिए कृपया अस्पताल के रिसेप्शन से संपर्क करें।';

  @override
  String get profileIntro => 'अस्पताल में दर्ज आपका विवरण।';

  @override
  String profileMenuFor(String name) {
    return '$name का प्रोफ़ाइल मेन्यू';
  }

  @override
  String get qualification => 'योग्यता';

  @override
  String get quantity => 'मात्रा';

  @override
  String get quantityNow => 'अभी देने की मात्रा';

  @override
  String get queueCall => 'बुलाएँ';

  @override
  String get queueComplete => 'पूरा करें';

  @override
  String get queueDoctorBusy =>
      'इस डॉक्टर के पास पहले से एक मरीज़ परामर्श में है। पहले उसे पूरा करें।';

  @override
  String queueFinishedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आज $count टोकन पूरे',
      one: 'आज 1 टोकन पूरा',
      zero: 'आज कोई टोकन पूरा नहीं',
    );
    return '$_temp0';
  }

  @override
  String get queueIntro =>
      'आज की परामर्श कतार में आपकी जगह। यह पेज खुला रहने पर हर 30 सेकंड में फिर जाँचता है।';

  @override
  String queueMoveConfirm(String token) {
    return 'टोकन #$token कतार से हटेगा। अस्पताल प्रणाली मरीज़ को सूचित कर सकती है।';
  }

  @override
  String get queueMoveFailed => 'कतार अपडेट नहीं हो सकी';

  @override
  String get queueNoShow => 'नहीं आए';

  @override
  String get queuePosition => 'कतार में स्थान';

  @override
  String get queueSkip => 'छोड़ें';

  @override
  String get queueStartConsultation => 'परामर्श शुरू करें';

  @override
  String get queueStatus => 'कतार की स्थिति';

  @override
  String get quickActions => 'तुरंत करने वाले काम';

  @override
  String get reasonForVisit => 'आने का कारण';

  @override
  String get reasonRequired => 'कारण (आवश्यक)';

  @override
  String get recentConsultations => 'हाल के परामर्श';

  @override
  String get recentDispensing => 'हाल में दी गई दवाएँ';

  @override
  String get recentLabReports => 'हाल की लैब रिपोर्ट';

  @override
  String get recentNursingActivity => 'हाल की नर्सिंग गतिविधि';

  @override
  String get recentPrescriptions => 'हाल के पर्चे';

  @override
  String get recentStockMovements => 'हाल की स्टॉक गतिविधि';

  @override
  String get recentlyRegistered => 'हाल में पंजीकृत मरीज़';

  @override
  String get receptionAppointmentsIntro =>
      'इस अस्पताल की बुकिंग। कतार टोकन देने के लिए मरीज़ों को चेक-इन करें।';

  @override
  String receptionCheckedIn(String name, String token) {
    return '$name चेक-इन हो गए। टोकन #$token।';
  }

  @override
  String get receptionCheckIn => 'चेक-इन';

  @override
  String get receptionLink => 'इस अस्पताल में पंजीकरण करें';

  @override
  String receptionLinked(String name, String uhid) {
    return '$name अब यहाँ पंजीकृत हैं। मरीज़ आईडी: $uhid';
  }

  @override
  String get receptionLinkIntro =>
      'ऐसे मरीज़ के लिए जिनका पहले से खाता है, जैसे मरीज़ ऐप से। उनका मोबाइल नंबर और जन्म तिथि पूछें।';

  @override
  String get receptionLinkTitle => 'मौजूदा मरीज़ का यहाँ पंजीकरण करें';

  @override
  String get receptionMultipleMatch =>
      'इस मोबाइल नंबर और जन्म तिथि से एक से अधिक मरीज़ मिले। मरीज़ से ऐप से जुड़ने को कहें।';

  @override
  String get receptionNoAppointments => 'इस दिन कोई बुकिंग नहीं।';

  @override
  String get receptionNoMatch =>
      'इस मोबाइल नंबर और जन्म तिथि से कोई मरीज़ नहीं मिला। उन्हें नए मरीज़ के रूप में पंजीकृत करें।';

  @override
  String get receptionNoResults => 'कोई मरीज़ नहीं मिला।';

  @override
  String get receptionPatientsIntro =>
      'मरीज़ खोजें, नया मरीज़ पंजीकृत करें, या मौजूदा मरीज़ का इस अस्पताल में पंजीकरण करें।';

  @override
  String get receptionPhoneInvalid => '10 अंकों का मोबाइल नंबर दर्ज करें।';

  @override
  String get receptionPortalAccount =>
      'इस मोबाइल नंबर का पहले से मरीज़ ऐप खाता है। नीचे जन्म तिथि से उसी मरीज़ का यहाँ पंजीकरण करें।';

  @override
  String get receptionPossibleDuplicate =>
      'इस मोबाइल नंबर से एक मरीज़ यहाँ पहले से पंजीकृत है। सूची देखें, या अलग व्यक्ति हो तो फिर भी पंजीकृत करें।';

  @override
  String get receptionQueueIntro =>
      'इस अस्पताल की आज की कतार। डॉक्टर अपनी कतार से मरीज़ों को बुलाते और देखते हैं।';

  @override
  String get receptionRegister => 'मरीज़ पंजीकृत करें';

  @override
  String get receptionRegisterAnyway => 'फिर भी पंजीकृत करें';

  @override
  String receptionRegistered(String name, String uhid) {
    return '$name पंजीकृत हो गए। मरीज़ आईडी: $uhid';
  }

  @override
  String get receptionRegisterTitle => 'नया मरीज़ पंजीकृत करें';

  @override
  String get receptionSearch => 'खोजें';

  @override
  String get receptionSearchHint => 'नाम, मोबाइल नंबर या मरीज़ आईडी';

  @override
  String get recordOn => 'इस पर दर्ज करें';

  @override
  String get recordSignedNoChange =>
      'यह रिकॉर्ड हस्ताक्षरित है और बदला नहीं जा सकता। इसके बजाय नया रिकॉर्ड जोड़ें।';

  @override
  String get referenceRange => 'संदर्भ सीमा';

  @override
  String get refresh => 'ताज़ा करें';

  @override
  String get refreshFailed => 'ताज़ा नहीं हो सका';

  @override
  String get refund => 'वापसी';

  @override
  String get registerAtHospital => 'पंजीकरण के लिए अस्पताल';

  @override
  String get registerIntro => 'स्टाफ़ खाते अस्पताल के निमंत्रण से बनते हैं।';

  @override
  String get registerTitle => 'अपना मरीज़ खाता बनाएँ';

  @override
  String registeredInTotal(String count) {
    return 'कुल $count पंजीकृत';
  }

  @override
  String get registration => 'पंजीकरण';

  @override
  String get releasedOn => 'जारी होने की तारीख';

  @override
  String get releasedResults => 'जारी परिणाम';

  @override
  String get remarks => 'टिप्पणी';

  @override
  String get removeMedicine => 'दवा हटाएँ';

  @override
  String get reorderLevel => 'पुनः ऑर्डर स्तर';

  @override
  String get reportNotes => 'रिपोर्ट टिप्पणी';

  @override
  String get resendCode => 'कोड दोबारा भेजें';

  @override
  String get resetCodeSent =>
      'यदि कोई सक्रिय स्टाफ़ खाता मेल खाता है, तो उसके दर्ज मोबाइल नंबर या ईमेल पते पर कोड भेजा गया है।';

  @override
  String get resetConfirmIntro =>
      'एसएमएस से आया कोड दर्ज करें और नया पासवर्ड चुनें।';

  @override
  String get resetPasswordTitle => 'अपना पासवर्ड रीसेट करें';

  @override
  String get resetRequestIntro =>
      'आपके स्टाफ़ खाते में दर्ज मोबाइल नंबर पर एक कोड भेजा जाता है।';

  @override
  String get restoreFailedBody =>
      'आपका साइन इन इस डिवाइस पर सुरक्षित है। कनेक्शन जाँचकर फिर कोशिश करें, या साइन आउट करें।';

  @override
  String get restoreFailedTitle => 'अस्पताल सर्वर तक नहीं पहुँच सके';

  @override
  String get restoringSession => 'आपका सत्र खोला जा रहा है…';

  @override
  String get resultNotReleased => 'परिणाम अभी जारी नहीं';

  @override
  String get results => 'परिणाम';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get roleAdmin => 'एडमिन';

  @override
  String get roleBillingStaff => 'बिलिंग स्टाफ़';

  @override
  String get roleBloodBankStaff => 'ब्लड बैंक स्टाफ़';

  @override
  String get roleCompounder => 'कंपाउंडर';

  @override
  String get roleDoctor => 'डॉक्टर';

  @override
  String get roleHomeBilling => 'आज की बिलिंग';

  @override
  String get roleHomeBloodBank => 'आज ब्लड बैंक';

  @override
  String get roleHomeDoctor => 'आज आपका क्लिनिक';

  @override
  String get roleHomeLaboratory => 'आज प्रयोगशाला';

  @override
  String get roleHomeNurse => 'आज आपका वार्ड';

  @override
  String get roleHomePharmacy => 'आज फ़ार्मेसी';

  @override
  String get roleHomeReceptionist => 'आज रिसेप्शन';

  @override
  String get roleHomeStore => 'आज भंडार';

  @override
  String get roleHospitalManager => 'अस्पताल प्रबंधक';

  @override
  String get roleInventoryStaff => 'भंडार स्टाफ़';

  @override
  String get roleLabStaff => 'लैब स्टाफ़';

  @override
  String get roleNurse => 'नर्स';

  @override
  String get rolePharmacist => 'फ़ार्मासिस्ट';

  @override
  String get roleReceptionist => 'रिसेप्शनिस्ट';

  @override
  String roomNumber(String room) {
    return 'कमरा $room';
  }

  @override
  String get route => 'मार्ग';

  @override
  String get saveNote => 'नोट सहेजें';

  @override
  String get saveNoteDraft => 'नोट मसौदे के रूप में सहेजें';

  @override
  String get saveVitals => 'वाइटल्स सहेजें';

  @override
  String get scheduledFor => 'निर्धारित समय';

  @override
  String get searchByNameOrCity => 'नाम या शहर से खोजें';

  @override
  String get searchHospitals => 'अस्पताल खोजें';

  @override
  String get searchMedicinesHint => 'नाम से दवा खोजें';

  @override
  String get searchPages => 'पेज खोजें';

  @override
  String get searchPatientName => 'मरीज़ के नाम से खोजें';

  @override
  String get searchPatientsHint => 'नाम, मोबाइल नंबर या यूएचआईडी';

  @override
  String get searchPrescriptionsHint => 'RX नंबर, मरीज़ का नाम या UHID';

  @override
  String get searchWardPatients => 'नाम, वार्ड या बेड से खोजें';

  @override
  String get selectDoctor => 'डॉक्टर चुनें';

  @override
  String get selectHospital => 'अस्पताल चुनें';

  @override
  String get selectHospitalForDashboard =>
      'डैशबोर्ड देखने के लिए ऊपर से अस्पताल चुनें।';

  @override
  String get selectHospitalTitle => 'अस्पताल चुनें';

  @override
  String get selectedHospital => 'चुना गया अस्पताल';

  @override
  String get sendEmailOtp => 'ईमेल OTP भेजें';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get sendResetCode => 'रीसेट कोड भेजें';

  @override
  String get serverConnection => 'सर्वर कनेक्शन';

  @override
  String get serverConnectionText =>
      'जाँचें कि यह डिवाइस अस्पताल सर्वर तक पहुँच सकता है।';

  @override
  String get sessionEndedNotice =>
      'आपका सत्र समाप्त हो गया। कृपया फिर से साइन इन करें।';

  @override
  String get setNewPassword => 'नया पासवर्ड सेट करें';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get shiftEvening => 'शाम';

  @override
  String get shiftMorning => 'सुबह';

  @override
  String get shiftNight => 'रात';

  @override
  String showingFirstOf(int shown, int total) {
    return '$total में से पहले $shown दिखाए गए हैं। सूची छोटी करने के लिए खोजें।';
  }

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get signInMethod => 'साइन इन का तरीका';

  @override
  String get signInRequired => 'साइन इन ज़रूरी है';

  @override
  String get signInTitle => 'साइन इन करें';

  @override
  String signInToOpen(String module) {
    return '$module खोलने के लिए अनुमति वाले स्टाफ़ खाते से साइन इन करें।';
  }

  @override
  String get signInToSee => 'देखने के लिए साइन इन करें';

  @override
  String get signInUnavailableBody =>
      'स्टाफ़ और मरीज़ साइन इन अगले ऐप अपडेट में आएगा। तब तक साइन इन के लिए वेब ऐप का उपयोग करें।';

  @override
  String get signInUnavailableTitle => 'इस ऐप संस्करण में अभी साइन इन नहीं है';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get signOutDevice => 'साइन आउट';

  @override
  String get signOutDeviceConfirm => 'इस डिवाइस को साइन आउट करें?';

  @override
  String get signOutEverywhere => 'हर जगह से साइन आउट';

  @override
  String get signOutEverywhereConfirm =>
      'इस डिवाइस समेत हर डिवाइस से साइन आउट करें?';

  @override
  String get signRecord => 'हस्ताक्षर करें';

  @override
  String get signRecordBody =>
      'हस्ताक्षरित रिकॉर्ड अंतिम होता है। सुधार नए रिकॉर्ड के रूप में जोड़े जाते हैं।';

  @override
  String get signRecordTitle => 'इस रिकॉर्ड पर हस्ताक्षर करें?';

  @override
  String signedInAs(String name) {
    return '$name के रूप में साइन इन';
  }

  @override
  String get signedInDevices => 'साइन-इन डिवाइस';

  @override
  String get signedInDevicesIntro =>
      'जिन डिवाइस पर आपका खाता साइन इन है। जिसे न पहचानें, उसे साइन आउट करें।';

  @override
  String signedOn(String date) {
    return 'हस्ताक्षरित $date';
  }

  @override
  String get sixDigitCode => '6 अंकों का कोड';

  @override
  String get skipTokenTitle => 'यह टोकन छोड़ें?';

  @override
  String get somePatientDataUnavailable => 'आपके कुछ रिकॉर्ड लोड नहीं हो सके।';

  @override
  String get somethingWentWrong => 'कुछ गलत हो गया';

  @override
  String get specialization => 'विशेषज्ञता';

  @override
  String get staffAccessEnded => 'पहुँच समाप्त';

  @override
  String get staffIntro => 'इस अस्पताल तक पहुँच वाले कर्मचारी।';

  @override
  String get staffInvitePending => 'निमंत्रण लंबित';

  @override
  String get staffManagersOnly =>
      'कर्मचारी सूची केवल इस अस्पताल के एडमिन या अस्पताल प्रबंधक देख सकते हैं।';

  @override
  String get staffNone => 'कोई कर्मचारी नहीं मिला।';

  @override
  String get staffPortal => 'स्टाफ़ पोर्टल';

  @override
  String get staffSearch => 'नाम या कर्मचारी आईडी से खोजें';

  @override
  String get staffSignIn => 'स्टाफ़ साइन इन';

  @override
  String get staffSignInIntro => 'अपने अस्पताल स्टाफ़ खाते का उपयोग करें।';

  @override
  String get startConsultation => 'परामर्श शुरू करें';

  @override
  String get startTask => 'शुरू करें';

  @override
  String get status => 'स्थिति';

  @override
  String get statusAcknowledged => 'पुष्टि की';

  @override
  String get statusAdmitted => 'भर्ती';

  @override
  String get statusCalled => 'बुलाया गया';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get statusCheckedIn => 'चेक-इन हो गया';

  @override
  String get statusCompleted => 'पूरा हुआ';

  @override
  String get statusConfirmed => 'पुष्ट';

  @override
  String get statusDeferred => 'टाला गया';

  @override
  String get statusDischargeInitiated => 'डिस्चार्ज शुरू';

  @override
  String get statusDischarged => 'डिस्चार्ज';

  @override
  String get statusDispensed => 'दवा दी गई';

  @override
  String get statusInConsultation => 'परामर्श में';

  @override
  String get statusInProgress => 'जारी';

  @override
  String get statusNoShow => 'नहीं आए';

  @override
  String get statusPaid => 'भुगतान हो गया';

  @override
  String get statusPartiallyDispensed => 'आंशिक दवा दी गई';

  @override
  String get statusPartiallyPaid => 'आंशिक भुगतान';

  @override
  String get statusPending => 'बाकी';

  @override
  String get statusReady => 'तैयार';

  @override
  String get statusReleased => 'जारी';

  @override
  String get statusScheduled => 'निर्धारित';

  @override
  String get statusUnpaid => 'बकाया';

  @override
  String get statusUrgent => 'तत्काल';

  @override
  String get statusWaiting => 'प्रतीक्षा में';

  @override
  String get stepChooseSlot => 'Choose a slot';

  @override
  String get stepChooseSlotText => 'Pick a date and an available time.';

  @override
  String get stepConfirm => 'Confirm';

  @override
  String get stepConfirmText => 'Sign in to confirm the booking.';

  @override
  String get stepSelectDoctor => 'डॉक्टर चुनें';

  @override
  String get stepSelectDoctorText => 'Choose a department and doctor.';

  @override
  String get stepSelectHospitalText => 'Pick where you want to be seen.';

  @override
  String get stockAdjust => 'समायोजित';

  @override
  String get stockBatch => 'स्टॉक बैच';

  @override
  String get stockChangedByStore =>
      'यहाँ स्टॉक केवल देखा जा सकता है। यह केवल दवा देने या आने पर, या स्टोर (एडमिन, हॉस्पिटल मैनेजर या इन्वेंटरी स्टाफ़) के सुधार से बदलता है।';

  @override
  String get stockIn => 'आया';

  @override
  String get stockMovements => 'स्टॉक गतिविधि';

  @override
  String get stockOut => 'गया';

  @override
  String get substitute => 'विकल्प';

  @override
  String substituteFor(String medicine) {
    return '$medicine के बदले';
  }

  @override
  String get substituteReason => 'विकल्प क्यों दिया जा रहा है?';

  @override
  String get supplier => 'आपूर्तिकर्ता';

  @override
  String get switchingHospitalNote =>
      'अस्पताल बदलने पर आपकी हर सूची उस अस्पताल के रिकॉर्ड दिखाने लगती है।';

  @override
  String get tabEmail => 'ईमेल';

  @override
  String get tabFamily => 'परिवार';

  @override
  String get tabMobileOtp => 'मोबाइल OTP';

  @override
  String get tabTokenId => 'टोकन / ID';

  @override
  String get testDate => 'जाँच की तारीख';

  @override
  String get thisDevice => 'यह डिवाइस';

  @override
  String get tileAppointmentsToday => 'आज के अपॉइंटमेंट';

  @override
  String get tileBedsAvailable => 'उपलब्ध बिस्तर';

  @override
  String get tileBillingPending => 'भुगतान बाकी बिल';

  @override
  String get tileCollectedToday => 'आज की वसूली';

  @override
  String get tileCurrentAdmissions => 'मौजूदा भर्ती';

  @override
  String get tileLabCompleted => 'पूरी हुई लैब जाँच';

  @override
  String get tileLabPending => 'बाकी लैब जाँच';

  @override
  String get tileLabUrgent => 'अर्जेंट लैब जाँच';

  @override
  String get tilePatientsToday => 'आज पंजीकृत मरीज़';

  @override
  String get tileWaitingInQueue => 'कतार में प्रतीक्षा';

  @override
  String get timeLabel => 'समय';

  @override
  String get toDispense => 'देना है';

  @override
  String get todayAtAGlance => 'आज एक नज़र में';

  @override
  String get todaysAppointments => 'आज के अपॉइंटमेंट';

  @override
  String get todaysPatientFlow => 'आज के मरीज़';

  @override
  String get todaysShift => 'आज की ड्यूटी';

  @override
  String get tokenCalled => 'आपका टोकन बुलाया गया है';

  @override
  String get tokenCalledBody => 'कृपया अभी परामर्श क्षेत्र में जाएँ।';

  @override
  String get tokenIdHint =>
      'पंजीकरण की मरीज़ ID अपने खाते के पासवर्ड के साथ उपयोग करें।';

  @override
  String get tokenIdIntro => 'अपना टोकन नंबर या अस्पताल मरीज़ ID दर्ज करें';

  @override
  String get tokenInConsultation =>
      'आप अभी डॉक्टर के पास हैं। आपका परामर्श चल रहा है।';

  @override
  String get tokenLabel => 'टोकन';

  @override
  String get tokenNext => 'अगला नंबर आपका है। डॉक्टर जल्द ही आपको देखेंगे।';

  @override
  String tokenNumber(String number) {
    return 'टोकन $number';
  }

  @override
  String get tokenOrPatientId => 'टोकन नंबर / मरीज़ ID';

  @override
  String get totalMedicines => 'दवा बैच';

  @override
  String get triageCritical => 'गंभीर';

  @override
  String get triageEmergency => 'आपातकालीन';

  @override
  String get triageNonUrgent => 'गैर-ज़रूरी';

  @override
  String get triageSemiUrgent => 'अर्ध-ज़रूरी';

  @override
  String get triageUrgent => 'ज़रूरी';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get typeModuleName => 'मॉड्यूल का नाम लिखें…';

  @override
  String typeToSearch(int count) {
    return 'खोजने के लिए कम से कम $count अक्षर लिखें';
  }

  @override
  String get unitPrice => 'इकाई मूल्य';

  @override
  String get unread => 'अपठित';

  @override
  String unreadNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपकी $count अपठित सूचनाएँ हैं',
      one: 'आपकी 1 अपठित सूचना है',
    );
    return '$_temp0';
  }

  @override
  String get upcomingAppointments => 'आगामी अपॉइंटमेंट';

  @override
  String get useDifferentNumber => 'दूसरा नंबर इस्तेमाल करें';

  @override
  String get usernameOrEmail => 'यूज़रनेम या ईमेल';

  @override
  String get verified => 'सत्यापित';

  @override
  String get verifyAndContinue => 'पुष्टि करें और आगे बढ़ें';

  @override
  String get verifyAndContinueShort => 'सत्यापित करें और आगे बढ़ें';

  @override
  String verifyEmailIntro(String email) {
    return '$email पर भेजा गया कोड दर्ज करें। फिर अपने ईमेल और पासवर्ड से साइन इन करें।';
  }

  @override
  String get verifyOtp => 'OTP सत्यापित करें';

  @override
  String get verifyUsingEmail => 'ईमेल से सत्यापित करें';

  @override
  String get verifyYourEmail => 'अपना ईमेल सत्यापित करें';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get viewMyAppointments => 'मेरे अपॉइंटमेंट देखें';

  @override
  String get viewProfile => 'प्रोफ़ाइल देखें';

  @override
  String viewingHospital(String name) {
    return '$name के रिकॉर्ड दिख रहे हैं';
  }

  @override
  String get visitClosedReadOnly =>
      'यह विज़िट बंद है। इसके रिकॉर्ड केवल पढ़ने के लिए हैं।';

  @override
  String get visitNotYourPatient =>
      'केवल इस विज़िट के डॉक्टर ही परामर्श शुरू या पूरा कर सकते हैं।';

  @override
  String get visitPatientNotCalled =>
      'इस मरीज़ को अभी बुलाया नहीं गया है। पहले कतार से बुलाएँ।';

  @override
  String get visits => 'विज़िट';

  @override
  String get visitStatusMovedOn =>
      'यह विज़िट पहले ही आगे बढ़ चुकी है, इसलिए स्थिति नहीं बदली। पेज अब इसकी मौजूदा स्थिति दिखाता है।';

  @override
  String get vitalBloodPressure => 'रक्तचाप';

  @override
  String get vitalBloodSugar => 'ब्लड शुगर';

  @override
  String get vitalDiastolic => 'डायस्टोलिक बीपी';

  @override
  String get vitalHeight => 'ऊँचाई';

  @override
  String get vitalNegative => 'ऋणात्मक नहीं हो सकता।';

  @override
  String get vitalNotANumber => 'संख्या दर्ज करें।';

  @override
  String get vitalPainScore => 'दर्द स्कोर';

  @override
  String get vitalPulse => 'नाड़ी';

  @override
  String get vitalRespiratoryRate => 'श्वसन दर';

  @override
  String get vitalSpo2 => 'एसपीओ₂';

  @override
  String get vitalSystolic => 'सिस्टोलिक बीपी';

  @override
  String get vitalTemperature => 'तापमान';

  @override
  String get vitalUnitNotRecorded => 'इकाई दर्ज नहीं';

  @override
  String get vitalTooHigh => 'अनुमत अधिकतम से अधिक।';

  @override
  String get vitalTooPrecise => 'अधिकतम 2 दशमलव स्थान।';

  @override
  String get vitalWeight => 'वज़न';

  @override
  String get vitalWholeNumber => 'पूर्ण संख्या दर्ज करें।';

  @override
  String get vitals => 'वाइटल्स';

  @override
  String get vitalsSaved => 'वाइटल्स अस्पताल प्रणाली में सहेजे गए।';

  @override
  String get waitingPatients => 'प्रतीक्षा में';

  @override
  String get wardAndBed => 'वार्ड और बेड';

  @override
  String get wardAttention => 'वार्ड में ध्यान देने योग्य';

  @override
  String get wardOrderAdd => 'दवा का आदेश दें';

  @override
  String get wardOrderDose => 'खुराक (शक्ति सहित)';

  @override
  String get wardOrderEndDate => 'अंतिम दिन (वैकल्पिक)';

  @override
  String get wardOrderFieldsRequired =>
      'दवा चुनें और खुराक, मार्ग और आवृत्ति भरें।';

  @override
  String get wardOrderMedicine => 'दवा (मरीज़ के पर्चों से)';

  @override
  String get wardOrderNoMedicines =>
      'आदेश के लिए कोई निर्धारित दवा नहीं। पहले परामर्श में पर्चा लिखें।';

  @override
  String get wardOrderNone => 'अभी कोई दवा आदेश नहीं।';

  @override
  String get wardOrdersIntro =>
      'नर्सों के लिए आदेश। खुराक तभी दी गई मानी जाती है जब नर्स उसे दर्ज करे।';

  @override
  String get wardOrdersTitle => 'वार्ड दवा आदेश';

  @override
  String get wardOrderStop => 'रोकें';

  @override
  String get wardOrderStopped => 'रोका गया';

  @override
  String get wardPatients => 'वार्ड के मरीज़';

  @override
  String get wardPatientsIntro =>
      'आज आपकी ड्यूटी के मरीज़: आपके वार्ड में, या आपको सौंपे गए।';

  @override
  String get weWillSendCode => 'हम 6 अंकों का सत्यापन कोड भेजेंगे';

  @override
  String get welcome => 'स्वागत है';

  @override
  String get writeInConsultation => 'परामर्श में लिखें';

  @override
  String get yourMobileNumber => 'आपका मोबाइल नंबर';

  @override
  String get firstDoseLabel => 'पहली खुराक';

  @override
  String get firstDoseNextRound => 'अगला दवा राउंड';

  @override
  String get firstDoseNow => 'अभी शुरू करें';

  @override
  String get firstDoseAt => 'निश्चित समय';

  @override
  String get firstDosePickTime => 'पहली खुराक की तारीख और समय चुनें';

  @override
  String get firstDoseReviewTitle => 'खुराक का समय देखें';

  @override
  String firstDoseReviewFirst(String when) {
    return 'पहली खुराक: $when';
  }

  @override
  String firstDoseReviewNext(String times) {
    return 'फिर: $times';
  }

  @override
  String firstDoseReviewCount(int count) {
    return '$count खुराकें तय';
  }

  @override
  String get firstDosePrn =>
      'ज़रूरत पड़ने पर (PRN): कोई खुराक तय नहीं होती। नर्स हर खुराक देने पर दर्ज करती है।';

  @override
  String get firstDoseChoose =>
      'पहली खुराक अपने आप तय नहीं हो सकती: इस अस्पताल में इस आदेश के लिए दवा राउंड तय नहीं हैं। अभी शुरू करें या निश्चित समय चुनें।';

  @override
  String get firstDoseRefused =>
      'पहली खुराक का यह समय नहीं चल सकता: यह बीत चुका है या आदेश की तारीखों से बाहर है। दूसरा समय चुनें।';

  @override
  String finalBillConfirmTitle(String patient) {
    return '$patient का अंतिम बिल बनाएँ?';
  }

  @override
  String get finalBillConfirmBody =>
      'अंतिम बिल में ऊपर दिए बिस्तर के दिन और इस भर्ती के पहले से दर्ज शुल्क शामिल होते हैं। बनने के बाद इसे केवल एडमिन या हॉस्पिटल मैनेजर कारण देकर रद्द कर सकते हैं।';

  @override
  String get prnGiveDose => 'खुराक दें';

  @override
  String get prnAsNeededHint =>
      'ज़रूरत पड़ने पर (PRN): मरीज़ को ज़रूरत हो तब दें, डॉक्टर की सीमा के भीतर।';

  @override
  String prnLimitInterval(String hours) {
    return 'खुराकों के बीच कम से कम $hours घंटे';
  }

  @override
  String prnLimitDaily(int count) {
    return '24 घंटे में अधिकतम $count खुराक';
  }

  @override
  String get prnNoLimits => 'डॉक्टर ने खुराक की कोई सीमा तय नहीं की';

  @override
  String get prnConfirmTitle => 'क्या यह ज़रूरत वाली खुराक अभी दें?';

  @override
  String get prnNoteLabel => 'कारण या टिप्पणी (वैकल्पिक)';

  @override
  String prnTooSoon(String hours) {
    return 'दर्ज नहीं हुई: पिछली खुराक के बहुत जल्दी बाद। यह आदेश हर $hours घंटे में एक खुराक की अनुमति देता है। मरीज़ को पहले ज़रूरत हो तो डॉक्टर से पूछें।';
  }

  @override
  String prnDailyLimitReached(int count) {
    return 'दर्ज नहीं हुई: यह आदेश 24 घंटे में अधिकतम $count खुराक की अनुमति देता है, और इतनी दी जा चुकी हैं। और देने से पहले डॉक्टर से पूछें।';
  }

  @override
  String get prnIntervalField => 'खुराकों के बीच न्यूनतम घंटे (वैकल्पिक)';

  @override
  String get prnMaxDosesField => '24 घंटे में अधिकतम खुराक (वैकल्पिक)';

  @override
  String get prnLimitsInvalid =>
      'खुराक की सीमा संख्या में लिखें (घंटे 0 से अधिक, खुराक 1 से 48), या खाली छोड़ें।';

  @override
  String get labStepReject => 'परिणाम अस्वीकार करें';

  @override
  String get labRejectReason => 'परिणाम गलत क्यों है?';

  @override
  String get labRejectHelp =>
      'जाँच फिर से प्रोसेसिंग में जाती है और परिणाम दोबारा दर्ज होता है, फिर कोई दूसरा व्यक्ति सत्यापित करता है। अस्वीकार किया गया परिणाम सुरक्षित रहता है।';

  @override
  String get labRejectReasonRequired =>
      'बताएँ परिणाम गलत क्यों है (कम से कम 5 अक्षर)।';

  @override
  String get devSignInTitle => 'डेवलपमेंट साइन-इन (अस्थायी)';

  @override
  String get devSignInIntro =>
      'हर रोल के लिए एक ही मोबाइल नंबर या ईमेल और पासवर्ड। बाद में OTP साइन-इन इसकी जगह लेगा।';

  @override
  String get devSignInIdentifier => 'मोबाइल नंबर या ईमेल';

  @override
  String get devSignInPassword => 'डेमो पासवर्ड';

  @override
  String get devSignInRole => 'किस रोल में साइन इन करें';

  @override
  String devSignInAs(String role) {
    return '$role के रूप में साइन इन करें';
  }

  @override
  String adminIntro(String hospital) {
    return '$hospital के कर्मचारी, ढाँचा और गतिविधि।';
  }

  @override
  String get adminSelectHospital => 'प्रबंधन के लिए अस्पताल चुनें।';

  @override
  String get adminSelectHospitalTitle => 'अस्पताल चुनें';

  @override
  String get adminSelectHospitalBody => 'ऊपर हेडर में अस्पताल चुनें।';

  @override
  String get adminSomeFigures => 'कुछ आँकड़े लोड नहीं हो सके';

  @override
  String get adminActiveStaff => 'सक्रिय कर्मचारी';

  @override
  String adminInTotal(String count) {
    return 'कुल $count';
  }

  @override
  String get adminInvitePending => 'निमंत्रण बाकी';

  @override
  String get adminInviteHint => 'निमंत्रित, पासवर्ड अभी सेट नहीं';

  @override
  String adminPatientsRegistered(String total) {
    return '$total मरीज़ पंजीकृत';
  }

  @override
  String get adminAreas => 'प्रशासन के क्षेत्र';

  @override
  String get adminAreaSetup => 'अस्पताल सेटअप';

  @override
  String get adminAreaSetupText => 'नया अस्पताल, वार्ड, बेड और कर्मचारी';

  @override
  String get adminAreaUsersText =>
      'कर्मचारियों को आमंत्रित करें और रोल तय करें';

  @override
  String get adminAreaRolesText => 'हर रोल किस काम के लिए है';

  @override
  String get adminAreaPermissionsText => 'हर रोल की मॉड्यूल पहुँच';

  @override
  String get adminAreaDepartmentsText => 'क्लिनिक और उनके प्रमुख';

  @override
  String get adminAreaHospitalsText => 'अस्पताल का विवरण';

  @override
  String get adminAreaDoctorsText => 'निर्देशिका और उपलब्धता';

  @override
  String get adminAreaNursing => 'नर्सिंग';

  @override
  String get adminAreaNursingText => 'नर्सें और वार्ड का काम';

  @override
  String get adminAreaCompounders => 'कंपाउंडर';

  @override
  String get adminAreaCompoundersText => 'कंपाउंडर कार्यक्षेत्र';

  @override
  String get adminRecentActivity => 'हाल की गतिविधि';

  @override
  String get adminFromAudit => 'ऑडिट ट्रेल से';

  @override
  String get adminOpenAudit => 'ऑडिट लॉग खोलें';

  @override
  String get adminAuditUnavailable => 'ऑडिट ट्रेल उपलब्ध नहीं';

  @override
  String get adminAuditUnavailableBody =>
      'केवल अस्पताल प्रशासक ऑडिट ट्रेल पढ़ सकते हैं।';

  @override
  String get adminNoActivity => 'अभी कोई गतिविधि दर्ज नहीं';

  @override
  String get adminJustNow => 'अभी-अभी';

  @override
  String adminMinutesAgo(String count) {
    return '$count मिनट पहले';
  }

  @override
  String adminHoursAgo(String count) {
    return '$count घंटे पहले';
  }

  @override
  String adminUserId(String id) {
    return 'यूज़र $id';
  }

  @override
  String get adminDeliveryTitle => 'संदेश डिलीवरी';

  @override
  String get adminDeliveryIntro =>
      'हर सूचना भेजने की कोशिश, उसके नतीजे के साथ।';

  @override
  String get adminNotForRole => 'आपके रोल के लिए उपलब्ध नहीं';

  @override
  String get adminDeliveryFailed => 'डिलीवरी लोड नहीं हो सकी';

  @override
  String get adminNoDeliveries => 'अभी कोई संदेश नहीं भेजा गया';

  @override
  String get adminVoiceTitle => 'वॉइस कॉल विकल्प';

  @override
  String get adminVoiceIntro =>
      'टेक्स्ट संदेश न पहुँचने पर कतार में लगी स्वचालित कॉल।';

  @override
  String get adminVoiceFailed => 'वॉइस कॉल लोड नहीं हो सकीं';

  @override
  String get adminNoVoice => 'कोई वॉइस कॉल कतार में नहीं';

  @override
  String get adminRightsTitle => 'मरीज़ों के डेटा अनुरोध';

  @override
  String get adminRightsIntro =>
      'DPDP अधिनियम के तहत अनुरोध और शिकायतें, नियत तारीख तक जवाब।';

  @override
  String get adminNoRights => 'कोई खुला डेटा अनुरोध नहीं';

  @override
  String get adminRightsFailed => 'डेटा अनुरोध लोड नहीं हो सके।';

  @override
  String get adminOverdue => 'समय निकल गया';

  @override
  String adminDue(String date) {
    return 'नियत $date';
  }

  @override
  String get adminAnswer => 'जवाब दें';

  @override
  String get adminAnswerTitle => 'अनुरोध का जवाब दें';

  @override
  String get adminOutcome => 'परिणाम';

  @override
  String get adminInProgress => 'प्रगति पर';

  @override
  String get adminCompleted => 'पूरा हुआ';

  @override
  String get adminRefused => 'अस्वीकार';

  @override
  String get adminAnswerToPatient => 'मरीज़ को जवाब';

  @override
  String get adminAnswerHint =>
      'क्या किया गया, या क्यों नहीं (जैसे कानून के तहत रखा जाने वाला रिकॉर्ड)।';

  @override
  String get adminSave => 'सहेजें';

  @override
  String get adminAnswerRecorded => 'जवाब दर्ज हो गया।';

  @override
  String get adminAnswerFailed => 'जवाब सहेजा नहीं गया।';

  @override
  String adminChannelStatus(String channel, String when) {
    return '$channel · $when';
  }

  @override
  String get usersTotal => 'कुल कर्मचारी';

  @override
  String get usersActive => 'सक्रिय';

  @override
  String get usersInactive => 'निष्क्रिय';

  @override
  String get usersAllRoles => 'सभी रोल';

  @override
  String get usersAllStatus => 'सभी स्थिति';

  @override
  String get usersInvite => 'कर्मचारी आमंत्रित करें';

  @override
  String get usersInviteIntro =>
      'उन्हें पासवर्ड सेट करने का लिंक मिलेगा, फिर वे आपके चुने रोल से साइन इन करेंगे।';

  @override
  String get usersFullName => 'पूरा नाम';

  @override
  String get usersMobile => 'मोबाइल नंबर';

  @override
  String get usersMobileHint => 'साइन-इन कोड इस पर आता है';

  @override
  String get usersEmail => 'ईमेल';

  @override
  String get usersEmailHint => 'ईमेल सेट होने पर निमंत्रण यहाँ भेजा जाता है';

  @override
  String get usersRole => 'रोल';

  @override
  String get usersSpeciality => 'विशेषज्ञता';

  @override
  String get usersSpecialityHint =>
      'बुकिंग में दिखती है; खाली छोड़ने पर विभाग का नाम';

  @override
  String get usersDepartment => 'विभाग';

  @override
  String get usersDepartmentHint => 'सभी विभागों में काम के लिए खाली छोड़ें';

  @override
  String get usersAllDepartments => 'सभी विभाग';

  @override
  String get usersSend => 'निमंत्रण भेजें';

  @override
  String get usersPhoneInvalid =>
      '10 अंकों का मोबाइल नंबर डालें। साइन-इन कोड इसी पर भेजा जाता है।';

  @override
  String get usersNameRequired => 'व्यक्ति का पूरा नाम डालें।';

  @override
  String usersInviteFor(String name) {
    return '$name के लिए निमंत्रण';
  }

  @override
  String usersInviteUsername(String username) {
    return 'यूज़रनेम $username।';
  }

  @override
  String get usersEmailed => 'लिंक उन्हें ईमेल कर दिया गया।';

  @override
  String get usersNotEmailed => 'ईमेल सेट नहीं है, इसलिए यह लिंक खुद भेजें।';

  @override
  String get usersLinkOnce =>
      'यह एक बार काम करता है और कुछ दिनों में समाप्त हो जाता है।';

  @override
  String get usersCopyLink => 'लिंक कॉपी करें';

  @override
  String get usersCopied => 'कॉपी हो गया';

  @override
  String usersAlreadyStaff(String name, String role) {
    return '$name का पहले से स्टाफ खाता है, उन्हें इस अस्पताल में $role के रूप में जोड़ा गया। वे अपने मौजूदा पासवर्ड से साइन इन करेंगे।';
  }

  @override
  String get usersManage => 'प्रबंधित करें';

  @override
  String usersRoleChanged(String name, String role) {
    return '$name अब $role हैं।';
  }

  @override
  String usersDeptChanged(String name, String department) {
    return '$name अब $department में काम करते हैं।';
  }

  @override
  String usersAllDeptChanged(String name) {
    return '$name अब सभी विभागों में काम करते हैं।';
  }

  @override
  String get usersRemoveAccess => 'पहुँच हटाएँ';

  @override
  String get usersRestoreAccess => 'पहुँच वापस दें';

  @override
  String usersRemoveConfirm(String name) {
    return '$name की इस अस्पताल तक पहुँच हटाएँ?';
  }

  @override
  String usersRestored(String name) {
    return '$name इस अस्पताल में फिर से साइन इन कर सकते हैं।';
  }

  @override
  String usersRemoved(String name) {
    return '$name की पहुँच हटा दी गई।';
  }

  @override
  String get usersNewLink => 'नया लिंक';

  @override
  String usersNewLinkNotice(String name) {
    return '$name के लिए नया निमंत्रण लिंक नीचे है।';
  }

  @override
  String get usersNotSaved => 'बदलाव सहेजा नहीं गया।';

  @override
  String get usersInviteFailed => 'निमंत्रण नहीं भेजा गया।';

  @override
  String get usersInvitePendingTotal => 'निमंत्रण बाकी';

  @override
  String get roleDescAdmin =>
      'स्टाफ़ और सेटिंग्स सहित इस अस्पताल का पूरा प्रशासन';

  @override
  String get roleDescHospitalManager =>
      'अस्पताल संचालन, स्टाफ़ (एडमिन छोड़कर), बिलिंग और रिपोर्ट';

  @override
  String get roleDescDoctor =>
      'परामर्श, निदान, पर्चे, ऑर्डर, AI नोट्स, डिस्चार्ज सारांश';

  @override
  String get roleDescNurse =>
      'वाइटल्स, नर्सिंग नोट्स और आकलन, MAR, नमूना संग्रह, IPD और ER देखभाल';

  @override
  String get roleDescReceptionist =>
      'मरीज़ पंजीकरण, अपॉइंटमेंट, कतार और OPD बिलिंग';

  @override
  String get roleDescPharmacist => 'दवाइयाँ, स्टॉक, वितरण और फ़ार्मेसी बिक्री';

  @override
  String get roleDescCompounder => 'दवा तैयारी और वितरण में सहायता';

  @override
  String get roleDescLabStaff =>
      'नमूना प्रबंधन, परिणाम दर्ज करना, सत्यापन और जारी करना';

  @override
  String get roleDescRadiologyStaff =>
      'Imaging schedule, studies performed and images attached';

  @override
  String get roleDescBillingStaff => 'बिल, भुगतान, रिफ़ंड और बीमा दावे';

  @override
  String get roleDescInventoryStaff =>
      'आपूर्तिकर्ता, खरीद ऑर्डर, माल प्राप्ति और स्टॉक';

  @override
  String get roleDescBloodBankStaff => 'रक्त भंडार, अनुरोध और जारी करना';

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
  String get roleRadiologyStaff => 'रेडियोलॉजी स्टाफ़';

  @override
  String get rolesIntro =>
      'हर अस्पताल सदस्यता पर सर्वर ये भूमिकाएँ लागू करता है। लोगों को भूमिकाएँ उपयोगकर्ता पेज पर दें।';

  @override
  String rolesActive(String count) {
    return '$count सक्रिय';
  }

  @override
  String get rolesCountsFailed => 'स्टाफ़ की गिनती उपलब्ध नहीं।';

  @override
  String get rolesMatrix => 'पहुँच तालिका';

  @override
  String get rolesMatrixHint =>
      'R = पढ़ना, RW = पढ़ना और लिखना। मरीज़ केवल अपने जारी किए गए रिकॉर्ड देखते हैं।';

  @override
  String get rolesModule => 'मॉड्यूल';

  @override
  String get permIntro =>
      'इस अस्पताल प्रणाली में हर भूमिका क्या देख और कर सकती है।';

  @override
  String get permBuiltInTitle => 'भूमिकाएँ पहले से तय हैं';

  @override
  String get permBuiltInAdmin =>
      'ये नियम एप्लिकेशन का हिस्सा हैं, और सर्वर हर अनुरोध को इनसे जाँचता है। इस अस्पताल में आप किसी भूमिका के लिए मॉड्यूल को सिर्फ़ देखने लायक या बंद कर सकते हैं; किसी भूमिका को उसकी मौजूदा पहुँच से ज़्यादा नहीं दे सकते। किसी एक व्यक्ति की पहुँच बदलने के लिए Users में उसकी भूमिका बदलें।';

  @override
  String get permBuiltInReadOnly =>
      'ये नियम एप्लिकेशन का हिस्सा हैं और सर्वर हर अनुरोध को इनसे जाँचता है। इन्हें यहाँ बदला नहीं जा सकता। किसी व्यक्ति की अनुमति बदलने के लिए, उपयोगकर्ता में उस अस्पताल के लिए उसे दूसरी भूमिका दें।';

  @override
  String get permAtHospital => 'इस अस्पताल में';

  @override
  String get permBuiltIn => 'मूल';

  @override
  String get permViewOnly => 'सिर्फ़ देखना';

  @override
  String get permNoAccess => 'पहुँच नहीं';

  @override
  String get permAllowed => 'अनुमति है';

  @override
  String get permNotAllowed => 'अनुमति नहीं';

  @override
  String get permAdminFull =>
      'एडमिन को अपने अस्पताल के हर मॉड्यूल तक पूरी पहुँच है।';

  @override
  String permNotListed(String name) {
    return 'जो मॉड्यूल सूची में नहीं हैं वे $name के लिए उपलब्ध नहीं हैं।';
  }

  @override
  String permSaved(String role, String module) {
    return '$role के लिए सेव: $module।';
  }

  @override
  String get permSaveFailed => 'प्रतिबंध सहेजा नहीं जा सका।';

  @override
  String deptIntroHospital(String hospital) {
    return '$hospital के विभाग और क्लिनिक।';
  }

  @override
  String get deptAdd => 'विभाग जोड़ें';

  @override
  String get deptAddTitle => 'विभाग जोड़ें';

  @override
  String get deptEditTitle => 'विभाग संपादित करें';

  @override
  String get deptUpdate => 'विभाग अपडेट करें';

  @override
  String get deptEdit => 'बदलें';

  @override
  String get deptName => 'विभाग का नाम';

  @override
  String get deptCode => 'कोड';

  @override
  String get deptHeadOf => 'विभागाध्यक्ष';

  @override
  String get deptNotAssigned => 'नियुक्त नहीं';

  @override
  String get deptDescriptionField => 'विवरण';

  @override
  String get deptStatus => 'स्थिति';

  @override
  String get deptTotal => 'कुल विभाग';

  @override
  String get deptDoctorsAssigned => 'नियुक्त डॉक्टर';

  @override
  String get deptSearch => 'नाम, कोड या प्रमुख से खोजें';

  @override
  String get deptAllStatus => 'सभी स्थितियाँ';

  @override
  String get deptNameRequired => 'विभाग का नाम डालें';

  @override
  String get deptSaveFailed => 'विभाग सहेजा नहीं गया।';

  @override
  String get deptStatusFailed => 'स्थिति नहीं बदली।';

  @override
  String get deptNoneYet => 'अभी कोई विभाग नहीं।';

  @override
  String get hospListAdd => 'अस्पताल जोड़ें';

  @override
  String get hospAddTitle => 'अस्पताल जोड़ें';

  @override
  String get hospEditTitle => 'अस्पताल संपादित करें';

  @override
  String get hospUpdate => 'अस्पताल अपडेट करें';

  @override
  String get hospFormIntro => 'अस्पताल की जानकारी दर्ज करें';

  @override
  String get hospTotal => 'कुल अस्पताल';

  @override
  String get hospActiveTotal => 'सक्रिय अस्पताल';

  @override
  String get hospGovernment => 'सरकारी';

  @override
  String get hospPrivate => 'निजी';

  @override
  String get hospSearch => 'अस्पताल खोजें...';

  @override
  String get hospAllTypes => 'सभी प्रकार';

  @override
  String get hospNoneFound => 'कोई अस्पताल नहीं मिला';

  @override
  String get hospDelete => 'हटाएँ';

  @override
  String get hospDeleteConfirm => 'क्या आप सच में यह अस्पताल हटाना चाहते हैं?';

  @override
  String get hospNameLabel => 'अस्पताल का नाम';

  @override
  String get hospCodeLabel => 'अस्पताल कोड';

  @override
  String get hospCodeHint => 'उदाहरण: CHB001';

  @override
  String get hospUhidPrefix => 'UHID उपसर्ग';

  @override
  String hospUhidHint(String example) {
    return 'केवल अक्षर और अंक। नए मरीज़ों को $example जैसे UHID मिलेंगे। ख़ाली छोड़ने पर अस्पताल कोड लिया जाएगा।';
  }

  @override
  String get hospGrievanceTitle => 'शिकायत अधिकारी (डेटा सुरक्षा)';

  @override
  String get hospGrievanceName => 'शिकायत अधिकारी का नाम';

  @override
  String get hospGrievanceEmail => 'शिकायत अधिकारी का ईमेल';

  @override
  String get hospGrievancePhone => 'शिकायत अधिकारी का फ़ोन';

  @override
  String get hospAddressLabel => 'पता';

  @override
  String get hospContactNumber => 'संपर्क नंबर';

  @override
  String get hospEmailLabel => 'ईमेल';

  @override
  String get hospTypeLabel => 'अस्पताल का प्रकार';

  @override
  String get hospNameRequired => 'अस्पताल का नाम डालें';

  @override
  String get hospCodeRequired => 'अस्पताल कोड डालें';

  @override
  String get hospPhoneInvalid => '10 अंकों का सही फ़ोन नंबर डालें';

  @override
  String get hospSaveFailed => 'अस्पताल सहेजा नहीं जा सका।';

  @override
  String get hospDeleteFailed => 'अस्पताल हटाया नहीं जा सका।';

  @override
  String get hospStatusFailed => 'अस्पताल की स्थिति नहीं बदली।';

  @override
  String hospCounts(String departments, String doctors, String nurses) {
    return '$departments विभाग · $doctors डॉक्टर · $nurses नर्स';
  }

  @override
  String dutyIntro(String hospital) {
    return '$hospital की वार्ड और शिफ़्ट ड्यूटी। नर्स अपनी ड्यूटी के मरीज़ देखती है।';
  }

  @override
  String dutyUnlinked(String names) {
    return 'स्टाफ़ लॉगिन से जुड़ी नहीं, इसलिए अभी वार्ड के मरीज़ नहीं दिखते: $names। Nursing पेज पर हर नर्स का ईमेल उसके लॉगिन ईमेल जैसा रखें।';
  }

  @override
  String get dutyAssignTitle => 'ड्यूटी लगाएँ';

  @override
  String get dutyAssignIntro => 'चुने गए दिन की एक नर्स, एक वार्ड, एक शिफ़्ट।';

  @override
  String get dutyDate => 'तारीख';

  @override
  String get dutyNurse => 'नर्स';

  @override
  String get dutyWard => 'वार्ड';

  @override
  String get dutyShift => 'शिफ़्ट';

  @override
  String get dutyMorning => 'सुबह';

  @override
  String get dutyEvening => 'शाम';

  @override
  String get dutyNight => 'रात';

  @override
  String get dutyAssign => 'सौंपें';

  @override
  String dutyOn(String day) {
    return '$day की ड्यूटी';
  }

  @override
  String get dutyNone => 'इस दिन के लिए कोई ड्यूटी नहीं।';

  @override
  String get dutyOnDuty => 'ड्यूटी पर';

  @override
  String get dutyCancelled => 'रद्द';

  @override
  String get dutyCancel => 'रद्द करें';

  @override
  String get dutyRestore => 'वापस करें';

  @override
  String get dutyAssigned => 'ड्यूटी सौंप दी गई।';

  @override
  String get dutyLoadFailed => 'ड्यूटी सूची लोड नहीं हो सकी।';

  @override
  String get dutyAssignFailed => 'ड्यूटी नहीं सौंपी जा सकी।';

  @override
  String get dutyChangeFailed => 'ड्यूटी नहीं बदली जा सकी।';

  @override
  String get dutyNoWards =>
      'अभी कोई वार्ड नहीं। Hospital setup में वार्ड जोड़ें।';

  @override
  String auditIntroHospital(String hospital) {
    return '$hospital में दर्ज हर बदलाव, नवीनतम पहले। केवल पढ़ने के लिए।';
  }

  @override
  String get auditIntro => 'दर्ज हर बदलाव, नवीनतम पहले। केवल पढ़ने के लिए।';

  @override
  String get auditAction => 'कार्य';

  @override
  String get auditRecordType => 'रिकॉर्ड का प्रकार';

  @override
  String get auditUser => 'यूज़र';

  @override
  String get auditFrom => 'से';

  @override
  String get auditTo => 'तक';

  @override
  String get auditActionHint => 'जैसे delete';

  @override
  String get auditModelHint => 'जैसे Patient';

  @override
  String get auditUserHint => 'यूज़रनेम';

  @override
  String get auditClear => 'साफ़ करें';

  @override
  String get auditRemoved => 'हटाए गए रिकॉर्ड';

  @override
  String get auditApply => 'फ़िल्टर लगाएँ';

  @override
  String get auditNoMatch => 'कोई मेल खाती गतिविधि नहीं';

  @override
  String get auditForbidden =>
      'केवल इस अस्पताल के प्रशासक ऑडिट ट्रेल पढ़ सकते हैं।';

  @override
  String get auditSystem => 'सिस्टम';

  @override
  String get auditReason => 'कारण';

  @override
  String get auditValuesBefore => 'पहले के मान';

  @override
  String auditPageOf(String page, String pages, String count) {
    return 'पेज $page / $pages · $count रिकॉर्ड';
  }

  @override
  String get auditNext => 'अगला';

  @override
  String get auditPrevious => 'पिछला';

  @override
  String get auditAnyDate => 'कोई भी तारीख';

  @override
  String auditIp(String ip) {
    return 'IP $ip';
  }

  @override
  String get secTitle => 'सुरक्षा सेटिंग्स';

  @override
  String get secIntro =>
      'इस अस्पताल के सत्र, साइन-इन, अनुमतियाँ और अलर्ट। सिर्फ़ पढ़ने के लिए।';

  @override
  String secAlertCount(String count) {
    return '$count सुरक्षा अलर्ट';
  }

  @override
  String get secNoAlerts => 'कोई सुरक्षा अलर्ट नहीं';

  @override
  String get secVerifiedRequired =>
      'डॉक्टर अपना पंजीकरण सत्यापित होने के बाद ही हस्ताक्षर करते हैं।';

  @override
  String secUnverified(String count) {
    return '$count डॉक्टर अभी सत्यापित नहीं; सत्यापन अभी ज़रूरी नहीं।';
  }

  @override
  String get secAlerts => 'सुरक्षा अलर्ट';

  @override
  String get secAlertsEmpty => 'ध्यान देने लायक कुछ नहीं।';

  @override
  String get secSessions => 'सक्रिय सत्र';

  @override
  String get secSessionsEmpty => 'कोई स्टाफ़ साइन इन नहीं है।';

  @override
  String get secSignIns => 'साइन-इन इतिहास (30 दिन)';

  @override
  String get secSignInsEmpty => 'कोई साइन-इन दर्ज नहीं।';

  @override
  String get secStaff => 'स्टाफ़ अनुमतियाँ';

  @override
  String get secStaffEmpty => 'कोई स्टाफ़ नहीं।';

  @override
  String secSignedInLast(String signedIn, String lastUsed) {
    return 'साइन इन $signedIn · आख़िरी इस्तेमाल $lastUsed';
  }

  @override
  String get secServer => 'सर्वर कॉन्फ़िगरेशन (प्लेटफ़ॉर्म स्टाफ़)';

  @override
  String secWeak(String weak) {
    return '$weak सेटिंग प्रोडक्शन के लिए उपयुक्त नहीं';
  }

  @override
  String get secAllGood => 'जाँची गई सभी सेटिंग्स अनुशंसित मान पर हैं';

  @override
  String get secRecommended => 'अनुशंसित';

  @override
  String get secNotProduction => 'प्रोडक्शन के लिए नहीं';

  @override
  String get secInformation => 'जानकारी';

  @override
  String get secOn => 'चालू';

  @override
  String get secOff => 'बंद';

  @override
  String get secForbidden =>
      'केवल इस अस्पताल का Admin इसका सुरक्षा विवरण देख सकता है।';

  @override
  String get secUnavailable => 'सुरक्षा सेटिंग्स उपलब्ध नहीं';

  @override
  String get setupTitle => 'अस्पताल सेटअप';

  @override
  String get setupIntro =>
      'अस्पताल, उसके विभाग, वार्ड और बेड जोड़ें, और उसके स्टाफ़ को उनकी भूमिकाओं के साथ आमंत्रित करें।';

  @override
  String get setupStepHospital => 'अस्पताल';

  @override
  String get setupStepDepartments => 'विभाग';

  @override
  String get setupStepWards => 'वार्ड और बेड';

  @override
  String get setupStepStaff => 'स्टाफ़';

  @override
  String setupStepLabel(String number, String title) {
    return '$number. $title';
  }

  @override
  String setupSettingUp(String hospital) {
    return '$hospital का सेटअप। इसके विभाग, वार्ड और स्टाफ़ जोड़ने के लिए आगे बढ़ें।';
  }

  @override
  String get setupAddNew => 'इसके बजाय नया अस्पताल जोड़ें';

  @override
  String get setupOnlyAdmin => 'केवल एडमिन अस्पताल जोड़ सकते हैं';

  @override
  String get setupOnlyAdminBody =>
      'अपने प्लेटफ़ॉर्म एडमिनिस्ट्रेटर से एडमिन खाता माँगें, या अपने लिए अस्पताल जुड़वाएँ।';

  @override
  String get setupBecomeAdmin => 'आप नए अस्पताल के एडमिन बन जाएँगे।';

  @override
  String get setupHospitalName => 'अस्पताल का नाम';

  @override
  String get setupRegCode => 'पंजीकरण कोड';

  @override
  String get setupRegCodeHint => 'सूचियों में दिखने वाला छोटा कोड, जैसे CCH01';

  @override
  String get setupType => 'प्रकार';

  @override
  String get setupTrust => 'ट्रस्ट';

  @override
  String get setupPhone => 'फ़ोन';

  @override
  String get setupCity => 'शहर';

  @override
  String get setupState => 'राज्य';

  @override
  String get setupPhoneInvalid =>
      '10 अंकों का फ़ोन नंबर डालें, या खाली छोड़ें।';

  @override
  String get setupCreateHospital => 'अस्पताल बनाएँ';

  @override
  String get setupCreateFailed => 'अस्पताल नहीं बना।';

  @override
  String get setupDeptName => 'विभाग का नाम';

  @override
  String get setupDeptHint => 'जैसे जनरल मेडिसिन';

  @override
  String get setupAdd => 'जोड़ें';

  @override
  String get setupDeptFailed => 'विभाग नहीं जुड़ा।';

  @override
  String get setupNoDepts => 'अभी कोई विभाग नहीं।';

  @override
  String get setupNoWards => 'अभी कोई वार्ड नहीं।';

  @override
  String setupWardCreated(String name, String rooms, String beds) {
    return '$name बनाया गया: $rooms कमरे और $beds बेड।';
  }

  @override
  String get setupWardName => 'वार्ड का नाम';

  @override
  String get setupWardHint => 'जैसे जनरल वार्ड A';

  @override
  String get setupWardType => 'वार्ड का प्रकार';

  @override
  String get setupRoomsBeds => 'कमरे और बेड';

  @override
  String setupRoom(String number) {
    return 'कमरा $number';
  }

  @override
  String get setupBeds => 'बेड';

  @override
  String get setupAddRoom => 'कमरा जोड़ें';

  @override
  String setupRemoveRoom(String number) {
    return 'कमरा $number हटाएँ';
  }

  @override
  String get setupRoomRequired => 'हर कमरे को नंबर या नाम दें।';

  @override
  String setupCreateWard(String count) {
    return '$count बेड वाला वार्ड बनाएँ';
  }

  @override
  String get setupWardFailed => 'वार्ड सहेजा नहीं गया।';

  @override
  String get setupBedsLater =>
      'बेड का नाम बदलना या रखरखाव में डालना बाद में IPD पेज पर हो सकता है।';

  @override
  String get setupInvitedOne =>
      '1 व्यक्ति को आमंत्रित किया गया। सबके रोल Users पेज पर बदलें।';

  @override
  String setupInvitedMany(String count) {
    return '$count लोगों को आमंत्रित किया गया। सबके रोल Users पेज पर बदलें।';
  }

  @override
  String get setupBack => 'पीछे';

  @override
  String get setupNext => 'आगे';

  @override
  String get setupFinish => 'पूरा करें';

  @override
  String setupSwitchFailed(String hospital) {
    return 'ऐप $hospital पर नहीं बदल सका।';
  }

  @override
  String setupSwitchFailedBody(String hospital) {
    return 'इन चरणों के विभाग, वार्ड और निमंत्रण फिर भी $hospital में ही सहेजे जाते हैं। बदलाव पूरा करने के लिए फिर से कोशिश करें।';
  }

  @override
  String setupNotMember(String hospital) {
    return 'आप $hospital के सदस्य नहीं हैं';
  }

  @override
  String get setupNotMemberBody =>
      'इसके विभाग, वार्ड और स्टाफ़ इसके एडमिन जोड़ते हैं। इसमें जोड़े जाने के लिए अपने प्लेटफ़ॉर्म एडमिनिस्ट्रेटर से कहें।';

  @override
  String get bgTitle => 'आपातकालीन पहुँच';

  @override
  String get bgIntro =>
      'चिकित्सक की देखरेख से बाहर के मरीज़ों तक आपातकालीन (ब्रेक-ग्लास) पहुँच, कारण और समीक्षा के साथ।';

  @override
  String get bgSelectHospital => 'अस्पताल चुनें';

  @override
  String get bgNotForRoleBody =>
      'डॉक्टर और नर्स आपातकालीन पहुँच खोलते हैं; एडमिन और हॉस्पिटल मैनेजर उसकी समीक्षा करते हैं।';

  @override
  String get bgOpenTitle => 'आपातकालीन पहुँच खोलें';

  @override
  String get bgOpenIntro =>
      'आपकी देखरेख से बाहर के उस मरीज़ के लिए जिसे अभी आपकी ज़रूरत है। पहुँच सीमित समय के लिए है, आपके द्वारा खोला गया हर रिकॉर्ड दर्ज होता है, और एडमिन उसकी समीक्षा करता है।';

  @override
  String get bgPatientNumber => 'मरीज़ संख्या';

  @override
  String get bgReason => 'कारण';

  @override
  String bgReasonHint(String count) {
    return 'कम से कम $count अक्षर।';
  }

  @override
  String get bgPatientInvalid => 'मरीज़ संख्या दर्ज करें, जैसे P012।';

  @override
  String bgReasonShort(String count) {
    return 'आपात स्थिति का वर्णन कम से कम $count अक्षरों में करें।';
  }

  @override
  String get bgOpen => 'पहुँच खोलें';

  @override
  String get bgYours => 'आपकी आपातकालीन पहुँच';

  @override
  String bgGrantsAt(String hospital) {
    return '$hospital में दी गई पहुँच';
  }

  @override
  String get bgAwaiting => 'समीक्षा की प्रतीक्षा';

  @override
  String get bgAll => 'सभी';

  @override
  String get bgNothingAwaiting => 'समीक्षा के लिए कुछ नहीं';

  @override
  String get bgNone => 'अभी कोई आपातकालीन पहुँच नहीं';

  @override
  String get bgActive => 'सक्रिय';

  @override
  String get bgEnded => 'समाप्त';

  @override
  String get bgExpired => 'समय पूरा';

  @override
  String bgUntil(String opened, String until) {
    return '$opened से $until तक';
  }

  @override
  String get bgEndNow => 'अभी समाप्त करें';

  @override
  String get bgReview => 'समीक्षा';

  @override
  String get bgReviewTitle => 'आपातकालीन पहुँच की समीक्षा';

  @override
  String get bgReviewNote => 'समीक्षा नोट (आपने क्या जाँचा)';

  @override
  String get bgSignOff => 'स्वीकृत करें';

  @override
  String bgReviewedBy(String name) {
    return '$name ने समीक्षा की';
  }

  @override
  String get queueRequeue => 'वापस कतार में';

  @override
  String get queueMissedGroup => 'छोड़े गए या नहीं आए';

  @override
  String get queueSearchHint => 'मरीज़, डॉक्टर या टोकन';

  @override
  String get queueAllDepartments => 'सभी विभाग';

  @override
  String get queueTileWaiting => 'प्रतीक्षा में';

  @override
  String get queueTileCalled => 'बुलाए गए';

  @override
  String get queueTileInConsultation => 'परामर्श में';

  @override
  String get queueTileCompleted => 'पूरे हुए';

  @override
  String get queueNoMatch => 'इन फ़िल्टर से कोई टोकन नहीं मिला';

  @override
  String deskQueueIntro(String hospital) {
    return '$hospital में टोकन और परामर्श प्रवाह।';
  }

  @override
  String get queueCallNext => 'अगले मरीज़ को बुलाएँ';

  @override
  String get queueIssueToken => 'टोकन जारी करें';

  @override
  String queueIssueTokenCount(String count) {
    return 'टोकन जारी करें ($count)';
  }

  @override
  String get queueIssueTitle => 'बुक की गई अपॉइंटमेंट की हाज़िरी';

  @override
  String get queueIssueIntro =>
      'डेस्क पर मौजूद मरीज़ चुनें। हर अपॉइंटमेंट को एक टोकन मिलता है।';

  @override
  String queueIssueFor(String patient) {
    return '$patient को टोकन दें';
  }

  @override
  String get queueNoBooked =>
      'कोई बुक अपॉइंटमेंट टोकन की प्रतीक्षा में नहीं है।';

  @override
  String queueTokenIssued(String tokenNumber, String patient) {
    return '$patient के लिए टोकन #$tokenNumber बनाया गया।';
  }

  @override
  String queueCalledNext(String token) {
    return 'टोकन #$token बुलाया गया। मरीज़ के आने पर परामर्श शुरू करें।';
  }

  @override
  String get queueBookedFailed =>
      'बुक अपॉइंटमेंट लोड नहीं हो सकीं, इसलिए अभी टोकन जारी नहीं हो सकते।';

  @override
  String get queueNobodyToCall => 'कतार में कोई मरीज़ प्रतीक्षा में नहीं है।';

  @override
  String get apptNew => 'नया अपॉइंटमेंट';

  @override
  String apptIntro(String hospital) {
    return '$hospital में बुकिंग।';
  }

  @override
  String get apptSearchHint => 'मरीज़, फ़ोन या अपॉइंटमेंट आईडी';

  @override
  String get apptAllDoctors => 'सभी डॉक्टर';

  @override
  String get apptAllDates => 'सभी तारीखें';

  @override
  String apptStatusCount(String status, String count) {
    return '$status ($count)';
  }

  @override
  String get apptNoMatch => 'इन फ़िल्टर से कोई अपॉइंटमेंट मेल नहीं खाता';

  @override
  String get apptNoMatchHint => 'स्थिति, डॉक्टर या तारीख फ़िल्टर बदलें।';

  @override
  String apptShowing(String shown, String total) {
    return '$total में से $shown अपॉइंटमेंट दिख रहे हैं';
  }

  @override
  String apptEditTitle(String appointmentId) {
    return 'अपॉइंटमेंट $appointmentId संपादित करें';
  }

  @override
  String get apptSaveChanges => 'बदलाव सहेजें';

  @override
  String get apptBook => 'अपॉइंटमेंट बुक करें';

  @override
  String get apptNotSaved => 'सहेजा नहीं गया';

  @override
  String get apptNoDoctors => 'कोई डॉक्टर पंजीकृत नहीं';

  @override
  String get apptNoDoctorsHint =>
      'बुकिंग से पहले इस अस्पताल के लिए डॉक्टर जोड़ें।';

  @override
  String get apptDoctorsFailed =>
      'अस्पताल के डॉक्टर लोड नहीं हो सके। यह फ़ॉर्म बंद करके फिर से कोशिश करें।';

  @override
  String get apptPatientHint =>
      'मौजूदा मरीज़ चुनने के लिए टाइप करें; कोई मेल न मिले तभी नया रिकॉर्ड बनता है।';

  @override
  String get apptPatientName => 'मरीज़ का नाम';

  @override
  String get apptTenDigits => '10 अंक';

  @override
  String get apptVillage => 'गाँव / मोहल्ला';

  @override
  String get apptVisitSection => 'विज़िट';

  @override
  String get apptTimeHint => 'HH:MM, 24 घंटे';

  @override
  String get apptPickTime => 'समय चुनें';

  @override
  String get apptDetails => 'अपॉइंटमेंट का विवरण';

  @override
  String get apptDelete => 'हटाएँ';

  @override
  String get apptCancel => 'अपॉइंटमेंट रद्द करें';

  @override
  String get apptEdit => 'संपादित करें';

  @override
  String get apptMobile => 'मोबाइल';

  @override
  String get apptDeleteTitle => 'अपॉइंटमेंट हटाएँ?';

  @override
  String get apptCancelTitle => 'अपॉइंटमेंट रद्द करें?';

  @override
  String get apptKeep => 'रहने दें';

  @override
  String apptDeleteMessage(String patient, String date, String time) {
    return '$date को $time बजे $patient का अपॉइंटमेंट हमेशा के लिए हट जाएगा। इसे वापस नहीं किया जा सकता।';
  }

  @override
  String apptCancelMessage(String patient, String date, String time) {
    return '$date को $time बजे $patient का अपॉइंटमेंट रद्द हो जाएगा।';
  }

  @override
  String get apptBooked => 'अपॉइंटमेंट बुक हो गया।';

  @override
  String get apptUpdated => 'अपॉइंटमेंट अपडेट हो गया।';

  @override
  String get apptDeleted => 'अपॉइंटमेंट हटा दिया गया।';

  @override
  String get apptCancelled => 'अपॉइंटमेंट रद्द हो गया।';

  @override
  String apptNotDeleted(String reason) {
    return 'हटाया नहीं गया: $reason';
  }

  @override
  String apptNotCancelled(String reason) {
    return 'रद्द नहीं हुआ: $reason';
  }

  @override
  String get apptContactInvalid =>
      'कृपया 10 अंकों का सही संपर्क नंबर दर्ज करें।';

  @override
  String get apptFillRequired => '* वाले सभी फ़ील्ड भरें।';

  @override
  String get apptTimeInvalid => 'समय HH:MM (24 घंटे) में लिखें।';

  @override
  String get apptPastDate => 'नई बुकिंग पिछली तारीख की नहीं हो सकती।';

  @override
  String get ptListTitle => 'इस अस्पताल के मरीज़';

  @override
  String ptPageOf(String page, String pages, String count) {
    return 'पेज $page / $pages · $count मरीज़';
  }

  @override
  String get ptNoneYet => 'अभी तक कोई मरीज़ पंजीकृत नहीं';

  @override
  String get ptNoneYetHint => 'इस अस्पताल के पंजीकृत मरीज़ यहाँ दिखेंगे।';

  @override
  String get ptClearSearch => 'खोज साफ़ करें';

  @override
  String get ptDetails => 'मरीज़ का विवरण';

  @override
  String get ptEditTitle => 'मरीज़ संपादित करें';

  @override
  String get ptEdit => 'संपादित करें';

  @override
  String get ptRemove => 'हटाएँ';

  @override
  String get ptUpdated => 'मरीज़ की जानकारी अपडेट हो गई।';

  @override
  String get ptNotIssued => 'जारी नहीं';

  @override
  String get ptMaritalStatus => 'वैवाहिक स्थिति';

  @override
  String get ptIdLabel => 'पहचान पत्र';

  @override
  String ptIdEnding(String type, String last4) {
    return '$type, आख़िरी अंक $last4';
  }

  @override
  String get ptPayer => 'भुगतानकर्ता';

  @override
  String get ptRemoveTitle => 'मरीज़ को हटाएँ?';

  @override
  String ptRemoveMessage(String patient, String uhid) {
    return '$patient ($uhid) को मरीज़ों की सूची और खोज से हटा देगा। इसका इस्तेमाल सिर्फ़ गलती से हुए रजिस्ट्रेशन के लिए करें।';
  }

  @override
  String get ptRemoveKept =>
      'रिकॉर्ड छिपाया जाता है, मिटाया नहीं जाता। आपका नाम, समय और कारण सुरक्षित रहते हैं।';

  @override
  String get ptRemoveReason => 'यह गलती से क्यों दर्ज हुआ?';

  @override
  String get ptRemoveReasonHint => 'जैसे: गलत मरीज़ के लिए दर्ज हुआ';

  @override
  String get ptRemoveTypeName => 'पुष्टि के लिए मरीज़ का नाम लिखें';

  @override
  String get ptRemoved =>
      'मरीज़ हटाया गया। रिकॉर्ड आपके नाम और कारण के साथ सुरक्षित है।';

  @override
  String ptNotRemoved(String reason) {
    return 'नहीं हटाया गया: $reason';
  }

  @override
  String ptNotSaved(String reason) {
    return 'सहेजा नहीं गया: $reason';
  }

  @override
  String get ptNameHint => 'पहचान पत्र के अनुसार';

  @override
  String get ptPhoneHint =>
      '10 अंकों का नंबर; अपॉइंटमेंट और टोकन की सूचना के लिए।';

  @override
  String get ptConditionHint => 'जैसे 3 दिन से बुखार';

  @override
  String get ptEmergencySection => 'आपातकालीन संपर्क (वैकल्पिक)';

  @override
  String get ptRelation => 'रिश्ता';

  @override
  String get ptRelationHint => 'जैसे पति/पत्नी';

  @override
  String get ptPhone => 'फ़ोन';

  @override
  String get ptMoreDetails => 'और विवरण (वैकल्पिक)';

  @override
  String get ptNotRecorded => 'दर्ज नहीं';

  @override
  String get ptAddressHint => 'मकान, गली, मोहल्ला';

  @override
  String get ptCityVillage => 'शहर / गाँव';

  @override
  String get ptDistrict => 'ज़िला';

  @override
  String get ptState => 'राज्य';

  @override
  String get ptPincode => 'पिन कोड';

  @override
  String get ptIdType => 'पहचान पत्र का प्रकार';

  @override
  String get ptIdLast4 => 'पहचान पत्र के आख़िरी 4 अंक';

  @override
  String get ptIdLast4Hint =>
      'केवल आख़िरी 4 अक्षर रखे जाते हैं, पूरा नंबर कभी नहीं।';

  @override
  String get ptWhoPays => 'भुगतान कौन करेगा';

  @override
  String get ptPayerName => 'बीमा कंपनी / योजना / संस्था';

  @override
  String get ptPolicy => 'पॉलिसी / कार्ड नंबर';

  @override
  String get ptErrName => 'मरीज़ का नाम ज़रूरी है।';

  @override
  String get ptErrAge => '0 से 130 के बीच उम्र लिखें।';

  @override
  String get ptErrGender => 'कृपया लिंग चुनें।';

  @override
  String get ptErrPhone => 'फ़ोन नंबर में कम से कम 10 अंक होने चाहिए।';

  @override
  String get ptErrEmergencyPhone => 'आपातकालीन संपर्क का फ़ोन नंबर जोड़ें।';

  @override
  String get ptErrPincode => 'पिन कोड 6 अंकों का होता है।';

  @override
  String get ptErrIdLast4 => 'सिर्फ़ आख़िरी 4 अक्षर लिखें।';

  @override
  String get ptErrIdType => 'पहचान पत्र का प्रकार चुनें।';

  @override
  String get ptErrPayerName => 'बीमा कंपनी, योजना या संस्था का नाम लिखें।';

  @override
  String drIntro(String hospital) {
    return '$hospital में डॉक्टर, विशेषज्ञता और उपलब्धता।';
  }

  @override
  String get drWritePrescription => 'पर्चा लिखें';

  @override
  String get drAdd => 'डॉक्टर जोड़ें';

  @override
  String get drSearchHint => 'नाम, विशेषज्ञता या आईडी';

  @override
  String drAllCount(String count) {
    return 'सभी ($count)';
  }

  @override
  String drAvailableCount(String count) {
    return 'उपलब्ध ($count)';
  }

  @override
  String drOnLeaveCount(String count) {
    return 'छुट्टी पर ($count)';
  }

  @override
  String get drNoneYet => 'अभी कोई डॉक्टर नहीं';

  @override
  String get drNoneYetHint => 'इस अस्पताल में काम करने वाले डॉक्टर जोड़ें।';

  @override
  String get drNoMatch => 'कोई डॉक्टर मेल नहीं खाता';

  @override
  String get drNoMatchHint => 'कोई दूसरा नाम, विशेषज्ञता या फ़िल्टर आज़माएँ।';

  @override
  String get drSpecialityNotSet => 'विशेषज्ञता तय नहीं';

  @override
  String get drHoursNotSet => 'समय तय नहीं';

  @override
  String get drDetails => 'डॉक्टर का विवरण';

  @override
  String get drId => 'डॉक्टर आईडी';

  @override
  String get drExperience => 'अनुभव';

  @override
  String get drExperienceHint => 'जैसे 8 साल';

  @override
  String get drOpdHours => 'ओपीडी समय';

  @override
  String get drOpdHoursHint => 'जैसे सोम–शनि, 10:00–14:00';

  @override
  String get drDeleteTitle => 'डॉक्टर को हटाएँ?';

  @override
  String get drDeleteConfirm => 'डॉक्टर हटाएँ';

  @override
  String drDeleteMessage(String name) {
    return '$name को हटाने से उनके सभी अपॉइंटमेंट और शेड्यूल भी हमेशा के लिए हट जाएँगे। इसे वापस नहीं किया जा सकता। इतिहास रखते हुए नई बुकिंग रोकनी हो तो डॉक्टर को संपादित करके स्थिति “छुट्टी पर” (On Leave) करें।';
  }

  @override
  String get drAdded => 'डॉक्टर जोड़ा गया।';

  @override
  String get drUpdated => 'डॉक्टर की जानकारी अपडेट हो गई।';

  @override
  String get drDeleted => 'डॉक्टर हटाया गया।';

  @override
  String drNotDeleted(String reason) {
    return 'हटाया नहीं गया: $reason';
  }

  @override
  String drEditTitle(String name) {
    return '$name संपादित करें';
  }

  @override
  String drAt(String hospital) {
    return '$hospital में';
  }

  @override
  String get drNameHint => 'डॉ. …';

  @override
  String get drSpeciality => 'विशेषज्ञता';

  @override
  String get drRegistration => 'पंजीकरण संख्या';

  @override
  String get drRegistrationHint =>
      'मेडिकल काउंसिल पंजीकरण; शेड्यूल H1 रजिस्टर में छपता है';

  @override
  String get drLoginEmail => 'लॉगिन ईमेल';

  @override
  String get drLoginLinked => 'इस डॉक्टर के स्टाफ़ लॉगिन से जुड़ा है।';

  @override
  String get drLoginHint =>
      'डॉक्टर का स्टाफ़ लॉगिन ईमेल। इससे लॉगिन जुड़ता है ताकि डॉक्टर अपने मरीज़ देख सकें।';

  @override
  String get drStatusAvailable => 'उपलब्ध';

  @override
  String get drStatusOnLeave => 'छुट्टी पर';

  @override
  String get docTitle => 'प्रमाणपत्र और रेफ़रल';

  @override
  String docListHint(String patient) {
    return '$patient के सभी, नए पहले';
  }

  @override
  String get docNoneYet => 'अभी कोई नहीं';

  @override
  String get docNoneYetHint => 'जारी प्रमाणपत्र और रेफ़रल यहाँ दिखेंगे।';

  @override
  String get docCertTitle => 'मेडिकल प्रमाणपत्र जारी करें';

  @override
  String docCertIntro(String patient) {
    return '$patient के लिए। आपके हस्ताक्षर से; बाद में संपादित नहीं हो सकता।';
  }

  @override
  String get docType => 'प्रकार';

  @override
  String get docKindSickLeave => 'बीमारी की छुट्टी';

  @override
  String get docKindFitness => 'फ़िटनेस';

  @override
  String get docKindOther => 'अन्य';

  @override
  String get docDiagnosis => 'निदान';

  @override
  String get docFrom => 'से';

  @override
  String get docTo => 'तक';

  @override
  String get docNotSet => 'तय नहीं';

  @override
  String get docRemarks => 'टिप्पणी';

  @override
  String get docIssue => 'प्रमाणपत्र जारी करें';

  @override
  String get docEndRequired =>
      'बीमारी की छुट्टी के प्रमाणपत्र में अंतिम तारीख ज़रूरी है।';

  @override
  String get docEndBeforeStart =>
      'अंतिम तारीख शुरुआत की तारीख से पहले नहीं हो सकती।';

  @override
  String get docIssued => 'प्रमाणपत्र जारी हो गया।';

  @override
  String docCertificateRow(String kind) {
    return 'प्रमाणपत्र: $kind';
  }

  @override
  String get docReferTitle => 'मरीज़ को रेफ़र करें';

  @override
  String get docReferIntro =>
      'यहाँ के किसी साथी को, या बाहर के डॉक्टर या संस्थान को।';

  @override
  String get docReferTo => 'किसे रेफ़र करें';

  @override
  String get docInternal => 'इसी अस्पताल के डॉक्टर';

  @override
  String get docExternal => 'बाहर के डॉक्टर या संस्थान';

  @override
  String get docChooseDoctor => 'डॉक्टर चुनें';

  @override
  String get docFacility => 'डॉक्टर या संस्थान';

  @override
  String get docSpecialty => 'विशेषज्ञता';

  @override
  String get docUrgency => 'तात्कालिकता';

  @override
  String get docUrgencyRoutine => 'सामान्य';

  @override
  String get docUrgencyUrgent => 'तत्काल';

  @override
  String get docUrgencyEmergency => 'आपातकालीन';

  @override
  String get docReason => 'कारण';

  @override
  String get docSend => 'रेफ़रल भेजें';

  @override
  String get docSent => 'रेफ़रल भेज दिया गया।';

  @override
  String docReferralRow(String to) {
    return 'रेफ़रल: $to';
  }

  @override
  String get docStatusPending => 'लंबित';

  @override
  String get docStatusAccepted => 'स्वीकार';

  @override
  String get docStatusDeclined => 'अस्वीकार';

  @override
  String get docStatusCompleted => 'पूरा';

  @override
  String docStatusMarked(String status) {
    return 'रेफ़रल $status चिह्नित किया गया।';
  }

  @override
  String docStatusOf(String id) {
    return 'रेफ़रल $id की स्थिति';
  }

  @override
  String get vacTitle => 'टीकाकरण का इतिहास';

  @override
  String vacListHint(String patient) {
    return '$patient की सभी खुराकें, नई पहले';
  }

  @override
  String get vacNone => 'अभी कोई टीकाकरण दर्ज नहीं';

  @override
  String get vacRecordTitle => 'टीकाकरण दर्ज करें';

  @override
  String get vacCorrectTitle => 'खुराक सुधारें';

  @override
  String vacFor(String patient) {
    return '$patient के लिए।';
  }

  @override
  String get vacCorrectIntro => 'सुधार ऑडिट लॉग में रखे जाते हैं।';

  @override
  String get vacVaccine => 'टीका';

  @override
  String get vacVaccineHint => 'जैसे हेपेटाइटिस B';

  @override
  String get vacDoseNo => 'खुराक नं.';

  @override
  String get vacGivenOn => 'दिया गया';

  @override
  String get vacRoute => 'तरीका';

  @override
  String get vacSite => 'जगह';

  @override
  String get vacSiteHint => 'जैसे बायाँ कंधा';

  @override
  String get vacBatch => 'बैच नं.';

  @override
  String get vacManufacturer => 'निर्माता';

  @override
  String get vacNextDue => 'अगली खुराक';

  @override
  String get vacNotes => 'टिप्पणी';

  @override
  String get vacClear => 'हटाएँ';

  @override
  String get vacSaveCorrection => 'सुधार सहेजें';

  @override
  String get vacRecordDose => 'खुराक दर्ज करें';

  @override
  String get vacCorrect => 'सुधारें';

  @override
  String vacDoseLine(String number, String date) {
    return 'खुराक $number · $date';
  }

  @override
  String vacBatchLine(String batch) {
    return 'बैच $batch';
  }

  @override
  String vacNextLine(String date) {
    return 'अगली बार $date';
  }

  @override
  String get vacRouteIM => 'मांसपेशी में';

  @override
  String get vacRouteSC => 'त्वचा के नीचे';

  @override
  String get vacRouteID => 'त्वचा में';

  @override
  String get vacRouteOral => 'मुँह से';

  @override
  String get vacRouteNasal => 'नाक से';

  @override
  String get vacNameRequired => 'टीके का नाम लिखें।';

  @override
  String get vacDoseInvalid => 'खुराक नंबर कम से कम 1 है।';

  @override
  String get vacNextAfter => 'अगली खुराक इस खुराक के बाद की होनी चाहिए।';

  @override
  String get vacRecorded => 'खुराक दर्ज हो गई।';

  @override
  String get vacCorrected => 'खुराक सुधार दी गई।';

  @override
  String get vacDue => 'बाकी';

  @override
  String get vacOverdue => 'समय निकल गया';

  @override
  String get soTitle => 'सेवा ऑर्डर';

  @override
  String get soNone => 'इस विज़िट के लिए कोई सेवा ऑर्डर नहीं';

  @override
  String get soAddTitle => 'सेवा ऑर्डर जोड़ें';

  @override
  String get soEditTitle => 'सेवा ऑर्डर संपादित करें';

  @override
  String get soService => 'सेवा';

  @override
  String get soServiceHint => 'जैसे CBC खून जाँच';

  @override
  String get soQuantity => 'मात्रा';

  @override
  String get soRemarks => 'टिप्पणी';

  @override
  String get soAdd => 'ऑर्डर जोड़ें';

  @override
  String soQtyLine(String quantity) {
    return 'मात्रा $quantity';
  }

  @override
  String get soNameRequired => 'सेवा का नाम ज़रूरी है।';

  @override
  String get soQuantityInvalid => 'मात्रा कम से कम 1 होनी चाहिए।';

  @override
  String get soAdded => 'सेवा ऑर्डर जोड़ा गया।';

  @override
  String get soUpdated => 'सेवा ऑर्डर अपडेट हो गया।';

  @override
  String get soDeleted => 'सेवा ऑर्डर हटाया गया।';

  @override
  String get soRemoveTitle => 'यह सेवा ऑर्डर हटाएँ?';

  @override
  String get soRemoveMessage => 'यह रिकॉर्ड मरीज़ की विज़िट से हट जाएगा।';

  @override
  String get soStatusPending => 'लंबित';

  @override
  String get soStatusCompleted => 'पूरा';

  @override
  String get soStatusCancelled => 'रद्द';

  @override
  String get aiAcceptSection => 'स्वीकार करें';

  @override
  String get aiRejectSection => 'अस्वीकार करें';

  @override
  String get aiSectionAccepted => 'स्वीकार किया';

  @override
  String get aiSectionRejected => 'अस्वीकार किया';

  @override
  String get aiSectionEdited => 'डॉक्टर द्वारा बदला गया';

  @override
  String get aiReviewHistory => 'समीक्षा इतिहास';

  @override
  String get aiNoReviews => 'अभी कोई समीक्षा दर्ज नहीं।';

  @override
  String aiReviewLine(String section, String doctor) {
    return '$section · $doctor द्वारा';
  }

  @override
  String aiReviewAiValue(String value) {
    return 'AI मान: $value';
  }

  @override
  String aiReviewDoctorValue(String value) {
    return 'डॉक्टर का मान: $value';
  }

  @override
  String get aiReviewRecorded => 'समीक्षा दर्ज हो गई';

  @override
  String get wardAssessTitle => 'मरीज़ का आकलन';

  @override
  String get wardAssessHint => 'नर्सिंग आकलन';

  @override
  String get wardAssessNew => 'नया आकलन';

  @override
  String get wardAssessNewTitle => 'नया मरीज़ आकलन';

  @override
  String get wardAssessField => 'आकलन और देखभाल की योजना';

  @override
  String get wardAssessRequired => 'आकलन लिखें।';

  @override
  String get wardAssessNone => 'अभी कोई शिफ़्ट आकलन नहीं';

  @override
  String get wardAssessSaved => 'आकलन सहेजा गया।';

  @override
  String wardAssessNotSaved(String reason) {
    return 'आकलन सहेजा नहीं गया: $reason';
  }

  @override
  String get wardStartDischarge => 'डिस्चार्ज शुरू करें';

  @override
  String wardStartDischargeAsk(String patient) {
    return '$patient की डिस्चार्ज प्रक्रिया शुरू करें?';
  }

  @override
  String get wardDischargeStarted => 'डिस्चार्ज शुरू हो गया।';

  @override
  String wardDischargeNotStarted(String reason) {
    return 'डिस्चार्ज शुरू नहीं हुआ: $reason';
  }

  @override
  String rosterNursesIntro(String hospital) {
    return '$hospital की नर्सें।';
  }

  @override
  String rosterCompoundersIntro(String hospital) {
    return '$hospital के कंपाउंडर।';
  }

  @override
  String get rosterSearchHint => 'नाम, विभाग या फ़ोन';

  @override
  String rosterOnDutyCount(String onDuty, String total) {
    return 'ड्यूटी पर: $total में से $onDuty';
  }

  @override
  String get rosterNone => 'अभी कोई सूची में नहीं';

  @override
  String get rosterNoMatch => 'इस खोज से कोई मेल नहीं';

  @override
  String get rosterAddNurse => 'नर्स जोड़ें';

  @override
  String rosterAddNurseTo(String hospital) {
    return '$hospital में नर्स जोड़ें';
  }

  @override
  String get rosterNurseName => 'नर्स का नाम';

  @override
  String get rosterDepartment => 'विभाग';

  @override
  String get rosterShift => 'शिफ़्ट';

  @override
  String get rosterQualification => 'योग्यता';

  @override
  String get rosterJoiningDate => 'जॉइन करने की तारीख़';

  @override
  String get rosterNameRequired => 'नर्स का नाम लिखें।';

  @override
  String get rosterAdded => 'नर्स जोड़ी गई।';

  @override
  String rosterNotAdded(String reason) {
    return 'नर्स नहीं जोड़ी जा सकी: $reason';
  }

  @override
  String get rosterOnDuty => 'ड्यूटी पर';

  @override
  String get rosterOffDuty => 'ड्यूटी से बाहर';

  @override
  String get rosterMorning => 'सुबह';

  @override
  String get rosterEvening => 'शाम';

  @override
  String get rosterNight => 'रात';

  @override
  String labCriticalTitle(String count) {
    return 'डॉक्टर की प्रतीक्षा में गंभीर परिणाम ($count)';
  }

  @override
  String labCriticalLoadFailed(String reason) {
    return 'गंभीर परिणाम लोड नहीं हो सके: $reason';
  }

  @override
  String labCriticalOrderedBy(String doctor) {
    return 'ऑर्डर देने वाले $doctor';
  }

  @override
  String get labAcknowledge => 'स्वीकार करें';

  @override
  String get labAcknowledgeAsk => 'इस गंभीर मान पर क्या किया गया?';

  @override
  String get labAcknowledged => 'गंभीर मान स्वीकार किया गया।';

  @override
  String labNotAcknowledged(String reason) {
    return 'स्वीकार नहीं हुआ: $reason';
  }

  @override
  String labRangesFailed(String reason) {
    return 'संदर्भ सीमाएँ लोड नहीं हो सकीं, इसलिए मानों पर निशान नहीं लगेगा: $reason';
  }

  @override
  String labParamLabel(String parameter, String unit) {
    return '$parameter ($unit)';
  }

  @override
  String labParamRange(String low, String high) {
    return 'सीमा $low–$high; न मापा हो तो खाली छोड़ें';
  }

  @override
  String get labParamNotMeasured => 'न मापा हो तो खाली छोड़ें';

  @override
  String get labResultComment => 'टिप्पणी (वैकल्पिक)';

  @override
  String get labResultOneValue => 'कम से कम एक मान या टिप्पणी लिखें।';

  @override
  String imgIntro(String hospital) {
    return '$hospital में इमेजिंग ऑर्डर, स्कैन और रिपोर्ट।';
  }

  @override
  String get imgNew => 'नया इमेजिंग ऑर्डर';

  @override
  String imgTabToPerform(String count) {
    return 'करना बाकी ($count)';
  }

  @override
  String imgTabAwaiting(String count) {
    return 'रिपोर्ट की प्रतीक्षा ($count)';
  }

  @override
  String imgTabReported(String count) {
    return 'रिपोर्ट हो चुकी ($count)';
  }

  @override
  String imgTabAll(String count) {
    return 'सभी ($count)';
  }

  @override
  String get imgNothing => 'यहाँ कुछ नहीं है';

  @override
  String get imgSchedule => 'समय तय करें';

  @override
  String get imgPerformed => 'हो गया';

  @override
  String get imgReport => 'रिपोर्ट';

  @override
  String get imgImages => 'इमेज';

  @override
  String get imgCancel => 'रद्द करें';

  @override
  String get imgPlaceOrder => 'ऑर्डर दें';

  @override
  String get imgPatient => 'मरीज़';

  @override
  String get imgPatientSearch => 'नाम, फ़ोन या UHID';

  @override
  String get imgFind => 'खोजें';

  @override
  String get imgChange => 'बदलें';

  @override
  String get imgVisit => 'विज़िट (वैकल्पिक)';

  @override
  String get imgNoVisit => 'कोई विज़िट नहीं';

  @override
  String get imgModality => 'जाँच का प्रकार';

  @override
  String get imgPriority => 'प्राथमिकता';

  @override
  String get imgBodyPart => 'शरीर का हिस्सा';

  @override
  String get imgBodyPartHint => 'जैसे Chest PA';

  @override
  String get imgQuestion => 'क्लिनिकल प्रश्न';

  @override
  String get imgOrderMissing =>
      'मरीज़ चुनें और शरीर का हिस्सा व क्लिनिकल प्रश्न भरें।';

  @override
  String get imgScheduleTitle => 'स्कैन का समय तय करें';

  @override
  String get imgDateTime => 'तारीख़ और समय';

  @override
  String get imgPerformTitle => 'स्कैन हो गया दर्ज करें';

  @override
  String get imgMarkPerformed => 'हो गया दर्ज करें';

  @override
  String get imgTechNotes => 'टेक्नीशियन के नोट्स';

  @override
  String get imgReportTitle => 'रिपोर्ट लिखें और हस्ताक्षर करें';

  @override
  String get imgFindings => 'निष्कर्ष';

  @override
  String get imgImpression => 'राय';

  @override
  String get imgReportLocks =>
      'हस्ताक्षर के बाद रिपोर्ट लॉक हो जाती है; फिर बदली नहीं जा सकती।';

  @override
  String get imgSignReport => 'रिपोर्ट पर हस्ताक्षर करें';

  @override
  String get imgReportMissing => 'निष्कर्ष और राय दोनों लिखें।';

  @override
  String imgTechnicianSaid(String notes) {
    return 'टेक्नीशियन: $notes';
  }

  @override
  String get imgCancelTitle => 'इमेजिंग ऑर्डर रद्द करें?';

  @override
  String get imgCancelBody => 'ऑर्डर रद्द के रूप में रिकॉर्ड में रहेगा।';

  @override
  String get imgCancelOrder => 'ऑर्डर रद्द करें';

  @override
  String get imgImagesTitle => 'स्टडी की इमेज';

  @override
  String get imgNoImages => 'कोई इमेज नहीं जुड़ी';

  @override
  String get imgImagesWebOnly => 'इमेज अभी वेब पर ही जोड़ी और खोली जाती हैं।';

  @override
  String get imgOrdered => 'इमेजिंग का ऑर्डर दिया गया।';

  @override
  String get imgScheduled => 'स्कैन का समय तय हुआ।';

  @override
  String get imgPerformedDone => 'स्कैन हो गया; रिपोर्ट की प्रतीक्षा।';

  @override
  String get imgSigned => 'रिपोर्ट पर हस्ताक्षर हो गए।';

  @override
  String get imgCancelled => 'ऑर्डर रद्द हुआ।';

  @override
  String get imgLoadFailed => 'इमेजिंग लोड नहीं हो सकी';

  @override
  String get phRecordsTab => 'वापसी और रजिस्टर';

  @override
  String get phReturnsTitle => 'दवा वापसी';

  @override
  String get phReturnsHint =>
      'मरीज़ द्वारा लौटाई गई दवा। सिर्फ़ सील बंद और बिना एक्सपायरी वाली दवा ही स्टॉक में वापस जाती है।';

  @override
  String get phReturnsSearch => 'मरीज़, दवा या SALE-नंबर खोजें';

  @override
  String get phNoSales => 'दिखाने के लिए कोई बिक्री नहीं';

  @override
  String phSaleLine(String sold, String returned) {
    return 'बेचा $sold · लौटाया $returned';
  }

  @override
  String phInsteadOf(String name) {
    return '$name की जगह';
  }

  @override
  String get phReturn => 'वापसी';

  @override
  String get phReturnTitle => 'दवा वापस लें';

  @override
  String phReturnUpTo(String medicine, String patient, String left) {
    return '$medicine · $patient · अधिकतम $left';
  }

  @override
  String get phReturnQty => 'लौटाई गई मात्रा';

  @override
  String get phReturnReason => 'कारण';

  @override
  String get phReturnReasonHint => 'जैसे: डॉक्टर ने दवा बंद की';

  @override
  String get phReturnRestock =>
      'सील बंद और फिर से देने लायक: स्टॉक में वापस रखें';

  @override
  String get phRecordReturn => 'वापसी दर्ज करें';

  @override
  String phReturnQtyRange(String left) {
    return '1 से $left तक की मात्रा लिखें।';
  }

  @override
  String get phReturnReasonRequired => 'वापसी का कारण लिखें।';

  @override
  String phReturnRefund(String amount) {
    return 'वापसी दर्ज हो गई। लौटाने की राशि $amount।';
  }

  @override
  String phReturnOffBill(String invoice) {
    return 'वापसी दर्ज हुई और बिल $invoice से घटाई गई।';
  }

  @override
  String phReturnBillRefund(String amount, String invoice) {
    return 'वापसी दर्ज हुई। बिल $invoice पर $amount लौटाए गए।';
  }

  @override
  String get phH1Title => 'शेड्यूल H1 रजिस्टर';

  @override
  String get phH1Hint =>
      'शेड्यूल H1, X और NDPS दवाओं की बिक्री: लिखने वाले डॉक्टर, मरीज़, बैच और मात्रा सहित। तीन साल तक रखें।';

  @override
  String phH1From(String date) {
    return '$date से';
  }

  @override
  String phH1To(String date) {
    return '$date तक';
  }

  @override
  String get phH1None => 'इन तारीखों में शेड्यूल दवाओं की कोई बिक्री नहीं';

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
    return 'बैच $batch · मात्रा $quantity · $sale';
  }

  @override
  String get phTranscribe => 'पर्चे की नकल दर्ज करें';

  @override
  String get phTranscribeIntro =>
      'हस्ताक्षरित पर्चे को हूबहू उतारें। दवा देने से पहले कोई दूसरा फ़ार्मासिस्ट या एडमिन इसे जाँचेगा।';

  @override
  String get phTranscribeSave => 'जाँच के लिए सहेजें';

  @override
  String get phTpPatient => 'मरीज़';

  @override
  String get phTpFindHint => 'नाम, फ़ोन या UHID (कम से कम 3 अक्षर)';

  @override
  String get phTpFind => 'खोजें';

  @override
  String get phTpChange => 'बदलें';

  @override
  String get phTpMinChars => 'नाम, फ़ोन या UHID के कम से कम 3 अक्षर लिखें।';

  @override
  String get phTpSignedBy => 'हस्ताक्षर करने वाले';

  @override
  String get phTpOutside => 'बाहर के डॉक्टर';

  @override
  String get phTpStaff => 'इस अस्पताल के डॉक्टर';

  @override
  String get phTpDoctorName => 'डॉक्टर का नाम';

  @override
  String get phTpRegistration => 'पंजीकरण संख्या';

  @override
  String get phTpDoctor => 'डॉक्टर';

  @override
  String get phTpChooseDoctor => 'डॉक्टर चुनें';

  @override
  String phTpPaperDate(String date) {
    return 'पर्चे की तारीख़: $date';
  }

  @override
  String get phTpMedicines => 'दवाएँ';

  @override
  String get phTpMedicine => 'दवा';

  @override
  String get phTpDose => 'खुराक';

  @override
  String get phTpFrequency => 'कितनी बार';

  @override
  String get phTpDuration => 'अवधि';

  @override
  String get phTpInstructions => 'निर्देश';

  @override
  String get phTpQty => 'मात्रा';

  @override
  String get phTpAddMedicine => 'दवा जोड़ें';

  @override
  String get phTpRemove => 'हटाएँ';

  @override
  String get phTpNeedPatient => 'पर्चे पर लिखे मरीज़ को चुनें।';

  @override
  String get phTpNeedMedicine => 'कम से कम एक दवा जोड़ें।';

  @override
  String get phTpNeedPrescriber =>
      'हस्ताक्षर करने वाले डॉक्टर का नाम और पंजीकरण संख्या लिखें।';

  @override
  String get phTpNeedDoctor => 'हस्ताक्षर करने वाले डॉक्टर को चुनें।';

  @override
  String phTpNotSaved(String reason) {
    return 'सहेजा नहीं गया: $reason';
  }

  @override
  String phPaperSigned(String doctor, String date, String by) {
    return 'कागज़ी पर्चा: $doctor के हस्ताक्षर, तारीख़ $date। नकल: $by।';
  }

  @override
  String phPaperVerifiedBy(String name) {
    return 'जाँच: $name।';
  }

  @override
  String get phPaperNotVerified =>
      'अभी जाँच नहीं हुई: कोई दूसरा पर्चे से मिलान करे, तब तक दवा नहीं दी जा सकती।';

  @override
  String get phVerifyPaper => 'पर्चे से मिलान करके जाँचें';

  @override
  String get phVerifyNotSelf => 'नकल करने वाले के अलावा कोई और इसे जाँचे।';

  @override
  String phVerified(String rx) {
    return '$rx जाँचा गया; अब दवा दी जा सकती है।';
  }

  @override
  String invIntro(String hospital) {
    return '$hospital का स्टॉक स्तर।';
  }

  @override
  String get invTabStock => 'स्टॉक';

  @override
  String invTabSuppliers(String count) {
    return 'सप्लायर ($count)';
  }

  @override
  String get invItems => 'आइटम';

  @override
  String get invUnits => 'स्टॉक में यूनिट';

  @override
  String get invLow => 'कम स्टॉक';

  @override
  String get invOut => 'स्टॉक ख़त्म';

  @override
  String get invSearch => 'आइटम, श्रेणी या सप्लायर से खोजें';

  @override
  String get invNone => 'कोई आइटम मेल नहीं खाता';

  @override
  String get invInStock => 'स्टॉक में';

  @override
  String get invLowStock => 'कम स्टॉक';

  @override
  String get invOutOfStock => 'स्टॉक ख़त्म';

  @override
  String invItemLine(String quantity, String unit, String reorder) {
    return '$quantity $unit · $reorder पर दोबारा मँगाएँ';
  }

  @override
  String get invUpdateStock => 'स्टॉक अपडेट करें';

  @override
  String get invAddStock => 'स्टॉक जोड़ें';

  @override
  String get invRemoveStock => 'स्टॉक घटाएँ';

  @override
  String get invQuantity => 'मात्रा';

  @override
  String get invReason => 'कारण';

  @override
  String get invReasonHint => 'स्टॉक में हाथ से बदलाव';

  @override
  String get invQtyPositive => 'मात्रा 0 से ज़्यादा होनी चाहिए।';

  @override
  String invOnlyAvailable(String quantity, String unit) {
    return 'सिर्फ़ $quantity $unit उपलब्ध।';
  }

  @override
  String invUpdated(String name) {
    return '$name का स्टॉक सफलतापूर्वक अपडेट हुआ।';
  }

  @override
  String get supAdd => 'सप्लायर जोड़ें';

  @override
  String supEditTitle(String name) {
    return '$name संपादित करें';
  }

  @override
  String get supName => 'सप्लायर का नाम';

  @override
  String get supContact => 'संपर्क व्यक्ति';

  @override
  String get supEmail => 'ईमेल';

  @override
  String get supAddress => 'पता';

  @override
  String get supActiveHint =>
      'सक्रिय (निष्क्रिय सप्लायर नए खरीद ऑर्डर में नहीं दिखते)';

  @override
  String get supNameRequired => 'सप्लायर का नाम लिखें।';

  @override
  String get supAdded => 'सप्लायर जोड़ा गया।';

  @override
  String get supUpdated => 'सप्लायर अपडेट हुआ।';

  @override
  String get supNone => 'अभी कोई सप्लायर नहीं';

  @override
  String get supNoneHint =>
      'जिनसे आप खरीदते हैं उन कंपनियों को जोड़ें, फिर उन्हें खरीद ऑर्डर भेजें।';

  @override
  String get supActive => 'सक्रिय';

  @override
  String get supInactive => 'निष्क्रिय';

  @override
  String poTab(String count) {
    return 'खरीद ऑर्डर ($count)';
  }

  @override
  String get poNew => 'नया खरीद ऑर्डर';

  @override
  String get poNone => 'अभी कोई खरीद ऑर्डर नहीं';

  @override
  String get poNoneHint =>
      'आपूर्तिकर्ता को ऑर्डर दें, फिर माल यहाँ प्राप्त करें।';

  @override
  String get poAddSupplierFirst => 'पहले आपूर्तिकर्ता जोड़ें।';

  @override
  String get poReference => 'ऑर्डर संदर्भ';

  @override
  String get poReferenceHint => 'जैसे PO-2026-014';

  @override
  String get poDate => 'ऑर्डर की तारीख';

  @override
  String get poConsignment => 'कंसाइनमेंट';

  @override
  String get poConsignmentHint =>
      'कंसाइनमेंट: सप्लायर को सिर्फ़ इस्तेमाल हुए सामान का भुगतान';

  @override
  String poItem(String number) {
    return 'आइटम $number';
  }

  @override
  String get poSelectItem => 'वस्तु चुनें';

  @override
  String get poUnitCost => 'इकाई लागत (₹)';

  @override
  String get poAddItem => 'सामान जोड़ें';

  @override
  String poRemoveItem(String number) {
    return 'आइटम $number हटाएँ';
  }

  @override
  String get poRaise => 'ऑर्डर दें';

  @override
  String get poNeedBasics =>
      'आपूर्तिकर्ता चुनें, संदर्भ दर्ज करें और कम से कम एक आइटम जोड़ें।';

  @override
  String get poNeedLineValues =>
      'हर आइटम की मात्रा 0 से अधिक और इकाई लागत होनी चाहिए।';

  @override
  String poRaised(String reference) {
    return 'खरीद ऑर्डर $reference बनाया गया।';
  }

  @override
  String poTotal(String amount) {
    return 'कुल $amount';
  }

  @override
  String get poReceive => 'प्राप्त करें';

  @override
  String poReceiveTitle(String reference) {
    return 'माल प्राप्त करें — $reference';
  }

  @override
  String get poInvoiceNo => 'आपूर्तिकर्ता बिल / डिलीवरी नोट नं.';

  @override
  String get poInvoiceHint =>
      'एक ही नंबर दो बार दर्ज नहीं होता, ताकि स्टॉक दो बार न जुड़े।';

  @override
  String get poReceivedBy => 'किसने प्राप्त किया';

  @override
  String poStillToReceive(String count) {
    return '$count अभी प्राप्त होना बाकी';
  }

  @override
  String get poQtyNow => 'अभी की मात्रा';

  @override
  String get poRecord => 'प्राप्ति दर्ज करें';

  @override
  String get poNeedInvoice =>
      'आपूर्तिकर्ता का बिल या डिलीवरी नोट नंबर दर्ज करें।';

  @override
  String get poNeedQty => 'कम से कम एक आइटम की मात्रा दर्ज करें।';

  @override
  String poOverReceive(String name, String remaining) {
    return '$name: केवल $remaining प्राप्त होना बाकी।';
  }

  @override
  String poReceived(String reference) {
    return '$reference के सामने माल प्राप्त हुआ। स्टॉक अपडेट हुआ।';
  }

  @override
  String get poCancelOrder => 'ऑर्डर रद्द करें';

  @override
  String poCancelTitle(String reference) {
    return '$reference रद्द करें';
  }

  @override
  String poCancelled(String reference) {
    return 'खरीद ऑर्डर $reference रद्द हो गया।';
  }

  @override
  String get reqTab => 'माँग पत्र';

  @override
  String get reqIntro =>
      'स्टॉक की माँग, जिसे ऑर्डर से पहले एडमिन या मैनेजर स्वीकृत करते हैं।';

  @override
  String get reqNew => 'नया माँग पत्र';

  @override
  String get reqRaise => 'माँग पत्र भेजें';

  @override
  String get reqRaised => 'माँग पत्र स्वीकृति के लिए भेज दिया गया।';

  @override
  String get reqStore => 'स्टोर';

  @override
  String get reqStoreNone => 'स्टोर (कोई विभाग नहीं)';

  @override
  String get reqReasonHint => 'जैसे: वार्ड का मासिक स्टॉक';

  @override
  String get reqNeedLine => 'कम से कम एक सामान मात्रा के साथ जोड़ें।';

  @override
  String get reqRemoveLine => 'पंक्ति हटाएँ';

  @override
  String get reqNone => 'अभी कोई माँग पत्र नहीं';

  @override
  String reqRequestedBy(String name) {
    return 'माँगने वाले: $name';
  }

  @override
  String get reqApprove => 'स्वीकृत करें';

  @override
  String get reqReject => 'अस्वीकार करें';

  @override
  String reqRejectTitle(String reference) {
    return '$reference अस्वीकार करें';
  }

  @override
  String get reqApproved => 'माँग पत्र स्वीकृत।';

  @override
  String get reqRejected => 'माँग पत्र अस्वीकृत।';

  @override
  String get reqOrder => 'ऑर्डर करें';

  @override
  String reqOrderTitle(String reference) {
    return '$reference का ऑर्डर';
  }

  @override
  String get reqValidUntil => 'मान्य तक';

  @override
  String reqValidUntilValue(String date) {
    return '$date तक मान्य';
  }

  @override
  String get reqDirect => 'सीधे ऑर्डर करें';

  @override
  String get reqQuote => 'कोटेशन दर्ज करें';

  @override
  String get reqQuoteRef => 'कोटेशन संदर्भ';

  @override
  String reqLineCost(String name, String quantity) {
    return '$name × $quantity: इकाई लागत (₹)';
  }

  @override
  String get reqPlaceOrder => 'खरीद ऑर्डर दें';

  @override
  String get reqSaveQuote => 'कोटेशन सेव करें';

  @override
  String get reqOrdered => 'खरीद ऑर्डर दे दिया गया।';

  @override
  String get reqQuoteAccepted => 'कोटेशन स्वीकार; खरीद ऑर्डर दे दिया गया।';

  @override
  String get reqAccept => 'स्वीकार करें';

  @override
  String get reqChoose => 'चुनें…';

  @override
  String get mvTab => 'जारी और वापसी';

  @override
  String get mvIssueTitle => 'विभाग को जारी करें';

  @override
  String get mvIssue => 'जारी करें';

  @override
  String get mvNeedIssue => 'विभाग और सामान चुनें और मात्रा लिखें।';

  @override
  String get mvIssued => 'स्टॉक जारी हो गया।';

  @override
  String get mvNoIssues => 'अभी कुछ जारी नहीं हुआ';

  @override
  String mvIssueLine(String quantity, String item, String department) {
    return '$quantity $item → $department';
  }

  @override
  String mvIssuedBy(String name) {
    return 'जारी करने वाले: $name';
  }

  @override
  String get mvReceivedTitle => 'प्राप्त स्टॉक: वापसी या भुगतान';

  @override
  String get mvNoReceived => 'वापसी के लिए कोई प्राप्त स्टॉक नहीं';

  @override
  String mvOpen(String open, String received) {
    return 'खुला $open / $received';
  }

  @override
  String get mvReturn => 'सप्लायर को लौटाएँ';

  @override
  String get mvRecordUse => 'उपयोग दर्ज करें';

  @override
  String get mvSettleTitle => 'कंसाइनमेंट उपयोग दर्ज करें';

  @override
  String mvUpTo(String left) {
    return 'अधिकतम $left';
  }

  @override
  String mvEach(String amount) {
    return '$amount प्रति';
  }

  @override
  String get mvReasonHint => 'जैसे: खराब पैक';

  @override
  String get mvBillRef => 'सप्लायर बिल संदर्भ';

  @override
  String mvNeedQty(String left) {
    return '1 से $left तक मात्रा लिखें।';
  }

  @override
  String get mvNeedReason => 'वापसी का कारण लिखें।';

  @override
  String get mvReturned => 'सप्लायर को लौटा दिया गया।';

  @override
  String get mvSettled => 'कंसाइनमेंट उपयोग दर्ज हो गया।';

  @override
  String get mvItem => 'सामान';

  @override
  String get itemAddTitle => 'भंडार वस्तु जोड़ें';

  @override
  String itemEditTitle(String name) {
    return '$name बदलें';
  }

  @override
  String get itemName => 'सामान का नाम';

  @override
  String get itemSalt => 'साल्ट (जेनेरिक नाम)';

  @override
  String get itemSaltHint =>
      'जैसे ibuprofen, या मिश्रण के लिए paracetamol, caffeine। पर्चे की सुरक्षा जाँच में इस्तेमाल होता है।';

  @override
  String get itemSelectCategory => 'श्रेणी चुनें';

  @override
  String get catMedicalSupplies => 'चिकित्सा सामग्री';

  @override
  String get catSurgical => 'सर्जिकल';

  @override
  String get catEquipment => 'उपकरण';

  @override
  String get catGeneral => 'सामान्य';

  @override
  String get itemQtyInStock => 'स्टॉक में मात्रा';

  @override
  String get itemUnit => 'इकाई';

  @override
  String get itemUnitHint => 'जैसे टैबलेट, डिब्बा, बोतल, पीस';

  @override
  String get itemReorderHint => 'इतना या इससे कम होने पर कम स्टॉक दिखेगा';

  @override
  String get itemUsualSupplier => 'सामान्य आपूर्तिकर्ता';

  @override
  String get itemExpiryMonth => 'समाप्ति (महीना)';

  @override
  String get itemLedgerNote =>
      'कारण के साथ स्टॉक जोड़ने या घटाने के लिए सूची में “समायोजित करें” का उपयोग करें, या खरीद ऑर्डर प्राप्त करें; दोनों स्टॉक खाते में दर्ज होते हैं।';

  @override
  String get itemNeedName => 'सामान का नाम लिखें।';

  @override
  String get itemNeedCategory => 'श्रेणी चुनें।';

  @override
  String get itemNeedQty => 'स्टॉक में मात्रा लिखें।';

  @override
  String get itemDeleteConfirm => 'क्या आप सच में यह दवा हटाना चाहते हैं?';

  @override
  String get itemViewTitle => 'स्टॉक का सामान';

  @override
  String get itemId => 'सामान आईडी';

  @override
  String get itemView => 'देखें';

  @override
  String get invHistoryTitle => 'स्टॉक इतिहास';

  @override
  String get invHistoryNone => 'अभी स्टॉक में कोई बदलाव दर्ज नहीं';

  @override
  String get invHistoryUnknown => 'अज्ञात वस्तु';

  @override
  String get invAllCategories => 'सभी श्रेणियाँ';

  @override
  String get invAllStock => 'सभी स्टॉक';

  @override
  String invShown(String shown, String total) {
    return '$total में से $shown वस्तुएँ';
  }

  @override
  String get invNoItems => 'अभी कोई भंडार वस्तु नहीं';

  @override
  String get advTitle => 'अग्रिम भुगतान';

  @override
  String get advIntro =>
      'मरीज़ों की जमा राशि, जो उनके बिलों में समायोजित होती है।';

  @override
  String get advReceive => 'अग्रिम राशि लें';

  @override
  String get advNone => 'अभी कोई अग्रिम भुगतान नहीं';

  @override
  String advBalance(String amount) {
    return 'शेष राशि $amount';
  }

  @override
  String get advAdjust => 'बिल में समायोजित करें';

  @override
  String get advRefund => 'रिफ़ंड';

  @override
  String get advAdjustTitle => 'अग्रिम राशि को बिल में समायोजित करें';

  @override
  String get advRefundTitle => 'अग्रिम राशि लौटाएँ';

  @override
  String advAccountLine(String name, String amount) {
    return '$name · अग्रिम शेष: $amount';
  }

  @override
  String get advBill => 'बिल';

  @override
  String advDueOnBill(String due) {
    return 'इस बिल पर बकाया: $due';
  }

  @override
  String get advNoBills => 'इस मरीज़ का कोई बकाया बिल नहीं';

  @override
  String advBillOption(String number, String amount) {
    return '$number · बकाया $amount';
  }

  @override
  String get advAmount => 'राशि (₹)';

  @override
  String get advPaidBackBy => 'किस तरह लौटाया';

  @override
  String get advReceivedBy => 'किस तरह मिला';

  @override
  String get advReference => 'संदर्भ (वैकल्पिक)';

  @override
  String get advReferenceHint => 'UPI या चेक संदर्भ';

  @override
  String get advReasonHint => 'जैसे: छुट्टी हो गई, अग्रिम राशि बची';

  @override
  String get advNeedAmount => 'शून्य से बड़ी राशि लिखें।';

  @override
  String get advNeedPatient => 'मरीज़ चुनें।';

  @override
  String get advNeedBill => 'बिल चुनें।';

  @override
  String get advNeedReason => 'रिफ़ंड का कारण लिखें।';

  @override
  String get advReceived => 'अग्रिम राशि मिल गई।';

  @override
  String get advAdjusted => 'अग्रिम राशि बिल में समायोजित हो गई।';

  @override
  String get advRefunded => 'अग्रिम राशि लौटा दी गई।';

  @override
  String get advKindDeposit => 'जमा';

  @override
  String get advKindApplied => 'बिल में लगाया';

  @override
  String get advKindReturned => 'बिल से वापस';

  @override
  String get advKindRefund => 'मरीज़ को लौटाया';

  @override
  String unbTitle(String count) {
    return 'बिना बिल का काम ($count)';
  }

  @override
  String get unbIntro =>
      'जिन परामर्श और लैब जाँचों का दाम न होने से बिल नहीं बना, और रद्द बिलों के शुल्क।';

  @override
  String get unbSince => 'कब से (अधिकतम 90 दिन पहले)';

  @override
  String unbBillPriced(String count) {
    return 'दाम वाला काम बिल करें ($count)';
  }

  @override
  String get unbConsultation => 'परामर्श';

  @override
  String get unbImaging => 'इमेजिंग जाँच';

  @override
  String get unbLab => 'लैब जाँच';

  @override
  String unbOnCancelled(String invoice, String reason) {
    return 'रद्द बिल $invoice पर: $reason';
  }

  @override
  String get unbNoReason => 'कोई कारण दर्ज नहीं';

  @override
  String get unbPriced => 'दाम तय';

  @override
  String get unbNeedsPrice => 'पहले दाम जोड़ें';

  @override
  String get unbBill => 'बिल करें';

  @override
  String get unbBillAgainTitle => 'इसे फिर से बिल करें?';

  @override
  String unbBillAgainMsg(String invoice, String reason) {
    return 'यह बिल $invoice पर था, जो इस कारण रद्द हुआ: $reason';
  }

  @override
  String get unbBillIt => 'बिल करें';

  @override
  String unbBillAllTitle(String count) {
    return '$count सेवाएँ बिल करें?';
  }

  @override
  String get unbBillAllMsg =>
      'हर सेवा आज के दाम पर मरीज़ के खुले बिल में जुड़ेगी। बिना दाम वाली सेवाएँ इसी सूची में रहेंगी।';

  @override
  String get unbBillThem => 'इन्हें बिल करें';

  @override
  String unbBilled(String count) {
    return '$count सेवाएँ बिल हुईं।';
  }

  @override
  String get plTitle => 'मूल्य सूची';

  @override
  String get plIntro =>
      'आज लागू दाम। परामर्श, लैब जाँच और बेड के दिन यहीं से अपने-आप जुड़ते हैं।';

  @override
  String get plShow => 'दिखाएँ';

  @override
  String get plHide => 'छिपाएँ';

  @override
  String get plNone =>
      'अभी कोई दाम नहीं। जब तक किसी सेवा का दाम न हो, उसका काम बिना बिल के दर्ज होता है।';

  @override
  String get plForAll => 'सभी';

  @override
  String plRowLine(String category, String who, String tax, String from) {
    return '$category · $who · GST $tax% · $from से';
  }

  @override
  String get plRetire => 'बंद करें';

  @override
  String plRetireTitle(String name) {
    return '$name का शुल्क बंद करें?';
  }

  @override
  String get plRetireMsg =>
      'आज इसका आखिरी दिन है। बन चुके बिलों में यही दाम रहेगा।';

  @override
  String get plRetirePrice => 'दाम बंद करें';

  @override
  String get plRetired => 'दाम बंद किया गया।';

  @override
  String get plAdd => 'दाम जोड़ें';

  @override
  String get plCode => 'कोड';

  @override
  String get plName => 'नाम';

  @override
  String get plNameHint => 'OPD परामर्श';

  @override
  String get plAppliesTo => 'किस पर लागू';

  @override
  String get plOptional => 'वैकल्पिक';

  @override
  String get plHintConsultation =>
      'विज़िट का प्रकार, जैसे OPD; हर विज़िट के लिए खाली छोड़ें';

  @override
  String get plHintLaboratory =>
      'जाँच का नाम ठीक वैसा जैसा ऑर्डर होता है, जैसे Lipid Profile';

  @override
  String get plHintImaging =>
      'मोडैलिटी और अंग, जैसे X-ray Chest PA; या केवल मोडैलिटी, जैसे X-ray';

  @override
  String get plHintBed => 'बेड का प्रकार, जैसे ICU; हर बेड के लिए खाली छोड़ें';

  @override
  String get plPrice => 'दाम (₹)';

  @override
  String get plGst => 'GST %';

  @override
  String get plAddPrice => 'दाम जोड़ें';

  @override
  String get plNeed => 'कोड, नाम और ₹0 से अधिक दाम दें।';

  @override
  String get plGstInvalid => 'GST 0 से 100 के बीच होना चाहिए।';

  @override
  String get plAdded => 'दाम जोड़ा गया।';

  @override
  String get plCatConsultation => 'परामर्श';

  @override
  String get plCatLaboratory => 'लैब जाँच';

  @override
  String get plCatImaging => 'इमेजिंग / रेडियोलॉजी';

  @override
  String get plCatBed => 'प्रति दिन बेड शुल्क';

  @override
  String get plCatInpatient => 'भर्ती सेवा';

  @override
  String get plCatProcedure => 'प्रक्रिया';

  @override
  String get plCatOther => 'अन्य सेवा';

  @override
  String get psTitle => 'मूल्य सूची से सेवाएँ';

  @override
  String get psService => 'सेवा';

  @override
  String get psAdd => 'सेवा जोड़ें';

  @override
  String get psNone => 'मूल्य सूची में अभी कोई और सेवा नहीं है।';

  @override
  String psEach(String amount) {
    return '$amount प्रति';
  }

  @override
  String psGst(String rate) {
    return '+ GST $rate%';
  }

  @override
  String get psNeedLine => 'कोई पंक्ति या मूल्य सूची से सेवा जोड़ें।';

  @override
  String bbIntro(String hospital) {
    return '$hospital में स्टॉक और अनुरोध।';
  }

  @override
  String get bbNewRequest => 'नया अनुरोध';

  @override
  String get bbStockTitle => 'ब्लड ग्रुप के अनुसार स्टॉक';

  @override
  String get bbStockIntro =>
      'सभी घटक, यूनिट में। 7 दिन में समाप्त होने वाले स्टॉक वाले ग्रुप चिह्नित हैं।';

  @override
  String get bbExpiringSoon => 'जल्द समाप्त';

  @override
  String get bbNoneInStock => 'स्टॉक में कुछ नहीं';

  @override
  String get bbUnits => 'यूनिट';

  @override
  String get bbRequests => 'अनुरोध';

  @override
  String bbOpenCount(String count) {
    return '$count खुले';
  }

  @override
  String get bbNoRequests => 'अभी कोई रक्त अनुरोध नहीं';

  @override
  String bbRequestLine(String group, String component, String units) {
    return '$group · $component · $units यूनिट';
  }

  @override
  String get bbApprove => 'स्वीकृत करें';

  @override
  String get bbReject => 'अस्वीकार करें';

  @override
  String get bbIssue => 'जारी करें';

  @override
  String get bbEditRequest => 'अनुरोध बदलें';

  @override
  String get bbDeleteRequest => 'अनुरोध हटाएँ';

  @override
  String get bbLots => 'स्टॉक लॉट';

  @override
  String get bbNoLots => 'कोई स्टॉक दर्ज नहीं';

  @override
  String get bbExpired => ' (समाप्त)';

  @override
  String bbLotLine(String group, String component, String units, String date) {
    return '$group · $component · $units यूनिट · समाप्ति $date';
  }

  @override
  String get bbNewTitle => 'नया रक्त अनुरोध';

  @override
  String get bbEditTitle => 'रक्त अनुरोध संपादित करें';

  @override
  String get bbCreate => 'अनुरोध बनाएँ';

  @override
  String get bbBloodGroup => 'ब्लड ग्रुप';

  @override
  String get bbComponent => 'घटक';

  @override
  String get bbUnitsLabel => 'यूनिट';

  @override
  String get bbCompWhole => 'संपूर्ण रक्त';

  @override
  String get bbCompPrbc => 'पैक्ड रेड सेल्स';

  @override
  String get bbCompPlatelets => 'प्लेटलेट्स';

  @override
  String get bbCompFfp => 'फ्रेश फ्रोज़न प्लाज़्मा';

  @override
  String get bbCompCryo => 'क्रायोप्रेसिपिटेट';

  @override
  String get bbNeedFields =>
      'मरीज़ और ब्लड ग्रुप चुनें और कम से कम 1 यूनिट लिखें।';

  @override
  String get bbDeleteTitle => 'रक्त अनुरोध हटाएँ?';

  @override
  String bbDeleteMsg(String patient) {
    return '$patient का अनुरोध हटाएँ? इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get bbApproveTitle => 'अनुरोध स्वीकृत करें?';

  @override
  String bbApproveMsg(
    String units,
    String bloodGroup,
    String component,
    String patient,
  ) {
    return '$patient के लिए $bloodGroup $component की $units यूनिट स्वीकृत करें? स्टॉक जाँचा गया है पर अभी घटाया नहीं गया।';
  }

  @override
  String get bbIssueTitle => 'रक्त जारी करें?';

  @override
  String bbIssueMsg(
    String units,
    String bloodGroup,
    String component,
    String patient,
  ) {
    return '$patient को $bloodGroup $component की $units यूनिट जारी करें? इससे यूनिट स्टॉक से घट जाएँगी।';
  }

  @override
  String get bbRejectTitle => 'अनुरोध अस्वीकार करें?';

  @override
  String bbRejectMsg(String patient) {
    return '$patient का अनुरोध अस्वीकार करें?';
  }

  @override
  String get bbApproved => 'अनुरोध स्वीकृत';

  @override
  String get bbIssued => 'रक्त जारी हुआ और स्टॉक अपडेट हुआ';

  @override
  String get bbRejected => 'अनुरोध अस्वीकृत';

  @override
  String get bbCreated => 'रक्त अनुरोध बनाया गया';

  @override
  String get bbUpdated => 'रक्त अनुरोध अपडेट हुआ';

  @override
  String get bbDeleted => 'रक्त अनुरोध हटाया गया';

  @override
  String get svTitle => 'अस्पताल सेवाएँ';

  @override
  String get svTabOt => 'ऑपरेशन थिएटर';

  @override
  String get svTabAmbulance => 'एम्बुलेंस';

  @override
  String get svTabMortuary => 'शवगृह';

  @override
  String get svTabCssd => 'CSSD';

  @override
  String get svTabLaundry => 'लॉन्ड्री';

  @override
  String get svTabLeave => 'छुट्टी';

  @override
  String get svTabFeedback => 'प्रतिक्रिया';

  @override
  String get svTabTemplates => 'टेम्पलेट';

  @override
  String get svOtIntro =>
      'थिएटर का शेड्यूल। एक थिएटर एक ही समय के लिए दो बार बुक नहीं हो सकता।';

  @override
  String get svTheatresIntro => 'इस अस्पताल के थिएटर और प्रोसीजर रूम।';

  @override
  String get svTripsIntro =>
      'एम्बुलेंस की कॉल। एक एम्बुलेंस एक समय में एक ही यात्रा पर जाती है।';

  @override
  String get svAmbulancesIntro => 'अस्पताल की एम्बुलेंस।';

  @override
  String get svMortuaryIntro =>
      'अस्पताल की अभिरक्षा में शव। सौंपने के लिए डॉक्टर या मैनेजर, और पुलिस केस में मंज़ूरी संदर्भ ज़रूरी है।';

  @override
  String get svCyclesIntro =>
      'स्टेरिलाइज़ेशन साइकिल। सिर्फ़ स्टेराइल, बिना एक्सपायरी और पास इंडिकेटर वाले सेट ही जारी होते हैं।';

  @override
  String get svSetsIntro => 'उपकरण सेट।';

  @override
  String get svLaundryIntro => 'लॉन्ड्री भेजी गई चादरें और जो वापस आईं।';

  @override
  String get svLeaveIntro =>
      'आपके छुट्टी के आवेदन। एडमिन और मैनेजर सबके आवेदन देखते और तय करते हैं।';

  @override
  String get svFeedbackIntro =>
      'मरीज़ों की प्रतिक्रिया, जिसका उत्तर एडमिन या मैनेजर देते हैं।';

  @override
  String get svBookTheatre => 'थिएटर बुक करें';

  @override
  String get svAddTheatre => 'थिएटर जोड़ें';

  @override
  String get svNewCall => 'नई कॉल';

  @override
  String get svAddAmbulance => 'एम्बुलेंस जोड़ें';

  @override
  String get svReceiveBody => 'शव प्राप्त करें';

  @override
  String get svRecordCycle => 'साइकिल दर्ज करें';

  @override
  String get svAddSet => 'सेट जोड़ें';

  @override
  String get svSendLinen => 'चादरें भेजें';

  @override
  String get svApplyLeave => 'छुट्टी का आवेदन';

  @override
  String get svRecordFeedback => 'प्रतिक्रिया दर्ज करें';

  @override
  String get svNewTemplate => 'नया टेम्पलेट';

  @override
  String get svStarts => 'शुरुआत';

  @override
  String get svEnds => 'समाप्ति';

  @override
  String get svTheatre => 'थिएटर';

  @override
  String get svPatient => 'मरीज़';

  @override
  String get svProcedure => 'प्रक्रिया';

  @override
  String get svSurgeon => 'सर्जन';

  @override
  String get svAnaesthesia => 'एनेस्थीसिया';

  @override
  String get svNotes => 'नोट्स';

  @override
  String get svInUse => 'उपयोग में';

  @override
  String get svName => 'नाम';

  @override
  String get svCalled => 'कॉल का समय';

  @override
  String get svCaller => 'कॉल करने वाले';

  @override
  String get svCallerName => 'कॉल करने वाले का नाम';

  @override
  String get svCallerPhone => 'कॉल करने वाले का फ़ोन';

  @override
  String get svPickup => 'पिकअप';

  @override
  String get svPickupAddress => 'पिकअप पता';

  @override
  String get svDestination => 'गंतव्य';

  @override
  String get svCrew => 'दल';

  @override
  String get svVehicle => 'वाहन';

  @override
  String get svVehicleNumber => 'वाहन नंबर';

  @override
  String get svType => 'प्रकार';

  @override
  String get svDeceasedName => 'मृतक का नाम';

  @override
  String get svTimeOfDeath => 'मृत्यु का समय';

  @override
  String get svStorageUnit => 'भंडारण इकाई';

  @override
  String get svUnit => 'इकाई';

  @override
  String get svCause => 'प्रमाणित कारण';

  @override
  String get svMedicoLegal => 'मेडिको-लीगल (पुलिस) केस';

  @override
  String get svPoliceCase => 'पुलिस केस';

  @override
  String get svPoliceReference => 'पुलिस संदर्भ';

  @override
  String get svReleasedTo => 'किसे सौंपा';

  @override
  String get svRelation => 'संबंध';

  @override
  String get svIdLast4 => 'पहचान पत्र के आखिरी 4 अंक';

  @override
  String get svPoliceClearance => 'पुलिस मंज़ूरी संदर्भ';

  @override
  String get svSet => 'सेट';

  @override
  String get svMethod => 'विधि';

  @override
  String get svLoad => 'लोड';

  @override
  String get svLoadNumber => 'लोड नंबर';

  @override
  String get svSterilizedAt => 'स्टेरिलाइज़ करने का समय';

  @override
  String get svSterileUntil => 'कब तक स्टेराइल';

  @override
  String get svIndicatorPassed => 'इंडिकेटर पास';

  @override
  String get svIssuedTo => 'किसे जारी';

  @override
  String get svIssueTo => 'किसे जारी करें';

  @override
  String get svCode => 'कोड';

  @override
  String get svSent => 'भेजा';

  @override
  String get svDepartment => 'विभाग';

  @override
  String get svItem => 'सामान';

  @override
  String get svItemHint => 'जैसे: चादरें';

  @override
  String get svQuantity => 'मात्रा';

  @override
  String get svReturned => 'लौटाया';

  @override
  String get svShort => 'कम';

  @override
  String get svQuantityBack => 'वापस आई मात्रा';

  @override
  String get svNote => 'नोट';

  @override
  String get svStaff => 'स्टाफ़';

  @override
  String get svFrom => 'से';

  @override
  String get svTo => 'तक';

  @override
  String get svReason => 'कारण';

  @override
  String get svWhen => 'कब';

  @override
  String get svRating => 'रेटिंग';

  @override
  String get svRatingField => 'रेटिंग (1–5)';

  @override
  String get svAbout => 'विषय';

  @override
  String get svComments => 'टिप्पणी';

  @override
  String get svResponse => 'उत्तर';

  @override
  String get svResponseField => 'उत्तर या की गई कार्रवाई';

  @override
  String get svCloseIt => 'बंद करें';

  @override
  String get svKind => 'प्रकार';

  @override
  String get svText => 'टेक्स्ट';

  @override
  String get svStart => 'शुरू करें';

  @override
  String get svComplete => 'पूरा करें';

  @override
  String get svCancel => 'रद्द करें';

  @override
  String get svDispatch => 'रवाना करें';

  @override
  String get svRelease => 'सौंपें';

  @override
  String get svIssue => 'जारी करें';

  @override
  String get svReceivedBack => 'वापस मिला';

  @override
  String get svApprove => 'स्वीकृत करें';

  @override
  String get svReject => 'अस्वीकार करें';

  @override
  String get svRespond => 'उत्तर दें';

  @override
  String get svOptGeneral => 'जनरल';

  @override
  String get svOptSpinal => 'स्पाइनल';

  @override
  String get svOptRegional => 'रीजनल';

  @override
  String get svOptLocal => 'लोकल';

  @override
  String get svOptSedation => 'सेडेशन';

  @override
  String get svOptAutoclave => 'ऑटोक्लेव';

  @override
  String get svOptPlasma => 'प्लाज़्मा';

  @override
  String get svOptCasual => 'आकस्मिक';

  @override
  String get svOptSick => 'बीमारी';

  @override
  String get svOptEarned => 'अर्जित';

  @override
  String get svOptOther => 'अन्य';

  @override
  String get svOptCare => 'देखभाल';

  @override
  String get svOptCleanliness => 'साफ़-सफ़ाई';

  @override
  String get svOptWaiting => 'इंतज़ार का समय';

  @override
  String get svOptStaff => 'स्टाफ़ का व्यवहार';

  @override
  String get svOptBilling => 'बिलिंग';

  @override
  String get svOptClinicalNote => 'क्लिनिकल नोट';

  @override
  String get svOptDischarge => 'डिस्चार्ज सलाह';

  @override
  String get svOptLetter => 'पत्र';

  @override
  String get svOptMessage => 'संदेश';

  @override
  String get svYes => 'हाँ';

  @override
  String get svNo => 'नहीं';

  @override
  String get svNothing => 'अभी कुछ दर्ज नहीं';

  @override
  String get svNotForRole => 'आपकी भूमिका के लिए उपलब्ध नहीं।';

  @override
  String get svSaved => 'सेव हो गया।';

  @override
  String svIntro(String hospital) {
    return '$hospital में थिएटर, एम्बुलेंस, शवगृह, CSSD, लॉन्ड्री, छुट्टी, प्रतिक्रिया और टेम्पलेट।';
  }

  @override
  String svTemplatesIntro(String token) {
    return 'दोबारा इस्तेमाल होने वाला टेक्स्ट: नोट, डिस्चार्ज सलाह, पत्र और संदेश। इस्तेमाल के समय $token भरे जाते हैं।';
  }

  @override
  String svNeedField(String field) {
    return '$field भरें।';
  }

  @override
  String rpIntro(String hospital) {
    return '$hospital के संचालन और वित्तीय आँकड़े, सर्वर पर गिने गए।';
  }

  @override
  String get rpToday => 'आज';

  @override
  String get rpWeek => 'इस सप्ताह';

  @override
  String get rpMonth => 'इस महीने';

  @override
  String get rpYear => 'इस वर्ष';

  @override
  String get rpLoading => 'रिपोर्ट के आँकड़े लोड हो रहे हैं…';

  @override
  String get rpPartial => 'रिपोर्ट का कुछ डेटा लोड नहीं हो सका।';

  @override
  String get rpOverview => 'सारांश';

  @override
  String get rpPatients => 'मरीज़';

  @override
  String get rpPatientsSub => 'पंजीकृत मरीज़';

  @override
  String get rpDoctors => 'डॉक्टर';

  @override
  String get rpDoctorsSub => 'सक्रिय डॉक्टर';

  @override
  String get rpAppointments => 'अपॉइंटमेंट';

  @override
  String rpInPeriod(String period) {
    return '$period में';
  }

  @override
  String get rpPrescriptions => 'पर्चे';

  @override
  String get rpPrescriptionsSub => 'डॉक्टर के पर्चे';

  @override
  String get rpFinancial => 'वित्तीय रिपोर्ट';

  @override
  String get rpTotalRevenue => 'कुल आय';

  @override
  String get rpTotalRevenueSub => 'कुल आय';

  @override
  String get rpPharmacy => 'फ़ार्मेसी';

  @override
  String get rpPharmacySub => 'दवा बिक्री';

  @override
  String get rpLaboratory => 'लैब';

  @override
  String get rpLaboratorySub => 'लैब आय';

  @override
  String get rpNotTracked => 'दर्ज नहीं किया जाता';

  @override
  String get rpRestricted => 'प्रतिबंधित';

  @override
  String get rpBills => 'बिल';

  @override
  String rpBillsSub(String paid, String pending) {
    return '$paid भुगतान हुए • $pending लंबित';
  }

  @override
  String get rpAppointmentReport => 'अपॉइंटमेंट रिपोर्ट';

  @override
  String get rpAppointmentIntro => 'अपॉइंटमेंट की मौजूदा स्थिति।';

  @override
  String get rpCompleted => 'पूरे हुए';

  @override
  String get rpWaiting => 'प्रतीक्षा में';

  @override
  String get rpConfirmed => 'पक्के';

  @override
  String get rpBedReport => 'बेड रिपोर्ट';

  @override
  String get rpBedIntro => 'अस्पताल में बेड की मौजूदा भराई।';

  @override
  String get rpTotal => 'कुल';

  @override
  String get rpAvailable => 'उपलब्ध';

  @override
  String get rpOccupied => 'भरे हुए';

  @override
  String rpOccupancy(String percent) {
    return 'भराई $percent%';
  }

  @override
  String get rpDoctorDepartments => 'डॉक्टरों के विभाग';

  @override
  String get rpDoctorDepartmentsIntro => 'इस अस्पताल में काम करने वाले डॉक्टर।';

  @override
  String get rpLabReport => 'लैब रिपोर्ट';

  @override
  String get rpLabIntro => 'इस अस्पताल की लैब गतिविधि।';

  @override
  String rpLabLine(String id, String patient) {
    return 'LAB-$id · $patient';
  }

  @override
  String get rpActivity => 'अस्पताल की हाल की गतिविधि';

  @override
  String rpActivityFor(String hospital) {
    return 'हाल की गतिविधियाँ: $hospital।';
  }

  @override
  String get rpPeriod => 'रिपोर्ट की अवधि';

  @override
  String get rpIsolated =>
      'हर अस्पताल का डेटा अस्पताल आईडी से अलग रखा जाता है।';

  @override
  String get rpNone => 'दिखाने को कुछ नहीं';

  @override
  String get ercAddOrder => 'ऑर्डर जोड़ें';

  @override
  String get ercOrderType => 'ऑर्डर का प्रकार';

  @override
  String get ercOrderLab => 'लैब जाँच';

  @override
  String get ercOrderImaging => 'इमेजिंग';

  @override
  String get ercOrderMedication => 'दवा';

  @override
  String get ercOrderProcedure => 'प्रक्रिया';

  @override
  String get ercOrderConsult => 'विशेषज्ञ परामर्श';

  @override
  String get ercDescription => 'विवरण';

  @override
  String get ercOrderedBy => 'ऑर्डर देने वाले';

  @override
  String get ercNotSpecified => 'नहीं बताया';

  @override
  String get ercOrderAdded => 'ऑर्डर जोड़ा गया';

  @override
  String get ercPrescribe => 'दवा लिखें';

  @override
  String get ercMedicine => 'दवा';

  @override
  String get ercDose => 'खुराक';

  @override
  String get ercRoute => 'मार्ग';

  @override
  String get ercFrequency => 'आवृत्ति';

  @override
  String get ercFrequencyHint => 'जैसे Q8H, BID';

  @override
  String get ercDuration => 'अवधि';

  @override
  String get ercDurationHint => 'जैसे 5 दिन';

  @override
  String get ercPrescribedBy => 'लिखने वाले';

  @override
  String get ercPrescribeAction => 'लिखें';

  @override
  String get ercMedPrescribed => 'दवा लिखी गई';

  @override
  String get ercNeedOrder => 'ऑर्डर का विवरण लिखें।';

  @override
  String get ercNeedMed => 'दवा, खुराक और आवृत्ति लिखें।';

  @override
  String get ercGive => 'प्राप्त और दिया गया';

  @override
  String ercGivenNotice(String name) {
    return '$name प्राप्त और दी गई के रूप में चिह्नित।';
  }

  @override
  String get ercChargeSlip => 'इमरजेंसी चार्ज स्लिप';

  @override
  String get ercNothingCharged => 'अभी कोई शुल्क नहीं';

  @override
  String get ercPricesNote => 'दाम बिलिंग में बिल बनाते समय लगते हैं।';

  @override
  String get ercOrderButton => 'ऑर्डर';

  @override
  String get ipdReleaseBed => 'बेड खाली करें';

  @override
  String get ipdReleaseTitle => 'बेड खाली करें?';

  @override
  String ipdReleaseMsg(String bed, String patient) {
    return '$patient का $bed खाली करें?';
  }

  @override
  String get ipdBedReleasedNotice => 'बिस्तर खाली किया गया';

  @override
  String get consultationIntroHospital =>
      'इस अस्पताल की विज़िट। वाइटल्स, नोट्स, निदान, पर्चे और ऑर्डर देखने के लिए कोई विज़िट खोलें।';

  @override
  String get visitSearchHint => 'मरीज़ या विज़िट #';

  @override
  String visitsAtHospital(String count) {
    return 'इस अस्पताल में $count';
  }

  @override
  String get noVisitMatches => 'कोई विज़िट मेल नहीं खाती';

  @override
  String get prescriptionsIntroHospital =>
      'इस अस्पताल के पर्चे। डॉक्टर इन्हें परामर्श में लिखते हैं।';

  @override
  String get csTitle => 'सहमति और साझा करना';

  @override
  String get csIntro =>
      'सहमति पत्र देखें और हस्ताक्षर करें, और तय करें कि आपके रिकॉर्ड कौन देख सकता है।';

  @override
  String get csLoadFailed => 'आपकी सहमति की जानकारी लोड नहीं हो सकी।';

  @override
  String get csNoForms => 'कोई सहमति पत्र उपलब्ध नहीं';

  @override
  String get csNoFormsHint => 'अभी आपका कोई सहमति पत्र लंबित नहीं है।';

  @override
  String csVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get csRequired => 'आवश्यक';

  @override
  String csSignedOn(String date) {
    return 'हस्ताक्षर की तारीख $date';
  }

  @override
  String get csNotSigned => 'हस्ताक्षर नहीं';

  @override
  String get csReviewSign => 'पढ़ें और हस्ताक्षर करें';

  @override
  String get csWithdraw => 'वापस लें';

  @override
  String csSignedBy(String who) {
    return 'हस्ताक्षरकर्ता: $who';
  }

  @override
  String get csSignedByPatient => 'मरीज़';

  @override
  String csSignedByProxy(String relationship) {
    return 'प्रतिनिधि ($relationship)';
  }

  @override
  String csSignTitle(String name) {
    return 'सहमति पत्र पर हस्ताक्षर करें: $name';
  }

  @override
  String csWithdrawLater(String version) {
    return 'संस्करण $version। आप बाद में इसी पेज पर यह सहमति वापस ले सकते हैं।';
  }

  @override
  String get csSignatureLabel =>
      'इलेक्ट्रॉनिक हस्ताक्षर के लिए अपना पूरा नाम लिखें';

  @override
  String get csSignaturePlaceholder => 'अपना पूरा नाम लिखें';

  @override
  String get csAgree =>
      'मैंने यह सहमति पत्र पढ़ और समझ लिया है और इसकी शर्तों से सहमत हूँ।';

  @override
  String get csSignDocument => 'दस्तावेज़ पर हस्ताक्षर करें';

  @override
  String csSignedNotice(String name) {
    return 'हस्ताक्षर किए गए: $name';
  }

  @override
  String csWithdrawAsk(String name) {
    return '\"$name\" के लिए अपनी सहमति वापस लें?';
  }

  @override
  String csWithdrawn(String name) {
    return 'सहमति वापस ली गई: $name';
  }

  @override
  String get csShareTitle => 'मेरे रिकॉर्ड साझा करें';

  @override
  String get csShareIntro =>
      'किसी दूसरे अस्पताल को आपकी चुनी तारीख तक इस अस्पताल के चुने हुए रिकॉर्ड देखने दें। हर बार जब वे आपके रिकॉर्ड खोलते हैं, यहाँ दर्ज होता है।';

  @override
  String get csShareWith => 'अस्पताल के साथ साझा करें';

  @override
  String get csSelectHospital => 'अस्पताल चुनें';

  @override
  String csAccessEnds(String date) {
    return 'पहुँच समाप्त होगी: $date';
  }

  @override
  String get csRecordsToShare => 'साझा करने के रिकॉर्ड';

  @override
  String get csScopeVisits => 'विज़िट इतिहास';

  @override
  String get csScopeDiagnoses => 'निदान';

  @override
  String get csScopePrescriptions => 'पर्चे';

  @override
  String get csScopeLabResults => 'जारी लैब परिणाम';

  @override
  String get csScopeDischarge => 'डिस्चार्ज सारांश';

  @override
  String get csScopeAllergies => 'एलर्जी';

  @override
  String get csReason => 'कारण';

  @override
  String get csReasonPlaceholder => 'जैसे हृदय रोग विशेषज्ञ से दूसरी राय';

  @override
  String get csShareRecords => 'रिकॉर्ड साझा करें';

  @override
  String get csShareMissing =>
      'अस्पताल, कम से कम एक रिकॉर्ड प्रकार और साझा करने का कारण चुनें।';

  @override
  String get csShared =>
      'रिकॉर्ड साझा किए गए। आप कभी भी साझा करना बंद कर सकते हैं।';

  @override
  String get csNoShares =>
      'आप किसी अस्पताल के साथ रिकॉर्ड साझा नहीं कर रहे हैं।';

  @override
  String get csShareActive => 'सक्रिय';

  @override
  String get csShareStopped => 'बंद';

  @override
  String get csShareExpired => 'समाप्त';

  @override
  String csShareLine(String scope, String date, String count) {
    return '$scope · $date तक · $count बार खोला गया';
  }

  @override
  String get csStopSharing => 'साझा करना बंद करें';

  @override
  String csStopAsk(String hospital) {
    return '$hospital के साथ साझा करना बंद करें? उनकी पहुँच तुरंत समाप्त हो जाएगी।';
  }

  @override
  String csStopped(String hospital) {
    return '$hospital के साथ साझा करना बंद किया गया।';
  }

  @override
  String get csContactTitle => 'हम आपसे कैसे संपर्क करें';

  @override
  String get csContactIntro =>
      'इस अस्पताल से रिमाइंडर और अपडेट। आप इसे कभी भी बदल सकते हैं।';

  @override
  String get csContactNote =>
      'इस पोर्टल के अंदर संदेश हमेशा दिखते हैं। टेक्स्ट, WhatsApp और कॉल तभी भेजे जाते हैं जब अस्पताल ने इन्हें सेट किया हो।';

  @override
  String get csChannelSms => 'टेक्स्ट मैसेज (SMS)';

  @override
  String get csChannelWhatsapp => 'WhatsApp';

  @override
  String get csChannelVoice => 'स्वचालित वॉइस कॉल';

  @override
  String get csChannelEmail => 'ईमेल';

  @override
  String get csContactLoadFailed => 'आपकी संपर्क पसंद लोड नहीं हो सकी।';

  @override
  String get csRightsTitle => 'आपके डेटा अधिकार';

  @override
  String get csRightsIntro =>
      'अपने डेटा का सारांश, सुधार या मिटाने का अनुरोध करें, या शिकायत दर्ज करें।';

  @override
  String csOfficer(String name) {
    return 'शिकायत अधिकारी: $name';
  }

  @override
  String get csNoOfficer =>
      'इस अस्पताल ने अभी शिकायत अधिकारी नियुक्त नहीं किया है; रिसेप्शन पर पूछें।';

  @override
  String csAnswersWithin(String days) {
    return '$days दिनों के भीतर जवाब मिलेगा।';
  }

  @override
  String get csAskingFor => 'आप क्या माँग रहे हैं';

  @override
  String get csDetails => 'विवरण';

  @override
  String get csDetailsHint => 'क्या बदलना चाहिए, या शिकायत किस बारे में है।';

  @override
  String get csSendRequest => 'अनुरोध भेजें';

  @override
  String csRequestSent(String date) {
    return 'अनुरोध भेजा गया। अस्पताल $date तक जवाब देगा।';
  }

  @override
  String get csRightsLoadFailed => 'आपके डेटा अनुरोध लोड नहीं हो सके।';

  @override
  String get csRequestNotSent => 'अनुरोध नहीं भेजा गया।';

  @override
  String get csStatusReceived => 'प्राप्त';

  @override
  String get csStatusInProgress => 'प्रगति में';

  @override
  String get csStatusCompleted => 'पूर्ण';

  @override
  String get csStatusRefused => 'अस्वीकृत';

  @override
  String get csOverdue => 'समय से अधिक';

  @override
  String get csFamilyTitle => 'परिवार की पहुँच';

  @override
  String get csFamilyIntro =>
      'परिवार के किसी सदस्य या देखभाल करने वाले को अपनी अपॉइंटमेंट, पर्चे, लैब रिपोर्ट और बिल देखने दें। वे अपने मोबाइल पर OTP से साइन इन करते हैं और कुछ भी बदल नहीं सकते।';

  @override
  String get csFamilyName => 'नाम';

  @override
  String get csFamilyRelationship => 'रिश्ता';

  @override
  String get csFamilyPhone => 'उनका मोबाइल नंबर';

  @override
  String get csFamilyNamePlaceholder => 'जैसे रवि कुमार';

  @override
  String get csFamilyRelationshipPlaceholder => 'जैसे बेटा';

  @override
  String get csFamilyPhonePlaceholder => '10 अंकों का नंबर';

  @override
  String get csGiveAccess => 'पहुँच दें';

  @override
  String get csNoFamily =>
      'परिवार के किसी सदस्य को आपके रिकॉर्ड की पहुँच नहीं है।';

  @override
  String get csRemoveAccess => 'पहुँच हटाएँ';

  @override
  String get csFamilyPhoneInvalid =>
      'परिवार के सदस्य का 10 अंकों का मोबाइल नंबर लिखें।';

  @override
  String csFamilyGranted(String name, String phone) {
    return '$name अब +91 $phone से साइन इन करके आपके रिकॉर्ड देख सकते हैं।';
  }

  @override
  String csFamilyRemoveAsk(String name) {
    return '$name की आपके रिकॉर्ड तक पहुँच तुरंत समाप्त हो जाएगी।';
  }

  @override
  String csFamilyRemoved(String name) {
    return '$name की पहुँच अब नहीं है।';
  }

  @override
  String get csFamilyViewOnly =>
      'परिवार के सदस्य यह पेज देख सकते हैं, पर हस्ताक्षर, साझा या पहुँच का प्रबंधन नहीं कर सकते।';

  @override
  String get docPrint => 'प्रिंट / PDF सहेजें';

  @override
  String get docPrintFailed =>
      'दस्तावेज़ प्रिंट के लिए तैयार नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get imgAttach => 'इमेज जोड़ें';

  @override
  String get imgAttachHint => 'PNG, JPEG, DICOM या PDF, 50 MB तक।';

  @override
  String get imgClosedForImages =>
      'हस्ताक्षरित या रद्द जाँच में और इमेज नहीं जोड़ी जा सकतीं।';

  @override
  String get imgOpen => 'खोलें';

  @override
  String imgUploaded(String name) {
    return '$name जोड़ी गई।';
  }

  @override
  String get imgUploadWrongType =>
      'PNG, JPEG, DICOM (.dcm) या PDF फ़ाइल चुनें।';

  @override
  String get imgUploadTooLarge => 'फ़ाइल खाली है या 50 MB से बड़ी है।';

  @override
  String get imgCannotShow =>
      'यह फ़ाइल प्रकार फ़ोन पर नहीं दिखाया जा सकता। इसे वेब पर खोलें।';

  @override
  String get chatOpen => 'एआई सहायक खोलें';

  @override
  String get chatClose => 'चैट बंद करें';

  @override
  String get chatSubtitle => 'आपका अस्पताल सहायक';

  @override
  String get chatWelcome => 'नमस्ते! हॉस्पिटल ऑटोमेट में आपका स्वागत है।';

  @override
  String get chatHowHelp => 'मैं आज आपकी क्या मदद कर सकता हूँ?';

  @override
  String get chatQuickQuestions => 'झटपट सवाल';

  @override
  String get chatAskAppointments => 'मेरे आने वाले अपॉइंटमेंट दिखाएँ।';

  @override
  String get chatAskDoctor => 'उपलब्ध डॉक्टर खोजें।';

  @override
  String get chatAskBill => 'मेरे बिल की स्थिति क्या है?';

  @override
  String get chatAskBooking => 'अपॉइंटमेंट कैसे बुक करूँ?';

  @override
  String get chatAskDepartments => 'कौन-कौन से विभाग उपलब्ध हैं?';

  @override
  String get chatHint => 'अपने अस्पताल के बारे में कुछ भी पूछें…';

  @override
  String get chatSend => 'संदेश भेजें';

  @override
  String get chatNoReply =>
      'माफ़ कीजिए, जवाब नहीं बन सका। कृपया फिर से कोशिश करें।';

  @override
  String get chatHistory => 'पुरानी चैट';

  @override
  String get chatNew => 'नई चैट';

  @override
  String get chatHuman => 'किसी व्यक्ति से बात करें';

  @override
  String get chatStop => 'जवाब रोकें';

  @override
  String get chatBack => 'चैट पर वापस जाएँ';

  @override
  String get chatStopped => 'आपने यह जवाब रोक दिया।';

  @override
  String get chatInterrupted => 'यह जवाब पूरा होने से पहले रुक गया।';

  @override
  String get chatEarlier => 'पहले के संदेश दिखाएँ';

  @override
  String get chatSearch => 'चैट खोजें';

  @override
  String get chatNoMatch => 'आपकी खोज से कोई चैट नहीं मिली।';

  @override
  String get chatNoHistory => 'आपकी चैट यहाँ दिखेंगी।';

  @override
  String get chatName => 'चैट का नाम';

  @override
  String get chatSaveName => 'नाम सेव करें';

  @override
  String get chatRename => 'चैट का नाम बदलें';

  @override
  String get chatDelete => 'चैट हटाएँ';

  @override
  String get chatDeleteAsk => 'यह चैट हटाएँ?';

  @override
  String get chatDeleteYes => 'हटाएँ';

  @override
  String get chatKeep => 'रहने दें';

  @override
  String get chatMore => 'और दिखाएँ';

  @override
  String get chatAskToday => 'आज के अपॉइंटमेंट दिखाएँ';

  @override
  String get chatFrontDesk => 'कृपया अस्पताल के रिसेप्शन पर पूछें।';

  @override
  String get chatCopyPhone => 'फ़ोन नंबर कॉपी करें';

  @override
  String get chatCopied => 'कॉपी हो गया';

  @override
  String get chatStillAnswering =>
      'इस सवाल का जवाब अभी बन रहा है। कृपया थोड़ा इंतज़ार करें।';

  @override
  String get chatOff => 'सहायक अभी बंद है। कृपया रिसेप्शन से संपर्क करें।';

  @override
  String get chatTyping => 'एआई लिख रहा है';

  @override
  String get rxTitle => 'डिजिटल पर्चा पैड';

  @override
  String get rxOpen => 'पर्चा पैड खोलें';

  @override
  String get rxHint =>
      'स्टाइलस से हाथ से लिखें। यह हाथ से लिखा रिकॉर्ड है, फ़ार्मेसी ऑर्डर नहीं।';

  @override
  String get rxPage => 'पृष्ठ';

  @override
  String get rxAddPage => 'पृष्ठ जोड़ें';

  @override
  String get rxDeletePage => 'पृष्ठ हटाएँ';

  @override
  String get rxDeletePageAsk => 'इस पृष्ठ और उसकी लिखावट को हटाएँ?';

  @override
  String get rxClear => 'पृष्ठ साफ़ करें';

  @override
  String get rxClearAsk => 'इस पृष्ठ पर लिखा सब कुछ साफ़ करें?';

  @override
  String get rxUndo => 'पूर्ववत';

  @override
  String get rxRedo => 'फिर से';

  @override
  String get rxPen => 'पेन';

  @override
  String get rxPencil => 'पेंसिल';

  @override
  String get rxHighlighter => 'हाइलाइटर';

  @override
  String get rxEraser => 'रबर';

  @override
  String get rxThickness => 'मोटाई';

  @override
  String get rxFinger => 'उँगली से लिखें';

  @override
  String get rxStylusOnly => 'केवल स्टाइलस';

  @override
  String get rxGuides => 'गाइड लेबल';

  @override
  String get rxSaved => 'सहेजा गया';

  @override
  String get rxSaving => 'सहेजा जा रहा है…';

  @override
  String get rxUnsaved => 'बिना सहेजे बदलाव';

  @override
  String get rxOffline => 'ऑफ़लाइन – बदलाव इस डिवाइस में रखे हैं';

  @override
  String get rxFailed => 'सहेजना विफल';

  @override
  String get rxConflict => 'दूसरे डिवाइस पर बदला गया';

  @override
  String get rxConflictAsk =>
      'यह पृष्ठ दूसरे डिवाइस से सहेजा गया। यहाँ का लिखा रखें, या सहेजा हुआ संस्करण लें?';

  @override
  String get rxKeepMine => 'मेरा रखें';

  @override
  String get rxUseSaved => 'सहेजा हुआ लें';

  @override
  String get rxRecovered => 'ऐप बंद होने से पहले न सहेजी गई लिखावट वापस मिली।';

  @override
  String get rxFinalize => 'अंतिम करें';

  @override
  String get rxFinalizeAsk =>
      'इस पर्चे को अंतिम करें? इसे फिर बदला नहीं जा सकेगा।';

  @override
  String get rxSign => 'हस्ताक्षर';

  @override
  String get rxSignAsk => 'उपचार करने वाले डॉक्टर के रूप में हस्ताक्षर करें?';

  @override
  String get rxAmend => 'संशोधित करें';

  @override
  String get rxVoid => 'रद्द करें';

  @override
  String get rxVoidReason => 'रद्द करने का कारण';

  @override
  String get rxPdf => 'PDF देखें';

  @override
  String get rxHistory => 'इतिहास';

  @override
  String get rxLoadFailed => 'पर्चा पैड लोड नहीं हो सका।';

  @override
  String get rxReadOnly => 'केवल पढ़ने के लिए';

  @override
  String get rxZoomIn => 'बड़ा करें';

  @override
  String get rxZoomOut => 'छोटा करें';

  @override
  String get rxStatusDraft => 'मसौदा';

  @override
  String get rxStatusFinalized => 'अंतिम';

  @override
  String get rxStatusSigned => 'हस्ताक्षरित';

  @override
  String get rxStatusVoided => 'रद्द';

  @override
  String get rxLocked =>
      'यह पर्चा कहीं और अंतिम या बदल दिया गया है और यहाँ संपादित नहीं हो सकता।';

  @override
  String get rxReload => 'फिर लोड करें';
}
