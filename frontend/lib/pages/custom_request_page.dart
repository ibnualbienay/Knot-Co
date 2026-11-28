
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';

class CustomRequestPage extends StatefulWidget {
  final String? initialTitle;

  const CustomRequestPage({
    super.key,
    this.initialTitle,
  });

  @override
  State<CustomRequestPage> createState() =>
      _CustomRequestPageState();
}

class _CustomRequestPageState extends State<CustomRequestPage> {
  late TextEditingController _titleController;

  final _descController = TextEditingController();
  final _budgetController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _imageFile;
  Uint8List? _imageBytesPreview;

  bool _isLoading = false;

  static const Color _cream = Color(0xFFFFF9F1);
  static const Color _terracotta = Color(0xFFB96848);
  static const Color _brown = Color(0xFF382D27);
  static const Color _beige = Color(0xFFF1E5D6);
  static const Color _mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.initialTitle != null
          ? 'Custom ${widget.initialTitle}'
          : '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  // PICK REFERENCE IMAGE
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

  // REMOVE REFERENCE IMAGE
  void _removeImage() {
    setState(() {
      _imageFile = null;
      _imageBytesPreview = null;
    });
  }

  // SUBMIT REQUEST
  Future<void> _submitRequest() async {
    if (_titleController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty ||
        _budgetController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data wajib diisi!'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final String cleanBudget =
        _budgetController.text.replaceAll('.', '');

    Uint8List? bytesToSend;

    if (_imageFile != null) {
      bytesToSend = await _imageFile!.readAsBytes();
    }

    final result = await ApiService.createCustomRequest(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      budget: cleanBudget,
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

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: _brown,
        ),
      );
    }
  }

  // SECTION LABEL
  Widget _buildLabel(String text, {bool optional = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'DMSans',
              color: _brown,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (optional) ...[
            const SizedBox(width: 7),
            const Text(
              'OPTIONAL',
              style: TextStyle(
                fontFamily: 'DMSans',
                color: _mutedBrown,
                fontSize: 9,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration(
    String hint, {
    Widget? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'DMSans',
        color: Color(0xFFAA9B90),
        fontSize: 12,
      ),
      prefix: prefix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _beige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _beige),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: _terracotta,
          width: 1.4,
        ),
      ),
    );
  }

  // REFERENCE IMAGE UPLOAD
  Widget _buildImageUpload() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 215,
        decoration: BoxDecoration(
          color: _beige.withOpacity(0.65),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: const Color(0xFFE3D3C2),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _imageBytesPreview == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 27,
                      color: _terracotta,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Upload Foto Referensi',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      color: _brown,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ketuk untuk memilih gambar dari galeri',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      color: _mutedBrown,
                      fontSize: 11,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    _imageBytesPreview!,
                    fit: BoxFit.cover,
                  ),

                  Positioned(
                    right: 12,
                    top: 12,
                    child: Row(
                      children: [
                        _imageActionButton(
                          icon: Icons.edit_outlined,
                          onTap: _pickImage,
                        ),
                        const SizedBox(width: 8),
                        _imageActionButton(
                          icon: Icons.close_rounded,
                          onTap: _removeImage,
                        ),
                      ],
                    ),
                  ),

                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Foto referensi dipilih',
                        style: TextStyle(
                          fontFamily: 'DMSans',
                          color: _brown,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _imageActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.93),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Icon(
            icon,
            color: _brown,
            size: 18,
          ),
        ),
      ),
    );
  }

  // FORM SECTION
  Widget _buildFormSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE
          _buildLabel('Mau Rajut Apa?'),

          TextField(
            controller: _titleController,
            style: const TextStyle(
              fontFamily: 'DMSans',
              color: _brown,
              fontSize: 13,
            ),
            decoration: _inputDecoration(
              'Contoh: Boneka beruang custom',
            ),
          ),

          const SizedBox(height: 23),

          // DESCRIPTION
          _buildLabel('Detail Permintaan'),

          TextField(
            controller: _descController,
            maxLines: 5,
            minLines: 4,
            style: const TextStyle(
              fontFamily: 'DMSans',
              color: _brown,
              fontSize: 13,
              height: 1.5,
            ),
            decoration: _inputDecoration(
              'Jelaskan warna, ukuran, bahan, '
              'model, dan detail lainnya...',
            ),
          ),

          const SizedBox(height: 23),

          // BUDGET
          _buildLabel('Budget Maksimal'),

          TextField(
            controller: _budgetController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              CurrencyInputFormatter(),
            ],
            style: const TextStyle(
              fontFamily: 'DMSans',
              color: _brown,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: _inputDecoration(
              'Masukkan budget kamu',
              prefix: const Text(
                'Rp ',
                style: TextStyle(
                  fontFamily: 'DMSans',
                  color: _brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HANDMADE INFORMATION
  Widget _buildInfoNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _beige.withOpacity(0.65),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'A LITTLE NOTE',
            style: TextStyle(
              fontFamily: 'DMSans',
              color: _terracotta,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Semakin detail informasi yang kamu berikan, '
            'semakin mudah kami memahami dan mewujudkan '
            'ide rajutanmu.',
            style: TextStyle(
              fontFamily: 'DMSans',
              color: _brown,
              fontSize: 12,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  // SUBMIT BUTTON
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitRequest,
        style: ElevatedButton.styleFrom(
          backgroundColor: _terracotta,
          disabledBackgroundColor:
              _terracotta.withOpacity(0.5),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 23,
                height: 23,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.send_rounded,
                    size: 17,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'KIRIM PERMINTAAN',
                    style: TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,

      // APP BAR
      appBar: AppBar(
        backgroundColor: _cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: _brown,
          ),
        ),
        title: const Text(
          'CUSTOM REQUEST',
          style: TextStyle(
            fontFamily: 'DMSans',
            color: _brown,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),

      // BODY
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double contentWidth =
              constraints.maxWidth > 650
                  ? 560
                  : double.infinity;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              30,
            ),
            child: Center(
              child: SizedBox(
                width: contentWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HEADER
                    const Text(
                      'Bring Your Idea\nto Life.',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        color: _brown,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        height: 1.05,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Punya ide rajutan sendiri? Ceritakan '
                      'detailnya dan kami akan membantu '
                      'mewujudkannya.',
                      style: TextStyle(
                        fontFamily: 'DMSans',
                        color: _mutedBrown,
                        fontSize: 12,
                        height: 1.8,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // REFERENCE IMAGE
                    _buildLabel(
                      'Foto Referensi',
                      optional: true,
                    ),

                    _buildImageUpload(),

                    const SizedBox(height: 25),

                    // FORM
                    _buildFormSection(),

                    const SizedBox(height: 18),

                    // NOTE
                    _buildInfoNote(),

                    const SizedBox(height: 25),

                    // SUBMIT
                    _buildSubmitButton(),

                    const SizedBox(height: 20),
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

// CURRENCY INPUT FORMATTER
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
