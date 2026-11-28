import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'login_page.dart';
import 'verification_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  XFile? _imageFile;
  Uint8List? _imageBytesPreview;
  String? _currentImageUrl;

  bool _isLoading = true;
  bool _isEditing = false;
  bool _isVerified = false;
  String _role = '';

  // KNOT & CO. THEME
  static const Color cream = Color(0xFFFFF9F1);
  static const Color terracotta = Color(0xFFB96848);
  static const Color darkBrown = Color(0xFF382D27);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    final result = await ApiService.getProfile();

    if (!mounted) return;

    if (result['status']) {
      final user = result['data'];

      setState(() {
        _usernameController.text = user['username'] ?? '';
        _bioController.text = user['bio'] ?? '';
        _currentImageUrl = user['profile_picture'];
        _isVerified =
            user['is_verified'] == 1 || user['is_verified'] == true;
        _role = user['role'] ?? 'customer';
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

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
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: terracotta,
                ),
                title: const Text(
                  'Ambil dari Kamera',
                  style: TextStyle(color: darkBrown),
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
                      _imageFile = pickedFile;
                      _imageBytesPreview = bytes;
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
                  style: TextStyle(color: darkBrown),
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
                      _imageFile = pickedFile;
                      _imageBytesPreview = bytes;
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

  void _saveProfile() async {
    setState(() => _isLoading = true);

    Uint8List? bytesToSend;

    if (_imageFile != null) {
      bytesToSend = await _imageFile!.readAsBytes();
    }

    final result = await ApiService.updateProfile(
      username: _usernameController.text,
      bio: _bioController.text,
      address: "",
      imagePath: _imageFile?.path,
      imageBytes: bytesToSend,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['status']
              ? "Profil berhasil diupdate!"
              : result['message'],
        ),
        backgroundColor: result['status'] ? terracotta : darkBrown,
      ),
    );

    if (result['status']) {
      setState(() {
        _imageFile = null;
        _imageBytesPreview = null;
        _isEditing = false;
      });

      _loadProfile();
    }
  }

  void _cancelEdit() {
    _loadProfile();

    setState(() {
      _imageFile = null;
      _imageBytesPreview = null;
      _isEditing = false;
    });
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    );
  }

  Widget _buildAvatar(double size) {
    ImageProvider? imageProvider;

    if (_imageBytesPreview != null) {
      imageProvider = MemoryImage(_imageBytesPreview!);
    } else if (_currentImageUrl != null &&
        _currentImageUrl!.isNotEmpty) {
      imageProvider = NetworkImage(_currentImageUrl!);
    }

    return GestureDetector(
      onTap: _isEditing ? _pickImage : null,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: beige,
              border: Border.all(
                color: Colors.white,
                width: 5,
              ),
              boxShadow: [
                BoxShadow(
                  color: darkBrown.withOpacity(0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: imageProvider != null
                  ? Image(
                      image: imageProvider,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          size: 55,
                          color: terracotta,
                        );
                      },
                    )
                  : Icon(
                      Icons.person,
                      size: size * 0.55,
                      color: terracotta,
                    ),
            ),
          ),
          if (_isEditing)
            Container(
              padding: const EdgeInsets.all(9),
              decoration: const BoxDecoration(
                color: terracotta,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 18,
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = terracotta,
    Color? backgroundColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: beige),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 14,
          color: mutedBrown,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildEditField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: darkBrown,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            color: darkBrown,
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: mutedBrown,
              fontSize: 12,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: beige),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: beige),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: terracotta,
                width: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: terracotta),
      );
    }

    return Container(
      color: cream,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 650;
          final contentWidth = isWide ? 560.0 : double.infinity;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 30 : 20,
              vertical: 28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: contentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'My Account',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontSize: 29,
                        fontWeight: FontWeight.w600,
                        color: darkBrown,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Kelola informasi akun KNOT & CO kamu.',
                      style: TextStyle(
                        color: mutedBrown,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // PROFILE CARD
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: beige),
                      ),
                      child: Column(
                        children: [
                          _buildAvatar(isWide ? 120 : 110),

                          const SizedBox(height: 20),

                          if (!_isEditing) ...[
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 7,
                              children: [
                                Text(
                                  _usernameController.text.isEmpty
                                      ? "Tanpa Nama"
                                      : _usernameController.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontSize: 25,
                                    fontWeight: FontWeight.w600,
                                    color: darkBrown,
                                  ),
                                ),
                                if (_isVerified)
                                  const Icon(
                                    Icons.verified,
                                    color: terracotta,
                                    size: 21,
                                  ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Text(
                              _bioController.text.isEmpty
                                  ? "Belum ada bio."
                                  : _bioController.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.6,
                                color: mutedBrown,
                              ),
                            ),
                          ] else ...[
                            const Text(
                              'Ganti Foto Profil',
                              style: TextStyle(
                                color: terracotta,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // EDIT PROFILE
                    if (_isEditing) ...[
                      _buildEditField(
                        label: 'Nama / Username',
                        controller: _usernameController,
                        hint: 'Masukkan nama',
                      ),

                      const SizedBox(height: 20),

                      _buildEditField(
                        label: 'Bio',
                        controller: _bioController,
                        hint: 'Ceritakan tentang dirimu...',
                        maxLines: 4,
                      ),

                      const SizedBox(height: 25),

                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: terracotta,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'SIMPAN PERUBAHAN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      TextButton(
                        onPressed: _cancelEdit,
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            color: mutedBrown,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ] else ...[
                      // SELLER VERIFICATION
                      if (_role == 'owner' && !_isVerified) ...[
                        Container(
                          padding: const EdgeInsets.all(17),
                          decoration: BoxDecoration(
                            color: beige,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: beige),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    color: terracotta,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Akun Belum Terverifikasi',
                                      style: TextStyle(
                                        color: darkBrown,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              const Text(
                                'Verifikasi identitas untuk meningkatkan kepercayaan pembeli.',
                                style: TextStyle(
                                  color: mutedBrown,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 14),

                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final res = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const VerificationPage(),
                                      ),
                                    );

                                    if (res == true) {
                                      _loadProfile();
                                    }
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: terracotta,
                                    side: const BorderSide(
                                      color: terracotta,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Verifikasi Sekarang',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],

                      // EDIT BUTTON
                      SizedBox(
                        height: 49,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() => _isEditing = true);
                          },
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                          ),
                          label: const Text(
                            'Edit Profil',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: terracotta,
                            side: const BorderSide(color: terracotta),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ACCOUNT SETTINGS
                      const Text(
                        'Pengaturan Akun',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          color: darkBrown,
                          fontSize: 23,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 14),

                      _buildMenuItem(
                        icon: Icons.logout,
                        title: 'Logout',
                        iconColor: terracotta,
                        backgroundColor: Colors.white,
                        onTap: _logout,
                      ),
                    ],

                    const SizedBox(height: 20),

                    // HANDMADE NOTE
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: beige,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            color: terracotta,
                            size: 22,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Made with love',
                                  style: TextStyle(
                                    color: darkBrown,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Setiap rajutan memiliki sentuhan kreativitas dan dibuat dengan penuh perhatian.',
                                  style: TextStyle(
                                    color: mutedBrown,
                                    fontSize: 11,
                                    height: 1.6,
                                  ),
                                ),
                              ],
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
    );
  }
}