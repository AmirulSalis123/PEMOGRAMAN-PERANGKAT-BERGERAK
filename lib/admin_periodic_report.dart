import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class AdminPeriodicReportScreen extends StatefulWidget {
  const AdminPeriodicReportScreen({super.key});

  @override
  State<AdminPeriodicReportScreen> createState() => _AdminPeriodicReportScreenState();
}

class _AdminPeriodicReportScreenState extends State<AdminPeriodicReportScreen> {
  String _selectedPeriod = '';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;
  bool _hasFilterApplied = false;
  final TextEditingController _searchController = TextEditingController();
  
  // Filter state
  String? _selectedPeriodFilter;
  
  final List<Map<String, dynamic>> _reportData = [
    {
      'date': '2024-08-01',
      'orders': 15,
      'revenue': 350000,
      'customers': 12,
      'productsSold': 18,
    },
    {
      'date': '2024-08-02',
      'orders': 22,
      'revenue': 520000,
      'customers': 18,
      'productsSold': 26,
    },
    {
      'date': '2024-08-03',
      'orders': 18,
      'revenue': 410000,
      'customers': 15,
      'productsSold': 21,
    },
    {
      'date': '2024-08-04',
      'orders': 25,
      'revenue': 610000,
      'customers': 20,
      'productsSold': 30,
    },
    {
      'date': '2024-08-05',
      'orders': 30,
      'revenue': 750000,
      'customers': 24,
      'productsSold': 36,
    },
  ];

  // Filter options untuk periode
  final List<Map<String, dynamic>> _periodOptionsFilter = [
    {'label': 'Harian', 'value': 'harian'},
    {'label': 'Mingguan', 'value': 'mingguan'},
    {'label': 'Bulanan', 'value': 'bulanan'},
    {'label': 'Tahunan', 'value': 'tahunan'},
    {'label': 'Periode Custom', 'value': 'kustom'},
  ];

  @override
  void initState() {
    super.initState();
    // Set default filter ke "Bulanan" (Bulan Ini)
    _setDefaultFilter();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setDefaultFilter() {
    // Set default filter ke "Bulanan"
    _selectedPeriodFilter = 'bulanan';
    _selectedPeriod = 'bulanan';
    _hasFilterApplied = true;
    
    // Panggil generate report dengan filter default
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateReport();
    });
  }

  void _showFilterBottomSheet() {
  // Gunakan state filter yang saat ini aktif untuk popup
  String? initialSelectedPeriodFilter = _selectedPeriodFilter;
  DateTime? initialStartDate = _startDate;
  DateTime? initialEndDate = _endDate;
  
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      // Variabel untuk menyimpan state di dalam modal
      String? modalSelectedPeriodFilter = initialSelectedPeriodFilter;
      DateTime? modalStartDate = initialStartDate;
      DateTime? modalEndDate = initialEndDate;
      
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          
          void updateModalState(String? periodFilter, DateTime? startDate, DateTime? endDate) {
            setModalState(() {
              modalSelectedPeriodFilter = periodFilter;
              modalStartDate = startDate;
              modalEndDate = endDate;
            });
          }
          
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF000000).withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Filter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Filter Periode',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _periodOptionsFilter.map((option) {
                    bool isSelected = modalSelectedPeriodFilter == option['value'];
                    return FilterChip(
                      label: Text(option['label']! as String),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          // Pilih filter baru
                          if (option['value'] != 'kustom') {
                            updateModalState(option['value'] as String?, null, null);
                          } else {
                            updateModalState(option['value'] as String?, modalStartDate, modalEndDate);
                          }
                        } else if (isSelected) {
                          // Deselect jika diklik lagi
                          updateModalState(null, modalStartDate, modalEndDate);
                        }
                      },
                      backgroundColor: Colors.grey[100],
                      selectedColor: Colors.blue[100],
                      showCheckmark: false,
                      side: BorderSide(
                        color: isSelected ? Colors.blue : Colors.grey[300]!,
                        width: isSelected ? 1 : 1, 
                      ),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.blue : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Tanggal Custom (hanya muncul jika pilih periode custom)
                if (modalSelectedPeriodFilter == 'kustom')
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Dari Tanggal',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final DateTime? picked = await showDatePicker(
                                      context: context,
                                      initialDate: modalStartDate ?? DateTime.now(),
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime.now(),
                                    );
                                    if (picked != null && picked != modalStartDate) {
                                      updateModalState(modalSelectedPeriodFilter, picked, modalEndDate);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: modalStartDate != null ? Colors.blue : Colors.grey,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          modalStartDate != null
                                              ? DateFormat('dd/MM/yyyy').format(modalStartDate!)
                                              : 'Pilih tanggal',
                                          style: TextStyle(
                                            color: modalStartDate != null ? Colors.blue : Colors.grey,
                                            fontWeight: modalStartDate != null ? FontWeight.w500 : FontWeight.normal,
                                          ),
                                        ),
                                        Icon(
                                          Icons.calendar_today, 
                                          size: 20, 
                                          color: modalStartDate != null ? Colors.blue : Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Sampai Tanggal',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () async {
                                    final DateTime? picked = await showDatePicker(
                                      context: context,
                                      initialDate: modalEndDate ?? (modalStartDate ?? DateTime.now()),
                                      firstDate: modalStartDate ?? DateTime(2020),
                                      lastDate: DateTime.now(),
                                    );
                                    if (picked != null && picked != modalEndDate) {
                                      updateModalState(modalSelectedPeriodFilter, modalStartDate, picked);
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: modalEndDate != null ? Colors.blue : Colors.grey,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          modalEndDate != null
                                              ? DateFormat('dd/MM/yyyy').format(modalEndDate!)
                                              : 'Pilih tanggal',
                                          style: TextStyle(
                                            color: modalEndDate != null ? Colors.blue : Colors.grey,
                                            fontWeight: modalEndDate != null ? FontWeight.w500 : FontWeight.normal,
                                          ),
                                        ),
                                        Icon(
                                          Icons.calendar_today, 
                                          size: 20, 
                                          color: modalEndDate != null ? Colors.blue : Colors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),

                // Filter buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: modalSelectedPeriodFilter != null || modalStartDate != null || modalEndDate != null
                            ? () {
                                updateModalState(null, null, null);
                              }
                            : null,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          side: BorderSide(
                            color: (modalSelectedPeriodFilter != null || modalStartDate != null || modalEndDate != null)
                                ? Colors.grey[300]!
                                : Colors.grey[100]!,
                          ),
                        ),
                        child: Text(
                          'HAPUS',
                          style: TextStyle(
                            color: (modalSelectedPeriodFilter != null || modalStartDate != null || modalEndDate != null)
                                ? Colors.black87
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: modalSelectedPeriodFilter != null && 
                                 !(modalSelectedPeriodFilter == 'kustom' && (modalStartDate == null || modalEndDate == null))
                            ? () {
                                // Update state utama dengan pilihan dari modal
                                setState(() {
                                  _selectedPeriodFilter = modalSelectedPeriodFilter;
                                  _startDate = modalStartDate;
                                  _endDate = modalEndDate;
                                  _hasFilterApplied = true;
                                  _selectedPeriod = modalSelectedPeriodFilter ?? '';
                                });
                                
                                Navigator.pop(context);
                                
                                // Panggil generate report
                                _generateReport();
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: const Text(
                          'TERAPKAN',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Periodik'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari Transaksi',
                        border: InputBorder.none,
                        prefixIcon: const Icon(Icons.search),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: _showFilterBottomSheet,
                    icon: const Icon(Icons.tune, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          // Transaction List Header (hanya muncul jika filter sudah diterapkan)
          if (_hasFilterApplied && _selectedPeriod.isNotEmpty)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Text(
                    _getPeriodLabel(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Tanggal',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

          // Transaction List (hanya muncul jika filter sudah diterapkan)
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (_hasFilterApplied && _selectedPeriod.isNotEmpty)
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _reportData.length,
                      itemBuilder: (context, index) {
                        final data = _reportData[index];
                        
                        return Container(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 1),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.receipt,
                                color: Colors.blue[700],
                                size: 20,
                              ),
                            ),
                            title: Text(
                              'Transaksi #${1000 + index}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(
                                  '${data['orders']} pesanan • ${data['customers']} konsumen',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rp ${NumberFormat('#,###').format(data['revenue'])}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  data['date'] as String,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${data['productsSold']} produk',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  // Export PDF Button (hanya muncul jika filter sudah diterapkan)
                  if (_hasFilterApplied && _selectedPeriod.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: _isExporting
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : ElevatedButton.icon(
                              onPressed: _exportToPdf,
                              icon: const Icon(Icons.picture_as_pdf, size: 20),
                              label: const Text('Download Laporan'),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 48),
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  String _getPeriodLabel() {
    switch (_selectedPeriod) {
      case 'harian': return 'Hari Ini';
      case 'mingguan': return 'Minggu Ini';
      case 'bulanan': return 'Bulan Ini';
      case 'tahunan': return 'Tahun Ini';
      case 'kustom': return 'Periode Custom';
      default: return 'Periode';
    }
  }

  String _getPeriodDateText() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'harian': return DateFormat('dd MMM yyyy').format(now);
      case 'mingguan': 
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return '${DateFormat('dd MMM').format(startOfWeek)} - ${DateFormat('dd MMM yyyy').format(endOfWeek)}';
      case 'bulanan': return DateFormat('MMMM yyyy').format(now);
      case 'tahunan': return DateFormat('yyyy').format(now);
      case 'kustom': return 'Custom Period';
      default: return '';
    }
  }

  int _calculateTotalOrders() => _reportData.fold(0, (sum, data) => sum + (data['orders'] as int));
  int _calculateTotalRevenue() => _reportData.fold(0, (sum, data) => sum + (data['revenue'] as int));
  int _calculateTotalCustomers() => _reportData.fold(0, (sum, data) => sum + (data['customers'] as int));
  int _calculateTotalProductsSold() => _reportData.fold(0, (sum, data) => sum + (data['productsSold'] as int));

  void _generateReport() {
  }

  Future<void> _exportToPdf() async {
    setState(() {
      _isExporting = true;
    });

    try {
      final pdf = pw.Document();
      final totalOrders = _calculateTotalOrders();
      final totalRevenue = _calculateTotalRevenue();
      final totalCustomers = _calculateTotalCustomers();
      final totalProductsSold = _calculateTotalProductsSold();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Laporan Periodik',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Periode: ${_getPeriodLabel()} - ${_getPeriodDateText()}',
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
              pw.Header(
                level: 1,
                child: pw.Text('Ringkasan Statistik'),
              ),
              pw.SizedBox(height: 10),
              pw.GridView(
                crossAxisCount: 2,
                childAspectRatio: 2.0,
                children: [
                  _buildPdfSummaryCard('Total Pesanan', totalOrders.toString()),
                  _buildPdfSummaryCard('Total Pendapatan', 'Rp ${NumberFormat('#,###').format(totalRevenue)}'),
                  _buildPdfSummaryCard('Total Konsumen', totalCustomers.toString()),
                  _buildPdfSummaryCard('Produk Terjual', totalProductsSold.toString()),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Header(
                level: 1,
                child: pw.Text('Detail Transaksi'),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                border: pw.TableBorder.all(),
                headers: ['Tanggal', 'Pesanan', 'Pendapatan', 'Konsumen', 'Produk Terjual'],
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                data: _reportData.map((data) => [
                  data['date'] as String,
                  data['orders'].toString(),
                  'Rp ${NumberFormat('#,###').format(data['revenue'])}',
                  data['customers'].toString(),
                  data['productsSold'].toString(),
                ]).toList(),
              ),
            ];
          },
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final periodText = _selectedPeriod.isEmpty ? 'semua' : _selectedPeriod;
      final fileName = 'laporan_periodik_${periodText}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());
      await OpenFile.open(file.path);
      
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

  pw.Widget _buildPdfSummaryCard(String title, String value) {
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
              fontSize: 14,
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
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }
}