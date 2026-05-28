import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/event.dart';

class EventsRepository {
  const EventsRepository(this._client);

  final ApiClient _client;

  Future<List<Event>> listEvents() async {
    try {
      final json = await _client.get('/events');
      final events = _parse(json);
      _saveCache(json);
      return events;
    } on ApiException catch (e) {
      if (!e.isRetryable) rethrow;
      return _loadCache();
    }
  }

  List<Event> _parse(Map<String, dynamic> json) {
    final eventsJson = json['events'];
    if (eventsJson is! List) {
      throw const FormatException('Expected events list response');
    }
    return eventsJson
        .map((e) => Event.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> _saveCache(Map<String, dynamic> json) async {
    if (kIsWeb) return;
    try {
      final file = await _cacheFile();
      await file.writeAsString(jsonEncode(json));
    } catch (_) {}
  }

  Future<List<Event>> _loadCache() async {
    if (kIsWeb) return const [];
    try {
      final file = await _cacheFile();
      if (!await file.exists()) return const [];
      final raw = await file.readAsString();
      return _parse(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const [];
    }
  }

  Future<File> _cacheFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/events_cache.json');
  }
}
