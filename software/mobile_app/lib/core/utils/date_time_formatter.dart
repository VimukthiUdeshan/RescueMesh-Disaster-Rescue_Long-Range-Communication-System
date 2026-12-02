class DateTimeFormatter {
  static String format(DateTime dateTime) {
    return dateTime.toString().split('.').first;
  }
}