import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'transaksi_successful.dart';
import 'cart_model.dart';
import 'location_screen.dart';
import 'delivery_screen.dart';
import 'diskon_screen.dart';

class PaymentScreen extends StatefulWidget {
  final double totalAmount;
  final List<CartItem> cartItems;
  final String? orderDetails;

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.cartItems,
    this.orderDetails,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _paymentController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  double _change = 0;
  String? _errorText;
  bool _freeShipping = false;
  double _shippingCost = 0;
  double _discount = 0;
  String _selectedShipping = '';
  String _customerName = '';
  String _phoneNumber = '';
  String _address = '';
  
  // Variabel untuk bukti pembayaran
  File? _paymentProofImage;
  final ImagePicker _picker = ImagePicker();
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    _loadShippingData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedAddress = prefs.getString('delivery_address');
    final savedMessage = prefs.getString('seller_message');
    final savedPhone = prefs.getString('customer_phone');
    final savedName = prefs.getString('customer_name');
    final savedPaymentProof = prefs.getString('payment_proof_path');

    if (mounted) {
      setState(() {
        // Hanya set data jika ada data tersimpan
        if (savedAddress != null) {
          _addressController.text = savedAddress;
          _address = savedAddress;
        } else {
          _addressController.text = '';
          _address = '';
        }

        if (savedMessage != null) {
          _messageController.text = savedMessage;
        } else {
          _messageController.text = '';
        }

        if (savedPhone != null) {
          _phoneController.text = savedPhone;
          _phoneNumber = savedPhone;
        } else {
          _phoneController.text = '';
          _phoneNumber = '';
        }

        if (savedName != null) {
          _customerName = savedName;
        } else {
          _customerName = '';
        }

        // Load bukti pembayaran jika ada
        if (savedPaymentProof != null && File(savedPaymentProof).existsSync()) {
          _paymentProofImage = File(savedPaymentProof);
        }
      });
    }
  }

  Future<void> _loadShippingData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedShipping = prefs.getString('selected_shipping');
    final savedCost = prefs.getDouble('shipping_cost');
    final savedFreeShipping = prefs.getBool('free_shipping');

    if (mounted) {
      setState(() {
        _selectedShipping = savedShipping ?? '';
        _shippingCost = savedCost ?? 0;
        _freeShipping = savedFreeShipping ?? false;
      });
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('delivery_address', _addressController.text);
    await prefs.setString('seller_message', _messageController.text);
    await prefs.setString('customer_phone', _phoneController.text);
    await prefs.setString('customer_name', _customerName);
  }

  Future<void> _saveShippingData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_shipping', _selectedShipping);
    await prefs.setDouble('shipping_cost', _shippingCost);
    await prefs.setBool('free_shipping', _freeShipping);
  }

  Future<void> _clearCheckoutData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('delivery_address');
    await prefs.remove('seller_message');
    await prefs.remove('customer_phone');
    await prefs.remove('customer_name');
    await prefs.remove('selected_shipping');
    await prefs.remove('shipping_cost');
    await prefs.remove('free_shipping');
    await prefs.remove('payment_proof_path');

    if (mounted) {
      setState(() {
        _paymentProofImage = null;
        _paymentController.clear();
        _addressController.clear();
        _messageController.clear();
        _phoneController.clear();
      });
    }
  }

  // Tambahkan method untuk menghapus data alamat saja
  Future<void> _clearAddressData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customer_name');
    await prefs.remove('customer_phone');
    await prefs.remove('delivery_address');
    await prefs.remove('customer_region');

    setState(() {
      _customerName = '';
      _phoneNumber = '';
      _address = '';
      _addressController.text = '';
      _phoneController.text = '';
    });
  }

  String _formatRupiah(double amount) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );
    return format.format(amount);
  }

  String _createOrderSummary() {
    if (widget.cartItems.isEmpty) {
      return 'Pembelian barang';
    }

    List<String> itemSummaries = [];
    for (var item in widget.cartItems) {
      itemSummaries.add('${item.productName} (${item.quantity}x)');
    }

    String summary = itemSummaries.join(', ');
    if (summary.length > 100) {
      summary = '${summary.substring(0, 97)}...';
    }

    return summary;
  }

  void _calculateChange() {
    final paymentAmount = double.tryParse(_paymentController.text) ?? 0;
    final subtotal = widget.totalAmount;
    final totalAmount = subtotal - _discount + _shippingCost;

    setState(() {
      _change = paymentAmount - totalAmount;

      if (_paymentController.text.isEmpty) {
        _errorText = null;
      } else if (paymentAmount == 0) {
        _errorText = 'Masukkan jumlah pembayaran yang valid';
      } else if (paymentAmount < totalAmount) {
        _errorText = 'Jumlah pembayaran kurang dari total transaksi';
      } else {
        _errorText = null;
      }
    });
  }

  Future<void> _saveTransaction() async {
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('HH:mm:ss');

    final transactionId =
        'TRX-BLNJ-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';

    List<Map<String, dynamic>> itemDetails = widget.cartItems.map((item) {
      return {
        'name': item.productName,
        'quantity': item.quantity,
        'price': item.price,
        'subtotal': item.subtotal,
      };
    }).toList();

    final subtotal = widget.totalAmount;
    final totalAmount = subtotal - _discount + _shippingCost;

    final newTransaction = {
      'id': transactionId,
      'type': 'belanja',
      'title': 'Pembelian Produk',
      'date': dateFormat.format(now),
      'time': timeFormat.format(now),
      'dateTime': now.toIso8601String(),
      'subtotal': subtotal,
      'discount': _discount,
      'shippingCost': _shippingCost,
      'amount': totalAmount,
      'amountFormatted': _formatRupiah(totalAmount),
      'status': 'Sukses',
      'itemDetails': _createOrderSummary(),
      'itemDetailsFull': jsonEncode(itemDetails),
      'paymentAmount': double.tryParse(_paymentController.text) ?? 0,
      'change': _change,
      'deliveryAddress': _addressController.text,
      'customerName': _customerName,
      'customerPhone': _phoneNumber,
      'sellerMessage': _messageController.text,
      'shippingMethod': _selectedShipping,
      'hasPaymentProof': _paymentProofImage != null,
      'paymentProofPath': _paymentProofImage?.path ?? '',
    };

    final List<String>? transactionsJson = prefs.getStringList('transactions');
    List<Map<String, dynamic>> transactions = [];

    if (transactionsJson != null) {
      transactions = transactionsJson
          .map((json) => Map<String, dynamic>.from(jsonDecode(json)))
          .toList();
    }

    transactions.insert(0, newTransaction);

    final updatedJson = transactions.map((t) => jsonEncode(t)).toList();
    await prefs.setStringList('transactions', updatedJson);
  }

  void _processPayment() {
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap masukkan alamat pengiriman'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedShipping.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih opsi pengiriman'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // VALIDASI BUKTI PEMBAYARAN - WAJIB
    if (_paymentProofImage == null) {
      _showPaymentProofRequiredDialog();
      return;
    }

    if (_paymentController.text.isEmpty) {
      setState(() {
        _errorText = 'Harap masukkan jumlah pembayaran terlebih dahulu';
      });
      return;
    }

    final paymentAmount = double.tryParse(_paymentController.text) ?? 0;
    final subtotal = widget.totalAmount;
    final totalAmount = subtotal - _discount + _shippingCost;
    
    debugPrint('=== DEBUG PAYMENT ===');
    debugPrint('Payment Controller: ${_paymentController.text}');
    debugPrint('Parsed Payment Amount: $paymentAmount');
    debugPrint('Subtotal: $subtotal');
    debugPrint('Discount: $_discount');
    debugPrint('Shipping: $_shippingCost');
    debugPrint('Total Amount: $totalAmount');
    debugPrint('Change: $_change');
    debugPrint('=== END DEBUG ===');

    if (paymentAmount == 0) {
      setState(() {
        _errorText = 'Masukkan jumlah pembayaran yang valid';
      });
      return;
    }

    if (paymentAmount < totalAmount) {
      setState(() {
        _errorText = 'Jumlah pembayaran kurang dari total transaksi';
      });
      return;
    }

    _saveData();
    _saveShippingData();
    _savePaymentProof();
    _completePayment();
  }

  Future<void> _completePayment() async {
    final paymentAmount = double.tryParse(_paymentController.text) ?? 0;
    final subtotal = widget.totalAmount;
    final totalAmount = subtotal - _discount + _shippingCost;
    
    debugPrint('=== COMPLETE PAYMENT ===');
    debugPrint('Payment Amount: $paymentAmount');
    debugPrint('Payment Amount Formatted: ${_formatRupiah(paymentAmount)}');
    debugPrint('Change: $_change');
    debugPrint('Change Formatted: ${_formatRupiah(_change)}');

    await _saveTransaction();

    await _clearCheckoutData();

    final now = DateTime.now();
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('HH:mm:ss');

    final transactionId =
        'TRX-BLNJ-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';

    List<Map<String, dynamic>> itemDetailsForSuccess =
        widget.cartItems.map((item) {
      return {
        'name': item.productName,
        'quantity': item.quantity,
        'price': item.price,
        'subtotal': item.subtotal,
        'type': item.productType,
      };
    }).toList();

    final Map<String, dynamic> transaksiData = {
      'id': transactionId,
      'date': dateFormat.format(now),
      'time': timeFormat.format(now),
      'subtotal': subtotal,
      'discount': _discount,
      'shippingCost': _shippingCost,
      'amount': totalAmount,
      'amountFormatted': _formatRupiah(totalAmount),
      'status': 'Sukses',
      'itemDetails': _createOrderSummary(),
      'itemDetailsFull': itemDetailsForSuccess,
      'paymentAmount': paymentAmount,
      'paymentAmountFormatted': _formatRupiah(paymentAmount),
      'change': paymentAmount - totalAmount,
      'changeFormatted': _formatRupiah(paymentAmount - totalAmount),
      'deliveryAddress': _addressController.text,
      'customerName': _customerName,
      'customerPhone': _phoneNumber,
      'sellerMessage': _messageController.text,
      'shippingMethod': _selectedShipping,
      'hasPaymentProof': _paymentProofImage != null,
      'paymentProofPath': _paymentProofImage?.path ?? '',
    };

    debugPrint('=== TRANSACTION DATA TO SEND ===');
    debugPrint('paymentAmount: ${transaksiData['paymentAmount']}');
    debugPrint('paymentAmountFormatted: ${transaksiData['paymentAmountFormatted']}');
    debugPrint('change: ${transaksiData['change']}');
    debugPrint('changeFormatted: ${transaksiData['changeFormatted']}');

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => TransaksiSuccessfulScreen(
            transaksiData: transaksiData,
            isFromPayment: true,
          ),
        ),
        (route) => false,
      );
    }
  }

  Future<void> _navigateToLocationScreen() async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const LocationScreen(fromProfile: false),
    ),
  );

    if (result != null && result is Map<String, String>) {
    // Update dengan data dari LocationScreen
    setState(() {
      _customerName = result['name'] ?? '';
      _phoneNumber = result['phone'] ?? '';
      _address = result['address'] ?? '';

      _addressController.text = _address;
      _phoneController.text = _phoneNumber;
    });

    // Simpan data yang dipilih ke SharedPreferences
    await _saveData();
  } else {
    setState(() {
      _customerName = '';
      _phoneNumber = '';
      _address = '';
      _addressController.text = '';
      _phoneController.text = '';
    });

    await _clearAddressData();
  }
}

  Future<void> _navigateToDeliveryScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeliveryScreen(
          selectedShipping: _selectedShipping,
          shippingCost: _shippingCost,
          freeShipping: _freeShipping,
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _selectedShipping = result['selectedShipping'] ?? '';
        _shippingCost = (result['shippingCost'] as num?)?.toDouble() ?? 0;
        _freeShipping = result['freeShipping'] ?? false;
      });

      await _saveShippingData();
    }
  }

  // Method untuk upload bukti pembayaran
  Future<void> _pickPaymentProofImage() async {
    if (_isUploadingImage) return;
    
    setState(() {
      _isUploadingImage = true;
    });

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _paymentProofImage = File(image.path);
        });
        await _savePaymentProof();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memilih gambar'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  Future<void> _takePaymentProofImage() async {
    if (_isUploadingImage) return;
    
    setState(() {
      _isUploadingImage = true;
    });

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _paymentProofImage = File(image.path);
        });
        await _savePaymentProof();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengambil foto'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  void _removePaymentProofImage() {
    setState(() {
      _paymentProofImage = null;
    });
    _removeSavedPaymentProof();
  }

  Future<void> _savePaymentProof() async {
    if (_paymentProofImage != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('payment_proof_path', _paymentProofImage!.path);
    }
  }

  Future<void> _removeSavedPaymentProof() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('payment_proof_path');
  }

  void _showPaymentProofRequiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 10),
            Text(
              'Bukti Pembayaran Wajib',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Anda belum mengunggah bukti pembayaran. '
              'Untuk melanjutkan checkout, Anda harus mengunggah:',
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('Struk pembayaran'),
              ],
            ),
            SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('Screenshot transfer'),
              ],
            ),
            SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue, size: 16),
                SizedBox(width: 8),
                Text('Foto bukti pembayaran lainnya'),
              ],
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[100]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Checkout tidak dapat diproses tanpa bukti pembayaran',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: Text('Unggah Sekarang'),
          ),
        ],
      ),
    );
  }

  Future<bool> _onWillPop() async {
    await _clearCheckoutData();
    return true;
  }

  Widget _buildAddressSection() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: GestureDetector(
        onTap: _navigateToLocationScreen,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.blue,
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Alamat Pengiriman',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: _navigateToLocationScreen,
                    child: Text(
                      _addressController.text.isEmpty ? 'Pilih' : 'Ubah',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_customerName.isNotEmpty)
                              Text(
                                _customerName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            if (_phoneNumber.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  _phoneNumber,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 4),
                            Text(
                              _addressController.text.isEmpty
                                  ? 'Belum memilih alamat pengiriman'
                                  : _addressController.text,
                              style: TextStyle(
                                fontSize: 13,
                                color: _addressController.text.isEmpty
                                    ? Colors.grey[500]
                                    : Colors.grey[700],
                                fontStyle: _addressController.text.isEmpty
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                                height: 1.4,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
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

  Widget _buildProductSection() {
    if (widget.cartItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.shopping_bag,
                  size: 20,
                  color: Colors.blue,
                ),
                SizedBox(width: 8),
                Text(
                  'Produk',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...widget.cartItems.map((item) {
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: AssetImage(item.imageAsset),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.productType}, x${item.quantity}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  _formatRupiah(item.price),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageSection() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pesan untuk Penjual',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Tinggalkan pesan untuk penjual',
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black,
                        ),
                        onChanged: (_) {
                          _saveData();
                          setState(() {});
                        },
                        maxLines: null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShippingSection() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: GestureDetector(
        onTap: _navigateToDeliveryScreen,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Opsi Pengiriman',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: _navigateToDeliveryScreen,
                    child: Text(
                      _selectedShipping.isEmpty ? 'Pilih' : 'Ubah',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectedShipping.isEmpty
                              ? 'Belum memilih opsi pengiriman'
                              : '$_selectedShipping - ${_formatRupiah(_shippingCost)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: _selectedShipping.isEmpty
                                ? Colors.grey[500]
                                : Colors.black,
                            fontStyle: _selectedShipping.isEmpty
                                ? FontStyle.italic
                                : FontStyle.normal,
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

  Widget _buildSummarySection() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: GestureDetector(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const VoucherScreen(),
            ),
          );

          if (result != null && result is Map<String, dynamic>) {}
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Diskon',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const VoucherScreen(),
                        ),
                      );
                      if (result != null && result is Map<String, dynamic>) {}
                    },
                    child: Text(
                      _discount > 0 ? 'Ubah' : 'Pilih',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _discount > 0
                              ? '${_formatRupiah(_discount)} potongan'
                              : 'Gunakan / masukkan kode',
                          style: TextStyle(
                            fontSize: 13,
                            color:
                                _discount > 0 ? Colors.black : Colors.grey[500],
                            fontStyle: _discount > 0
                                ? FontStyle.normal
                                : FontStyle.italic,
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

  Widget _buildStoreAccountSection() {
  return Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
    ),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header dengan ikon
          Row(
            children: [
              Icon(
                Icons.account_balance,
                color: Colors.blue,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Rekening Warung',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          
          // Isi rekening langsung
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nama Bank
              Text(
                'Nomor Rekening : 111202214258',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 6),
              
              // Nomor Rekening
              Text(
                'E-wallet : DANA',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              // Atas Nama
              Text(
                'Atas Nama : Amirul Salis',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

  Widget _buildPaymentProofSection() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.receipt,
                  color: Colors.blue,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bukti Pembayaran',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_paymentProofImage != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 12,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Terunggah',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Status atau Preview Gambar
            if (_paymentProofImage == null)
            Container(
              height: 150,
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.grey[300]!,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, // Pusatkan konten
                children: [
                  Icon(
                    Icons.cloud_upload,
                    size: 40,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unggah Bukti Pembayaran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Struk atau bukti transfer',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            
            if (_paymentProofImage != null)
              Column(
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _paymentProofImage!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.error, color: Colors.red, size: 40),
                                      SizedBox(height: 8),
                                      Text(
                                        'Gagal memuat gambar',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: IconButton(
                              icon: Icon(Icons.close, color: Colors.white, size: 18),
                              onPressed: _removePaymentProofImage,
                              padding: EdgeInsets.all(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            
            const SizedBox(height: 16),
            
            // Tombol Aksi
            if (_isUploadingImage)
              Center(
                child: CircularProgressIndicator(),
              )
            else if (_paymentProofImage == null)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _takePaymentProofImage,
                      icon: Icon(Icons.camera_alt, size: 18),
                      label: Text('Ambil Foto'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickPaymentProofImage,
                      icon: Icon(Icons.photo_library, size: 18),
                      label: Text('Pilih dari Galeri'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.blue,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickPaymentProofImage,
                      icon: Icon(Icons.change_circle, size: 18),
                      label: Text('Ganti Gambar'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.blue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetailsSection() {
  final subtotal = widget.totalAmount;
  final totalAmount = subtotal - _discount + _shippingCost;

  return Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
    ),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rincian Pembayaran',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subtotal Pesanan',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    _formatRupiah(subtotal),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // SELALU tampilkan Subtotal Pengiriman
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subtotal Pengiriman',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    _formatRupiah(_shippingCost), // Selalu tampilkan Rp 0 jika gratis
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.black, // Selalu hitam
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_discount > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Diskon',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '-${_formatRupiah(_discount)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 5),
              const Divider(
                height: 1,
                color: Color(0xFFF0F0F0),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatRupiah(totalAmount),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

  Widget _buildPaymentInput() {
    final subtotal = widget.totalAmount;
    final totalAmount = subtotal - _discount + _shippingCost;
    Text('Total: Rp $totalAmount');

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jumlah Pembayaran',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _paymentController,
              decoration: InputDecoration(
                hintText: 'Masukkan jumlah pembayaran',
                border: const OutlineInputBorder(),
                focusedBorder: const OutlineInputBorder(
                ),
                prefixText: 'Rp ',
                prefixStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                errorText: _errorText,
                errorStyle: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) => _calculateChange(),
            ),
            const SizedBox(height: 12),
            if (_paymentController.text.isNotEmpty)
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kembalian',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        _formatRupiah(_change),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _change >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Align(
            alignment: Alignment.centerLeft,
            child: Text('Checkout'),
          ),
          centerTitle: true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              await _clearCheckoutData();
              if (mounted) Navigator.pop(context);
            },
          ),
        ),
        body: Container(
          color: Colors.grey[100],
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    const SizedBox(height: 8),
                    _buildAddressSection(),
                    _buildProductSection(),
                    _buildMessageSection(),
                    _buildShippingSection(),
                    _buildSummarySection(),
                    _buildStoreAccountSection(),
                    _buildPaymentProofSection(),
                    _buildPaymentDetailsSection(),
                    _buildPaymentInput(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Total Belanja',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatRupiah(
                                widget.totalAmount - _discount + _shippingCost),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Buat Pesanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _paymentController.dispose();
    _addressController.dispose();
    _messageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}