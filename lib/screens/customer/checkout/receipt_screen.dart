import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/formatters.dart';
import '../../../data/models/order.dart';
import '../../../widgets/primary_button.dart';
import '../rating/rating_screen.dart';
import 'qris_scan_result_screen.dart';

class ReceiptScreen extends StatefulWidget {
  final FoodOrder order;
  final bool showQrCode;

  const ReceiptScreen({
    super.key,
    required this.order,
    this.showQrCode = true,
  });

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  bool _isDownloading = false;

  double get _subtotal => widget.order.items.fold<double>(
        0,
        (sum, item) =>
            sum +
            ((item['price'] as num?)?.toDouble() ?? 0) *
                (item['quantity'] as num? ?? 0),
      );

  double get _discount =>
      _subtotal -
      widget.order.items.fold<double>(
        0,
        (sum, item) => sum + _itemTotal(item),
      );

  double _itemUnitPrice(Map<String, dynamic> item) =>
      ((item['discountedPrice'] as num?)?.toDouble() ??
          (item['price'] as num?)?.toDouble() ??
          0);

  double _itemTotal(Map<String, dynamic> item) =>
      _itemUnitPrice(item) * (item['quantity'] as num? ?? 0);

  String _paymentLabel(String method) => method == 'Cash' ? 'Tunai' : method;

  String _dateLabel(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String get _qrData =>
      'https://joreman.app/order/${widget.order.id ?? 'unknown'}';

  Future<void> _openScanResult() async {
    if (widget.order.id == null) return;
    if (!mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QrisScanResultScreen.fromScannedPayload(_qrData),
      ),
    );
  }

  Future<void> _downloadQrCode() async {
    setState(() => _isDownloading = true);
    try {
      final painter = QrPainter(
        data: _qrData,
        version: QrVersions.auto,
        gapless: false,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Color(0xFF000000),
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Color(0xFF000000),
        ),
      );

      const qrSize = Size(600, 600);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        Offset.zero & qrSize,
        Paint()..color = Colors.white,
      );
      painter.paint(canvas, qrSize);

      final picture = recorder.endRecording();
      final image = await picture.toImage(600, 600);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('Gagal membuat gambar QR.');
      }

      final directory = await getTemporaryDirectory();
      final filePath =
          '${directory.path}/qris-${widget.order.id ?? 'order'}.png';
      final file = File(filePath);
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'QRIS Joreman',
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengunduh QR code.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  void _continueToRating() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
          builder: (_) => RatingScreen(orderId: widget.order.id!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Struk Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // For non-QRIS, show the normal receipt like before.
            if (order.paymentMethod != 'QRIS' || !widget.showQrCode) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DefaultTextStyle(
                  style: const TextStyle(color: Colors.black, fontSize: 12),
                  child: Column(
                    children: [
                      const Text('JOREMAN FOOD',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('STRUK PEMBAYARAN'),
                      const Divider(color: Colors.black54),
                      _infoRow('No. pesanan', '#${order.id ?? '-'}'),
                      _infoRow('Tanggal', _dateLabel(order.createdAt)),
                      _infoRow('Nama pelanggan', order.customerName),
                      _infoRow('Nomor meja', order.tableNumber),
                      _infoRow(
                          'Pembayaran', _paymentLabel(order.paymentMethod)),
                      const Divider(color: Colors.black54),
                      ...order.items.map((item) => _itemRow(item)),
                      const Divider(color: Colors.black54),
                      _infoRow('Subtotal', formatRupiah(_subtotal)),
                      if (_discount > 0)
                        _infoRow('Diskon', '-${formatRupiah(_discount)}'),
                      const SizedBox(height: 4),
                      _infoRow('TOTAL', formatRupiah(order.total), bold: true),
                      const SizedBox(height: 14),
                      const Text('Terima kasih atas pesanan Anda.'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],

            // For QRIS, only show the barcode and keep the receipt hidden until the QR is scanned.
            if (order.paymentMethod == 'QRIS' && widget.showQrCode) ...[
              Center(
                child: GestureDetector(
                  onTap: _openScanResult,
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: Container(
                      color: Colors.white,
                      child: QrImageView(
                        data: _qrData,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isDownloading ? null : _downloadQrCode,
                      icon: const Icon(Icons.download),
                      label: Text(
                          _isDownloading ? 'Menyiapkan...' : 'Unduh QR Code'),
                    ),
                  ),
                ],
              ),
            ],
            if (order.paymentMethod != 'QRIS' || !widget.showQrCode) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Silahkan Pesan Kembali',
                onPressed: _continueToRating,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      color: Colors.black,
      fontSize: bold ? 14 : 12,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }

  Widget _itemRow(Map<String, dynamic> item) {
    final discount = (item['discount'] as num?)?.toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${item['name']} x${item['quantity']}${discount != null && discount > 0 ? ' (-${discount.toStringAsFixed(0)}%)' : ''}',
              style: const TextStyle(color: Colors.black, fontSize: 12),
            ),
          ),
          Text(formatRupiah(_itemTotal(item)),
              style: const TextStyle(color: Colors.black, fontSize: 12)),
        ],
      ),
    );
  }
}
