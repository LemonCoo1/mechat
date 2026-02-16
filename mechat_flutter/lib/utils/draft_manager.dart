import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 草稿管理器
///
/// 使用SharedPreferences在本地存储会话草稿
///
/// <h3>主要功能：</h3>
/// <ul>
///   <li>保存会话草稿</li>
///   <li>读取会话草稿</li>
///   <li>删除会话草稿</li>
///   <li>获取所有草稿</li>
/// </ul>
///
/// <h3>使用场景：</h3>
/// <ul>
///   <li>用户在输入框输入内容但未发送</li>
///   <li>用户离开会话页面时保存草稿</li>
///   <li>用户返回会话页面时恢复草稿</li>
///   <li>消息发送成功后删除草稿</li>
/// </ul>
///
/// @author MeChat Team
/// @since 2026-02-13
class DraftManager {
  static const String _keyPrefix = 'draft_';

  /// SharedPreferences实例
  static SharedPreferences? _prefs;

  /// 初始化草稿管理器
  ///
  /// 必须在使用前调用此方法
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// 确保SharedPreferences已初始化
  static SharedPreferences get _preferences {
    if (_prefs == null) {
      throw StateError('DraftManager未初始化，请先调用DraftManager.init()');
    }
    return _prefs!;
  }

  /// 保存草稿
  ///
  /// [conversationId] 会话ID
  /// [content] 草稿内容
  /// [cursorPosition] 光标位置（可选）
  ///
  /// 返回是否保存成功
  static Future<bool> saveDraft(
    String conversationId, {
    required String content,
    int? cursorPosition,
  }) async {
    if (content.isEmpty) {
      // 如果内容为空，删除草稿
      return await deleteDraft(conversationId);
    }

    final key = '$_keyPrefix$conversationId';
    final draftData = {
      'content': content,
      'cursorPosition': cursorPosition ?? 0,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    final jsonString = jsonEncode(draftData);
    final success = await _preferences.setString(key, jsonString);

    if (success) {
      print('✓ 草稿保存成功: conversationId=$conversationId');
    } else {
      print('✗ 草稿保存失败: conversationId=$conversationId');
    }

    return success;
  }

  /// 获取草稿
  ///
  /// [conversationId] 会话ID
  ///
  /// 返回草稿数据，如果不存在则返回null
  static Future<Map<String, dynamic>?> getDraft(String conversationId) async {
    final key = '$_keyPrefix$conversationId';
    final jsonString = _preferences.getString(key);

    if (jsonString == null || jsonString.isEmpty) {
      return null;
    }

    try {
      final draftData = jsonDecode(jsonString) as Map<String, dynamic>;
      print('✓ 草稿读取成功: conversationId=$conversationId');
      return draftData;
    } catch (e) {
      print('✗ 草稿解析失败: conversationId=$conversationId, error=$e');
      return null;
    }
  }

  /// 获取草稿内容
  ///
  /// [conversationId] 会话ID
  ///
  /// 返回草稿内容字符串，如果不存在则返回空字符串
  static Future<String> getDraftContent(String conversationId) async {
    final draft = await getDraft(conversationId);
    return draft?['content'] as String? ?? '';
  }

  /// 删除草稿
  ///
  /// [conversationId] 会话ID
  ///
  /// 返回是否删除成功
  static Future<bool> deleteDraft(String conversationId) async {
    final key = '$_keyPrefix$conversationId';
    final success = await _preferences.remove(key);

    if (success) {
      print('✓ 草稿删除成功: conversationId=$conversationId');
    } else {
      print('✗ 草稿删除失败: conversationId=$conversationId');
    }

    return success;
  }

  /// 判断是否存在草稿
  ///
  /// [conversationId] 会话ID
  ///
  /// 返回是否存在草稿
  static bool hasDraft(String conversationId) {
    final key = '$_keyPrefix$conversationId';
    return _preferences.containsKey(key);
  }

  /// 获取所有草稿
  ///
  /// 返回所有草稿的Map，key为conversationId，value为草稿数据
  static Map<String, Map<String, dynamic>> getAllDrafts() {
    final drafts = <String, Map<String, dynamic>>{};

    final keys = _preferences.getKeys();
    final draftKeys = keys.where((key) => key.startsWith(_keyPrefix));

    for (final key in draftKeys) {
      final conversationId = key.substring(_keyPrefix.length);
      final jsonString = _preferences.getString(key);

      if (jsonString != null && jsonString.isNotEmpty) {
        try {
          final draftData = jsonDecode(jsonString) as Map<String, dynamic>;
          drafts[conversationId] = draftData;
        } catch (e) {
          print('✗ 草稿解析失败: key=$key, error=$e');
        }
      }
    }

    print('✓ 获取所有草稿: ${drafts.length} 个');
    return drafts;
  }

  /// 清除所有草稿
  ///
  /// 返回是否清除成功
  static Future<bool> clearAllDrafts() async {
    final keys = _preferences.getKeys();
    final draftKeys = keys.where((key) => key.startsWith(_keyPrefix));

    for (final key in draftKeys) {
      await _preferences.remove(key);
    }

    print('✓ 清除所有草稿: ${draftKeys.length} 个');
    return true;
  }

  /// 获取草稿数量
  ///
  /// 返回草稿总数
  static int getDraftCount() {
    final keys = _preferences.getKeys();
    final draftKeys = keys.where((key) => key.startsWith(_keyPrefix));
    return draftKeys.length;
  }

  /// 获取草稿更新时间
  ///
  /// [conversationId] 会话ID
  ///
  /// 返回草稿最后更新时间，如果不存在则返回null
  static DateTime? getDraftUpdateTime(String conversationId) {
    final draft = _preferences.getString('$_keyPrefix$conversationId');

    if (draft == null || draft.isEmpty) {
      return null;
    }

    try {
      final draftData = jsonDecode(draft) as Map<String, dynamic>;
      final updatedAt = draftData['updatedAt'] as String?;

      if (updatedAt != null) {
        return DateTime.parse(updatedAt);
      }
    } catch (e) {
      print('✗ 草稿时间解析失败: conversationId=$conversationId, error=$e');
    }

    return null;
  }
}

/// 草稿数据模型
///
/// 用于表示一个草稿的完整信息
class DraftData {
  /// 草稿内容
  final String content;

  /// 光标位置
  final int cursorPosition;

  /// 最后更新时间
  final DateTime updatedAt;

  DraftData({
    required this.content,
    required this.cursorPosition,
    required this.updatedAt,
  });

  /// 从Map创建
  factory DraftData.fromMap(Map<String, dynamic> map) {
    return DraftData(
      content: map['content'] as String? ?? '',
      cursorPosition: map['cursorPosition'] as int? ?? 0,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'cursorPosition': cursorPosition,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'DraftData(content: $content, cursorPosition: $cursorPosition, updatedAt: $updatedAt)';
  }
}
