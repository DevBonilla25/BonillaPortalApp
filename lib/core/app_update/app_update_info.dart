class AppUpdateInfo {
  const AppUpdateInfo({
    required this.updateRequired,
    required this.currentBuildNumber,
    required this.minimumBuildNumber,
    required this.title,
    required this.message,
    required this.downloadUrl,
  });

  final bool updateRequired;
  final int currentBuildNumber;
  final int minimumBuildNumber;
  final String title;
  final String message;
  final String downloadUrl;
}
