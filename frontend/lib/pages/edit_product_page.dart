
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class EditProductPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const EditProductPage({
    super.key,
    required this.product,
  });

  @override
  State<EditProductPage> createState() =>
      _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _imageFile;
  Uint8List? _imageBytesPreview;
  bool _isLoading = false;
  int? _selectedCategoryId;

  final List<Map<String, dynamic>> _categories = [
    {'id': 1, 'name': 'Baju Rajut'},
    {'id': 2, 'name': 'Karakter Rajut'},
    {'id': 3, 'name': 'Topi & Aksesoris'},
    {'id': 4, 'name': 'Tas Rajutan'},
  ];

  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _brown = Color(0xFF382D27);
  static const Color _beige = Color(0xFFF1E5D6);
  static const Color _muted = Color(0xFF968477);

  static const String _headingFont = 'CormorantGaramond';
  static const String _bodyFont = 'DMSans';

  // ==========================================
  // ORIGINAL FUNCTIONS - LOGIC TETAP DIPERTAHANKAN
  // ==========================================

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.product['name'] ?? '';

    double price =
        double.tryParse(widget.product['price'].toString()) ?? 0;

    String priceStr = price.toStringAsFixed(0);

    _priceController.text = priceStr.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    _stockController.text = widget.product['stock'].toString();
    _descController.text = widget.product['description'] ?? '';
    _selectedCategoryId = widget.product['category_id'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageFile = pickedFile;
        _imageBytesPreview = bytes;
      });
    }
  }

  void _submitEdit() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _stockController.text.isEmpty ||
        _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Semua data wajib diisi!"),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    String cleanPrice =
        _priceController.text.replaceAll('.', '');

    Uint8List? bytesToSend;

    if (_imageFile != null) {
      bytesToSend = await _imageFile!.readAsBytes();
    }

    final result = await ApiService.updateProduct(
      productId: widget.product['id'],
      name: _nameController.text,
      price: cleanPrice,
      stock: _stockController.text,
      description: _descController.text,
      categoryId: _selectedCategoryId.toString(),
      imagePath: _imageFile?.path,
      imageBytes: bytesToSend,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['status']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: _terracotta,
        ),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: _brown,
        ),
      );
    }
  }

  // ==========================================
  // DESIGN HELPERS
  // ==========================================

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: _bodyFont,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _brown,
          ),
          children: const [
            TextSpan(
              text: ' *',
              style: TextStyle(
                color: _terracotta,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint, {
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: _bodyFont,
        fontSize: 12,
        color: Color(0xFFB2A69C),
      ),
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        fontFamily: _bodyFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _brown,
      ),
      filled: true,
      fillColor: const Color(0xFFFFFDF9),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: _beige,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: _beige,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: _terracotta,
          width: 1.3,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? prefixText,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: const TextStyle(
        fontFamily: _bodyFont,
        fontSize: 13,
        color: _brown,
        height: 1.5,
      ),
      decoration: _inputDecoration(
        hint,
        prefixText: prefixText,
      ),
    );
  }

  Widget _sectionHeading(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: _headingFont,
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: _brown,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: _bodyFont,
            fontSize: 11,
            color: _muted,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _formSection({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: _beige,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(title, subtitle),
          const SizedBox(height: 21),
          child,
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedCategoryId,
      isExpanded: true,
      decoration: _inputDecoration(
        'Pilih kategori produk',
      ),
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: _muted,
      ),
      style: const TextStyle(
        fontFamily: _bodyFont,
        fontSize: 13,
        color: _brown,
      ),
      items: _categories.map((cat) {
        return DropdownMenuItem<int>(
          value: cat['id'],
          child: Text(
            cat['name'],
            style: const TextStyle(
              fontFamily: _bodyFont,
              fontSize: 13,
              color: _brown,
            ),
          ),
        );
      }).toList(),
      onChanged: (val) {
        setState(() {
          _selectedCategoryId = val;
        });
      },
    );
  }

  // ==========================================
  // PRODUCT IMAGE
  // ==========================================

  Widget _buildImagePicker(
    ImageProvider? imageProvider,
  ) {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 285,
        decoration: BoxDecoration(
          color: _beige,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFFE5D8CA),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: imageProvider == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 28,
                      color: _terracotta,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Pilih Foto Produk',
                    style: TextStyle(
                      fontFamily: _bodyFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _brown,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Ketuk untuk mengganti atau menambahkan foto',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: _bodyFont,
                      fontSize: 10,
                      color: _muted,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: imageProvider,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                          color: _muted,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 15,
                            color: _brown,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Ganti Foto',
                            style: TextStyle(
                              fontFamily: _bodyFont,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _brown,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _brown.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Product Preview',
                        style: TextStyle(
                          fontFamily: _bodyFont,
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ==========================================
  // INFORMATION FORM
  // ==========================================

  Widget _buildProductInformation({
    required bool compact,
  }) {
    return _formSection(
      title: 'Product Information',
      subtitle: 'Perbarui detail produk yang ditampilkan.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Nama Produk'),
          _textField(
            controller: _nameController,
            hint: 'Contoh: Crochet Teddy Bear',
          ),

          const SizedBox(height: 19),

          _buildLabel('Kategori Produk'),
          _buildCategoryDropdown(),

          const SizedBox(height: 19),

          // Harga dan stok menyesuaikan ukuran layar.
          LayoutBuilder(
            builder: (context, constraints) {
              final bool sideBySide = constraints.maxWidth > 420;

              if (sideBySide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Harga Produk'),
                          _textField(
                            controller: _priceController,
                            hint: 'Masukkan harga',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              CurrencyInputFormatter(),
                            ],
                            prefixText: 'Rp ',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Stok Produk'),
                          _textField(
                            controller: _stockController,
                            hint: 'Jumlah stok',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Harga Produk'),
                  _textField(
                    controller: _priceController,
                    hint: 'Masukkan harga',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyInputFormatter(),
                    ],
                    prefixText: 'Rp ',
                  ),
                  const SizedBox(height: 19),
                  _buildLabel('Stok Produk'),
                  _textField(
                    controller: _stockController,
                    hint: 'Jumlah stok',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 19),

          _buildLabel('Deskripsi Produk'),
          _textField(
            controller: _descController,
            hint: 'Ceritakan detail produk rajutan...',
            maxLines: 5,
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 51,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: _terracotta,
                disabledBackgroundColor:
                    _terracotta.withOpacity(0.5),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 21,
                      width: 21,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.save_outlined,
                          size: 18,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'SIMPAN PERUBAHAN',
                          style: TextStyle(
                            fontFamily: _bodyFont,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (_imageBytesPreview != null) {
      imageProvider = MemoryImage(_imageBytesPreview!);
    } else if (widget.product['image_url'] != null) {
      imageProvider = NetworkImage(widget.product['image_url']);
    }

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: _bodyFont,
        ),
        primaryTextTheme:
            Theme.of(context).primaryTextTheme.apply(
          fontFamily: _bodyFont,
        ),
      ),
      child: Scaffold(
        backgroundColor: _cream,

        appBar: AppBar(
          backgroundColor: _cream,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: _brown,
              size: 21,
            ),
          ),
          title: const Text(
            'Edit Produk',
            style: TextStyle(
              fontFamily: _bodyFont,
              color: _brown,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
        ),

        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;

              final bool isDesktop = width >= 950;
              final bool isTablet = width >= 600 && width < 950;

              final double maxContentWidth =
                  isDesktop ? 1120 : isTablet ? 760 : 520;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: width < 400 ? 17 : isDesktop ? 35 : 23,
                  vertical: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Edit Your Creation',
                                    style: TextStyle(
                                      fontFamily: _headingFont,
                                      fontSize: isDesktop ? 39 : 33,
                                      height: 1.1,
                                      fontWeight: FontWeight.w700,
                                      color: _brown,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  const Text(
                                    'Perbarui informasi dan tampilan produk '
                                    'KNOT & CO. agar selalu menarik.',
                                    style: TextStyle(
                                      fontFamily: _bodyFont,
                                      fontSize: 12,
                                      height: 1.7,
                                      color: _muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isDesktop)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _beige,
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.edit_note_rounded,
                                      size: 17,
                                      color: _terracotta,
                                    ),
                                    SizedBox(width: 7),
                                    Text(
                                      'PRODUCT EDITOR',
                                      style: TextStyle(
                                        fontFamily: _bodyFont,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.7,
                                        color: _brown,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 27),

                        // DESKTOP: TWO COLUMN LAYOUT
                        if (isDesktop)
                          Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 4,
                                child: Column(
                                  children: [
                                    _formSection(
                                      title: 'Product Image',
                                      subtitle:
                                          'Foto utama produk yang ditampilkan.',
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildImagePicker(
                                            imageProvider,
                                          ),
                                          const SizedBox(height: 13),
                                          const Row(
                                            children: [
                                              Icon(
                                                Icons.info_outline_rounded,
                                                size: 15,
                                                color: _muted,
                                              ),
                                              SizedBox(width: 7),
                                              Expanded(
                                                child: Text(
                                                  'Klik foto untuk menggantinya.',
                                                  style: TextStyle(
                                                    fontFamily: _bodyFont,
                                                    fontSize: 10,
                                                    color: _muted,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(17),
                                      decoration: BoxDecoration(
                                        color: _beige.withOpacity(0.65),
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                      child: const Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'PRODUCT MANAGEMENT',
                                            style: TextStyle(
                                              fontFamily: _bodyFont,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1,
                                              color: _terracotta,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'Pastikan setiap informasi produk '
                                            'sudah sesuai sebelum menyimpan '
                                            'perubahan.',
                                            style: TextStyle(
                                              fontFamily: _bodyFont,
                                              fontSize: 11,
                                              height: 1.7,
                                              color: _brown,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 20),

                              Expanded(
                                flex: 6,
                                child: _buildProductInformation(
                                  compact: false,
                                ),
                              ),
                            ],
                          )

                        // MOBILE & TABLET
                        else
                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              _formSection(
                                title: 'Product Image',
                                subtitle:
                                    'Tampilkan foto terbaik produkmu.',
                                child: _buildImagePicker(
                                  imageProvider,
                                ),
                              ),

                              const SizedBox(height: 16),

                              _buildProductInformation(
                                compact: true,
                              ),
                            ],
                          ),

                        const SizedBox(height: 25),

                        const Center(
                          child: Text(
                            'KNOT & CO.  •  Handmade with care',
                            style: TextStyle(
                              fontFamily: _bodyFont,
                              fontSize: 10,
                              letterSpacing: 0.5,
                              color: _muted,
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ==========================================
// CURRENCY FORMATTER - ORIGINAL
// ==========================================

class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final int value =
        int.parse(newValue.text.replaceAll('.', ''));

    final String newText = value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: newText.length,
      ),
    );
  }
}
