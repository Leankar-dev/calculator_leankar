enum LogLevel {
  debug(priority: 0, label: 'DEBUG', developerLevel: 500),
  info(priority: 1, label: 'INFO', developerLevel: 800),
  warning(priority: 2, label: 'WARN', developerLevel: 900),
  error(priority: 3, label: 'ERROR', developerLevel: 1000);

  const LogLevel({
    required this.priority,
    required this.label,
    required this.developerLevel,
  });

  final int priority;
  final String label;
  final int developerLevel;
}
