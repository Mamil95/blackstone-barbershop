class DayScheduleModel {
  final String dayName;
  final String dateNumber;
  final String month;
  final DateTime dateTime;
  final bool isToday;

  DayScheduleModel({
    required this.dayName,
    required this.dateNumber,
    required this.month,
    required this.dateTime,
    this.isToday = false,
  });
}

class TimeSlotModel {
  final int id;
  final String time;
  final bool isAvailable;

  TimeSlotModel({
    required this.id,
    required this.time,
    required this.isAvailable,
  });
}
