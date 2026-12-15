/// Datas em pt-BR para o calendário (sem depender do pacote `intl`).
library;

const _weekdaysShort = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
const _weekdaysLong = [
  'Segunda-feira',
  'Terça-feira',
  'Quarta-feira',
  'Quinta-feira',
  'Sexta-feira',
  'Sábado',
  'Domingo',
];
const _monthsShort = [
  'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
  'jul', 'ago', 'set', 'out', 'nov', 'dez',
];

/// Dia (sem hora) no fuso do aparelho.
DateTime dateOnly(DateTime moment) =>
    DateTime(moment.year, moment.month, moment.day);

/// Segunda-feira da semana de [day] (Q27 provisório: semana começa na
/// segunda).
DateTime weekStart(DateTime day) {
  final d = dateOnly(day);
  return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

/// [day] + [days] dias, sem efeito de horário de verão.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Seg", "Ter", …
String weekdayShort(DateTime day) => _weekdaysShort[day.weekday - 1];

/// "Segunda-feira", …
String weekdayLong(DateTime day) => _weekdaysLong[day.weekday - 1];

/// "15 de dez."
String dayMonth(DateTime day) =>
    '${day.day} de ${_monthsShort[day.month - 1]}.';

/// "15 de dez. de 2026"
String fullDate(DateTime day) => '${dayMonth(day)} de ${day.year}';

/// Intervalo da semana: "14 – 20 de dez. de 2026" ou, se mudar de mês,
/// "28 de dez. – 3 de jan. de 2027".
String weekRange(DateTime start) {
  final end = addDays(start, 6);
  final first = start.month == end.month
      ? '${start.day}'
      : start.year == end.year
      ? dayMonth(start)
      : fullDate(start);
  return '$first – ${fullDate(end)}';
}

/// "18:05"
String timeOfDay(DateTime moment) =>
    '${moment.hour.toString().padLeft(2, '0')}:'
    '${moment.minute.toString().padLeft(2, '0')}';

/// Duração curta: "45 min", "1 h 05 min", "menos de 1 min".
String shortDuration(Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes < 1) return 'menos de 1 min';
  if (minutes < 60) return '$minutes min';
  final rest = (minutes % 60).toString().padLeft(2, '0');
  return '${minutes ~/ 60} h $rest min';
}

/// Data curta para eixos: "14 dez".
String axisDate(DateTime day) => '${day.day} ${_monthsShort[day.month - 1]}';
