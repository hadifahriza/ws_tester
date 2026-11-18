import 'package:equatable/equatable.dart';

enum LogDirection { sent, received, system }

class LogEntry extends Equatable {
  LogEntry(this.direction, this.text, {DateTime? time}) : time = time ?? DateTime.now();

  final LogDirection direction;
  final String text;
  final DateTime time;

  @override
  List<Object?> get props => [direction, text, time];
}
