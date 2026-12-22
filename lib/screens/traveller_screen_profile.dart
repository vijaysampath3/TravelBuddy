import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/traveller_registration_data.dart';
import '../services/auth_scope.dart';
import '../theme/app_theme.dart';
import 'screen1_login.dart';

class TravellerProfileScreen extends StatefulWidget {
  final TravellerRegistrationData data;
  final VoidCallback? onBackToHome;
  final VoidCallback? onGoToReels;

  const TravellerProfileScreen({
    super.key,
    required this.data,
    this.onBackToHome,
    this.onGoToReels,
  });

  @override
  State<TravellerProfileScreen> createState() => _TravellerProfileScreenState();
}

class _TravellerProfileScreenState extends State<TravellerProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _notificationsEnabled = true;
  bool _locationSharingEnabled = true;

  final List<Map<String, String>> _coTravellers = [
    {'name': 'Ananya Rao', 'relation': 'Family', 'age': '26 • Female'},
    {'name': 'Rohan Verma', 'relation': 'Friend', 'age': '29 • Male'},
  ];

  @override
  void initState() {
    super.initState();
    // Ensure sensible defaults if fields are empty during quick login
    if (widget.data.fullName.isEmpty) {
      widget.data.fullName = 'Elena Rostova';
    }
    if (widget.data.email.isEmpty) {
      widget.data.email = 'elena.rostova@travelbuddy.com';
    }
    if (widget.data.phoneNumber.isEmpty) {
      widget.data.phoneNumber = '98765 43210';
    }
    if (widget.data.nationality.isEmpty) {
      widget.data.nationality = 'Indian';
    }
    if (widget.data.gender.isEmpty) {
      widget.data.gender = 'Female';
    }
    if (widget.data.dateOfBirth == null) {
      widget.data.dateOfBirth = DateTime(1998, 5, 14);
    }
    if (widget.data.passportExpiryDate == null) {
      widget.data.passportExpiryDate = DateTime(2031, 8, 22);
    }
    if (widget.data.languagesKnown.isEmpty) {
      widget.data.languagesKnown = ['English', 'Hindi', 'Telugu'];
    }
    if (widget.data.interests.isEmpty) {
      widget.data.interests = ['Beaches', 'Photography', 'Local Food'];
    }
  }

  double get _completionPercent {
    int filled = 0;
    const int total = 8;
    if (widget.data.profileImagePath.isNotEmpty) filled++;
    if (widget.data.fullName.trim().isNotEmpty) filled++;
    if (widget.data.email.trim().isNotEmpty) filled++;
    if (widget.data.phoneNumber.trim().isNotEmpty) filled++;
    if (widget.data.dateOfBirth != null) filled++;
    if (widget.data.passportNumber.trim().isNotEmpty) filled++;
    if (widget.data.emergencyContactPhone.trim().isNotEmpty) filled++;
    if (widget.data.bio.trim().isNotEmpty) filled++;
    return filled / total;
  }

  String _formatDate(DateTime? d) {
    if (d == null) return 'Not set';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: AppTheme.sans(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: isError ? AppTheme.primaryRed : AppTheme.darkNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 14,
          left: 20,
          right: 20,
        ),
        duration: const Duration(milliseconds: 2200),
      ),
    );
  }

  // ==================== IMAGE PICKER (GALLERY & SELFIE CAMERA) ====================

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: const BoxDecoration(
          color: Color(0xFFFFFBF7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.softBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Update Profile Photo',
                style: AppTheme.serif(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose a photo from your gallery or snap a quick selfie.',
                textAlign: TextAlign.center,
                style: AppTheme.sans(fontSize: 12, color: AppTheme.slateText),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _PhotoSourceOption(
                      icon: Icons.camera_alt_rounded,
                      label: 'Take a Selfie',
                      subtitle: 'Front Camera',
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickProfileImage(
                          source: ImageSource.camera,
                          preferredCamera: CameraDevice.front,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PhotoSourceOption(
                      icon: Icons.photo_library_rounded,
                      label: 'From Gallery',
                      subtitle: 'Choose Image',
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickProfileImage(source: ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
              if (widget.data.profileImagePath.isNotEmpty) ...[
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    setState(() => widget.data.profileImagePath = '');
                    _showSnack('Profile photo removed');
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.primaryRed,
                    size: 18,
                  ),
                  label: Text(
                    'Remove Current Photo',
                    style: AppTheme.sans(
                      color: AppTheme.primaryRed,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _requestMediaPermission(ImageSource source) async {
    if (!Platform.isAndroid && !Platform.isIOS) return true;

    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (status.isGranted || status.isLimited) return true;
        if (status.isPermanentlyDenied) {
          _showPermissionSettingsDialog(
            title: 'Camera Permission Needed',
            message:
                'Please allow camera access in app settings so you can take a selfie for your Travel Buddy profile.',
          );
          return false;
        }
        _showSnack('Camera permission is required to take a selfie.', isError: true);
        return false;
      }

      // Gallery: Android 13+ uses Permission.photos (READ_MEDIA_IMAGES);
      // Android 12 and below uses Permission.storage (READ_EXTERNAL_STORAGE).
      PermissionStatus status = await Permission.photos.request();
      if (status.isGranted || status.isLimited) return true;

      if (Platform.isAndroid) {
        final storageStatus = await Permission.storage.request();
        if (storageStatus.isGranted || storageStatus.isLimited) return true;
        if (status.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
          _showPermissionSettingsDialog(
            title: 'Gallery Permission Needed',
            message:
                'Please allow photos & media access in app settings to choose a profile image from your mobile gallery.',
          );
          return false;
        }
      } else if (status.isPermanentlyDenied) {
        _showPermissionSettingsDialog(
          title: 'Photos Permission Needed',
          message:
              'Please allow Photos access in Settings to choose a profile image.',
        );
        return false;
      }

      _showSnack('Gallery permission is required to pick an image.', isError: true);
      return false;
    } on MissingPluginException {
      _showSnack(
        'Please stop and rebuild the app (flutter run) to enable camera & gallery permissions.',
        isError: true,
      );
      return false;
    } catch (_) {
      // Fall through and let image_picker / system photo picker attempt to open
      return true;
    }
  }

  void _showPermissionSettingsDialog({
    required String title,
    required String message,
  }) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFBF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          title,
          style: AppTheme.serif(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkNavy,
          ),
        ),
        content: Text(
          message,
          style: AppTheme.sans(fontSize: 13, color: AppTheme.slateText, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: AppTheme.sans(color: AppTheme.slateText, fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOrange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: Text(
              'Open Settings',
              style: AppTheme.sans(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProfileImage({
    required ImageSource source,
    CameraDevice preferredCamera = CameraDevice.rear,
  }) async {
    final allowed = await _requestMediaPermission(source);
    if (!allowed) return;

    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        preferredCameraDevice: preferredCamera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      if (!mounted) return;
      setState(() {
        widget.data.profileImagePath = picked.path;
      });
      _showSnack(
        source == ImageSource.camera
            ? 'Selfie updated successfully!'
            : 'Profile photo updated from gallery!',
      );
    } on MissingPluginException {
      _showSnack(
        'Native plugin not loaded. Please do a full rebuild (flutter run), not hot reload.',
        isError: true,
      );
    } on PlatformException catch (e) {
      _showSnack(
        e.message ??
            (source == ImageSource.camera
                ? 'Could not open camera.'
                : 'Could not open gallery.'),
        isError: true,
      );
    } catch (e) {
      _showSnack(
        source == ImageSource.camera
            ? 'Could not open camera: $e'
            : 'Could not open gallery: $e',
        isError: true,
      );
    }
  }

  // ==================== EDIT MODALS ====================

  void _openEditPersonalDetailsSheet() {
    final nameCtrl = TextEditingController(text: widget.data.fullName);
    final emailCtrl = TextEditingController(text: widget.data.email);
    final phoneCtrl = TextEditingController(text: widget.data.phoneNumber);
    final nationalityCtrl = TextEditingController(text: widget.data.nationality);
    final cityCtrl = TextEditingController(text: widget.data.homeCity);
    final bioCtrl = TextEditingController(text: widget.data.bio);
    String gender = widget.data.gender.isNotEmpty ? widget.data.gender : 'Female';
    DateTime? dob = widget.data.dateOfBirth;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.86,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFBF7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.softBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Edit Personal Details',
                        style: AppTheme.serif(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded, color: AppTheme.slateText),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSheetField('Full Name', nameCtrl, Icons.person_outline_rounded),
                        _buildSheetField('Email Address', emailCtrl, Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress),
                        _buildSheetField('Mobile Number (${widget.data.countryCode})', phoneCtrl,
                            Icons.phone_outlined,
                            keyboardType: TextInputType.phone),
                        _buildSheetField('Home City', cityCtrl, Icons.location_city_rounded),
                        _buildSheetField('Nationality', nationalityCtrl, Icons.public_rounded),
                        const SizedBox(height: 6),
                        Text(
                          'Date of Birth',
                          style: AppTheme.sans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: dob ?? DateTime(1998, 5, 14),
                              firstDate: DateTime(1930),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setSheetState(() => dob = picked);
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(
                              color: AppTheme.inputBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppTheme.softBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.cake_outlined,
                                    color: AppTheme.primaryOrange, size: 19),
                                const SizedBox(width: 10),
                                Text(
                                  _formatDate(dob),
                                  style: AppTheme.sans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Gender',
                          style: AppTheme.sans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: ['Male', 'Female', 'Other'].map((g) {
                            final selected = gender == g;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setSheetState(() => gender = g),
                                child: Container(
                                  margin: EdgeInsets.only(right: g != 'Other' ? 8 : 0),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppTheme.primaryOrange.withValues(alpha: 0.14)
                                        : AppTheme.inputBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? AppTheme.primaryOrange
                                          : AppTheme.softBorder,
                                      width: selected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      g,
                                      style: AppTheme.sans(
                                        fontSize: 12.5,
                                        fontWeight:
                                            selected ? FontWeight.bold : FontWeight.w500,
                                        color: selected
                                            ? AppTheme.primaryOrange
                                            : AppTheme.darkNavy,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        _buildSheetField(
                          'Short Travel Bio',
                          bioCtrl,
                          Icons.edit_note_rounded,
                          maxLines: 2,
                          hint: 'e.g. Solo explorer loving beaches & coastal food',
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryOrange,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                widget.data.fullName = nameCtrl.text.trim();
                                widget.data.email = emailCtrl.text.trim();
                                widget.data.phoneNumber = phoneCtrl.text.trim();
                                widget.data.nationality = nationalityCtrl.text.trim();
                                widget.data.homeCity = cityCtrl.text.trim();
                                widget.data.bio = bioCtrl.text.trim();
                                widget.data.gender = gender;
                                widget.data.dateOfBirth = dob;
                              });
                              Navigator.pop(ctx);
                              _showSnack('Personal details saved!');
                            },
                            child: Text(
                              'Save Changes',
                              style: AppTheme.sans(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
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

  void _openEditPassportSheet() {
    final numberCtrl = TextEditingController(text: widget.data.passportNumber);
    final countryCtrl = TextEditingController(text: widget.data.issuingCountry);
    DateTime? expiry = widget.data.passportExpiryDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFBF7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.softBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Passport & KYC Details',
                  style: AppTheme.serif(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 14),
                _buildSheetField('Passport Number', numberCtrl, Icons.badge_outlined),
                _buildSheetField('Issuing Country', countryCtrl, Icons.flag_outlined),
                Text(
                  'Expiry Date',
                  style: AppTheme.sans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: expiry ?? DateTime(2031, 8, 22),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2045),
                    );
                    if (picked != null) {
                      setSheetState(() => expiry = picked);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: AppTheme.inputBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.softBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_rounded,
                            color: AppTheme.primaryOrange, size: 19),
                        const SizedBox(width: 10),
                        Text(
                          _formatDate(expiry),
                          style: AppTheme.sans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        widget.data.passportNumber = numberCtrl.text.trim();
                        widget.data.issuingCountry = countryCtrl.text.trim();
                        widget.data.passportExpiryDate = expiry;
                      });
                      Navigator.pop(ctx);
                      _showSnack('Passport details updated!');
                    },
                    child: Text(
                      'Update Passport',
                      style: AppTheme.sans(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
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

  void _openEditEmergencyContactSheet() {
    final nameCtrl = TextEditingController(text: widget.data.emergencyContactName);
    final phoneCtrl = TextEditingController(text: widget.data.emergencyContactPhone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBF7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.softBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Emergency Contact',
                style: AppTheme.serif(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Notified automatically along with live GPS during an SOS alert.',
                style: AppTheme.sans(fontSize: 12, color: AppTheme.slateText),
              ),
              const SizedBox(height: 14),
              _buildSheetField('Contact Name', nameCtrl, Icons.person_outline_rounded,
                  hint: 'e.g. Mom / Spouse / Friend'),
              _buildSheetField('Phone Number', phoneCtrl, Icons.call_outlined,
                  keyboardType: TextInputType.phone, hint: '+91 98765 00000'),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      widget.data.emergencyContactName = nameCtrl.text.trim();
                      widget.data.emergencyContactPhone = phoneCtrl.text.trim();
                    });
                    Navigator.pop(ctx);
                    _showSnack('Emergency contact saved!');
                  },
                  child: Text(
                    'Save Emergency Contact',
                    style: AppTheme.sans(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditPreferencesSheet() {
    final purposes = [
      'Leisure / Tourism',
      'Adventure',
      'Solo Explorer',
      'Family Trip',
      'Business',
    ];
    final seats = ['Window', 'Aisle', 'Middle'];
    final meals = ['No Preference', 'Veg', 'Non-Veg', 'Vegan', 'Jain'];

    String purpose = widget.data.travelPurpose;
    String seat = widget.data.preferredSeat;
    String meal = widget.data.mealPreference;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFBF7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.softBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Travel Preferences',
                style: AppTheme.serif(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Travel Style',
                style: AppTheme.sans(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: purposes.map((p) {
                  final sel = purpose == p;
                  return _buildSelectableChip(
                    label: p,
                    selected: sel,
                    onTap: () => setSheetState(() => purpose = p),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'Seat Preference',
                style: AppTheme.sans(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: seats.map((s) {
                  final sel = seat == s;
                  return _buildSelectableChip(
                    label: s,
                    selected: sel,
                    onTap: () => setSheetState(() => seat = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Text(
                'Meal Preference',
                style: AppTheme.sans(fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: meals.map((m) {
                  final sel = meal == m;
                  return _buildSelectableChip(
                    label: m,
                    selected: sel,
                    onTap: () => setSheetState(() => meal = m),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryOrange,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      widget.data.travelPurpose = purpose;
                      widget.data.preferredSeat = seat;
                      widget.data.mealPreference = meal;
                    });
                    Navigator.pop(ctx);
                    _showSnack('Travel preferences updated!');
                  },
                  child: Text(
                    'Save Preferences',
                    style: AppTheme.sans(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openCoTravellersSheet() {
    final nameCtrl = TextEditingController();
    final relCtrl = TextEditingController(text: 'Friend');
    final ageCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFBF7),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.softBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Saved Co-Travellers',
                  style: AppTheme.serif(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 12),
                ..._coTravellers.asMap().entries.map((entry) {
                  final i = entry.key;
                  final person = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.inputBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.softBorder),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppTheme.iconBoxBg,
                          child: Text(
                            person['name']![0].toUpperCase(),
                            style: AppTheme.sans(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                person['name']!,
                                style: AppTheme.sans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              Text(
                                '${person['relation']} • ${person['age']}',
                                style: AppTheme.sans(
                                  fontSize: 11.5,
                                  color: AppTheme.slateText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: AppTheme.slateText, size: 19),
                          onPressed: () {
                            setState(() => _coTravellers.removeAt(i));
                            setSheetState(() {});
                          },
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Text(
                  'Add New Co-Traveller',
                  style: AppTheme.sans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildSheetField('Name', nameCtrl, Icons.person_outline_rounded,
                          compact: true),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSheetField('Age', ageCtrl, Icons.cake_outlined,
                          compact: true, keyboardType: TextInputType.number),
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryOrange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      setState(() {
                        _coTravellers.add({
                          'name': nameCtrl.text.trim(),
                          'relation': relCtrl.text.trim().isEmpty
                              ? 'Companion'
                              : relCtrl.text.trim(),
                          'age': ageCtrl.text.trim().isEmpty
                              ? 'Adult'
                              : '${ageCtrl.text.trim()} yrs',
                        });
                      });
                      nameCtrl.clear();
                      ageCtrl.clear();
                      setSheetState(() {});
                    },
                    icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                    label: Text(
                      'Add Co-Traveller',
                      style: AppTheme.sans(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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

  void _openBookingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: const BoxDecoration(
          color: Color(0xFFFFFBF7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.softBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'My Trips & Bookings',
              style: AppTheme.serif(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 12),
            _buildBookingTile(
              title: 'Araku Valley Day Tour',
              date: '24 Dec 2026 • 2 Travellers',
              status: 'Upcoming',
              statusColor: const Color(0xFF15803D),
              icon: Icons.terrain_rounded,
            ),
            _buildBookingTile(
              title: 'Rushikonda Water Sports Pass',
              date: '26 Dec 2026 • Confirmed',
              status: 'Booked',
              statusColor: AppTheme.primaryOrange,
              icon: Icons.surfing_rounded,
            ),
            _buildBookingTile(
              title: 'The Park Beachfront Stay',
              date: 'Completed • Nov 2026',
              status: 'Completed',
              statusColor: AppTheme.slateText,
              icon: Icons.hotel_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingTile({
    required String title,
    required String date,
    required String status,
    required Color statusColor,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.softBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.iconBoxBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primaryOrange, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.sans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
                Text(
                  date,
                  style: AppTheme.sans(fontSize: 11.5, color: AppTheme.slateText),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: AppTheme.sans(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final hasImage = widget.data.profileImagePath.isNotEmpty &&
        File(widget.data.profileImagePath).existsSync();
    final percent = _completionPercent;
    final percentInt = (percent * 100).round();

    return ColoredBox(
      color: const Color(0xFFFAEEE2),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.only(bottom: bottomInset + 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SCENIC HEADER + AVATAR + BADGES
            _buildHeader(hasImage),

            const SizedBox(height: 14),

            // 2. PROFILE COMPLETION CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Profile Completion',
                          style: AppTheme.sans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        Text(
                          '$percentInt%',
                          style: AppTheme.sans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: percentInt == 100
                                ? const Color(0xFF15803D)
                                : AppTheme.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFF3E2D2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          percentInt == 100
                              ? const Color(0xFF16A34A)
                              : AppTheme.primaryOrange,
                        ),
                      ),
                    ),
                    if (percentInt < 100) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: widget.data.profileImagePath.isEmpty
                            ? _showImagePickerSheet
                            : _openEditEmergencyContactSheet,
                        child: Text(
                          widget.data.profileImagePath.isEmpty
                              ? 'Add a selfie or gallery photo to boost trust →'
                              : widget.data.emergencyContactPhone.isEmpty
                                  ? 'Add an emergency contact for safer travels →'
                                  : 'Add a short travel bio to complete your profile →',
                          style: AppTheme.sans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 3. QUICK STATS ROW (BookMyTrip style)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      value: '4',
                      label: 'My Trips',
                      icon: Icons.luggage_rounded,
                      onTap: _openBookingsSheet,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      value: '7',
                      label: 'Wishlist',
                      icon: Icons.favorite_rounded,
                      onTap: () => _showSnack('7 saved destinations in Wishlist'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatCard(
                      value: '${widget.data.rewardPoints}',
                      label: 'TB Points',
                      icon: Icons.stars_rounded,
                      onTap: () => _showSnack(
                        '${widget.data.membershipTier} • Redeem points on tours & cabs!',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 4. PERSONAL DETAILS CARD
            _buildSectionHeader(
              title: 'Personal Details',
              actionLabel: 'Edit',
              onAction: _openEditPersonalDetailsSheet,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    _buildInfoRow(
                      Icons.person_outline_rounded,
                      'Full Name',
                      widget.data.fullName,
                    ),
                    _divider(),
                    _buildInfoRow(
                      Icons.email_outlined,
                      'Email',
                      widget.data.email,
                    ),
                    _divider(),
                    _buildInfoRow(
                      Icons.phone_outlined,
                      'Mobile',
                      '${widget.data.countryCode} ${widget.data.phoneNumber}',
                    ),
                    _divider(),
                    _buildInfoRow(
                      Icons.cake_outlined,
                      'Date of Birth',
                      _formatDate(widget.data.dateOfBirth),
                    ),
                    _divider(),
                    _buildInfoRow(
                      Icons.wc_rounded,
                      'Gender & Nationality',
                      '${widget.data.gender} • ${widget.data.nationality}',
                    ),
                    _divider(),
                    _buildInfoRow(
                      Icons.location_city_rounded,
                      'Home City',
                      widget.data.homeCity.isNotEmpty
                          ? widget.data.homeCity
                          : 'Not set',
                    ),
                    if (widget.data.bio.isNotEmpty) ...[
                      _divider(),
                      _buildInfoRow(
                        Icons.edit_note_rounded,
                        'Bio',
                        widget.data.bio,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 5. PASSPORT & KYC VERIFICATION
            _buildSectionHeader(
              title: 'Passport & Verification',
              actionLabel: 'Update',
              onAction: _openEditPassportSheet,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.verified_user_rounded,
                            color: Color(0xFF16A34A),
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.data.passportNumber,
                                style: AppTheme.sans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              Text(
                                '${widget.data.issuingCountry} • Exp: ${_formatDate(widget.data.passportExpiryDate)}',
                                style: AppTheme.sans(
                                  fontSize: 11.5,
                                  color: AppTheme.slateText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.data.isPassportVerified
                                ? 'Verified'
                                : 'Pending',
                            style: AppTheme.sans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 6. EMERGENCY CONTACT CARD
            _buildSectionHeader(
              title: 'Emergency Contact',
              actionLabel: widget.data.emergencyContactPhone.isEmpty ? 'Add' : 'Edit',
              onAction: _openEditEmergencyContactSheet,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: _openEditEmergencyContactSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: _cardDecoration(),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.emergency_rounded,
                          color: Color(0xFFDC2626),
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.data.emergencyContactName.isNotEmpty
                                  ? widget.data.emergencyContactName
                                  : 'Add Trusted Contact',
                              style: AppTheme.sans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                            Text(
                              widget.data.emergencyContactPhone.isNotEmpty
                                  ? widget.data.emergencyContactPhone
                                  : 'Auto-notified during SOS alerts',
                              style: AppTheme.sans(
                                fontSize: 11.5,
                                color: AppTheme.slateText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppTheme.slateText),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 7. TRAVEL PREFERENCES
            _buildSectionHeader(
              title: 'Travel Preferences',
              actionLabel: 'Edit',
              onAction: _openEditPreferencesSheet,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildPrefBadge(
                            Icons.explore_outlined,
                            'Style',
                            widget.data.travelPurpose,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildPrefBadge(
                            Icons.airline_seat_recline_normal_rounded,
                            'Seat',
                            widget.data.preferredSeat,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPrefBadge(
                            Icons.schedule_rounded,
                            'Duration',
                            widget.data.stayDuration,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildPrefBadge(
                            Icons.restaurant_menu_rounded,
                            'Meal',
                            widget.data.mealPreference,
                          ),
                        ),
                      ],
                    ),
                    if (widget.data.languagesKnown.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Languages Known',
                        style: AppTheme.sans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.slateText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.data.languagesKnown
                            .map((lang) => _buildTagChip(lang))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 8. ACCOUNT & TRIPS MENU (BookMyTrip style)
            _buildSectionHeader(title: 'Account & Trips'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    _buildMenuTile(
                      icon: Icons.confirmation_number_outlined,
                      title: 'My Bookings & Trips',
                      subtitle: 'View upcoming & past bookings',
                      onTap: _openBookingsSheet,
                    ),
                    _menuDivider(),
                    _buildMenuTile(
                      icon: Icons.group_add_outlined,
                      title: 'Saved Co-Travellers',
                      subtitle: '${_coTravellers.length} travellers saved',
                      onTap: _openCoTravellersSheet,
                    ),
                    _menuDivider(),
                    _buildMenuTile(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Payments & Travel Wallet',
                      subtitle: 'UPI, cards & ${widget.data.rewardPoints} TB Points',
                      onTap: () => _showSnack('Travel Buddy Wallet: ₹0.00 • ${widget.data.rewardPoints} pts'),
                    ),
                    _menuDivider(),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                      secondary: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.iconBoxBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppTheme.primaryOrange,
                          size: 19,
                        ),
                      ),
                      title: Text(
                        'Trip & Price Alerts',
                        style: AppTheme.sans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                      subtitle: Text(
                        'Booking updates & local tips',
                        style: AppTheme.sans(fontSize: 11.5, color: AppTheme.slateText),
                      ),
                      activeThumbColor: AppTheme.primaryOrange,
                      value: _notificationsEnabled,
                      onChanged: (v) => setState(() => _notificationsEnabled = v),
                    ),
                    _menuDivider(),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                      secondary: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.iconBoxBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.my_location_rounded,
                          color: AppTheme.primaryOrange,
                          size: 19,
                        ),
                      ),
                      title: Text(
                        'Safety Live Location',
                        style: AppTheme.sans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkNavy,
                        ),
                      ),
                      subtitle: Text(
                        'Share only when SOS is active',
                        style: AppTheme.sans(fontSize: 11.5, color: AppTheme.slateText),
                      ),
                      activeThumbColor: AppTheme.primaryOrange,
                      value: _locationSharingEnabled,
                      onChanged: (v) => setState(() => _locationSharingEnabled = v),
                    ),
                    _menuDivider(),
                    _buildMenuTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Help Center & 24/7 Support',
                      subtitle: 'FAQs, refunds & safety desk',
                      onTap: () => _showSnack('24/7 Traveller Support: support@travelbuddy.app'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // 9. SIGN OUT BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppTheme.primaryRed, width: 1.4),
                    backgroundColor: const Color(0xFFFFF5F5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () async {
                    await AuthScope.of(context).signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const Screen1Login()),
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded,
                      color: AppTheme.primaryRed, size: 19),
                  label: Text(
                    'Sign Out',
                    style: AppTheme.sans(
                      color: AppTheme.primaryRed,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== HEADER ====================

  Widget _buildHeader(bool hasImage) {
    final topPad = MediaQuery.of(context).padding.top;
    return Stack(
      children: [
        // Scenic header banner
        Positioned.fill(
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/duration_header_clean.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.warmHeaderGradient,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        const Color(0xFFFAEEE2).withValues(alpha: 0.72),
                        const Color(0xFFFAEEE2),
                      ],
                      stops: const [0.0, 0.72, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Foreground content
        Padding(
          padding: EdgeInsets.fromLTRB(16, topPad + 10, 16, 12),
          child: Column(
            children: [
              // Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _headerCircleBtn(
                    Icons.arrow_back_rounded,
                    widget.onBackToHome ?? () => Navigator.maybePop(context),
                  ),
                  Text(
                    'My Profile',
                    style: AppTheme.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ).copyWith(
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                  _headerCircleBtn(
                    Icons.edit_rounded,
                    _openEditPersonalDetailsSheet,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Avatar with camera badge
              GestureDetector(
                onTap: _showImagePickerSheet,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 98,
                      height: 98,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.iconBoxBg,
                        border: Border.all(color: Colors.white, width: 3.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryOrange.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: hasImage
                            ? Image.file(
                                File(widget.data.profileImagePath),
                                fit: BoxFit.cover,
                                width: 98,
                                height: 98,
                              )
                            : Center(
                                child: Text(
                                  widget.data.fullName.isNotEmpty
                                      ? widget.data.fullName[0].toUpperCase()
                                      : 'T',
                                  style: AppTheme.serif(
                                    fontSize: 38,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryOrange,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.20),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Text(
                widget.data.fullName,
                style: AppTheme.serif(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.data.email,
                style: AppTheme.sans(
                  fontSize: 12.5,
                  color: const Color(0xFF5C4E42),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),

              // Verified + Tier Badges
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: Color(0xFF15803D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.data.isPassportVerified
                              ? 'Verified Explorer'
                              : 'Explorer Profile',
                          style: AppTheme.sans(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF047857),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5EB),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFED7AA)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 14,
                          color: AppTheme.primaryOrange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.data.membershipTier,
                          style: AppTheme.sans(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFC2410C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== HELPERS ====================

  Widget _headerCircleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppTheme.darkNavy, size: 20),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFFFFFBF7),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.softBorder),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFDC9566).withValues(alpha: 0.09),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTheme.serif(
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkNavy,
            ),
          ),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                actionLabel,
                style: AppTheme.sans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOrange,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryOrange, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTheme.serif(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.sans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.slateText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryOrange, size: 19),
          const SizedBox(width: 12),
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppTheme.sans(
                fontSize: 12,
                color: AppTheme.slateText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTheme.sans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrefBadge(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.softBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryOrange, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.sans(
                    fontSize: 10.5,
                    color: AppTheme.slateText,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.sans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFECE0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: AppTheme.sans(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFC2410C),
        ),
      ),
    );
  }

  Widget _buildSelectableChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryOrange
              : AppTheme.inputBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppTheme.primaryOrange : AppTheme.softBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.sans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.darkNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.iconBoxBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryOrange, size: 19),
      ),
      title: Text(
        title,
        style: AppTheme.sans(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppTheme.darkNavy,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.sans(fontSize: 11.5, color: AppTheme.slateText),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppTheme.slateText,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  Widget _buildSheetField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    String? hint,
    bool compact = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 10 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.sans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkNavy,
            ),
          ),
          const SizedBox(height: 5),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: AppTheme.sans(
              fontSize: 13.5,
              color: AppTheme.darkNavy,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTheme.sans(
                fontSize: 12,
                color: AppTheme.slateText,
              ),
              prefixIcon: Icon(icon, color: AppTheme.primaryOrange, size: 19),
              filled: true,
              fillColor: AppTheme.inputBg,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppTheme.softBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppTheme.softBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppTheme.primaryOrange,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFFF3E4D6));
  Widget _menuDivider() => const Divider(
        height: 1,
        indent: 62,
        endIndent: 14,
        color: Color(0xFFF3E4D6),
      );
}

class _PhotoSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _PhotoSourceOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.inputBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.softBorder, width: 1.2),
        ),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryOrange.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 25),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: AppTheme.sans(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTheme.sans(
                fontSize: 11,
                color: AppTheme.slateText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
