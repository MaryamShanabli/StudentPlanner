class ClassModel {
  String id;
  String title = '';
  int day = 0;
  String startTime = '';
  String endTime = '';
  String location = '';
  int colorIndex = 0;

  ClassModel(
      this.id,
      this.title,
      this.day,
      this.startTime,
      this.endTime,
      this.location,
      this.colorIndex,
      );

  ClassModel.fromMap(String id, Map<String, dynamic> data)
      : id = id {
    title = data['title'] ?? '';
    day = data['day'] ?? 0;
    startTime = data['startTime'] ?? '';
    endTime = data['endTime'] ?? '';
    location = data['location'] ?? '';
    colorIndex = data['colorIndex'] ?? 0;
  }
}
