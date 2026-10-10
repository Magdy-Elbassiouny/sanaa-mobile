import 'dart:convert';

enum ChatActionType {
  none,
  viewOrders,
  viewManufacturing,
  viewInventory,
  viewCosting,
  viewQc;

  static ChatActionType fromString(String? val) {
    if (val == null) return ChatActionType.none;
    return ChatActionType.values.firstWhere(
      (a) => a.name.toLowerCase() == val.toLowerCase(),
      orElse: () => ChatActionType.none,
    );
  }
}

class ChatActionMetadata {
  final ChatActionType actionType;
  final String? actionLabelAr;
  final String? actionLabelEn;
  final Map<String, String>? statHighlights;
  final List<String>? relevantIds;

  const ChatActionMetadata({
    this.actionType = ChatActionType.none,
    this.actionLabelAr,
    this.actionLabelEn,
    this.statHighlights,
    this.relevantIds,
  });

  String? localizedActionLabel(bool isArabic) =>
      isArabic ? actionLabelAr : actionLabelEn;

  Map<String, dynamic> toMap() {
    return {
      'actionType': actionType.name,
      'actionLabelAr': actionLabelAr,
      'actionLabelEn': actionLabelEn,
      'statHighlights': statHighlights,
      'relevantIds': relevantIds,
    };
  }

  factory ChatActionMetadata.fromMap(Map<String, dynamic> map) {
    return ChatActionMetadata(
      actionType: ChatActionType.fromString(map['actionType'] as String?),
      actionLabelAr: map['actionLabelAr'] as String?,
      actionLabelEn: map['actionLabelEn'] as String?,
      statHighlights: (map['statHighlights'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
      relevantIds: (map['relevantIds'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ChatActionMetadata.fromJson(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is Map<String, dynamic>) {
        return ChatActionMetadata.fromMap(decoded);
      }
    } catch (_) {}
    return const ChatActionMetadata();
  }
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final ChatActionMetadata? metadata;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'is_user': isUser ? 1 : 0,
      'timestamp': timestamp.toIso8601String(),
      'metadata_json': metadata?.toJson(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final metaStr = map['metadata_json'] as String?;
    return ChatMessage(
      id: map['id'] as String,
      text: map['text'] as String,
      isUser: (map['is_user'] as int) == 1,
      timestamp:
          DateTime.tryParse(map['timestamp'] as String) ?? DateTime.now(),
      metadata: metaStr != null ? ChatActionMetadata.fromJson(metaStr) : null,
    );
  }
}
