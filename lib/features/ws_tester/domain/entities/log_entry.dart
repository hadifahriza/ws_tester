enum LogDirection { sent, received, system }

class LogEntry {
  LogEntry(this.direction, this.text, {DateTime? time}) : time = time ?? DateTime.now();

  final LogDirection direction;
  final String text;
  final DateTime time;
}
