/// Modelo de datos para un programa de radio
class Program {
  final String id;
  final String name;
  final String description;
  final String host;
  final String? imageUrl;
  final String dayOfWeek; // Lunes, Martes, etc.
  final String startTime; // HH:mm format
  final String endTime; // HH:mm format
  final List<String>? tags; // géneros musicales, tipo de programa, etc.

  Program({
    required this.id,
    required this.name,
    required this.description,
    required this.host,
    this.imageUrl,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.tags,
  });

  /// Crea una instancia de Program desde un JSON
  factory Program.fromJson(Map<String, dynamic> json) {
    return Program(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Unknown Program',
      description: json['description'] ?? '',
      host: json['host'] ?? 'Unknown Host',
      imageUrl: json['image_url'] ?? json['imageUrl'],
      dayOfWeek: json['day_of_week'] ?? json['dayOfWeek'] ?? '',
      startTime: json['start_time'] ?? json['startTime'] ?? '00:00',
      endTime: json['end_time'] ?? json['endTime'] ?? '00:00',
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
    );
  }

  /// Convierte una instancia de Program a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'host': host,
      'image_url': imageUrl,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'tags': tags,
    };
  }

  /// Verifica si el programa está al aire en este momento
  bool get isLiveNow {
    final now = DateTime.now();
    final currentDay = _getDayOfWeek(now.weekday);

    if (currentDay != dayOfWeek) return false;

    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return currentTime.compareTo(startTime) >= 0 && currentTime.compareTo(endTime) <= 0;
  }

  String _getDayOfWeek(int weekday) {
    const days = {
      1: 'Lunes',
      2: 'Martes',
      3: 'Miércoles',
      4: 'Jueves',
      5: 'Viernes',
      6: 'Sábado',
      7: 'Domingo',
    };
    return days[weekday] ?? '';
  }

  @override
  String toString() {
    return 'Program(id: $id, name: $name, host: $host, day: $dayOfWeek, time: $startTime-$endTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Program && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
