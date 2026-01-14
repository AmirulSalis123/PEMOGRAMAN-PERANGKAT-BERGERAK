import 'package:flutter/material.dart';

class AddLocationScreen extends StatefulWidget {
  const AddLocationScreen({super.key});

  @override
  State<AddLocationScreen> createState() => _AddLocationScreenState();
}

class _AddLocationScreenState extends State<AddLocationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  
  // Untuk dropdown
  String? _selectedProvince;
  String? _selectedCity;
  
  final List<String> _provinces = [
    'BALI',
    'BANGKA BELITUNG',
    'BANTEN',
    'BENGKULU',
    'DI YOGYAKARTA',
    'DKI JAKARTA',
    'GORONTALO',
    'JAMBI',
    'JAWA BARAT',
    'JAWA TENGAH',
    'JAWA TIMUR',
    'KALIMANTAN BARAT',
    'KALIMANTAN SELATAN',
    'KALIMANTAN TENGAH',
    'KALIMANTAN TIMUR',
    'KALIMANTAN UTARA',
    'KEPULAUAN RIAU',
    'LAMPUNG',
    'MALUKU',
    'MALUKU UTARA',
    'NANGGROE ACEH DARUSSALAM (NAD)',
    'NUSA TENGGARA BARAT (NTB)',
    'NUSA TENGGARA TIMUR (NTT)',
    'PAPUA',
    'PAPUA BARAT',
    'RIAU',
    'SULAWESI BARAT',
    'SULAWESI SELATAN',
    'SULAWESI TENGAH',
    'SULAWESI TENGGARA',
    'SULAWESI UTARA',
    'SUMATERA BARAT',
    'SUMATERA SELATAN',
    'SUMATERA UTARA',
  ];

  final Map<String, List<String>> _citiesByProvince = {
    'BALI': ['KAB. BADUNG', 'KAB. BANGLI', 'KAB. BULELENG', 'KAB. GIANYAR', 'KAB. JEMBRANA', 'KAB. KARANGASEM', 'KAB. KLUNGKUNG', 'KAB. TABANAN', 'KOTA DENPASAR'],
    'BANGKA BELITUNG': ['KAB. BANGKA', 'KAB. BANGKA BARAT', 'KAB. BANGKA SELATAN', 'KAB. BANGKA TENGAH', 'KAB. BELITUNG', 'KAB. BELITUNG TIMUR', 'KOTA PANGKAL PINANG'],
    'BANTEN': ['KAB. LEBAK', 'KOTA PANDEGLANG', 'KAB. SERANG', 'KAB. TANGERANG', 'KOTA CILEGON', 'KOTA TANGERANG', 'KOTA TANGERANG SELATAN'],
    'BENGKULU': ['KAB. BENGKULU SELATAN', 'KAB. BENGKULU TENGAH', 'KAB. BENGKULU UTARA', 'KAB. KAUR', 'KAB. KEPAHIANG', 'KAB. LEBONG', 'KAB. MUKO MUKO', 'KAB. REJANG LEBONG', 'KAB. SELUMA', 'KOTA BENGKULU'],
    'DI YOGYAKARTA': ['KAB. BANTUL', 'KAB. GUNUNG KIDUL', 'KAB. KULON PROGO', 'KAB. SLEMAN', 'KOTA YOGYAKARTA'],
    'DKI JAKARTA': ['KAB. KEPULAUAN SERIBU', 'KOTA JAKARTA BARAT', 'KOTA JAKARTA PUSAT', 'KOTA JAKARTA SELATAN', 'KOTA JAKARTA TIMUR', 'KOTA JAKARTA UTARA'],
    'GORONTALO': ['KAB. BOALEMO', 'KAB. BONE BOLANGO', 'KAB. GORONTALO', 'KAB. GORONTALO UTARA', 'KAB. POHUWATO', 'KOTA GORONTALO'],
    'JAMBI': ['KAB. BATANG HARI', 'KAB. BUNGO', 'KAB. KERINCI', 'KAB. MERANGIN', 'KAB. MUARO JAMBI', 'KAB. SAROLANGUN', 'KAB. TANJUNG JABUNG BARAT', 'KAB. TANJUNG JABUNG TIMUR', 'KAB. TEBO', 'KOTA JAMBI', 'KOTA SUNGAIPENUH'],
    'JAWA BARAT': ['KAB. BANDUNG', 'KAB. BANDUNG BARAT', 'KAB. BEKASI', 'KAB. BOGOR', 'KAB. CIAMIS', 'KAB. CIANJUR', 'KAB. CIREBON', 'KAB. GARUT', 'KAB. INDRAMAYU', 'KAB. KARAWANG', 'KAB. KUNINGAN', 'KAB. MAJALENGKA', 'KAB. PANGANDARAN', 'KAB. PURWAKARTA', 'KAB. SUBANG', 'KAB. SUKABUMI', 'KAB. SUMEDANG', 'KAB. TASIKMALAYA', 'KOTA BANDUNG', 'KOTA BANJAR', 'KOTA BEKASI', 'KOTA BOGOR', 'KOTA CIMAHI', 'KOTA CIREBON', 'KOTA DEPOK', 'KOTA SUKABUMI', 'KOTA TASIKMALAYA'],
    'JAWA TENGAH': ['KAB. BANJARNEGARA', 'KAB. BANYUMAS', 'KAB. BATANG', 'KAB. BLORA', 'KAB. BOYOLALI', 'KAB. BREBES', 'KAB CILACAP', 'KAB. DEMAK', 'KAB. GROBOGAN', 'KAB. JEPARA', 'KARANGANYAR', 'KAB. KEBUMEN', 'KAB. KENDAL', 'KAB. KLATEN', 'KAB. KUDUS', 'KAB. MAGELANG', 'KAB. PATI', 'KAB. PEKALONGAN', 'KAB. PEMALANG', 'KAB. PURBALINGGA', 'KAB. PURWOREJO', 'KAB. REMBANG', 'KAB SEMARANG', 'KAB. SRAGEN', 'KAB. SUKOHARJO', 'KAB. TEGAL', 'KAB. TEMANGGUNG', 'KAB. WONOGIRI', 'KAB. WONOSOBO', 'KOTA MAGELANG', 'KOTA PEKALONGAN', 'KOTA SALATIGA', 'KOTA SEMARANG', 'KOTA SURAKARTA (SOLO)', 'KOTA TEGAL'],
    'JAWA TIMUR': ['KAB. BANGKALAN', 'KAB. BANYUWANGI', 'KAB. BLITAR', 'KAB. BOJONEGORO', 'KAB. BONDOWOSO', 'KAB. GRESIK', 'KAB. JEMBER', 'KAB. JOMBANG', 'KAB. KEDIRI', 'KAB. LAMONGAN', 'KAB. LUMAJANG', 'KAB. MADIUN', 'KAB. MAGETAN', 'KAB. MALANG', 'KAB. MOJOKERTO', 'KAB. NGANJUK', 'KAB. NGAWI', 'KAB. PACITAN', 'KAB. PAMEKASAN', 'KAB. PASURUAN', 'KAB. PONOROGO', 'KAB. PROBOLINGGO', 'KAB. SAMPANG', 'KAB. SIDOARJO', 'KAB. SITUBONDO', 'KAB. SUMENEP', 'KAB. TRENGGALEK', 'KAB. TUBAN', 'KAB. TULUNGAGUNG', 'KOTA BATU', 'KOTA BLITAR,' 'KOTA KEDIRI', 'KOTA MADIUN', 'KOTA MALANG', 'KOTA MOJOKERTO', 'KOTA PASURUAN', 'KOTA PROBOLINGGO', 'KOTA SURABAYA'],
    'KALIMANTAN BARAT': ['KAB. BENGKAYANG', 'KAB. KAPUAS HULU', 'KAB. KAYONG  UTARA', 'KAB. KETAPANG', 'KAB. KUBU RAYA', 'KAB. LANDAK', 'KAB. MELAWI', 'KAB. PONTIANAK', 'KAB. SAMBAS', 'KAB. SANGGAU', 'KAB. SEKADAU', 'KAB. SINTANG', 'KOTA PONTIANAK', 'KOTA SINGKAWANG'],
    'KALIMANTAN SELATAN': ['KAB. BALANGAN', 'KAB. BANJAR', 'KAB. BARIATO KUALA', 'KAB. HULU SUNGAI SELATAN', 'KAB. HULU SUNGAI TENGAH', 'KAB. HULU SUNGAI UTARA', 'KAB. KOTA BARU', 'KAB. TABALONG', 'KAB. TANAH BUMBU', 'KAB. TANAH LAUT', 'KAB. TAPIN', 'KOTA BANJARBARU', 'KOTA BANJARMASIN'],
    'KALIMANTAN TENGAH': ['KAB. BARITO SELATAN', 'KAB. BARITO TIMUR', 'KAB. BARITO UTARA', 'KAB. GUNUNG MAS', 'KAB. KAPUAS', 'KAB. KATINGAN', 'KAB. KOTA WARINGIN BARAT', 'KAB. KOTA WARINGIN TIMUR', 'KAB. LAMANDAU', 'KAB. MURUNG RAYA', 'KAB. PULANG PISAU', 'KAB. SERUYAN', 'KAB. SUKAMARA', 'KOTA PALANGKA RAYA'],
    'KALIMANTAN TIMUR': ['KAB. BERAU', 'KAB. KUTAI BARAT', 'KAB. KUTAI KARTANEGARA', 'KAB. KUTAI TIMUR', 'KAB. MAHAKAM ULU', 'KAB. PASER', 'KAB. PENAJAM PASER UTARA', 'KOTA BALIKPAPAN', 'KOTA BONTANG', 'KOTA SAMARINDA'],
    'KALIMANTAN UTARA': ['KAB. BULUNGAN (BULONGAN)', 'KAB. MALINAU', 'KAB. NUNUKAN', 'KAB. TANA TIDUNG', 'KOTA TARAKAN'],
    'KEPULAUAN RIAU': ['KAB. BINTAN', 'KAB. KARIMUN', 'KAB. KEPULAUAN ANAMBAS', 'KAB. LINGGA', 'KAB. NATURA', 'KOTA BATAM', 'KOTA TANJUNG PINANG'],
    'LAMPUNG': ['KAB. LAMPUNG BARAT', 'KAB. LAMPUNG SELATAN', 'KAB. LAMPUNG TENGAH', ' KAB. LAMPUNG TIMUR', 'KAB. LAMPUNG UTARA', 'KAB. MESUJI', 'KAB. PESAWARAN', 'KAB. PESISIR BARAT', 'KAB. PRINGSEWU', 'KAB. TANGGAMUS', 'KAB. TULANG BAWANG', 'KAB. TULANG BAWANG BARAT', 'KAB. WAY KANAN', 'KOTA BANDAR LAMPUNG', 'KOTA METRO'],
    'MALUKU': ['KAB. BURU', 'KAB. BURU SELATAN', 'KAB. KEPULAUAN ARU', 'KAB. MALUKU BARAT DAYA', 'KAB. MALUKU TENGAH', 'KAB. MALUKU TENGGARA', 'KAB. MALUKU TENGGARA BARAT', 'KAB. SERAM BAGIAN BARAT', 'KAB. SERAM BAGIAN TIMUR', 'KOTA AMBON', 'KOTA TUAL'],
    'MALUKU UTARA': ['KAB. HALMAHERA BARAT', 'KAB. HALMAHERA SELATAN', 'KAB. HALMAHERA TENGAH', 'KAB. HALMAHERA TIMUR', 'KAB. HALMAHERA UTARA', 'KAB. KEPULAUAN SULA', 'KAB. PULAU MOROTAI', 'KAB. PULAU TALIABU', 'KOTA TERNATE', 'KOTA TIDORE KEPULAUAN'],
    'NANGGROE ACEH DARUSSALAM (NAD)': ['KAB. ACEH BARAT', 'KAB. ACEH BARAT DAYA', 'KAB. ACEH BESAR', 'KAB. ACEH JAYA', 'KAB. ACEH SELATAN', 'KAB. ACEH SINGKIL', 'KAB. ACEH TAMIANG', 'KAB. ACEH TENGAH', 'KAB. ACEH  TENGGARA', 'KAB. ACEH TIMUR', 'KAB. ACEH UTARA', 'KAB. BENER MERIAH', 'KAB. BIREUEN', 'KAB. GAY0 LUES', 'KAB. NAGAN RAYA', 'KAB. PIDIE', 'KAB. PIDIE JAYA', 'KAB. SIMEULUE', 'KOTA BANDA ACEH', 'KOTA LANGSA', 'KOTA LHOKSEUMAWE', 'KOTA SABANG', 'KOTA SUBULUSSALAM'],
    'NUSA TENGGARA BARAT (NTB)': ['KAB. BIMA', 'KAB. DOMPU', 'KAB. LOMBOK BARAT', 'KAB. LOMBOK TENGAH', 'KAB. LOMBOK TIMUR', 'KAB. LOMBOK UTARA', 'KAB. SUMBAWA', 'KAB. SUMBAWA BARAT', 'KOTA BIMA', 'KOTA MATARAM'],
    'NUSA TENGGARA TIMUR (NTT)': ['KAB. ALOR', 'KAB. BELU', 'KAB. ENDE', 'KAB. FLORES TIMUR', 'KAB. KUPANG', 'KAB. LEMBATA', 'KAB. LEMBATA', 'KAB. MALAKA', 'KAB. MANGGARAI', 'KAB. MANGGARAI BARAT', 'KAB. MANGGARAI TIMUR', 'KAB. MAGEKEO', 'KAB. NGADA', 'KAB. ROTE NDAO', 'KAB. SABU RAIJUA', 'KAB. SIKKA', 'KAB. SUMBA BARAT', 'KAB. SUMBA BARAT DAYA', 'KAB. SUMBA TENGAH', 'KAB. SUMBA TIMUR', 'KAB. TIMOR TENGAH SELATAN', 'KAB. TIMOR TENGAH UTARA', 'KOTA KUPANG'],
    'PAPUA': ['KAB. ASMAT', 'KAB. BIAK', 'KAB. BOVEN DIGOEL', 'KAB. DEIYAI (DELIYAI)', 'KAB. DOGIYAI', 'KAB. INTAN JAYA', 'KAB. JAYAPURA', 'KAB. JAYAWIJAYA', 'KAB. KEEROM', 'KAB. KEPULUAN YAPEN (YAPEN WAROPEN)', 'KAB. LANNY JAYA', 'KAB. MAMBERAMO RAYA', 'KAB. MAMBERAMO TENGAH', 'KAB. MAPPI', 'KAB. MERAUKE', 'KAB. MIMIKA', 'KAB. NABIRE', 'KAB. NDUGA', 'KAB. PANIAI', 'KAB. PEGUNUNGAN BINTANG', 'KAB. PUNCAK', 'KAB. PUNCAK JAYA', 'KAB. SARMI', 'KAB. SUPIORI', 'KAB. TOLIKARA', 'KAB. WAROPEN', 'KAB. YAHUKIMO', 'KAB. YALIMO','KOTA JAYAPURA'],
    'PAPUA BARAT': ['KAB. FAKFAK', 'KAB. KAIMANA', 'KAB. MANOKWARI', 'KAB. MANOKWARI SELATAN', 'KAB. MAYBRAT', 'KAB. PEGUNUNGAN ARFAK', 'KAB. RAJA AMPAT', 'KAB. SORONG', 'KAB. SORONG SELATAN', 'KAB. TAMBRAUW', 'KAB. TELUK BINTUNI', 'KAB. TELUK WONDAMA', 'KOTA SORONG'],
    'RIAU': ['KAB. BENGKALIS', 'KAB. INDRAGIRI HILIR', 'KAB. INDRAGIRI HULU', 'KAB. KAMPAR', 'KAB. KEPULAUAN MERANTI', 'KAB. KUANTAN SINGINGI', 'KAB. PELALAWAN', 'KAB. ROKAN HILIR', 'KAB. ROKAN HULU', 'KAB. SIAK', 'KOTA DUMAI', 'KOTA PEKANBARU'],
    'SULAWESI BARAT': ['KAB. MAJENE', 'KAB. MAMASA', 'KAB. MAMUJU', 'KAB. MAMUJU TENGAH', 'KAB. MAMUJU UTARA', 'KAB. POLEWALI MANDAR'],
    'SULAWESI SELATAN': ['KAB. BANTAENG', 'KAB. BARRU', 'KAB. BONE', 'KAB. BULUKUMBA', 'KAB. ENREKANG', 'KAB. GOWA' 'KAB. JENEPONTO', 'KAB. LUWU', 'KAB. LUWU TIMUR', 'KAB. LUWU UTARA', 'KAB. MAROS', 'KAB. PANGKAJENE KEPULAUAN', 'KAB. PINRANG', 'KAB. SELAYAR (KEPULAUANA SELAYAR)', 'KAB. SIDENRENG RAPPANG/RAPANG', 'KAB. SINJAI', 'KAB. SOPPENG', 'KAB. TAKALAR', 'KAB. TANA TORAJA', 'KAB. TORAJA UTARA', 'KAB. WAJO', 'KOTA WAJO', 'KOTA MAKASSAR', 'KOTA PALOPO', 'KOTA PAREPARE'],
    'SULAWESI TENGAH': ['KAB. BANGGAI', 'KAB BANGGAI KEPULAUAN', 'KAB. BANGGAI LAUT', 'KAB. BUOL', 'KAB. DONGGALA', 'KAB. MOROWALI', 'KAB. MOROWALI UTARA', 'KAB. PARIGI MOUTONG', 'KAB. POSO', 'KAB. SIGI', 'KAB. TOJA UNA-UNA', 'KAB. TOLI-TOLI', 'KOTA PALU'],
    'SULAWESI TENGGARA': ['KAB. BOMBANA', 'KAB. BUTON', 'KAB. BUTON SELATAN', 'KAB. BUTON TENGAH', 'KAB, BUTON UTARA', 'KAB. KOLAKA', 'KAB. KOLAKA TIMUR', 'KAB. KOLAKA UTARA', 'KAB. KONAWE', 'KAB. KONAWE KEPULAUAN', 'KAB. KONAWE SELATAN', 'KAB. KONAWE UTARA', 'KAB. MUNA', 'KAB. MUNA BARAT', 'KAB. WAKATOBI', 'KOTA BAU-BAU', 'KOTA KENDARI'],
    'SULAWESI UTARA': ['KAB. BOLAANG MONGONDOW (BOLMONG)', 'KAB. BOLAANG MONGONDOW SELATAN', 'KAB. BOLAANG MONGONDOW TIMUR', 'KAB. BOLAANG MONGONDOW UTARA', 'KAB. KEPULAUAN SANGIHE', 'KAB. KEPULAUAN SIAU TAGULANDANG BIARO (SITARO)', 'KAB. KEPULAUAN TALAUD', 'KAB. MINAHASA', 'KAB. MINAHASA SELATAN', ' KAB. MINAHASA TENGGARA', 'KAB. MINAHASA UTARA', 'KOTA BITUNG', 'KOTA KOTAMOBAGU', 'KOTA MANADO', 'KOTA TOMOHON'],
    'SUMATERA BARAT': ['KAB. AGAM', 'KAB. DHARMASRAYA', 'KAB. KEPULAUAN MENTAWAI', 'KAB. LIMA PULUH KOTO/KOTA', 'KAB. PADANG PARIAMAN', 'KAB. PASAMAN', 'KAB. PASAMAN BARAT', 'KAB. PESISIR SELATAN', 'KAB. SIJUNJUNG (SAWAH LUNTO SIJUNJUNG)', 'KAB. SOLOK', 'KAB. SOLOK SELATAN', 'KAB. TANAH DATAR', 'KOTA BUKITTINGGI', 'KOTA PADANG', 'KOTA PADANG PANJANG', 'KOTA PARIAMAN', 'KOTA PAYAKUMBUH', 'KOTA SAWAH LUNTO', 'KOTA SOLOK'],
    'SUMATERA SELATAN': ['KAB. BANYUASIN', 'KAB. EMPAT LAWANG', 'KAB. LAHAT, KAB. MUARA ENIM', 'KAB. MUSI BANYASIN', 'KAB. MUSI RAWAS', 'KAB. MUSI RAWAS UTARA', 'KAB. OGAN ILIR', 'KAB. OGAN KOMERING ILIR', 'KAB. OGAN KOMERING ULU', 'KAB. OGAN KOMERING ULU SELATAN', 'KAB. OGAN KOMERING ULU TIMUR', 'KAB. PENUKAL ABAD LEMATANG ILIR', 'KOTA LUBUK LINGGAU', 'KOTA PAGAR ALAM', 'KOTA PALEMBANG', 'KOTA PRABUMULIH'],
    'SUMATERA UTARA': ['KAB. ASAHAN', 'KAB. BATU BARA', 'KAB. DAIRI', 'KAB. DELI SERDANG', 'KAB. HUMBANG HASUNDUTAN', 'KAB. KARO', 'KAB. LABUHAN BATU', 'KAB. LABUHAN BATU SELATAN', 'KAB. LABUHAN BATU UTARA', 'KAB. LANGKAT', 'KAB. MANDAILING NATAL', 'KAB. NIAS', 'KAB. NIAS BARAT', 'KAB. NIAS SELATAN', 'KAB. NIAS UTARA', 'KAB. PADANG LAWAS', 'KAB. PADANG LAWAS UTARA', 'KAB. PAKPAK BARAT', 'KAB. SAMOSIR', 'KAB. SERDANG BEDAGAI', 'KAB. SIMALUNGUN', 'KAB. TAPANULI SELATAN', 'KAB. TAPANULI TENGAH', 'KAB. TAPANULI UTARA', 'KAB. TOBA SAMOSIR', 'KOTA BINJAI', 'KOTA GUNUNGSITOLI', 'KOTA MEDAN', 'KOTA PADANG SIDEMPUAN', 'KOTA PEMATANG SIANTAR', 'KOTA SIBOLGA', 'KOTA TANJUNG BALAI', 'KOTA TEBING TINGGI'],
  };
  
  List<String> _cities = [];
  
  bool _hasChanges = false;

  bool _isValidPhoneNumber(String phone) {
    final phoneRegex = RegExp(r'^(08[0-9]{9,11}|(\+62)[0-9]{9,11})$');
    return phoneRegex.hasMatch(phone.replaceAll(' ', ''));
  }

  bool _isValidPostalCode(String postalCode) {
    final postalCodeRegex = RegExp(r'^[0-9]{5}$');
    return postalCodeRegex.hasMatch(postalCode);
  }

  void _saveAddress() {
    if (_formKey.currentState!.validate()) {
      // Kembalikan data alamat baru sebagai Map
      final newAddress = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': _nameController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
        'province': _selectedProvince,
        'city': _selectedCity,
        'district': _districtController.text,
        'village': _villageController.text,
        'postalCode': _postalCodeController.text,
      };
      
      Navigator.pop(context, newAddress);
    }
  }

  void _showDiscardChangesDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Perubahan Tidak Tersimpan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                
                const SizedBox(height: 20),
                
                const Text(
                  'Yakin ingin buang perubahan?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                ),
                
                const SizedBox(height: 30),
                
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.grey,
                          side: const BorderSide(color: Colors.grey),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'BATAL',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.grey,
                          side: const BorderSide(color: Colors.grey),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'YAKIN',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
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
      },
    );
  }

  Future<bool> _onWillPop() async {
    if (_hasChanges) {
      _showDiscardChangesDialog();
      return false;
    }
    return true;
  }

  void _checkForChanges() {
    final hasChanges = _nameController.text.isNotEmpty ||
                       _phoneController.text.isNotEmpty ||
                       _addressController.text.isNotEmpty ||
                       _districtController.text.isNotEmpty ||
                       _villageController.text.isNotEmpty ||
                       _postalCodeController.text.isNotEmpty ||
                       _selectedProvince != null ||
                       _selectedCity != null;
    
    if (hasChanges && !_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    } else if (!hasChanges && _hasChanges) {
      setState(() {
        _hasChanges = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_checkForChanges);
    _phoneController.addListener(_checkForChanges);
    _addressController.addListener(_checkForChanges);
    _districtController.addListener(_checkForChanges);
    _villageController.addListener(_checkForChanges);
    _postalCodeController.addListener(_checkForChanges);
  }

  @override
  void dispose() {
    _nameController.removeListener(_checkForChanges);
    _phoneController.removeListener(_checkForChanges);
    _addressController.removeListener(_checkForChanges);
    _districtController.removeListener(_checkForChanges);
    _villageController.removeListener(_checkForChanges);
    _postalCodeController.removeListener(_checkForChanges);
    
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _villageController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  void _onProvinceChanged(String? value) {
    setState(() {
      _selectedProvince = value;
      _selectedCity = null; // Reset kota ketika provinsi berubah
      _cities = value != null ? _citiesByProvince[value] ?? [] : [];
    });
    _checkForChanges();
  }

  void _onCityChanged(String? value) {
    setState(() {
      _selectedCity = value;
    });
    _checkForChanges();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          _handleBackButton();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Alamat Baru'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBackButton,
          ),
        ),
        body: Container(
          color: Colors.grey[100],
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: Colors.white,
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Alamat',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Penerima',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nama penerima harus diisi';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 12),
                        
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Telepon',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            errorMaxLines: 2,
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nomor telepon harus diisi';
                            }
                            
                            if (!_isValidPhoneNumber(value)) {
                              return 'Nomor telepon tidak valid';
                            }
                            
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 12),
                        
                        TextFormField(
                          controller: _addressController,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Lengkap',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 40,
                              horizontal: 12,
                            ),
                          ),
                          maxLines: 3,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Alamat harus diisi';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Dropdown untuk Provinsi
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Provinsi',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedProvince,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down),
                              hint: const Text('Pilih Provinsi'),
                              items: _provinces.map((String province) {
                                return DropdownMenuItem<String>(
                                  value: province,
                                  child: Text(province),
                                );
                              }).toList(),
                              onChanged: _onProvinceChanged,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Dropdown untuk Kota/Kabupaten
                        InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Kota/Kabupaten',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCity,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down),
                              hint: const Text('Pilih Kota/Kabupaten'),
                              items: _cities.map((String city) {
                                return DropdownMenuItem<String>(
                                  value: city,
                                  child: Text(city),
                                );
                              }).toList(),
                              onChanged: _onCityChanged,
                              disabledHint: _selectedProvince == null 
                                ? const Text('Pilih provinsi terlebih dahulu')
                                : const Text('Tidak ada data kota'),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Input untuk Kecamatan (manual)
                        TextFormField(
                          controller: _districtController,
                          decoration: const InputDecoration(
                            labelText: 'Kecamatan',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kecamatan harus diisi';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Input untuk Desa/Kelurahan (manual)
                        TextFormField(
                          controller: _villageController,
                          decoration: const InputDecoration(
                            labelText: 'Desa/Kelurahan',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Desa/Kelurahan harus diisi';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Input untuk Kode Pos (manual)
                        TextFormField(
                          controller: _postalCodeController,
                          decoration: const InputDecoration(
                            labelText: 'Kode Pos',
                            border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.blue, width: 2.0),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kode pos harus diisi';
                            }
                            
                            if (!_isValidPostalCode(value)) {
                              return 'Kode pos harus 5 digit angka';
                            }
                            
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _saveAddress,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: const Text(
                              'Simpan',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleBackButton() async {
    final shouldPop = await _onWillPop();
    if (shouldPop && context.mounted) {
      Navigator.pop(context);
    }
  }
}