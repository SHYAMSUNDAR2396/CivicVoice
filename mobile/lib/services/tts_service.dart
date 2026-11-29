import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/complaint.dart';
import '../utils/strings.dart';

/// A piece of text and the voice that should read it.
typedef SpeechPart = (String voice, String text);

/// The "resolved, please confirm" notification in the complaint's language.
/// Remarks are typed in English by the official and are not translated, so in
/// a Tamil message they are a separate part, read by the English voice.
List<SpeechPart> resolvedMessage(Complaint c) {
  final lang = c.preferredLanguage == 'ta' ? 'ta' : 'en';
  final voice = '$lang-IN';
  var remarks = c.resolutionRemarks?.trim() ?? '';
  if (remarks.isNotEmpty && !RegExp(r'[.!?]$').hasMatch(remarks)) remarks += '.';
  final tamilRemarks = RegExp(r'[஀-௿]').hasMatch(remarks);
  return [
    (voice, tr(lang, 'msg_resolved').replaceFirst('{}', c.complaintNumber)),
    if (remarks.isNotEmpty) ...[
      (voice, tr(lang, 'msg_remarks')),
      (tamilRemarks ? 'ta-IN' : 'en-IN', remarks),
    ],
    (voice, tr(lang, 'msg_confirm')),
  ];
}

/// Never throws. Uses the plugin's handlers rather than awaitSpeakCompletion,
/// whose Android future never completes when the engine reports an error.
class TtsService {
  TtsService() {
    _tts.setCompletionHandler(() => _finish(true));
    _tts.setCancelHandler(() => _finish(true));
    _tts.setErrorHandler((_) => _finish(false));
  }

  static const _limit = Duration(seconds: 8); // a missing engine may never answer
  final _tts = FlutterTts();
  Completer<bool>? _utterance;
  int _run = 0; // bumped by stop() and by each speak()

  void _finish(bool ok) {
    if (_utterance?.isCompleted == false) _utterance!.complete(ok);
  }

  Future<bool> _has(String voice) async => await _tts.isLanguageAvailable(voice).timeout(_limit) == true;

  /// Speaks [parts] in order, the first part's voice being the required one.
  /// Completes when done or stopped; false if the voice is unavailable or fails.
  Future<bool> speak(List<SpeechPart> parts) async {
    final run = ++_run;
    final main = parts.first.$1;
    try {
      if (!await _has(main)) return false;
      for (final (voice, text) in parts) {
        final usable = voice == main || await _has(voice) ? voice : main;
        if (run != _run) break;
        await _tts.setLanguage(usable).timeout(_limit);
        if (run != _run) break;
        final utterance = _utterance = Completer<bool>();
        // Hyphens in the complaint number would be read out.
        if (await _tts.speak(text.replaceAll('-', ' ')).timeout(_limit) != 1) return false;
        if (!await utterance.future) return false;
      }
      return true;
    } catch (e) {
      debugPrint('TTS: $e');
      return false;
    }
  }

  Future<void> stop() async {
    _run++;
    _finish(true);
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS: $e');
    }
  }
}
