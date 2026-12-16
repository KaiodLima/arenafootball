/// Regras puras do seletor de horário da partida ("HH:mm", 24 h).
class MatchTimePicker {
  MatchTimePicker._();

  /// Minutos da rodinha (de 5 em 5).
  static const List<int> minuteSteps = [0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55];

  /// Horário que a folha abre sem nenhum escolhido.
  static const (int, int) fallback = (16, 0);

  /// "HH:mm" → (hora, minuto); nulo se não der para ler.
  static (int, int)? parse(String time) {
    final parts = time.trim().split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0].trim());
    final minute = int.tryParse(parts[1].trim());
    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return (hour, minute);
  }

  static String format(int hour, int minute) => '${_two(hour)}:${_two(minute)}';

  /// Minuto da rodinha mais perto de [minute] (58 → 0: a hora não muda).
  static int nearestStep(int minute) => ((minute + 2) ~/ 5 * 5) % 60;

  static String _two(int n) => n.toString().padLeft(2, '0');
}
