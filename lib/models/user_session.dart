/// User session model for storing verification state.
/// Mirrors the Chrome extension's 'obec' storage object.
class UserSession {
  final String applicationId;
  final String? cem;
  final String? srn;
  final String? name;
  final String? userId;
  final String? transactionId;
  final String? ip;
  final String? userAgent;
  final DateTime createdAt;

  /// Proxy configuration from server (host:port:username:password format)
  final Map<String, dynamic>? proxy;

  /// Whether the selfie was already submitted (expired from API).
  final bool isExpired;

  /// Whether verification passed successfully.
  bool isVerified;

  UserSession({
    required this.applicationId,
    this.cem,
    this.srn,
    this.name,
    this.userId,
    this.transactionId,
    this.ip,
    this.userAgent,
    this.proxy,
    this.isExpired = false,
    this.isVerified = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Whether customer data exists.
  bool get customerExists => srn != null && srn!.isNotEmpty;

  /// Whether verification can proceed (customer exists, not expired, not verified).
  bool get canVerify => customerExists && !isExpired && !isVerified;

  /// Whether proxy is configured
  bool get hasProxy => proxyHost != null && proxyPort != null;

  /// Proxy host from config
  String? get proxyHost => proxy?['host'] as String?;

  /// Proxy port from config
  String? get proxyPort => proxy?['port']?.toString();

  /// Proxy username for authentication
  String? get proxyUsername => proxy?['username'] as String?;

  /// Proxy password for authentication
  String? get proxyPassword => proxy?['password'] as String?;

  factory UserSession.fromJson(Map<String, dynamic> json) {
    // Parse proxy if it's a string in the format host:port:username:password
    Map<String, dynamic>? parsedProxy;
    if (json['proxy'] is String) {
      final parts = (json['proxy'] as String).split(':');
      if (parts.length >= 2) {
        parsedProxy = {
          'host': parts[0],
          'port': parts[1],
          if (parts.length > 2) 'username': parts[2],
          if (parts.length > 3) 'password': parts[3],
        };
      }
    } else if (json['proxy'] is Map) {
      parsedProxy = Map<String, dynamic>.from(json['proxy']);
    }

    return UserSession(
      applicationId: json['applicationId'] as String,
      cem: json['cem'] as String?,
      srn: json['srn'] as String?,
      name: json['name'] as String?,
      userId: json['userId'] as String?,
      transactionId: json['transactionId'] as String?,
      ip: json['ip'] as String?,
      userAgent: json['userAgent'] as String?,
      proxy: parsedProxy,
      isExpired: json['isExpired'] ?? json['expired'] ?? false,
      isVerified: json['isVerified'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'applicationId': applicationId,
    'cem': cem,
    'srn': srn,
    'name': name,
    'userId': userId,
    'transactionId': transactionId,
    'ip': ip,
    'userAgent': userAgent,
    'proxy': proxy,
    'isExpired': isExpired,
    'isVerified': isVerified,
    'createdAt': createdAt.toIso8601String(),
  };

  UserSession copyWith({
    String? applicationId,
    String? cem,
    String? srn,
    String? name,
    String? userId,
    String? transactionId,
    String? ip,
    String? userAgent,
    Map<String, dynamic>? proxy,
    bool? isExpired,
    bool? isVerified,
  }) {
    return UserSession(
      applicationId: applicationId ?? this.applicationId,
      cem: cem ?? this.cem,
      srn: srn ?? this.srn,
      name: name ?? this.name,
      userId: userId ?? this.userId,
      transactionId: transactionId ?? this.transactionId,
      ip: ip ?? this.ip,
      userAgent: userAgent ?? this.userAgent,
      proxy: proxy ?? this.proxy,
      isExpired: isExpired ?? this.isExpired,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt,
    );
  }
}
