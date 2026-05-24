class UserModel {
  String id;
  String name = '';
  String email = '';

  UserModel(this.id, this.name, this.email);

  UserModel.fromMap(this.id, Map<String, dynamic> data) {
    name = data['name'];
    email = data['email'];
  }

  String getInitials() {
    List<String> names = name.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty && names[0].isNotEmpty) {
      return names[0].substring(0, names[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }
}
