import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockApi {
  bool failNextLoad = false;
  bool failNextSave = false;

  final List<Map<String, dynamic>> _notices = [];
  bool _initialized = false;
  Future<void> _initialize() async {
    if (_initialized) {
      return;
    }

    final jsonString = await rootBundle.loadString('assets/data/notices.json');

    final data = jsonDecode(jsonString);
    final prefs = await SharedPreferences.getInstance();

    for (final item in data['notices']) {
      final notice = Map<String, dynamic>.from(item);

      notice['is_read'] = prefs.getBool(notice['id']) ?? notice['is_read'];

      _notices.add(notice);
    }

    _initialized = true;
  }

  Future<Map<String, dynamic>> getNotices({bool unreadOnly = false}) async {
    await Future.delayed(const Duration(seconds: 5));

    if (failNextLoad) {
      failNextLoad = false;

      throw DioException(
        requestOptions: RequestOptions(path: '/notices'),
        message: 'Load failed',
      );
    }

    await _initialize();

    final List<Map<String, dynamic>> result = [];

    for (final notice in _notices) {
      if (!unreadOnly || notice['is_read'] == false) {
        result.add(Map<String, dynamic>.from(notice));
      }
    }

    return {'server_time': DateTime.now().toIso8601String(), 'notices': result};
  }

  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (failNextSave) {
      failNextSave = false;

      throw DioException(
        requestOptions: RequestOptions(path: '/notices/$id/read'),
        message: 'Save failed',
      );
    }

    await _initialize();

    final prefs = await SharedPreferences.getInstance();

    for (final notice in _notices) {
      if (notice['id'] == id) {
        final saved = await prefs.setBool(id, true);

        if (!saved) {
          throw Exception('Save failed');
        }

        notice['is_read'] = true;
        break;
      }
    }
  }

  Future<void> markAllAsRead() async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (failNextSave) {
      failNextSave = false;

      throw DioException(
        requestOptions: RequestOptions(path: '/notices/read-all'),
        message: 'Save failed',
      );
    }

    await _initialize();

    final prefs = await SharedPreferences.getInstance();

    for (final notice in _notices) {
      if (notice['is_read'] == false) {
        final saved = await prefs.setBool(notice['id'], true);

        if (!saved) {
          throw Exception('Save failed');
        }

        notice['is_read'] = true;
      }
    }
  }
}
