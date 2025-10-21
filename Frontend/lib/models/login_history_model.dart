class LoginHistoryItem {
  final String id;
  final DateTime loginDate;
  final String? deviceInfo;
  final String? userAgent;
  final bool isCurrentSession;

  LoginHistoryItem({
    required this.id,
    required this.loginDate,
    this.deviceInfo,
    this.userAgent,
    required this.isCurrentSession,
  });

  factory LoginHistoryItem.fromJson(Map<String, dynamic> json) {
    return LoginHistoryItem(
      id: json['id'] as String,
      loginDate: DateTime.parse(json['loginDate'] as String),
      deviceInfo: json['deviceInfo'] as String?,
      userAgent: json['userAgent'] as String?,
      isCurrentSession: json['isCurrentSession'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loginDate': loginDate.toIso8601String(),
      'deviceInfo': deviceInfo,
      'userAgent': userAgent,
      'isCurrentSession': isCurrentSession,
    };
  }
}

class LoginHistoryResponse {
  final bool success;
  final List<LoginHistoryItem> loginHistory;
  final int total;

  LoginHistoryResponse({
    required this.success,
    required this.loginHistory,
    required this.total,
  });

  factory LoginHistoryResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final historyList = data['loginHistory'] as List<dynamic>;

    return LoginHistoryResponse(
      success: json['success'] as bool,
      loginHistory: historyList
          .map((item) => LoginHistoryItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: data['total'] as int,
    );
  }
}
