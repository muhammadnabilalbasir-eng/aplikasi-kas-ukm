import 'package:intl/intl.dart';

final NumberFormat _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

final DateFormat _tanggal = DateFormat('dd MMM yyyy');

/// 1250000 -> "Rp 1.250.000"
String formatRupiah(int nominal) => _rupiah.format(nominal);

/// -75000 -> "-Rp 75.000" (tanda minus sudah termasuk dari format)
String formatRupiahBertanda(int nominal) => _rupiah.format(nominal);

/// DateTime -> "10 Des 2026" (nama bulan mengikuti locale perangkat).
String formatTanggal(DateTime tanggal) => _tanggal.format(tanggal);
