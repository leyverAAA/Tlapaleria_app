String formatoPrecio(double valor) {
  return '\$${valor.toStringAsFixed(2)}';
}

const _mesesCortos = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String formatoHora(DateTime fecha) {
  final local = fecha.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

String formatoFechaCorta(DateTime fecha) {
  final local = fecha.toLocal();
  final mes = _mesesCortos[local.month - 1];
  return '${local.day} $mes ${local.year}';
}

String formatoDiaEtiqueta(DateTime fecha, {DateTime? referencia}) {
  final local = fecha.toLocal();
  final ref = (referencia ?? DateTime.now()).toLocal();
  final soloFecha = DateTime(local.year, local.month, local.day);
  final hoy = DateTime(ref.year, ref.month, ref.day);
  final ayer = hoy.subtract(const Duration(days: 1));

  if (soloFecha == hoy) {
    return 'Hoy · ${formatoFechaCorta(local)}';
  }
  if (soloFecha == ayer) {
    return 'Ayer · ${formatoFechaCorta(local)}';
  }
  return formatoFechaCorta(local);
}
