class AppConfig {
  const AppConfig({
    required this.roboflowApiKey,
    required this.roboflowModel,
    required this.roboflowVersion,
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      roboflowApiKey: String.fromEnvironment(
        'ROBOFLOW_API_KEY',
        defaultValue: '9r3Zc2Z9W1izk96PzslT',
      ),
      roboflowModel: String.fromEnvironment(
        'ROBOFLOW_MODEL',
        defaultValue: 'detector-de-enferemedades',
      ),
      roboflowVersion: String.fromEnvironment(
        'ROBOFLOW_VERSION',
        defaultValue: '2',
      ),
    );
  }

  final String roboflowApiKey;
  final String roboflowModel;
  final String roboflowVersion;

  bool get canUseRoboflow => roboflowApiKey.trim().isNotEmpty;

  Uri get roboflowUri => Uri.https(
        'serverless.roboflow.com',
        '/$roboflowModel/$roboflowVersion',
        {'api_key': roboflowApiKey},
      );
}
