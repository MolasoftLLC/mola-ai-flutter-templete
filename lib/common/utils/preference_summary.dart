import 'package:flutter/widgets.dart' show StringCharacters;

/// For generated diagnosis prose only. Never truncate a user's edited notes.
String limitGeneratedPreference(String value) {
  final text = value.trim();
  if (text.characters.length <= 200) return text;
  final prefix = text.characters.take(199).toString();
  final sentences = RegExp(r'[.!?。！？](?:\s|$)').allMatches(prefix).toList();
  if (sentences.isNotEmpty && sentences.last.start >= 80) {
    return prefix.substring(0, sentences.last.start + 1).trim();
  }
  final space = prefix.lastIndexOf(' ');
  final end = space >= 80 ? prefix.substring(0, space) : prefix;
  return '${end.trim().replaceFirst(RegExp(r'[,;:\-–—]+$'), '').trim()}…';
}
