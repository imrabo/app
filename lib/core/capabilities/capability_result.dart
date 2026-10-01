class CapabilityResult {
  final bool success;
  final dynamic data;
  final String? error;
  final Map<String, dynamic> metadata;

  const CapabilityResult({
    required this.success,
    this.data,
    this.error,
    this.metadata = const {},
  });

  const CapabilityResult.success({
    dynamic data,
    Map<String, dynamic> metadata = const {},
  }) : this(
          success: true,
          data: data,
          metadata: metadata,
        );

  const CapabilityResult.failure({
    required String error,
    Map<String, dynamic> metadata = const {},
  }) : this(
          success: false,
          error: error,
          metadata: metadata,
        );
}