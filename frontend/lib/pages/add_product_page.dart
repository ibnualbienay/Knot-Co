
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _imageFile;
  Uint8List? _imageBytesPreview;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _categories = [
    {'id': 1, 'name': 'Baju Rajut'},
    {'id': 2, 'name': 'Karakter Rajut'},
    {'id': 3, 'name': 'Topi & Aksesoris'},
    {'id': 4, 'name': 'Tas Rajutan'},
  ];

  int? _selectedCategoryId;

  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _brown = Color(0xFF382D27);
  static const Color _beige = Color(0xFFF1E5D6);
  static const Color _muted = Color(0xFF968477);

  static const String _headingFont = 'CormorantGaramond';
  static const String _bodyFont = 'DMSans';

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

  void _removeImage() {
    setState(() {
      _imageFile = null;
      _imageBytesPreview = null;
    });
  }

  Future<void> _submitProduct() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _stockController.text.isEmpty ||
        _descController.text.isEmpty ||
        _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Semua data wajib diisi bree!",
            style: TextStyle(fontFamily: _bodyFont),
          ),
        ),
      );
      return;
    }

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Gambar produk wajib dipilih!",
            style: TextStyle(fontFamily: _bodyFont),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String cleanPrice =
          _priceController.text.replaceAll('.', '');

      final bytes = await _imageFile!.readAsBytes();

      final result = await ApiService.createProduct(
        name: _nameController.text,
        price: cleanPrice,
        stock: _stockController.text,
        description: _descController.text,
        categoryId: _selectedCategoryId.toString(),
        imagePath: _imageFile!.path,
        imageBytes: bytes,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['status']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'],
              style: const TextStyle(fontFamily: _bodyFont),
            ),
            backgroundColor: _terracotta,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'],
              style: const TextStyle(fontFamily: _bodyFont),
            ),
            backgroundColor: _brown,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Terjadi kesalahan. Coba lagi ya.",
            style: TextStyle(fontFamily: _bodyFont),
          ),
          backgroundColor: _brown,
        ),
      );
    }
  }

  Widget _sectionHeading(String title, String subtitle) {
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
            fontSize: 12,
            color: _muted,
            height: 1.5,
          ),
        ),
      ],
    );
  }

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
              style: TextStyle(color: _terracotta),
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
        color: _brown,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      filled: true,
      fillColor: const Color(0xFFFFFDF9),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _beige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _beige),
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

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _imageBytesPreview == null ? _pickImage : null,
      child: Container(
        width: double.infinity,
        height: 205,
        decoration: BoxDecoration(
          color: _beige,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE5D8CA),
          ),
        ),
        child: _imageBytesPreview == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 35,
                    color: _terracotta,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Upload Foto Produk',
                    style: TextStyle(
                      fontFamily: _bodyFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _brown,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Ketuk untuk memilih gambar',
                    style: TextStyle(
                      fontFamily: _bodyFont,
                      fontSize: 11,
                      color: _muted,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      _imageBytesPreview!,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Row(
                        children: [
                          _imageButton(
                            Icons.edit_outlined,
                            _pickImage,
                          ),
                          const SizedBox(width: 7),
                          _imageButton(
                            Icons.delete_outline_rounded,
                            _removeImage,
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

  Widget _imageButton(
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.94),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 18,
          color: _brown,
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
      value: _selectedCategoryId,
      isExpanded: true,
      decoration: _inputDecoration('Pilih kategori produk'),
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
      onChanged: (value) {
        setState(() {
          _selectedCategoryId = value;
        });
      },
    );
  }

  Widget _formSection({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(title, subtitle),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          'Tambah Produk',
          style: TextStyle(
            fontFamily: _bodyFont,
            color: _brown,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth =
              constraints.maxWidth > 650 ? 540.0 : double.infinity;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
            child: Center(
              child: SizedBox(
                width: contentWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Your Creation',
                      style: TextStyle(
                        fontFamily: _headingFont,
                        fontSize: 34,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: _brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tambahkan hasil rajutan terbaru ke etalase '
                      'KNOT & CO.',
                      style: TextStyle(
                        fontFamily: _bodyFont,
                        fontSize: 12,
                        height: 1.6,
                        color: _muted,
                      ),
                    ),
                    const SizedBox(height: 25),

                    _formSection(
                      title: 'Product Image',
                      subtitle:
                          'Tampilkan hasil rajutan terbaikmu.',
                      child: _buildImagePicker(),
                    ),

                    const SizedBox(height: 15),

                    _formSection(
                      title: 'Product Information',
                      subtitle:
                          'Lengkapi informasi produk yang ingin '
                          'ditampilkan.',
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

                          _buildLabel('Harga Produk'),
                          _textField(
                            controller: _priceController,
                            hint: 'Masukkan harga produk',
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
                            hint: 'Masukkan jumlah stok',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),

                          const SizedBox(height: 19),

                          _buildLabel('Deskripsi Produk'),
                          _textField(
                            controller: _descController,
                            hint:
                                'Ceritakan detail produk rajutan...',
                            maxLines: 4,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed:
                            _isLoading ? null : _submitProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _terracotta,
                          disabledBackgroundColor:
                              _terracotta.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
                            : const Text(
                                'SIMPAN PRODUK',
                                style: TextStyle(
                                  fontFamily: _bodyFont,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 13),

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
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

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
