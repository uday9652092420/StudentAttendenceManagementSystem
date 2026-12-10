class LoginModel {
  final String username;
  final String password;
  final String? roleId;
  final bool chooseRole;

  LoginModel({
    required this.username,
    required this.password,
    this.roleId,
    this.chooseRole = true,
  });

  Map<String, dynamic> toJson() {
    return {
      "username": username,
      "password": password,
      "chooseRole": chooseRole,
      if (roleId != null) "roleId": roleId,
    };
  }

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      username: json["username"] ?? "",
      password: json["password"] ?? "",
      roleId: json["roleId"]?.toString(),
      chooseRole: json["chooseRole"] == true,
    );
  }
}
