import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';

const officialLang = 'official';

// Citizen-facing text.
// Backend values (category, department, priority) are keys too: only Tamil needs
// an entry, because tr() falls back to the key itself.
const Map<String, Map<String, String>> _strings = {
  // Pseudo-language for official screens: English (via fallback) with these overrides.
  officialLang: {'st_CITIZEN_VERIFIED': 'Citizen Verified'},
  'en': {
    'role_desc':
        'Tell us about a problem on your street. We send it to the right office and keep you updated.',
    'continue_as': 'Continue as',
    'citizen': 'Citizen',
    'citizen_sub': 'Report and track problems',
    'official': 'Government Official',
    'official_sub': 'Manage and resolve',
    'demo_mode': 'Demo mode · no sign-in needed',
    'switch_role': 'Switch role',
    'welcome': 'Vanakkam.\nWhat needs fixing?',
    'reply_to_me': 'Reply to me in',
    'report': 'Report a Problem',
    'report_sub': 'Speak or type, in any language',
    'my_complaints': 'My Complaints',
    'how_title': 'How it works',
    'step1_lead': 'Tell us.',
    'step1': 'Speak or type what is wrong and where.',
    'step2_lead': 'We act.',
    'step2': 'An officer is assigned and works on it.',
    'step3_lead': 'You confirm.',
    'step3': 'Tell us if it is really fixed.',
    'report_label': 'What is the problem?',
    'hint_pre': 'Tap the text field and use the ',
    'hint_bubble': 'Wispr Flow floating bubble',
    'hint_post': ' to dictate. You can also type.',
    'report_example':
        'Example: Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu.',
    'report_note': 'Tamil, English or Tanglish. Your words are saved exactly as written.',
    'too_short': 'Please describe the problem in at least 10 characters.',
    'continue': 'Continue',
    'review_title': 'Check details',
    'category': 'Category',
    'department': 'Department',
    'duration': 'Duration',
    'priority': 'Priority',
    'location': 'Location',
    'where': 'Where is this problem?',
    'where_missing': 'We did not find a place in your message. Add street and area.',
    'where_hint': 'Street name, area',
    'where_req': 'Please enter the location.',
    'description': 'Description',
    'can_edit': '(you can edit)',
    'original': 'Your words',
    'confirm_title': 'Confirm complaint',
    'check_before': 'Please check before you send.',
    'replies_in': 'Replies in',
    'lang_name': 'English',
    'submit': 'Submit Complaint',
    'change_details': 'Change details',
    'success_title': 'Complaint registered',
    'keep_number': 'Keep this number to check progress.',
    'your_number': 'Reference number',
    'sent_to': 'Sent to the {} department.',
    'view_status': 'View complaint status',
    'back_home': 'Back to home',
    'no_complaints': 'No complaints yet.',
    'please_confirm': 'Please confirm if it is fixed',
    'retry': 'Retry',
    'updates': 'Updates',
    'resolution': 'Resolution remarks',
    'msg_resolved': 'Your complaint {} has been resolved.',
    'msg_remarks': "Officer's remarks:",
    'msg_confirm': 'Please confirm whether the problem is fixed.',
    'replay': 'Play again',
    'stop': 'Stop',
    'no_voice': 'Voice is not available on this device. Please read the message above.',
    'yes_resolved': 'Yes, it is fixed',
    'no_resolved': 'No, still not fixed',
    'confirmed': 'You confirmed the fix. Thank you.',
    'reopened': 'Complaint reopened. Work continues.',
    'st_NEW': 'New',
    'st_ASSIGNED': 'Assigned',
    'st_IN_PROGRESS': 'In Progress',
    'st_RESOLVED': 'Resolved',
    'st_CITIZEN_VERIFIED': 'Verified by you',
    'err_offline': 'Cannot reach the CivicVoice server. Check your connection and try again.',
    'err_server': 'The server had a problem. Please try again.',
  },
  'ta': {
    'role_desc':
        'உங்கள் தெருவின் பிரச்சனையைச் சொல்லுங்கள். சரியான அலுவலகத்திற்கு அனுப்பி, உங்களுக்குத் தகவல் தருவோம்.',
    'continue_as': 'தொடரவும்',
    'citizen': 'பொதுமக்கள்',
    'citizen_sub': 'பிரச்சனையைப் பதிவு செய்து கண்காணிக்கவும்',
    'official': 'அரசு அலுவலர்',
    'official_sub': 'நிர்வகித்துத் தீர்க்கவும்',
    'demo_mode': 'செயல்விளக்கம் · உள்நுழைவு தேவையில்லை',
    'switch_role': 'பயனர் வகையை மாற்று',
    'welcome': 'வணக்கம்.\nஎதைச் சரிசெய்ய வேண்டும்?',
    'reply_to_me': 'பதில் மொழி',
    'report': 'புகார் அளிக்கவும்',
    'report_sub': 'எந்த மொழியிலும் பேசலாம் அல்லது தட்டச்சு செய்யலாம்',
    'my_complaints': 'என் புகார்கள்',
    'how_title': 'இது எப்படிச் செயல்படுகிறது',
    'step1_lead': 'சொல்லுங்கள்.',
    'step1': 'என்ன பிரச்சனை, எங்கே என்று பேசுங்கள் அல்லது தட்டச்சு செய்யுங்கள்.',
    'step2_lead': 'நாங்கள் செயல்படுவோம்.',
    'step2': 'ஒரு அலுவலர் நியமிக்கப்பட்டு வேலை செய்வார்.',
    'step3_lead': 'நீங்கள் உறுதி செய்யுங்கள்.',
    'step3': 'பிரச்சனை உண்மையிலேயே சரியானதா என்று சொல்லுங்கள்.',
    'report_label': 'என்ன பிரச்சனை?',
    'hint_pre': 'உரைப்பெட்டியைத் தொட்டு, ',
    'hint_bubble': 'Wispr Flow மிதக்கும் பொத்தான்',
    'hint_post': ' மூலம் பேசுங்கள். தட்டச்சும் செய்யலாம்.',
    'report_example': 'உதாரணம்: அண்ணா, எங்க தெருவில் மூணு நாளா குப்பை எடுக்கல. ரொம்ப நாற்றம் வருது.',
    'report_note': 'தமிழ், ஆங்கிலம் அல்லது தங்கிலிஷ். உங்கள் சொற்கள் அப்படியே சேமிக்கப்படும்.',
    'too_short': 'பிரச்சனையைக் குறைந்தது 10 எழுத்துகளில் விவரியுங்கள்.',
    'continue': 'தொடரவும்',
    'review_title': 'விவரங்களைச் சரிபாருங்கள்',
    'category': 'வகை',
    'department': 'துறை',
    'duration': 'கால அளவு',
    'priority': 'முன்னுரிமை',
    'location': 'இடம்',
    'where': 'இந்தப் பிரச்சனை எங்கே உள்ளது?',
    'where_missing': 'உங்கள் செய்தியில் இடம் இல்லை. தெரு மற்றும் பகுதியைச் சேர்க்கவும்.',
    'where_hint': 'தெருப் பெயர், பகுதி',
    'where_req': 'இடத்தை உள்ளிடவும்.',
    'description': 'விளக்கம்',
    'can_edit': '(திருத்தலாம்)',
    'original': 'உங்கள் சொற்கள்',
    'confirm_title': 'புகாரை உறுதிப்படுத்துங்கள்',
    'check_before': 'அனுப்புவதற்கு முன் சரிபாருங்கள்.',
    'replies_in': 'பதில் மொழி',
    'lang_name': 'தமிழ் (Tamil)',
    'submit': 'புகாரைச் சமர்ப்பிக்கவும்',
    'change_details': 'விவரங்களை மாற்றவும்',
    'success_title': 'புகார் பதிவு செய்யப்பட்டது',
    'keep_number': 'முன்னேற்றத்தைப் பார்க்க இந்த எண்ணை வைத்துக்கொள்ளுங்கள்.',
    'your_number': 'குறிப்பு எண்',
    'sent_to': '{} துறைக்கு அனுப்பப்பட்டது.',
    'view_status': 'புகார் நிலையைப் பார்க்க',
    'back_home': 'முகப்புக்குத் திரும்ப',
    'no_complaints': 'இன்னும் புகார்கள் இல்லை.',
    'please_confirm': 'சரியானதா என்று உறுதிப்படுத்துங்கள்',
    'retry': 'மீண்டும் முயற்சிக்கவும்',
    'updates': 'முன்னேற்றம்',
    'resolution': 'தீர்வுக் குறிப்பு',
    'msg_resolved': 'உங்கள் புகார் {} தீர்க்கப்பட்டது.',
    'msg_remarks': 'அலுவலரின் குறிப்பு:',
    'msg_confirm': 'பிரச்சனை சரியாகிவிட்டதா என்று உறுதிப்படுத்துங்கள்.',
    'replay': 'மீண்டும் கேள்',
    'stop': 'நிறுத்து',
    'no_voice': 'இந்தச் சாதனத்தில் குரல் வசதி கிடைக்கவில்லை. மேலே உள்ள செய்தியைப் படியுங்கள்.',
    'yes_resolved': 'ஆம், தீர்ந்தது',
    'no_resolved': 'இல்லை, இன்னும் தீரவில்லை',
    'confirmed': 'தீர்வை உறுதி செய்தீர்கள். நன்றி.',
    'reopened': 'புகார் மீண்டும் திறக்கப்பட்டது. பணி தொடர்கிறது.',
    'st_NEW': 'புதியது',
    'st_ASSIGNED': 'அலுவலர் நியமனம்',
    'st_IN_PROGRESS': 'பணி நடக்கிறது',
    'st_RESOLVED': 'தீர்க்கப்பட்டது',
    'st_CITIZEN_VERIFIED': 'உறுதி செய்யப்பட்டது',
    'err_offline': 'CivicVoice சேவையகத்தை அணுக முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.',
    'err_server': 'சேவையகத்தில் சிக்கல். மீண்டும் முயற்சிக்கவும்.',
    'Garbage Collection': 'குப்பை அகற்றம்',
    'Road Damage': 'சாலை சேதம்',
    'Water Supply': 'குடிநீர் விநியோகம்',
    'Drainage': 'சாக்கடை',
    'Streetlight': 'தெருவிளக்கு',
    'Other': 'மற்றவை',
    'Sanitation': 'சுகாதாரம்',
    'Electrical': 'மின்சாரம்',
    'Public Works': 'பொதுப்பணி',
    'Water Board': 'குடிநீர் வாரியம்',
    'General Administration': 'பொது நிர்வாகம்',
    'High': 'உயர்',
    'Normal': 'சாதாரணம்',
    'Complaint registered': 'புகார் பதிவு செய்யப்பட்டது',
  },
};

String tr(String lang, String key) => _strings[lang]?[key] ?? _strings['en']![key] ?? key;

/// Backend duration such as "3 days"; anything else stays as it is.
String trDuration(String lang, String value) {
  final m = RegExp(r'^(\d+) (day|week)s?$').firstMatch(value);
  if (lang != 'ta' || m == null) return value;
  final one = m[1] == '1';
  final unit = m[2] == 'day' ? (one ? 'நாள்' : 'நாட்கள்') : (one ? 'வாரம்' : 'வாரங்கள்');
  return '${m[1]} $unit';
}

/// History lines written by the backend; typed remarks stay as they are.
String trRemark(String lang, String value) {
  if (lang != 'ta') return value;
  if (value == 'Complaint registered') return tr(lang, value);
  const assigned = 'Assigned to ';
  if (value.startsWith(assigned)) return '${value.substring(assigned.length)} நியமிக்கப்பட்டார்';
  return value;
}

extension Tr on BuildContext {
  /// Translate using the selected response language (rebuilds on change).
  String t(String key) => tr(watch<AppState>().responseLanguage, key);
}
