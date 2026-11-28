import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/api_service.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _phoneController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _ktpFile;
  Uint8List? _ktpBytes;
  bool _isLoading = false;

  // KNOT & CO. THEME
  static const Color cream = Color(0xFFFFF9F1);
  static const Color terracotta = Color(0xFFB96848);
  static const Color darkBrown = Color(0xFF382D27);
  static const Color softBeige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  // PICK IMAGE
  Future<void> _pickImage() async {
    if (!kIsWeb) {
      var cameraStatus = await Permission.camera.request();
      var storageStatus = await Permission.photos.request();

      if (cameraStatus.isDenied && storageStatus.isDenied) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Izin kamera dan galeri ditolak!"),
          ),
        );
        return;
      }
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Text(
                  'Pilih Foto KTP',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: darkBrown,
                  ),
                ),
              ),

              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: terracotta,
                ),
                title: const Text(
                  'Ambil dari Kamera',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 13,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  final XFile? pickedFile = await _picker.pickImage(
                    source: ImageSource.camera,
                  );

                  if (pickedFile != null) {
                    final bytes = await pickedFile.readAsBytes();

                    if (!mounted) return;

                    setState(() {
                      _ktpFile = pickedFile;
                      _ktpBytes = bytes;
                    });
                  }
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: terracotta,
                ),
                title: const Text(
                  'Pilih dari Galeri',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 13,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  final XFile? pickedFile = await _picker.pickImage(
                    source: ImageSource.gallery,
                  );

                  if (pickedFile != null) {
                    final bytes = await pickedFile.readAsBytes();

                    if (!mounted) return;

                    setState(() {
                      _ktpFile = pickedFile;
                      _ktpBytes = bytes;
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SUBMIT VERIFICATION
  void _submitVerification() async {
    if (_phoneController.text.isEmpty || _ktpBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No HP dan Foto KTP wajib diisi!"),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService.verifySeller(
      phoneNumber: _phoneController.text,
      imagePath: _ktpFile!.path,
      imageBytes: _ktpBytes!,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'])),
    );

    if (result['status']) {
      Navigator.pop(context, true);
    }
  }

  // SECTION TITLE
  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 23,
            fontWeight: FontWeight.w600,
            color: darkBrown,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            height: 1.6,
            color: mutedBrown,
          ),
        ),
      ],
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration() {
    return InputDecoration(
      hintText: 'Contoh: 081234567890',
      hintStyle: const TextStyle(
        color: mutedBrown,
        fontSize: 12,
      ),
      prefixIcon: const Icon(
        Icons.phone_outlined,
        color: terracotta,
        size: 20,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: softBeige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: softBeige),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: terracotta,
          width: 1.3,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: 'DMSans',
        ),
      ),
      child: Scaffold(
        backgroundColor: cream,

        appBar: AppBar(
          backgroundColor: cream,
          foregroundColor: darkBrown,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'Seller Verification',
            style: TextStyle(
              fontFamily: 'CormorantGaramond',
              fontSize: 23,
              fontWeight: FontWeight.w600,
              color: darkBrown,
            ),
          ),
        ),

        body: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 850;

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 35 : 22,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER CARD
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: softBeige,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 65,
                              height: 65,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.verified_user_outlined,
                                size: 32,
                                color: terracotta,
                              ),
                            ),

                            const SizedBox(height: 18),

                            const Text(
                              'Become a Seller',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontSize: 29,
                                fontWeight: FontWeight.w600,
                                color: darkBrown,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Lengkapi data berikut untuk mengajukan '
                              'verifikasi sebagai penjual KNOT & CO.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: mutedBrown,
                              ),
                            ),

                            const SizedBox(height: 13),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Text(
                                'KNOT & CO. SELLER PROGRAM',
                                style: TextStyle(
                                  color: terracotta,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // IDENTITY VERIFICATION
                      _buildSectionTitle(
                        'Identity Verification',
                        'Upload foto KTP yang jelas dan dapat dibaca.',
                      ),

                      const SizedBox(height: 17),

                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: double.infinity,
                          height: 210,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _ktpBytes == null
                                  ? const Color(0xFFE3D3C2)
                                  : terracotta,
                              width: 1.3,
                            ),
                          ),
                          child: _ktpBytes == null
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 40,
                                      color: terracotta,
                                    ),
                                    SizedBox(height: 13),
                                    Text(
                                      'Upload Foto KTP',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: darkBrown,
                                      ),
                                    ),
                                    SizedBox(height: 7),
                                    Text(
                                      'Ketuk untuk mengambil atau memilih foto',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: mutedBrown,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        _ktpBytes!,
                                        fit: BoxFit.contain,
                                      ),

                                      Positioned(
                                        right: 10,
                                        top: 10,
                                        child: Container(
                                          padding: const EdgeInsets.all(9),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            color: terracotta,
                                            size: 19,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // CONTACT INFORMATION
                      _buildSectionTitle(
                        'Contact Information',
                        'Masukkan nomor HP aktif yang dapat dihubungi.',
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          color: darkBrown,
                          fontSize: 13,
                        ),
                        decoration: _inputDecoration(),
                      ),

                      const SizedBox(height: 30),

                      // SUBMIT BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : _submitVerification,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: terracotta,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                terracotta.withOpacity(0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'SUBMIT VERIFICATION',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                    SizedBox(width: 9),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 17,
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // FOOTER
                      Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              color: mutedBrown,
                              size: 18,
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Your information will be used for seller '
                              'verification.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                color: mutedBrown,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 17),

                            const Text(
                              'A COLLECTION OF THINGS MADE WITH CARE.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 8,
                                letterSpacing: 1.2,
                                color: mutedBrown,
                              ),
                            ),
                          ],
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
    );
  }
}