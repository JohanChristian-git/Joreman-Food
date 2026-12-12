import 'package:intl/intl.dart';

/// Formats a number as Indonesian Rupiah, e.g. 50000 -> "Rp 50.000".
String formatRupiah(num amount) {
  final formatter = NumberFormat.decimalPattern('id_ID');
  return 'Rp ${formatter.format(amount)}';
}
