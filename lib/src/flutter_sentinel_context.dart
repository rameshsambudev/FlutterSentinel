/// Global context attached to all events (user info, device, screen, etc.)
class FlutterSentinelContext {
  String? userId;
  String? userName;
  String? email;
  String? screen;
  String? appVersion;
  Map<String, dynamic> extra = {};

  FlutterSentinelContext({
    this.userId,
    this.userName,
    this.email,
    this.screen,
    this.appVersion,
  });

  void setUser({String? id, String? name, String? email}) {
    userId = id;
    userName = name;
    this.email = email;
  }

  void setScreen(String screenName) {
    screen = screenName;
  }

  void setExtra(String key, dynamic value) {
    extra[key] = value;
  }

  void clearUser() {
    userId = null;
    userName = null;
    email = null;
  }

  Map<String, dynamic> toMap() => {
    if (userId != null) 'userId': userId,
    if (userName != null) 'userName': userName,
    if (email != null) 'email': email,
    if (screen != null) 'screen': screen,
    if (appVersion != null) 'appVersion': appVersion,
    if (extra.isNotEmpty) 'extra': extra,
  };
}
