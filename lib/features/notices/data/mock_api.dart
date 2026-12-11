import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class MockApi {
  bool failNextLoad = false;
  bool failNextSave = false;

  final Dio _dio = Dio(
    BaseOptions(baseUrl: 'https://notice101.example'),
  );

  final List<Map<String, dynamic>> _notices = [];

  bool _initialized = false;

  MockApi() {
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _handleRequest),
    );
  }

  Future<void> _initialize() async {
    if (_initialized) {
      return;
    }

    final jsonString = await rootBundle.loadString(
      'assets/data/notices.json',
    );

    final data = jsonDecode(jsonString);
    final prefs = await SharedPreferences.getInstance();
    final readIds = prefs.getStringList('read_notice_ids');

    for (final item in data['notices']) {
      final notice = Map<String, dynamic>.from(item);
      final id = notice['id'] as String;

      if (readIds != null) {
        notice['is_read'] = readIds.contains(id);
      } else {
        notice['is_read'] =
            prefs.getBool(id) ?? notice['is_read'];
      }

      _notices.add(notice);
    }

    _initialized = true;
  }

  Future<void> _handleRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    try {
      if (options.method == 'GET') {
        await Future.delayed(const Duration(seconds: 5));

        if (failNextLoad) {
          failNextLoad = false;
          throw Exception('Load failed');
        }
      } else {
        await Future.delayed(
          const Duration(milliseconds: 500),
        );

        if (failNextSave) {
          failNextSave = false;
          throw Exception('Save failed');
        }
      }

      final connection = await Connectivity().checkConnectivity();

      if (connection.contains(ConnectivityResult.none)) {
        throw Exception('No connection');
      }

      await _initialize();

      Map<String, dynamic> response;

      if (options.method == 'GET' &&
          options.path == '/notices') {
        response = _getNoticeData(
          options.queryParameters['filter'] == 'unread',
        );
      } else if (options.method == 'POST' &&
          options.path == '/notices/read-all') {
        response = await _saveReadStatus(markAll: true);
      } else if (options.method == 'POST' &&
          options.path.startsWith('/notices/') &&
          options.path.endsWith('/read')) {
        final id = options.path.split('/')[2];
        response = await _saveReadStatus(id: id);
      } else {
        throw Exception('Invalid request');
      }

      handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: response,
        ),
      );
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          message: error.toString(),
        ),
      );
    }
  }

  Map<String, dynamic> _getNoticeData(bool unreadOnly) {
    final List<Map<String, dynamic>> result = [];

    for (final notice in _notices) {
      if (!unreadOnly || notice['is_read'] == false) {
        result.add(Map<String, dynamic>.from(notice));
      }
    }

    return {
      'server_time': DateTime.now().toIso8601String(),
      'notices': result,
    };
  }

  Future<Map<String, dynamic>> _saveReadStatus({
    String? id,
    bool markAll = false,
  }) async {
    final List<String> readIds = [];
    int updated = 0;

    if (!markAll && !_notices.any((notice) => notice['id'] == id)) {
      throw Exception('Notice not found');
    }

    for (final notice in _notices) {
      final shouldRead = markAll || notice['id'] == id;

      if (notice['is_read'] == true || shouldRead) {
        readIds.add(notice['id'] as String);
      }

      if (shouldRead && notice['is_read'] == false) {
        updated++;
      }
    }

    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setStringList(
      'read_notice_ids',
      readIds,
    );

    if (!saved) {
      throw Exception('Save failed');
    }

    for (final notice in _notices) {
      notice['is_read'] = readIds.contains(notice['id']);
    }

    if (markAll) {
      return {'updated': updated};
    }

    return {
      'id': id,
      'is_read': true,
    };
  }

  Future<Map<String, dynamic>> getNotices({
    bool unreadOnly = false,
  }) async {
    final response = await _dio.get(
      '/notices',
      queryParameters: unreadOnly
          ? {'filter': 'unread'}
          : null,
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<void> markAsRead(String id) async {
    await _dio.post('/notices/$id/read');
  }

  Future<void> markAllAsRead() async {
    await _dio.post('/notices/read-all');
  }
}