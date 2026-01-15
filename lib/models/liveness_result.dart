/// Result from OzLiveness verification.
/// Matches the Chrome extension's on_complete callback result.
class LivenessResult {
  final String? id; // livenessId
  final String? state; // "finished" on success
  final Map<String, dynamic>? analyses;
  final String? userId;
  final String? transactionId;
  final bool isSuccess;
  final String? errorMessage;
  final Map<String, dynamic> rawResponse;

  LivenessResult({
    this.id,
    this.state,
    this.analyses,
    this.userId,
    this.transactionId,
    required this.isSuccess,
    this.errorMessage,
    required this.rawResponse,
  });

  /// Check if quality resolution passed
  bool get qualityPassed =>
      analyses?['quality']?['resolution'] == 'success';

  /// Check if liveness status passed
  bool get livenessPassed =>
      analyses?['liveness']?['status'] == 'success';

  /// Check if state is finished (alternative success indicator)
  bool get stateFinished => state == 'finished';

  factory LivenessResult.fromJson(Map<String, dynamic> json) {
    final analyses = json['analyses'] as Map<String, dynamic>?;
    final state = json['state'] as String?;

    // Success check exactly like extension:
    // analyses?.quality?.resolution === 'success' || state === 'finished'
    // Also respect isSuccess from JavaScript if it's explicitly set
    final calculatedSuccess =
        analyses?['quality']?['resolution'] == 'success' ||
        state == 'finished';

    // Use JavaScript's isSuccess value if present, otherwise calculate
    final isSuccess = json['isSuccess'] as bool? ?? calculatedSuccess;

    return LivenessResult(
      id: json['id'] as String? ?? json['livenessId'] as String?,
      state: state,
      analyses: analyses,
      userId: json['userId'] as String?,
      transactionId: json['transactionId'] as String?,
      isSuccess: isSuccess,
      rawResponse: json,
    );
  }

  factory LivenessResult.error(String message) {
    return LivenessResult(
      isSuccess: false,
      errorMessage: message,
      rawResponse: {'error': message},
    );
  }

  @override
  String toString() {
    return 'LivenessResult('
        'id: $id, '
        'state: $state, '
        'isSuccess: $isSuccess, '
        'qualityPassed: $qualityPassed, '
        'livenessPassed: $livenessPassed, '
        'analyses: $analyses, '
        'errorMessage: $errorMessage'
        ')';
  }
}



