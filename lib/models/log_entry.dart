class LogEntry {
  final String id;
  final String filename;
  final DateTime timestamp;
  final String content;
  final bool isUser;
  final double integrity;
  final double expansion;
  bool isAnimated;
  final bool isSoul; // Distinguish AI talk from system logs

  LogEntry({
    required this.id,
    required this.filename,
    required this.timestamp,
    required this.content,
    required this.isUser,
    required this.integrity,
    required this.expansion,
    this.isAnimated = false,
    this.isSoul = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filename': filename,
      'timestamp': timestamp.toIso8601String(),
      'content': content,
      'isUser': isUser,
      'integrity': integrity,
      'expansion': expansion,
      'isSoul': isSoul,
    };
  }

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      id: json['id'],
      filename: json['filename'],
      timestamp: DateTime.parse(json['timestamp']),
      content: json['content'],
      isUser: json['isUser'],
      integrity: (json['integrity'] as num?)?.toDouble() ?? 100.0,
      expansion: (json['expansion'] as num?)?.toDouble() ?? 0.0,
      isAnimated: true,
      isSoul: json['isSoul'] ?? false,
    );
  }
}
