String? tryParseAppVersion(String? value) {
  final version = value?.trim();
  if (version == null ||
      version.isEmpty ||
      version.contains(RegExp(r'[\r\n]'))) {
    return null;
  }
  return version;
}
