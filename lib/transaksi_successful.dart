import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dashboard_screen.dart';

class TransaksiSuccessfulScreen extends StatelessWidget {
  final Map<String, dynamic> transaksiData;
  final bool isFromPayment;

  const TransaksiSuccessfulScreen({
    super.key,
    required this.transaksiData,
    this.isFromPayment = false,
  });

  // ========== FUNGSI FORMAT RUPIAH ==========
  String _formatRupiah(double amount) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return format.format(amount);
  }

  // ========== HELPER UNTUK FORMAT AMOUNT ==========
  String _getFormattedAmount(dynamic amount) {
    if (amount == null) return _formatRupiah(0);
    
    if (amount is String) {
      // Cek apakah sudah mengandung "Rp"
      if (amount.contains('Rp')) {
        return amount;
      }
      try {
        // Coba parsing sebagai double
        return _formatRupiah(double.parse(amount.replaceAll(RegExp(r'[^0-9.]'), '')));
      } catch (e) {
        return _formatRupiah(0);
      }
    } else if (amount is int) {
      return _formatRupiah(amount.toDouble());
    } else if (amount is double) {
      return _formatRupiah(amount);
    }
    
    return _formatRupiah(0);
  }

  // ========== FUNGSI BUAT GAMBAR STRUK ==========
Future<Uint8List> _generateReceiptImage() async {
  try {
    // Buat painter untuk menggambar struk
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint();
    
    // Ukuran sesuai dengan tampilan screen (portrait)
    const double width = 350; // Lebar sesuai dengan screen
    double currentY = 20; // Posisi Y saat ini untuk menggambar

    // ===== DRAW HEADER (AppBar) =====
    paint.color = Colors.blue;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, 56), paint);
    
    // Judul di AppBar
    final titleParagraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 18,
      ),
    );
    titleParagraphBuilder.pushStyle(ui.TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    ));
    titleParagraphBuilder.addText('Detail Transaksi');
    final titleParagraph = titleParagraphBuilder.build();
    titleParagraph.layout(ui.ParagraphConstraints(width: width));
    canvas.drawParagraph(titleParagraph, Offset(0, 16));
    
    currentY = 80;

    // ===== DRAW SUCCESS HEADER =====
    // Container hijau terang
    paint.color = const Color(0xFFF8F9FA); // Colors.grey[50]
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, currentY, width - 32, 180),
        const Radius.circular(16),
      ),
      paint,
    );
    
    // Icon lingkaran
    paint.color = const Color(0xFFE8F5E9); // Colors.green.withOpacity(0.1)
    canvas.drawCircle(Offset(width / 2, currentY + 60), 40, paint);
    
    // Icon cart
    final iconParagraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 24,
      ),
    );
    iconParagraphBuilder.pushStyle(ui.TextStyle(
      color: Colors.green,
    ));
    // Simbol icon cart (simplified)
    iconParagraphBuilder.addText('🛒');
    final iconParagraph = iconParagraphBuilder.build();
    iconParagraph.layout(const ui.ParagraphConstraints(width: 40));
    canvas.drawParagraph(iconParagraph, Offset(width / 2 - 20, currentY + 48));
    
    currentY += 40;
    
    // Text "Pembelian Produk"
    final productParagraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 18,
      ),
    );
    productParagraphBuilder.pushStyle(ui.TextStyle(
      color: Colors.grey,
      fontWeight: FontWeight.w600,
    ));
    productParagraphBuilder.addText('Pembelian Produk\n\n');
    final productParagraph = productParagraphBuilder.build();
    productParagraph.layout(ui.ParagraphConstraints(width: width));
    canvas.drawParagraph(productParagraph, Offset(0, currentY + 40));
    
    currentY += 80;
    
    // Jumlah total
    final amountParagraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 32,
      ),
    );
    amountParagraphBuilder.pushStyle(ui.TextStyle(
      color: Colors.black87,
      fontWeight: FontWeight.bold,
    ));
    amountParagraphBuilder.addText('${transaksiData['amountFormatted']}\n\n');
    final amountParagraph = amountParagraphBuilder.build();
    amountParagraph.layout(ui.ParagraphConstraints(width: width));
    canvas.drawParagraph(amountParagraph, Offset(0, currentY));
    
    currentY += 60;
    
    // Status badge
    paint.color = const Color(0xFFE8F5E9); // Colors.green[50]
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(width / 2 - 60, currentY, 120, 32),
        const Radius.circular(20),
      ),
      paint,
    );
    
    paint.color = const Color(0xFFC8E6C9); // Colors.green[100]
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(width / 2 - 60, currentY, 120, 32),
        const Radius.circular(20),
      ),
      paint..style = PaintingStyle.stroke..strokeWidth = 1,
    );
    
    // Status text
    final statusParagraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 14,
      ),
    );
    statusParagraphBuilder.pushStyle(ui.TextStyle(
      color: const Color(0xFF388E3C), // Colors.green[700]
      fontWeight: FontWeight.w600,
    ));
    // Simbol check (simplified)
    statusParagraphBuilder.addText('✓ ${transaksiData['status']}');
    final statusParagraph = statusParagraphBuilder.build();
    statusParagraph.layout(const ui.ParagraphConstraints(width: 100));
    canvas.drawParagraph(statusParagraph, Offset(width / 2 - 50, currentY + 8));
    
    currentY += 200;

    // ===== DRAW ITEM DETAILS =====
    if (transaksiData['itemDetails'] != null || transaksiData['itemDetailsFull'] != null) {
      // Container item details
      paint.color = Colors.white;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(16, currentY, width - 32, 180),
          const Radius.circular(16),
        ),
        paint,
      );
      
      // Shadow effect
      paint.color = const Color(0x1A000000); // Colors.grey.withOpacity(0.1)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(16, currentY + 4, width - 32, 180),
          const Radius.circular(16),
        ),
        paint,
      );
      
      // Title "Barang yang Dibeli"
      final itemsTitleBuilder = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textAlign: TextAlign.left,
          fontSize: 18,
        ),
      );
      itemsTitleBuilder.pushStyle(ui.TextStyle(
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ));
      itemsTitleBuilder.addText('Barang yang Dibeli\n\n');
      final itemsTitle = itemsTitleBuilder.build();
      itemsTitle.layout(ui.ParagraphConstraints(width: width - 48));
      canvas.drawParagraph(itemsTitle, Offset(32, currentY + 20));
      
      currentY += 60;
      
      // Items list
      if (transaksiData['itemDetailsFull'] != null) {
        try {
          List<dynamic> items = [];
          
          if (transaksiData['itemDetailsFull'] is List) {
            items = transaksiData['itemDetailsFull'];
          } else if (transaksiData['itemDetailsFull'] is String) {
            items = jsonDecode(transaksiData['itemDetailsFull']);
          }
          
          if (items.isNotEmpty) {
            for (var item in items) {
              final name = item['name']?.toString() ?? 'Item';
              final quantity = item['quantity']?.toString() ?? '1';
              final subtotal = (item['subtotal'] ?? 0).toDouble();
              
              // Item name
              final itemNameBuilder = ui.ParagraphBuilder(
                ui.ParagraphStyle(
                  textAlign: TextAlign.left,
                  fontSize: 14,
                ),
              );
              itemNameBuilder.pushStyle(ui.TextStyle(
                color: Colors.black87,
              ));
              itemNameBuilder.addText('$name ($quantity×)');
              final itemName = itemNameBuilder.build();
              itemName.layout(ui.ParagraphConstraints(width: width - 150));
              canvas.drawParagraph(itemName, Offset(32, currentY));
              
              // Item price
              final itemPriceBuilder = ui.ParagraphBuilder(
                ui.ParagraphStyle(
                  textAlign: TextAlign.right,
                  fontSize: 14,
                ),
              );
              itemPriceBuilder.pushStyle(ui.TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ));
              itemPriceBuilder.addText(_formatRupiah(subtotal));
              final itemPrice = itemPriceBuilder.build();
              itemPrice.layout(const ui.ParagraphConstraints(width: 100));
              canvas.drawParagraph(itemPrice, Offset(width - 132, currentY));
              
              currentY += 24;
            }
          } else {
            final fallbackItemBuilder = ui.ParagraphBuilder(
              ui.ParagraphStyle(
                textAlign: TextAlign.left,
                fontSize: 14,
              ),
            );
            fallbackItemBuilder.pushStyle(ui.TextStyle(
              color: Colors.black87,
            ));
            fallbackItemBuilder.addText(transaksiData['itemDetails'] ?? 'Pembelian barang');
            final fallbackItem = fallbackItemBuilder.build();
            fallbackItem.layout(ui.ParagraphConstraints(width: width - 48));
            canvas.drawParagraph(fallbackItem, Offset(32, currentY));
            currentY += 24;
          }
        } catch (e) {
          final errorItemBuilder = ui.ParagraphBuilder(
            ui.ParagraphStyle(
              textAlign: TextAlign.left,
              fontSize: 14,
            ),
          );
          errorItemBuilder.pushStyle(ui.TextStyle(
            color: Colors.black87,
          ));
          errorItemBuilder.addText(transaksiData['itemDetails'] ?? 'Pembelian barang');
          final errorItem = errorItemBuilder.build();
          errorItem.layout(ui.ParagraphConstraints(width: width - 48));
          canvas.drawParagraph(errorItem, Offset(32, currentY));
          currentY += 24;
        }
      } else {
        final simpleItemBuilder = ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textAlign: TextAlign.left,
            fontSize: 14,
          ),
        );
        simpleItemBuilder.pushStyle(ui.TextStyle(
          color: Colors.black87,
        ));
        simpleItemBuilder.addText(transaksiData['itemDetails'] ?? 'Pembelian barang');
        final simpleItem = simpleItemBuilder.build();
        simpleItem.layout(ui.ParagraphConstraints(width: width - 48));
        canvas.drawParagraph(simpleItem, Offset(32, currentY));
        currentY += 24;
      }
      
      currentY += 80;
    } else {
      currentY += 20;
    }

    // ===== DRAW TRANSACTION DETAILS =====
    // Container transaction details
    paint.color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, currentY, width - 32, 400),
        const Radius.circular(16),
      ),
      paint,
    );
    
    // Shadow effect
    paint.color = const Color(0x1A000000); // Colors.grey.withOpacity(0.1)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, currentY + 4, width - 32, 400),
        const Radius.circular(16),
      ),
      paint,
    );
    
    // Title "Detail Transaksi"
    final detailsTitleBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.left,
        fontSize: 18,
      ),
    );
    detailsTitleBuilder.pushStyle(ui.TextStyle(
      color: Colors.black87,
      fontWeight: FontWeight.w600,
    ));
    detailsTitleBuilder.addText('Detail Transaksi\n\n');
    final detailsTitle = detailsTitleBuilder.build();
    detailsTitle.layout(ui.ParagraphConstraints(width: width - 48));
    canvas.drawParagraph(detailsTitle, Offset(32, currentY + 20));
    
    currentY += 60;
    
    // Detail rows
    final List<Map<String, String>> details = [
      {'label': 'Tanggal', 'value': transaksiData['date']},
      {'label': 'Waktu', 'value': transaksiData['time']},
      {'label': 'ID Transaksi', 'value': transaksiData['id']},
      {'label': 'Total Belanja', 'value': transaksiData['amountFormatted']},
      {
        'label': 'Jumlah Bayar', 
        'value': transaksiData['paymentAmountFormatted'] ?? 
          _getFormattedAmount(transaksiData['paymentAmount'] ?? transaksiData['amount'])
      },
      {
        'label': 'Kembalian', 
        'value': transaksiData['changeFormatted'] ?? 
          _getFormattedAmount(transaksiData['change'] ?? 0)
      },
    ];
    
    for (int i = 0; i < details.length; i++) {
      final detail = details[i];
      
      // Label
      final labelBuilder = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textAlign: TextAlign.left,
          fontSize: 14,
        ),
      );
      labelBuilder.pushStyle(ui.TextStyle(
        color: const Color(0xFF757575), // Colors.grey[600]
      ));
      labelBuilder.addText(detail['label']!);
      final label = labelBuilder.build();
      label.layout(const ui.ParagraphConstraints(width: 150));
      canvas.drawParagraph(label, Offset(32, currentY));
      
      // Value
      final valueBuilder = ui.ParagraphBuilder(
        ui.ParagraphStyle(
          textAlign: TextAlign.right,
          fontSize: 15,
        ),
      );
      valueBuilder.pushStyle(ui.TextStyle(
        color: Colors.black87,
        fontWeight: FontWeight.w500,
      ));
      valueBuilder.addText(detail['value']!);
      final value = valueBuilder.build();
      value.layout(const ui.ParagraphConstraints(width: 150));
      canvas.drawParagraph(value, Offset(width - 182, currentY));
      
      currentY += 30;
      
      // Draw divider if not last item
      if (i < details.length - 1) {
        paint.color = const Color(0xFFE0E0E0); // Colors.grey[300]
        canvas.drawRect(
          Rect.fromLTWH(32, currentY - 10, width - 64, 1),
          paint,
        );
        currentY += 20;
      }
    }
    
    currentY += 20;
    
    // ===== GAMBAR ULANG DENGAN BACKGROUND PUTIH YANG TEPAT =====
    // Setelah semua konten digambar, hitung tinggi total
    final double totalHeight = currentY + 40;
    
    // Buat gambar sementara
    final tempPicture = recorder.endRecording();
    final tempImage = await tempPicture.toImage(width.toInt(), totalHeight.toInt());
    
    // Buat recorder baru untuk gambar final dengan background putih
    final finalRecorder = ui.PictureRecorder();
    final finalCanvas = Canvas(finalRecorder);
    
    // Gambar background putih dulu - MENUTUPI SELURUH AREA
    finalCanvas.drawRect(
      Rect.fromLTWH(0, 0, width, totalHeight),
      Paint()..color = Colors.white,
    );
    
    // Gambar semua konten di atas background putih
    finalCanvas.drawImage(tempImage, Offset(0, 0), Paint());
    
    // ===== KONVERSI KE IMAGE =====
    final finalPicture = finalRecorder.endRecording();
    final finalImage = await finalPicture.toImage(width.toInt(), totalHeight.toInt());
    final byteData = await finalImage.toByteData(format: ui.ImageByteFormat.png);
    
    return byteData!.buffer.asUint8List();
    
  } catch (e) {
    debugPrint('Error generate image: $e');
    // Return gambar sederhana jika error
    return await _createErrorImage();
  }
}

  // Buat gambar error sebagai fallback
  Future<Uint8List> _createErrorImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const double width = 350;
    const double height = 200;
    
    // Background putih
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = Colors.white,
    );
    
    // Header AppBar
    final paint = Paint()..color = Colors.blue;
    canvas.drawRect(Rect.fromLTWH(0, 0, width, 56), paint);
    
    // Text error
    final paragraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: TextAlign.center,
        fontSize: 18,
      ),
    );
    
    paragraphBuilder.pushStyle(ui.TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
    ));
    paragraphBuilder.addText('Detail Transaksi\n\n');
    
    paragraphBuilder.pushStyle(ui.TextStyle(
      color: Colors.black,
      fontSize: 16,
    ));
    paragraphBuilder.addText('ID: ${transaksiData['id']}\n');
    paragraphBuilder.addText('Total: ${transaksiData['amountFormatted']}\n\n');
    paragraphBuilder.addText('Terima kasih telah berbelanja');
    
    final paragraph = paragraphBuilder.build();
    paragraph.layout(const ui.ParagraphConstraints(width: width));
    canvas.drawParagraph(paragraph, const Offset(0, 70));
    
    final picture = recorder.endRecording();
    final image = await picture.toImage(width.toInt(), height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    
    return byteData!.buffer.asUint8List();
  }

  // ========== FUNGSI SHARE GAMBAR ==========
  Future<void> _shareReceiptImage(BuildContext context) async {
    try {
      // Tampilkan loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Menyiapkan struk...'),
            ],
          ),
        ),
      );

      // Generate gambar struk dengan tampilan sama persis
      final imageBytes = await _generateReceiptImage();
      
      // Tutup loading
      if (context.mounted) {
        Navigator.pop(context);
      }
      
      // Simpan ke temporary file dan share
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/struk_${transaksiData['id']}.png');
      await file.writeAsBytes(imageBytes);
      
      // Share gambar
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Struk Transaksi ${transaksiData['id']} - ${transaksiData['amountFormatted']}',
        subject: 'Detail Transaksi',
      );
      
    } catch (e) {
      // Tutup loading
      if (context.mounted) {
        Navigator.pop(context);
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat struk: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ========== FUNGSI SHARE TEXT ==========
  String _createShareText() {
    StringBuffer buffer = StringBuffer();
    
    buffer.writeln('📋 *DETAIL TRANSAKSI BERHASIL*');
    buffer.writeln();
    
    buffer.writeln('🛒 *Barang yang Dibeli:*');
    if (transaksiData['itemDetailsFull'] != null) {
      try {
        List<dynamic> items = [];
        
        if (transaksiData['itemDetailsFull'] is List) {
          items = transaksiData['itemDetailsFull'];
        } else if (transaksiData['itemDetailsFull'] is String) {
          items = jsonDecode(transaksiData['itemDetailsFull']);
        }
        
        if (items.isNotEmpty) {
          for (var item in items) {
            double subtotal = (item['subtotal'] ?? 0).toDouble();
            buffer.writeln('• ${item['name']} (${item['quantity']}x): ${_formatRupiah(subtotal)}');
          }
        } else {
          buffer.writeln(transaksiData['itemDetails'] ?? 'Pembelian barang');
        }
      } catch (e) {
        buffer.writeln(transaksiData['itemDetails'] ?? 'Pembelian barang');
      }
    } else {
      buffer.writeln(transaksiData['itemDetails'] ?? 'Pembelian barang');
    }
    
    buffer.writeln();
    buffer.writeln('📊 *Detail Transaksi:*');
    buffer.writeln('Tanggal: ${transaksiData['date']}');
    buffer.writeln('Waktu: ${transaksiData['time']}');
    buffer.writeln('ID Transaksi: ${transaksiData['id']}');
    buffer.writeln('Total Belanja: ${transaksiData['amountFormatted']}');
    
    if (transaksiData['paymentAmountFormatted'] != null) {
      buffer.writeln('Jumlah Bayar: ${transaksiData['paymentAmountFormatted']}');
    } else if (transaksiData['paymentAmount'] != null) {
      buffer.writeln('Jumlah Bayar: ${_getFormattedAmount(transaksiData['paymentAmount'])}');
    }
    
    if (transaksiData['changeFormatted'] != null) {
      buffer.writeln('Kembalian: ${transaksiData['changeFormatted']}');
    } else if (transaksiData['change'] != null) {
      buffer.writeln('Kembalian: ${_getFormattedAmount(transaksiData['change'])}');
    }
    
    buffer.writeln();
    buffer.writeln('✅ *Status: ${transaksiData['status']}*');
    buffer.writeln();
    buffer.writeln('Terima kasih telah berbelanja!');
    
    return buffer.toString();
  }

  // Share text ke aplikasi
  Future<void> _shareToApps(BuildContext context) async {
    try {
      final shareText = _createShareText();
      
      await Share.share(
        shareText,
        subject: 'Detail Transaksi ${transaksiData['id']}',
      );
      
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal berbagi: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ========== DIALOG PILIHAN SHARE ==========
  Future<void> _showShareOptions(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5), // Colors.grey[50]
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.share, color: Colors.blue),
                    SizedBox(width: 10),
                    Text(
                      'Bagikan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Opsi Share Text
              ListTile(
                leading: const Icon(Icons.text_fields, color: Colors.blue),
                title: const Text('Bagikan sebagai Teks'),
                subtitle: const Text('WhatsApp, Email, dll'),
                onTap: () async {
                  Navigator.pop(context);
                  await _shareToApps(context);
                },
              ),
              
              // Opsi Share Gambar
              ListTile(
                leading: const Icon(Icons.image, color: Colors.purple),
                title: const Text('Bagikan sebagai Gambar'),
                subtitle: const Text('Tampilan sama persis dengan halaman'),
                onTap: () async {
                  Navigator.pop(context);
                  await _shareReceiptImage(context);
                },
              ),
              
              // Tombol Batal
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    side: const BorderSide(color: Color(0xFFE0E0E0)), // Colors.grey[300]
                  ),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ========== WIDGET BUILD ==========
  @override
  Widget build(BuildContext context) {

    debugPrint('=== TRANSACTION SUCCESS SCREEN ===');
    debugPrint('Received transaksiData keys: ${transaksiData.keys.toList()}');
    debugPrint('paymentAmount: ${transaksiData['paymentAmount']}');
    debugPrint('paymentAmountFormatted: ${transaksiData['paymentAmountFormatted']}');
    debugPrint('change: ${transaksiData['change']}');
    debugPrint('changeFormatted: ${transaksiData['changeFormatted']}');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Transaksi',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.blue,
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header dengan icon dan status
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA), // Colors.grey[50]
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9), // Colors.green.withOpacity(0.1)
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shopping_cart_checkout,
                        size: 40,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pembelian Produk',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      transaksiData['amountFormatted'],
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9), // Colors.green[50]
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFC8E6C9)), // Colors.green[100]
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: Colors.green[700],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            transaksiData['status'],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Detail Barang yang Dibeli
              if (transaksiData['itemDetails'] != null || 
                  transaksiData['itemDetailsFull'] != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Barang yang Dibeli',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildItemDetails(),
                    ],
                  ),
                ),

              if (transaksiData['itemDetails'] != null || 
                  transaksiData['itemDetailsFull'] != null)
                const SizedBox(height: 24),

              // Detail Transaksi
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detail Transaksi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _buildDetailRow('Tanggal', transaksiData['date']),
                    const Divider(height: 24),
                    
                    _buildDetailRow('Waktu', transaksiData['time']),
                    const Divider(height: 24),
                    
                    _buildDetailRow('ID Transaksi', transaksiData['id']),
                    const Divider(height: 24),
                    
                    _buildDetailRow('Total Belanja', transaksiData['amountFormatted']),
                    const Divider(height: 24),
                    
                    _buildDetailRow(
                      'Jumlah Bayar', 
                      transaksiData['paymentAmountFormatted'] ?? 
                      _getFormattedAmount(transaksiData['paymentAmount'] ?? transaksiData['amount'])
                    ),
                    const Divider(height: 24),
                    
                    _buildDetailRow(
                      'Kembalian', 
                      transaksiData['changeFormatted'] ?? 
                      _getFormattedAmount(transaksiData['change'] ?? 0)
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Aksi
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            _showShareOptions(context);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: Colors.blue[300]!),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.share, color: Colors.blue[700]),
                              const SizedBox(width: 8),
                              Text(
                                'Bagikan',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (isFromPayment) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const DashboardScreen(),
                                ),
                                (route) => false,
                              );
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isFromPayment ? Icons.home : Icons.check,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isFromPayment ? 'Beranda' : 'Selesai',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========== FUNGSI HELPER ==========
  Widget _buildItemDetails() {
    if (transaksiData['itemDetailsFull'] != null) {
      try {
        if (transaksiData['itemDetailsFull'] is List) {
          List<dynamic> items = transaksiData['itemDetailsFull'];
          if (items.isNotEmpty) {
            return Column(
              children: items.map((item) {
                double subtotal = (item['subtotal'] ?? 0).toDouble();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item['name']} (${item['quantity']}x)',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatRupiah(subtotal),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }
        }
        else if (transaksiData['itemDetailsFull'] is String) {
          try {
            List<dynamic> items = jsonDecode(transaksiData['itemDetailsFull']);
            if (items.isNotEmpty) {
              return Column(
                children: items.map((item) {
                  double subtotal = (item['subtotal'] ?? 0).toDouble();
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item['name']} (${item['quantity']}x)',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          _formatRupiah(subtotal),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            }
          } catch (e) {
            // Jika gagal decode JSON
          }
        }
      } catch (e) {
        // Fallback
      }
    }
    
    return Text(
      transaksiData['itemDetails'] ?? 'Pembelian barang',
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}