import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class AdminGlobalReportScreen extends StatefulWidget {
  const AdminGlobalReportScreen({super.key});

  @override
  State<AdminGlobalReportScreen> createState() => _AdminGlobalReportScreenState();
}

class _AdminGlobalReportScreenState extends State<AdminGlobalReportScreen> {
  // Data dummy untuk laporan global
  final Map<String, dynamic> _globalStats = {
    'totalProducts': 85,
    'totalCustomers': 124,
    'totalOrders': 456,
    'totalRevenue': 12500000,
    'avgOrderValue': 27400,
    'topProduct': 'Nike Air Max',
    'topCustomer': 'John Doe',
    'monthlyGrowth': 12.5,
  };

  final List<Map<String, dynamic>> _monthlyData = [
    {'month': 'Jan', 'orders': 35, 'revenue': 850000},
    {'month': 'Feb', 'orders': 42, 'revenue': 1050000},
    {'month': 'Mar', 'orders': 38, 'revenue': 920000},
    {'month': 'Apr', 'orders': 56, 'revenue': 1350000},
    {'month': 'May', 'orders': 67, 'revenue': 1650000},
    {'month': 'Jun', 'orders': 72, 'revenue': 1850000},
    {'month': 'Jul', 'orders': 65, 'revenue': 1600000},
    {'month': 'Aug', 'orders': 81, 'revenue': 2050000},
  ];

  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Global'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Laporan Global - Ringkasan Keseluruhan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Periode: Januari - Agustus ${DateTime.now().year}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Dibuat pada: ${DateFormat('dd MMMM yyyy HH:mm').format(DateTime.now())}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Statistik Utama
            const Text(
              'Statistik Utama',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard(
                  'Total Produk',
                  _globalStats['totalProducts'].toString(),
                  Icons.inventory,
                  Colors.green,
                ),
                _buildStatCard(
                  'Total Konsumen',
                  _globalStats['totalCustomers'].toString(),
                  Icons.people,
                  Colors.blue,
                ),
                _buildStatCard(
                  'Total Pesanan',
                  _globalStats['totalOrders'].toString(),
                  Icons.shopping_cart,
                  Colors.orange,
                ),
                _buildStatCard(
                  'Total Pendapatan',
                  'Rp ${NumberFormat('#,###').format(_globalStats['totalRevenue'])}',
                  Icons.attach_money,
                  Colors.purple,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Tren Bulanan
            const Text(
              'Tren Bulanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Bulan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Pesanan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Pendapatan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    ..._monthlyData.map((data) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  data['month'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  data['orders'].toString(),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Rp ${NumberFormat('#,###').format(data['revenue'])}',
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Informasi Tambahan
            const Text(
              'Informasi Tambahan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoRow(
                      'Rata-rata Nilai Pesanan',
                      'Rp ${NumberFormat('#,###').format(_globalStats['avgOrderValue'])}',
                    ),
                    _buildInfoRow(
                      'Produk Terlaris',
                      _globalStats['topProduct'],
                    ),
                    _buildInfoRow(
                      'Konsumen Teraktif',
                      _globalStats['topCustomer'],
                    ),
                    _buildInfoRow(
                      'Pertumbuhan Bulanan',
                      '${_globalStats['monthlyGrowth']}%',
                      isPositive: _globalStats['monthlyGrowth'] >= 0,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Tombol Cetak PDF (melebar kiri-kanan)
            _isExporting
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : ElevatedButton.icon(
                    onPressed: _exportToPdf,
                    icon: const Icon(Icons.picture_as_pdf, size: 20),
                    label: const Text('Download PDF'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool? isPositive}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
          Row(
            children: [
              if (isPositive != null)
                Icon(
                  isPositive ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  color: isPositive ? Colors.green : Colors.red,
                ),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isPositive == null
                      ? Colors.black
                      : isPositive
                          ? Colors.green
                          : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exportToPdf() async {
    setState(() {
      _isExporting = true;
    });

    try {
      // Membuat dokumen PDF
      final pdf = pw.Document();

      // Menambahkan halaman pertama
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Laporan Global - Ringkasan Keseluruhan',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Periode: Januari - Agustus ${DateTime.now().year}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Dibuat pada: ${DateFormat('dd MMMM yyyy HH:mm').format(DateTime.now())}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey,
                      ),
                    ),
                    pw.Divider(),
                  ],
                ),
              ),

              // Statistik Utama
              pw.Header(
                level: 1,
                child: pw.Text('Statistik Utama'),
              ),
              pw.SizedBox(height: 10),

              pw.GridView(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                children: [
                  _buildPdfStatCard('Total Produk', _globalStats['totalProducts'].toString()),
                  _buildPdfStatCard('Total Konsumen', _globalStats['totalCustomers'].toString()),
                  _buildPdfStatCard('Total Pesanan', _globalStats['totalOrders'].toString()),
                  _buildPdfStatCard('Total Pendapatan', 'Rp ${NumberFormat('#,###').format(_globalStats['totalRevenue'])}'),
                ],
              ),

              pw.SizedBox(height: 20),

              // Tren Bulanan
              pw.Header(
                level: 1,
                child: pw.Text('Tren Bulanan'),
              ),
              pw.SizedBox(height: 10),

              pw.Table.fromTextArray(
                border: pw.TableBorder.all(),
                headers: ['Bulan', 'Pesanan', 'Pendapatan'],
                data: _monthlyData.map((data) => [
                  data['month'],
                  data['orders'].toString(),
                  'Rp ${NumberFormat('#,###').format(data['revenue'])}',
                ]).toList(),
              ),

              pw.SizedBox(height: 20),

              // Informasi Tambahan
              pw.Header(
                level: 1,
                child: pw.Text('Informasi Tambahan'),
              ),
              pw.SizedBox(height: 10),

              pw.Column(
                children: [
                  _buildPdfInfoRow('Rata-rata Nilai Pesanan', 'Rp ${NumberFormat('#,###').format(_globalStats['avgOrderValue'])}'),
                  _buildPdfInfoRow('Produk Terlaris', _globalStats['topProduct']),
                  _buildPdfInfoRow('Konsumen Teraktif', _globalStats['topCustomer']),
                  _buildPdfInfoRow(
                    'Pertumbuhan Bulanan',
                    '${_globalStats['monthlyGrowth']}%',
                    isPositive: _globalStats['monthlyGrowth'] >= 0,
                  ),
                ],
              ),

              pw.SizedBox(height: 30),
              pw.Center(
                child: pw.Text(
                  'Laporan ini dibuat secara otomatis pada ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                  style: pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey,
                  ),
                ),
              ),
            ];
          },
        ),
      );

      // Menyimpan file PDF
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/laporan_global_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());

      // Membuka file PDF
      await OpenFile.open(file.path);

      // Menampilkan snackbar sukses
      if (mounted) {  
      }
    } catch (e) {
      if (mounted) {
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  pw.Widget _buildPdfStatCard(String title, String value) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      padding: const pw.EdgeInsets.all(10),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPdfInfoRow(String label, String value, {bool? isPositive}) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              color: PdfColors.grey,
            ),
          ),
          pw.Row(
            children: [
              if (isPositive != null)
                pw.Text(
                  isPositive ? '↑' : '↓',
                  style: pw.TextStyle(
                    color: isPositive ? PdfColors.green : PdfColors.red,
                  ),
                ),
              pw.SizedBox(width: 4),
              pw.Text(
                value,
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: isPositive == null
                      ? PdfColors.black
                      : isPositive
                          ? PdfColors.green
                          : PdfColors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}