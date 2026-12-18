class AppSettings {
  const AppSettings({
    this.dark = false,
    this.localeTag,
    this.signedIn = false,
    this.displayName = '',
    this.email = '',
  });
  final bool dark, signedIn;
  final String? localeTag;
  final String displayName, email;
  Map<String, dynamic> toJson() => {
    'schemaVersion': 1,
    'dark': dark,
    'localeTag': localeTag,
    'signedIn': signedIn,
    'displayName': displayName,
    'email': email,
  };
  factory AppSettings.fromJson(Map<String, dynamic> j) {
    if (j['schemaVersion'] != 1) return const AppSettings();
    return AppSettings(
      dark: j['dark'] as bool,
      localeTag: j['localeTag'] as String?,
      signedIn: j['signedIn'] as bool,
      displayName: j['displayName'] as String,
      email: j['email'] as String,
    );
  }
}
