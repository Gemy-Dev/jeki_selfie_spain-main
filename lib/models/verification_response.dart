/// Response model from the verification API.
/// Matches the Chrome extension's response handling.
class VerificationResponse {
  final String? srn;
  final String? name;
  final String? userId;
  final String? transactionId;
  final String? ip;
  final String? userAgent;
  final Map<String, dynamic>? proxy;

  /// Whether the selfie verification was already completed (from API 'expired' field).
  /// In the extension, this is used to disable the "Verify Selfie" button.
  final bool isExpired;

  /// Whether verification passed successfully (after calling verify endpoint).
  final bool isVerified;

  final bool isDuplicate;
  final String? errorMessage;

  /// Success message from server (e.g., "Liveness verified")
  final String? successMessage;

  /// Analyses results from OzLiveness
  final Map<String, dynamic>? analyses;

  /// State from OzLiveness
  final String? state;

  VerificationResponse({
    this.srn,
    this.name,
    this.userId,
    this.transactionId,
    this.ip,
    this.userAgent,
    this.proxy,
    this.isExpired = false,
    this.isVerified = false,
    this.isDuplicate = false,
    this.errorMessage,
    this.successMessage,
    this.analyses,
    this.state,
  });

  /// Whether customer data was found (srn exists).
  bool get customerExists => srn != null && srn!.isNotEmpty;

  factory VerificationResponse.fromJson(Map<String, dynamic> json) {
    // Parse proxy if it's a string in the format host:port:username:password
    Map<String, dynamic>? parsedProxy;
    if (json['proxy'] is String) {
      final parts = (json['proxy'] as String).split(':');
      if (parts.length >= 4) {
        parsedProxy = {
          'host': parts[0],
          'port': parts[1],
          'username': parts[2],
          'password': parts[3],
        };
      }
    } else if (json['proxy'] is Map) {
      parsedProxy = Map<String, dynamic>.from(json['proxy']);
    }

    // Check if verification was successful
    // Server returns {"message": "Liveness verified"} on success
    final message = json['message'] as String?;
    final isVerifiedFromMessage =
        message?.toLowerCase().contains('verified') == true ||
        message?.toLowerCase().contains('success') == true;

    // Also check explicit isVerified field if present
    final isVerifiedExplicit =
        json['isVerified'] == true ||
        json['verified'] == true ||
        json['success'] == true;

    return VerificationResponse(
      srn: json['srn'] as String?,
      name: json['name'] as String?,
      userId: json['userId'] as String?,
      transactionId: json['transactionId'] as String?,
      ip: (json['ip'] as String?)?.replaceAll('?', '').trim(),
      userAgent: json['userAgent'] as String?,
      proxy: parsedProxy,
      // 'expired' from API means selfie was already done
      isExpired: json['expired'] == true,
      // Check if verified from message or explicit field
      isVerified: isVerifiedFromMessage || isVerifiedExplicit,
      isDuplicate: json['duplicate'] == true,
      // Only set errorMessage if it's NOT a success message
      errorMessage: isVerifiedFromMessage
          ? null
          : (json['error'] as String? ?? message),
      // Set success message if verified
      successMessage: isVerifiedFromMessage ? message : null,
      analyses: json['analyses'] is Map
          ? Map<String, dynamic>.from(json['analyses'])
          : null,
      state: json['state'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'srn': srn,
    'name': name,
    'userId': userId,
    'transactionId': transactionId,
    'ip': ip,
    'userAgent': userAgent,
    'proxy': proxy,
    'expired': isExpired,
    'isVerified': isVerified,
    'isDuplicate': isDuplicate,
    'error': errorMessage,
    'message': successMessage,
    'analyses': analyses,
    'state': state,
  };

  VerificationResponse copyWith({
    String? srn,
    String? name,
    String? userId,
    String? transactionId,
    String? ip,
    String? userAgent,
    Map<String, dynamic>? proxy,
    bool? isExpired,
    bool? isVerified,
    bool? isDuplicate,
    String? errorMessage,
    String? successMessage,
    Map<String, dynamic>? analyses,
    String? state,
  }) {
    return VerificationResponse(
      srn: srn ?? this.srn,
      name: name ?? this.name,
      userId: userId ?? this.userId,
      transactionId: transactionId ?? this.transactionId,
      ip: ip ?? this.ip,
      userAgent: userAgent ?? this.userAgent,
      proxy: proxy ?? this.proxy,
      isExpired: isExpired ?? this.isExpired,
      isVerified: isVerified ?? this.isVerified,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      analyses: analyses ?? this.analyses,
      state: state ?? this.state,
    );
  }

  @override
  String toString() {
    return 'VerificationResponse('
        'srn: $srn, '
        'name: $name, '
        'userId: $userId, '
        'transactionId: $transactionId, '
        'isExpired: $isExpired, '
        'isVerified: $isVerified, '
        'isDuplicate: $isDuplicate, '
        'errorMessage: $errorMessage, '
        'successMessage: $successMessage, '
        'state: $state, '
        'analyses: $analyses'
        ')';
  }
}
