class ConsolePlatform {
  const ConsolePlatform({required this.consoleId, required this.name});
  final int consoleId;
  final String name;
  factory ConsolePlatform.fromJson(Map<String, dynamic> json) {
    if (json['consoleId'] is! int || json['name'] is! String) {
      throw const FormatException('Plataforma inválida.');
    }
    return ConsolePlatform(
      consoleId: json['consoleId'] as int,
      name: json['name'] as String,
    );
  }
}
