/// Modelo de datos para un programa de radio
class Program {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String? image;
  final String host;
  final List<String> days; // Días de la semana
  final String startTime; // HH:mm format
  final String endTime; // HH:mm format
  final List<String> tags; // géneros musicales, tipo de programa, etc.
  final bool isActive;

  Program({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    this.image,
    required this.host,
    required this.days,
    required this.startTime,
    required this.endTime,
    required this.tags,
    required this.isActive,
  });

  /// Crea una instancia de Program desde un JSON
  factory Program.fromJson(Map<String, dynamic> json) {
    return Program(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sin título',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      image: json['image'],
      host: json['host'] ?? 'Sin presentador',
      days: json['days'] != null ? List<String>.from(json['days']) : [],
      startTime: json['start_time'] ?? '00:00',
      endTime: json['end_time'] ?? '00:00',
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      isActive: json['is_active'] ?? true,
    );
  }

  /// Convierte una instancia de Program a JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'image': image,
      'host': host,
      'days': days,
      'start_time': startTime,
      'end_time': endTime,
      'tags': tags,
      'is_active': isActive,
    };
  }

  /// Obtiene los días formateados para mostrar
  String get daysFormatted {
    if (days.isEmpty) return 'Sin programación';
    if (days.length == 7) return 'Todos los días';
    if (days.length == 5 &&
        days.contains('Lunes') &&
        days.contains('Martes') &&
        days.contains('Miércoles') &&
        days.contains('Jueves') &&
        days.contains('Viernes')) {
      return 'Lunes a Viernes';
    }
    if (days.length == 2 && days.contains('Sábado') && days.contains('Domingo')) {
      return 'Fines de semana';
    }
    return days.join(', ');
  }

  /// Obtiene el horario formateado
  String get timeFormatted {
    return '$startTime - $endTime';
  }

  /// Verifica si el programa está al aire en este momento
  bool get isLiveNow {
    if (!isActive) return false;

    final now = DateTime.now();
    final currentDay = _getDayOfWeek(now.weekday);

    if (!days.contains(currentDay)) return false;

    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return currentTime.compareTo(startTime) >= 0 && currentTime.compareTo(endTime) <= 0;
  }

  String _getDayOfWeek(int weekday) {
    const daysMap = {
      1: 'Lunes',
      2: 'Martes',
      3: 'Miércoles',
      4: 'Jueves',
      5: 'Viernes',
      6: 'Sábado',
      7: 'Domingo',
    };
    return daysMap[weekday] ?? '';
  }

  @override
  String toString() {
    return 'Program(id: $id, title: $title, host: $host, days: ${days.join(", ")}, time: $startTime-$endTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Program && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
