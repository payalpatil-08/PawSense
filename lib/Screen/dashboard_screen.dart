

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:paw_sense/pet_state.dart';
import 'package:paw_sense/Screen/vaccination_store.dart';

class DashboardScreen extends StatefulWidget {
  final PetState petState;
  final VaccinationStore? vaccinationStore;
  final VoidCallback? onOpenVaccinations;
  final VoidCallback? onOpenAIChatbot;

  const DashboardScreen({
    super.key,
    required this.petState,
    this.vaccinationStore,
    this.onOpenVaccinations,
    this.onOpenAIChatbot,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Listen for shared pet profile/photo updates from PetState.
  @override
  void initState() {
    super.initState();
    widget.petState.addListener(_handlePetStateChanged);
  }

  void _handlePetStateChanged() {
    if (!mounted) return;
    setState(() {});
  }

  // Keep the listener correct if this screen receives a different PetState.
  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.petState != widget.petState) {
      oldWidget.petState.removeListener(_handlePetStateChanged);
      widget.petState.addListener(_handlePetStateChanged);
    }
  }

  @override
  void dispose() {
    widget.petState.removeListener(_handlePetStateChanged);
    _vaccinationController.dispose();
    super.dispose();
  }

  // ============================================================
  // COLORS
  // ============================================================

  static const Color background = Color(0xFFF7F1E8);
  static const Color card = Color(0xFFFFFEFB);
  static const Color surface = Color(0xFFFFFCF8);

  static const Color brown = Color(0xFF4B362C);
  static const Color brownLight = Color(0xFF8B6B55);

  static const Color green = Color(0xFF709A68);
  static const Color greenLight = Color(0xFFE8F1E4);

  static const Color border = Color(0xFFE9DED0);
  static const Color tan = Color(0xFFE8D4BC);

  // ============================================================
  // IMAGE
  // ============================================================

  final ImagePicker _imagePicker = ImagePicker();
  // Keep the controller alive while the dialog route completes its transition.
  final TextEditingController _vaccinationController =
  TextEditingController();

  final int _wellnessScore = 96;
  final int _dailyProgress = 91;

  // ============================================================
  // COLLAR STATE
  // ============================================================

  final bool _collarConnected = true;

  bool _collarLedOn = true;
  bool _nightLightOn = false;
  bool _locationTrackingOn = true;
  bool _airSensorOn = true;

  final int _batteryLevel = 82;

  // ============================================================
  // VACCINATION TRACKER
  // ============================================================

  // Temporary presentation-layer state. Replace with repository-backed
  // data from the PawSense API before production deployment.
  final List<_VaccinationEntry> _vaccinationEntries = [];

  // ============================================================
  // HEART RATE
  // ============================================================

  final List<double> _heartRateValues = [
    72,
    76,
    81,
    79,
    88,
    84,
    78,
    74,
  ];

  final List<String> _heartRateLabels = [
    '06:00',
    '08:00',
    '10:00',
    '12:00',
    '14:00',
    '16:00',
    '18:00',
    '20:00',
  ];

  int _selectedHeartRateIndex = 0;

  // ============================================================
  // ACTIVITY
  // ============================================================

  String _activityRange = 'Today';
  int _selectedActivityIndex = 0;

  final Map<String, List<double>> _activityData = {
    'Today': [
      0.52,
      0.66,
      0.84,
      0.74,
      0.91,
      0.78,
    ],
    'Week': [
      0.67,
      0.81,
      0.73,
      0.94,
      0.84,
      1.00,
      0.77,
    ],
    'Month': [
      0.72,
      0.84,
      0.69,
      0.92,
      0.80,
    ],
  };

  final Map<String, List<String>> _activityLabels = {
    'Today': [
      '6 AM',
      '9 AM',
      '12 PM',
      '3 PM',
      '6 PM',
      '9 PM',
    ],
    'Week': [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ],
    'Month': [
      'Week 1',
      'Week 2',
      'Week 3',
      'Week 4',
      'Week 5',
    ],
  };

  // ============================================================
  // ACTIVITY HISTORY
  // ============================================================

  final List<double> _activityHistoryValues = [
    0.67,
    0.81,
    0.73,
    0.94,
    0.84,
    1.00,
    0.77,
  ];

  final List<String> _activityHistoryLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  int _selectedHistoryIndex = 5;

  // ============================================================
  // VITALS
  // ============================================================

  final List<_VitalData> _vitals = const [
    _VitalData(
      title: 'Heart Rate',
      value: '76',
      unit: 'bpm',
      status: 'Normal',
      icon: Icons.favorite_rounded,
      iconColor: Color(0xFFB85C65),
    ),
    _VitalData(
      title: 'SpO₂',
      value: '97',
      unit: '%',
      status: 'Normal',
      icon: Icons.air,
      iconColor: Color(0xFF5D8395),
    ),
    _VitalData(
      title: 'Temperature',
      value: '38.4',
      unit: '°C',
      status: 'Normal',
      icon: Icons.thermostat_outlined,
      iconColor: Color(0xFFB27A4A),
    ),
    _VitalData(
      title: 'Respiration',
      value: '22',
      unit: '/min',
      status: 'Normal',
      icon: Icons.waves_rounded,
      iconColor: Color(0xFF84607D),
    ),
  ];

  // ============================================================
  // IMAGE PICKER
  // ============================================================

  Future<void> _selectPetImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 85,
      );

      final Uint8List? bytes = await image?.readAsBytes();
      if (bytes == null) return;

      if (!mounted) return;

      widget.petState.updatePet(
        imageBytes: bytes,
        updateImage: true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to select image.',
            style: GoogleFonts.dmSans(),
          ),
        ),
      );
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Choose ${widget.petState.name}\'s photo',
                  style: GoogleFonts.dmSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: greenLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.photo_library_outlined,
                      color: green,
                    ),
                  ),
                  title: Text(
                    'Choose from Gallery',
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      color: brown,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _selectPetImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: greenLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: green,
                    ),
                  ),
                  title: Text(
                    'Take a Photo',
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w600,
                      color: brown,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _selectPetImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // EDIT PET PROFILE
  // ============================================================


  Future<void> _showEditPetDialog() async {
    final TextEditingController nameController =
    TextEditingController(text: widget.petState.name);

    final TextEditingController locationController =
    TextEditingController(text: widget.petState.location);

    final TextEditingController ageController =
    TextEditingController(text: widget.petState.age);

    String selectedBreed = widget.petState.breed;
    String selectedColor = widget.petState.color;
    String selectedGender = widget.petState.gender;

    const List<String> breeds = [
      'German Shepherd',
      'Bulldog',
      'Labrador Retriever',
      'Golden Retriever',
      'Beagle',
      'Pomeranian',
      'Rottweiler',
      'Doberman',
      'Shih Tzu',
      'Pug',
      'Indian Pariah',
      'Other',
    ];

    const List<String> colors = [
      'Black',
      'White',
      'Brown',
      'Golden',
      'Cream',
      'Black & White',
      'Brown & White',
      'Golden & White',
      'Other',
    ];

    const List<String> genders = [
      'Male',
      'Female',
    ];

    if (!breeds.contains(selectedBreed)) {
      selectedBreed = 'Other';
    }

    if (!colors.contains(selectedColor)) {
      selectedColor = 'Other';
    }

    if (!genders.contains(selectedGender)) {
      selectedGender = 'Male';
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 520,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: greenLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              color: green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit Pet Profile',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: brown,
                                  ),
                                ),
                                Text(
                                  'Update your dog\'s information',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 11,
                                    color: brownLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                            color: brownLight,
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      Center(
                        child: Stack(
                          children: [
                            _buildPetImage(
                              width: 105,
                              height: 105,
                              borderRadius: 24,
                            ),
                            Positioned(
                              bottom: 3,
                              right: 3,
                              child: InkWell(
                                onTap: () {
                                  Navigator.pop(dialogContext);
                                  _showImagePicker();
                                },
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: green,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: card,
                                      width: 3,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      _buildTextField(
                        controller: nameController,
                        label: 'Dog Name',
                        icon: Icons.pets_outlined,
                      ),

                      const SizedBox(height: 14),

                      _buildDropdownField(
                        label: 'Breed',
                        value: selectedBreed,
                        items: breeds,
                        icon: Icons.pets_outlined,
                        onChanged: (value) {
                          if (value == null) return;

                          setDialogState(() {
                            selectedBreed = value;
                          });
                        },
                      ),

                      const SizedBox(height: 14),

                      _buildDropdownField(
                        label: 'Colour',
                        value: selectedColor,
                        items: colors,
                        icon: Icons.palette_outlined,
                        onChanged: (value) {
                          if (value == null) return;

                          setDialogState(() {
                            selectedColor = value;
                          });
                        },
                      ),

                      const SizedBox(height: 14),

                      _buildTextField(
                        controller: locationController,
                        label: 'Location',
                        icon: Icons.location_on_outlined,
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: ageController,
                              label: 'Age',
                              icon: Icons.cake_outlined,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDropdownField(
                              label: 'Gender',
                              value: selectedGender,
                              items: genders,
                              icon: Icons.male_outlined,
                              onChanged: (value) {
                                if (value == null) return;

                                setDialogState(() {
                                  selectedGender = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Cancel and Save Changes buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: brown,
                                side: const BorderSide(
                                  color: border,
                                ),
                                minimumSize: const Size(0, 54),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: GoogleFonts.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final String newName =
                                nameController.text.trim();

                                final String newLocation =
                                locationController.text.trim();

                                final String newAge =
                                ageController.text.trim();

                                if (newName.isEmpty) {
                                  return;
                                }

                                widget.petState.updatePet(
                                  name: newName,
                                  breed: selectedBreed,
                                  color: selectedColor,
                                  location: newLocation.isEmpty
                                      ? 'Not set'
                                      : newLocation,
                                  age: newAge.isEmpty
                                      ? 'Not set'
                                      : newAge,
                                  gender: selectedGender,
                                );

                                Navigator.pop(dialogContext);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(0, 54),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Save Changes',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: GoogleFonts.dmSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    locationController.dispose();
    ageController.dispose();
  }

  // ============================================================
  // FORM HELPERS
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: GoogleFonts.dmSans(
        fontSize: 13,
        color: brown,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.dmSans(
          fontSize: 12,
          color: brownLight,
        ),
        prefixIcon: Icon(
          icon,
          size: 18,
          color: brownLight,
        ),
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: green,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      onChanged: onChanged,
      style: GoogleFonts.dmSans(
        fontSize: 13,
        color: brown,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.dmSans(
          fontSize: 12,
          color: brownLight,
        ),
        prefixIcon: Icon(
          icon,
          size: 18,
          color: brownLight,
        ),
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: border,
          ),
        ),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(
            item,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // COLLAR CONTROL STATE
  // ============================================================

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Container(
      color: background,
      child: LayoutBuilder(
        builder: (
            context,
            constraints,
            ) {
          final bool desktop = constraints.maxWidth >= 900;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: desktop ? 28 : 16,
              vertical: 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1450,
                ),
                child: _buildDashboardContent(
                  desktop,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // DASHBOARD CONTENT
  // ============================================================

  Widget _buildDashboardContent(bool desktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGreeting(desktop),
        const SizedBox(height: 12),
        // PET PROFILE
        _buildPetCard(desktop),
        const SizedBox(height: 14),

        // AI HEALTH INSIGHT
        _buildAIHealthInsight(),
        const SizedBox(height: 14),
        _buildSectionTitle('LIVE MONITORING', 'Health Overview'),
        const SizedBox(height: 11),
        _buildVitals(desktop),
        const SizedBox(height: 14),
        if (desktop) _buildDesktopCharts() else _buildMobileCharts(),
        const SizedBox(height: 12),
        _buildActivityProgressCard(),
        const SizedBox(height: 12),
        _buildActivityHistoryCard(),
        const SizedBox(height: 14),
        _buildDailyStory(),
        const SizedBox(height: 14),
        _buildQuickCollarControl(desktop),
        const SizedBox(height: 14),
        _buildSensorFeed(desktop),
        const SizedBox(height: 14),
        _buildAlerts(),
        const SizedBox(height: 14),
        _buildGenerateReportCard(),
        const SizedBox(height: 22),
        _buildVaccinationTracker(desktop),
        const SizedBox(height: 28),
      ],
    );
  }

  // ============================================================
  // AI HEALTH INSIGHT
  // ============================================================

  Widget _buildAIHealthInsight() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: greenLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8E8D2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFD5E8D1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: green,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Health Insight',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your pet health summary will appear here when AI analysis is connected.',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    height: 1.4,
                    color: brownLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Ask PawSense AI',
            onPressed: widget.onOpenAIChatbot,
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: green,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // GREETING
  // ============================================================

  String _getGreeting() {
    final int hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good morning, Payal!';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon, Payal!';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening, Payal!';
    } else {
      return 'Good night, Payal!';
    }
  }

  Widget _buildGreeting(
      bool desktop,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: GoogleFonts.dmSans(
                  fontSize: desktop ? 28 : 23,
                  fontWeight: FontWeight.w700,
                  color: brown,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Here is ${widget.petState.name}\'s wellness snapshot. Everything is looking good.',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: brownLight,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildSmallPetAvatar(),
      ],
    );
  }

  Widget _buildSmallPetAvatar() {
    return GestureDetector(
      onTap: _showImagePicker,
      child: Stack(
        children: [
          _buildPetImage(
            width: 52,
            height: 52,
            borderRadius: 18,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: green,
                shape: BoxShape.circle,
                border: Border.all(
                  color: background,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PET CARD
  // ============================================================

  Widget _buildPetCard(
      bool desktop,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        desktop ? 20 : 16,
      ),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: border,
        ),
        boxShadow: [
          BoxShadow(
            color: brown.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Pet Profile',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: brownLight,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _showEditPetDialog,
                style: TextButton.styleFrom(
                  foregroundColor: green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 15,
                ),
                label: Text(
                  'Edit',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          if (desktop)
            _buildDesktopPetCardContent()
          else
            _buildMobilePetCardContent(),
        ],
      ),
    );
  }

  Widget _buildDesktopPetCardContent() {
    return Row(
      children: [
        GestureDetector(
          onTap: _showImagePicker,
          child: Stack(
            children: [
              _buildPetImage(
                width: 125,
                height: 125,
                borderRadius: 20,
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: _buildImageEditBadge(),
              ),
            ],
          ),
        ),

        const SizedBox(width: 18),

        Expanded(
          child: _buildPetDetails(),
        ),

        const SizedBox(width: 18),

        SizedBox(
          width: 310,
          child: Row(
            children: [
              Expanded(
                child: _buildScoreCard(
                  title: 'Wellness Score',
                  score: _wellnessScore,
                  suffix: '/100',
                  icon: Icons.favorite_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildScoreCard(
                  title: 'Daily Progress',
                  score: _dailyProgress,
                  suffix: '%',
                  icon: Icons.directions_run_rounded,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobilePetCardContent() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _showImagePicker,
              child: Stack(
                children: [
                  _buildPetImage(
                    width: 92,
                    height: 92,
                    borderRadius: 18,
                  ),
                  Positioned(
                    right: 5,
                    bottom: 5,
                    child: _buildImageEditBadge(),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: _buildPetDetails(),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _buildScoreCard(
                title: 'Wellness Score',
                score: _wellnessScore,
                suffix: '/100',
                icon: Icons.favorite_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildScoreCard(
                title: 'Daily Progress',
                score: _dailyProgress,
                suffix: '%',
                icon: Icons.directions_run_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPetDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                widget.petState.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: brown,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: greenLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Healthy',
                style: GoogleFonts.dmSans(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: green,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        Text(
          '${widget.petState.breed} · ${widget.petState.age} · ${widget.petState.gender}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: brownLight,
          ),
        ),

        const SizedBox(height: 11),

        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _buildPetInfoChip(
              Icons.palette_outlined,
              widget.petState.color,
            ),
            _buildPetInfoChip(
              Icons.location_on_outlined,
              widget.petState.location,
            ),
            _buildPetInfoChip(
              Icons.bluetooth_connected_rounded,
              _collarConnected
                  ? 'Collar Connected'
                  : 'Collar Offline',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPetInfoChip(
      IconData icon,
      String text,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: brownLight,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.dmSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: brown,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WELLNESS / DAILY PROGRESS
  // ============================================================

  Widget _buildScoreCard({
    required String title,
    required int score,
    required String suffix,
    required IconData icon,
  }) {
    final int safeScore = score.clamp(0, 100);

    return Container(
      height: 82,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 17,
              color: green,
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: brownLight,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      safeScore.toString(),
                      style: GoogleFonts.dmSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: brown,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 2,
                      ),
                      child: Text(
                        suffix,
                        style: GoogleFonts.dmSans(
                          fontSize: 9,
                          color: brownLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PET IMAGE
  // ============================================================

  Widget _buildPetImage({
    required double width,
    required double height,
    required double borderRadius,
  }) {
    if (widget.petState.imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.memory(
          widget.petState.imageBytes!,
          width: width,
          height: height,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: tan,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.pets_rounded,
        size: width * 0.38,
        color: brownLight,
      ),
    );
  }

  Widget _buildImageEditBadge() {
    return Container(
      width: 29,
      height: 29,
      decoration: BoxDecoration(
        color: green,
        shape: BoxShape.circle,
        border: Border.all(
          color: card,
          width: 2,
        ),
      ),
      child: const Icon(
        Icons.camera_alt_outlined,
        size: 14,
        color: Colors.white,
      ),
    );
  }

  // ============================================================
  // QUICK COLLAR CONTROL
  // ============================================================

  Widget _buildQuickCollarControl(bool desktop) {
    // Compact version of the earlier collar-control card.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                'Quick Collar Control',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
            ),
            _statusPill(_collarConnected ? 'Connected' : 'Offline', _collarConnected),
          ]),
          const SizedBox(height: 6),
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth > 500 ? 2 : 1;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: columns == 1 ? 4.6 : 5.2,
              children: [
                _referenceControlTile('GPS Tracking', _locationTrackingOn ? 'Active' : 'OFF', Icons.location_on_outlined, _locationTrackingOn, () => setState(() => _locationTrackingOn = !_locationTrackingOn)),
                _referenceControlTile('Collar LED', _collarLedOn ? 'ON' : 'OFF', Icons.lightbulb_outline, _collarLedOn, () => setState(() => _collarLedOn = !_collarLedOn)),
                _referenceControlTile('Air Quality', _airSensorOn ? 'Monitoring' : 'OFF', Icons.air_rounded, _airSensorOn, () => setState(() => _airSensorOn = !_airSensorOn)),
                _referenceControlTile('Battery', '$_batteryLevel%', Icons.battery_5_bar, false, null),
              ],
            );
          }),
          const SizedBox(height: 6),
          Material(
            color: const Color(0xFFFFF0E9),
            borderRadius: BorderRadius.circular(11),
            child: InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: _showSosDemoNotice,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: Row(children: [
                  const Icon(Icons.emergency_rounded, color: Color(0xFFB85D4C), size: 19),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Emergency Alert', style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w800, color: const Color(0xFF9F5143)))),
                  Text('SOS', style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF9F5143))),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String label, bool active) {
    final color = active ? green : const Color(0xFFB85D4C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: active ? greenLight : const Color(0xFFFFECE8), borderRadius: BorderRadius.circular(30)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, size: 7, color: color), const SizedBox(width: 6),
        Text(label, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }

  Widget _referenceControlTile(String title, String subtitle, IconData icon, bool highlighted, VoidCallback? onTap) {
    return Material(
      color: highlighted ? const Color(0xFFF0F6EB) : surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: highlighted ? green.withValues(alpha: .45) : border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: brownLight, size: 16), const SizedBox(height: 2),
            Text(title, style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w800, color: brown)),
            const SizedBox(height: 2),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.dmSans(fontSize: 9, color: brownLight)),
          ]),
        ),
      ),
    );
  }

  void _showSosDemoNotice() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('SOS preview only. Emergency messaging will be connected during hardware integration.'),
    ));
  }


  // ============================================================
  // VACCINATION TRACKER
  // ============================================================

  int get _completedVaccinations =>
      _vaccinationEntries.where((entry) => entry.isCompleted).length;

  int get _overdueVaccinations => _vaccinationEntries.where((entry) {
    return !entry.isCompleted &&
        entry.date.isBefore(DateUtils.dateOnly(DateTime.now()));
  }).length;

  int get _upcomingVaccinations => _vaccinationEntries.where((entry) {
    return !entry.isCompleted &&
        !entry.date.isBefore(DateUtils.dateOnly(DateTime.now()));
  }).length;

  String _vaccinationStatus(_VaccinationEntry entry) {
    if (entry.isCompleted) return 'Completed';
    if (entry.date.isBefore(DateUtils.dateOnly(DateTime.now()))) {
      return 'Overdue';
    }
    return 'Upcoming';
  }

  Future<void> _showAddVaccinationDialog() async {
    _vaccinationController.clear();
    DateTime selectedDate = DateUtils.dateOnly(DateTime.now());
    bool isCompleted = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final mediaQuery = MediaQuery.of(dialogContext);
            final availableHeight =
                mediaQuery.size.height - mediaQuery.viewInsets.bottom - 64;

            return Dialog(
              backgroundColor: card,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 440,
                  maxHeight: availableHeight > 180 ? availableHeight : 180,
                ),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Vaccination',
                        style: GoogleFonts.dmSans(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: brown,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Enter the schedule confirmed by your veterinarian.',
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          color: brownLight,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        controller: _vaccinationController,
                        textCapitalization: TextCapitalization.words,
                        maxLength: 100,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          color: brown,
                        ),
                        cursorColor: green,
                        decoration: InputDecoration(
                          labelText: 'Vaccine name',
                          hintText: 'Enter vaccine name',
                          labelStyle: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: brownLight,
                          ),
                          hintStyle: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: brownLight.withValues(alpha: 0.75),
                          ),
                          counterStyle: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: brownLight,
                          ),
                          prefixIcon: const Icon(
                            Icons.vaccines_outlined,
                            color: brownLight,
                          ),
                          filled: true,
                          fillColor: surface,
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: green,
                              width: 1.5,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: dialogContext,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                            builder: (context, child) => Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: green,
                                  onPrimary: Colors.white,
                                  surface: card,
                                  onSurface: brown,
                                ),
                                dialogBackgroundColor: card,
                              ),
                              child: child ?? const SizedBox.shrink(),
                            ),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              selectedDate = DateUtils.dateOnly(picked);
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_outlined,
                                color: brownLight,
                                size: 19,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  '${isCompleted ? 'Date administered' : 'Due date'}: '
                                      '${selectedDate.day.toString().padLeft(2, '0')}/'
                                      '${selectedDate.month.toString().padLeft(2, '0')}/'
                                      '${selectedDate.year}',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 12,
                                    color: brown,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.edit_calendar_outlined,
                                color: green,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: green,
                        checkColor: Colors.white,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          'Already administered',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: brown,
                          ),
                        ),
                        subtitle: Text(
                          'Tick only if the dose has been given.',
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            color: brownLight,
                          ),
                        ),
                        value: isCompleted,
                        onChanged: (value) {
                          setDialogState(() {
                            isCompleted = value ?? false;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: brown,
                                side: const BorderSide(color: border),
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              onPressed: () =>
                                  Navigator.pop(dialogContext),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              onPressed: () {
                                final String vaccine =
                                _vaccinationController.text.trim();
                                if (vaccine.isEmpty) {
                                  ScaffoldMessenger.of(dialogContext)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please enter the vaccine name.',
                                        ),
                                      ),
                                    );
                                  return;
                                }

                                if (!mounted) return;

                                setState(() {
                                  _vaccinationEntries.add(
                                    _VaccinationEntry(
                                      vaccineName: vaccine,
                                      date: selectedDate,
                                      isCompleted: isCompleted,
                                    ),
                                  );
                                  _vaccinationEntries.sort(
                                        (a, b) => a.date.compareTo(b.date),
                                  );
                                });
                                Navigator.pop(dialogContext);
                              },
                              child: Text(
                                'Save',
                                style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

  }

  Widget _buildVaccinationTracker(bool desktop) {
    final List<_VaccinationEntry> sortedEntries =
    List<_VaccinationEntry>.from(_vaccinationEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final _VaccinationEntry? nextEntry = sortedEntries.cast<_VaccinationEntry?>()
        .firstWhere(
          (entry) => entry != null &&
          !entry.isCompleted &&
          !entry.date.isBefore(DateUtils.dateOnly(DateTime.now())),
      orElse: () => null,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(desktop ? 19 : 15),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: brown.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: greenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.vaccines_outlined,
                  color: green,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vaccination Tracker',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: brown,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Keep ${widget.petState.name}’s vaccination records up to date',
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: brownLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildVaccinationCount(
                  'Completed',
                  _completedVaccinations,
                  green,
                  greenLight,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildVaccinationCount(
                  'Upcoming',
                  _upcomingVaccinations,
                  const Color(0xFFB27A4A),
                  const Color(0xFFF7EBDD),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildVaccinationCount(
                  'Overdue',
                  _overdueVaccinations,
                  const Color(0xFFB85C65),
                  const Color(0xFFF8E8E7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: border),
            ),
            child: nextEntry == null
                ? Row(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  color: green,
                  size: 20,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _vaccinationEntries.isEmpty
                        ? 'No vaccination records added yet.'
                        : 'No upcoming vaccination is scheduled.',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: brownLight,
                    ),
                  ),
                ),
              ],
            )
                : Row(
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  color: green,
                  size: 20,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Next: ${nextEntry.vaccineName}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: brown,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Due ${nextEntry.date.day.toString().padLeft(2, '0')}/'
                            '${nextEntry.date.month.toString().padLeft(2, '0')}/'
                            '${nextEntry.date.year}',
                        style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: brownLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: brownLight,
                ),
              ],
            ),
          ),
          if (sortedEntries.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...sortedEntries.take(3).map((entry) {
              final String status = _vaccinationStatus(entry);
              final Color statusColor = status == 'Completed'
                  ? green
                  : status == 'Overdue'
                  ? const Color(0xFFB85C65)
                  : const Color(0xFFB27A4A);
              return Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Row(
                  children: [
                    Icon(
                      entry.isCompleted
                          ? Icons.check_circle_outline_rounded
                          : Icons.schedule_rounded,
                      size: 16,
                      color: statusColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.vaccineName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: brown,
                        ),
                      ),
                    ),
                    Text(
                      status,
                      style: GoogleFonts.dmSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showAddVaccinationDialog,
              icon: const Icon(Icons.add, size: 17),
              label: const Text('Add vaccination record'),
              style: OutlinedButton.styleFrom(
                foregroundColor: green,
                side: const BorderSide(color: green),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Use dates and schedules confirmed by your veterinarian. '
                'Reminders require backend/push-notification integration.',
            style: GoogleFonts.dmSans(
              fontSize: 9,
              height: 1.35,
              color: brownLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationCount(
      String label,
      int count,
      Color accent,
      Color tint,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            count.toString(),
            style: GoogleFonts.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.dmSans(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: brownLight,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle(
      String title,
      String subtitle,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.dmSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: brown,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.dmSans(
                  fontSize: 10,
                  color: brownLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // HEALTH OVERVIEW
  // ============================================================

  Widget _buildVitals(
      bool desktop,
      ) {
    if (desktop) {
      return Row(
        children: [
          for (int i = 0; i < _vitals.length; i++) ...[
            Expanded(
              child: _buildVitalCard(
                _vitals[i],
              ),
            ),
            if (i != _vitals.length - 1)
              const SizedBox(width: 10),
          ],
        ],
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _vitals.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 108,
      ),
      itemBuilder: (
          context,
          index,
          ) {
        return _buildVitalCard(
          _vitals[index],
        );
      },
    );
  }

  Widget _buildVitalCard(
      _VitalData vital,
      ) {
    return Container(
      height: 108,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: vital.iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  vital.icon,
                  size: 16,
                  color: vital.iconColor,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: greenLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'LIVE',
                  style: GoogleFonts.dmSans(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    color: green,
                  ),
                ),
              ),
            ],
          ),

          const Spacer(),

          Text(
            vital.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.dmSans(
              fontSize: 10,
              color: brownLight,
            ),
          ),

          const SizedBox(height: 2),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                vital.value,
                style: GoogleFonts.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: brown,
                ),
              ),
              const SizedBox(width: 3),
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 2,
                ),
                child: Text(
                  vital.unit,
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    color: brownLight,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                vital.status,
                style: GoogleFonts.dmSans(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                  color: green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CHARTS
  // ============================================================

  Widget _buildDesktopCharts() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildHeartRateCard(),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildActivityCard(),
        ),
      ],
    );
  }

  Widget _buildMobileCharts() {
    return Column(
      children: [
        _buildHeartRateCard(),
        const SizedBox(height: 14),
        _buildActivityCard(),
      ],
    );
  }

  // ============================================================
  // HEART RATE CARD
  // ============================================================

  Widget _buildHeartRateCard() {
    int selectedIndex = _selectedHeartRateIndex;

    if (selectedIndex < 0) {
      selectedIndex = 0;
    }

    if (selectedIndex >= _heartRateValues.length) {
      selectedIndex = _heartRateValues.length - 1;
    }

    final double selectedValue =
    _heartRateValues[selectedIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HEART RATE',
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: brownLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${selectedValue.toStringAsFixed(0)} bpm',
                      style: GoogleFonts.dmSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: brown,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: greenLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _heartRateLabels[selectedIndex],
                  style: GoogleFonts.dmSans(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: green,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Text(
            'Drag across the chart to inspect readings.',
            style: GoogleFonts.dmSans(
              fontSize: 9,
              color: brownLight,
            ),
          ),

          const SizedBox(height: 7),

          SizedBox(
            height: 135,
            width: double.infinity,
            child: MouseRegion(
              onHover: (event) => _selectHeartRateFromPosition(event.localPosition.dx),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _selectHeartRateFromPosition(details.localPosition.dx),
                onPanStart: (details) => _selectHeartRateFromPosition(details.localPosition.dx),
                onPanUpdate: (details) => _selectHeartRateFromPosition(details.localPosition.dx),
                child: CustomPaint(
                  painter: _HeartRatePainter(
                    values: _heartRateValues,
                    labels: _heartRateLabels,
                    selectedIndex: selectedIndex,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

          Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 13,
                color: brownLight,
              ),
              const SizedBox(width: 5),
              Text(
                'Selected: ${_heartRateLabels[selectedIndex]}',
                style: GoogleFonts.dmSans(
                  fontSize: 9,
                  color: brownLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _selectHeartRateFromPosition(
      double dx,
      ) {
    final double width =
        MediaQuery.of(context).size.width;

    double chartWidth = width - 64;

    if (chartWidth < 100) {
      chartWidth = 100;
    }

    double normalized = dx / chartWidth;

    if (normalized < 0) {
      normalized = 0;
    }

    if (normalized > 1) {
      normalized = 1;
    }

    final int maxIndex =
        _heartRateValues.length - 1;

    int index =
    (normalized * maxIndex).round();

    if (index < 0) {
      index = 0;
    }

    if (index > maxIndex) {
      index = maxIndex;
    }

    if (index != _selectedHeartRateIndex) {
      setState(() {
        _selectedHeartRateIndex = index;
      });
    }
  }

  // ============================================================
  // ACTIVITY CARD
  // ============================================================

  Widget _buildActivityCard() {
    final List<double> values =
        _activityData[_activityRange] ?? [];

    final List<String> labels =
        _activityLabels[_activityRange] ?? [];

    int selectedIndex = _selectedActivityIndex;

    if (values.isEmpty) {
      selectedIndex = 0;
    } else {
      if (selectedIndex < 0) {
        selectedIndex = 0;
      }

      if (selectedIndex >= values.length) {
        selectedIndex = values.length - 1;
      }
    }

    final double selectedValue =
    values.isEmpty ? 0 : values[selectedIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTIVITY',
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: brownLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(selectedValue * 100).round()}% activity',
                      style: GoogleFonts.dmSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: brown,
                      ),
                    ),
                  ],
                ),
              ),

              _buildActivityRangeSelector(),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Drag across the chart to inspect activity.',
            style: GoogleFonts.dmSans(
              fontSize: 9,
              color: brownLight,
            ),
          ),

          const SizedBox(height: 7),

          SizedBox(
            height: 135,
            width: double.infinity,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // Select the nearest activity bar when the user taps the chart.
              onTapDown: (details) {
                _selectActivityFromPosition(
                  details.localPosition.dx,
                  values.length,
                );
              },
              // Select a bar when the user starts dragging across the chart.
              onPanStart: (details) {
                _selectActivityFromPosition(
                  details.localPosition.dx,
                  values.length,
                );
              },
              // Update the selected bar continuously while dragging.
              onPanUpdate: (details) {
                _selectActivityFromPosition(
                  details.localPosition.dx,
                  values.length,
                );
              },
              child: CustomPaint(
                painter: _ActivityPainter(
                  values: values,
                  labels: labels,
                  selectedIndex: selectedIndex,
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

          Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 13,
                color: brownLight,
              ),
              const SizedBox(width: 5),
              Text(
                values.isEmpty
                    ? 'No activity data'
                    : 'Selected: ${labels[selectedIndex]}',
                style: GoogleFonts.dmSans(
                  fontSize: 9,
                  color: brownLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityRangeSelector() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildRangeButton('Today'),
          _buildRangeButton('Week'),
          _buildRangeButton('Month'),
        ],
      ),
    );
  }

  Widget _buildRangeButton(
      String range,
      ) {
    final bool selected =
        _activityRange == range;

    return GestureDetector(
      onTap: () {
        setState(() {
          _activityRange = range;
          _selectedActivityIndex = 0;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: selected
              ? green
              : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          range,
          style: GoogleFonts.dmSans(
            fontSize: 8,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : brownLight,
          ),
        ),
      ),
    );
  }

  void _selectActivityFromPosition(
      double dx,
      int count,
      ) {
    if (count <= 0) return;

    final double width =
        MediaQuery.of(context).size.width;

    double chartWidth =
        width - 64;

    if (chartWidth < 100) {
      chartWidth = 100;
    }

    double normalized = dx / chartWidth;

    if (normalized < 0) {
      normalized = 0;
    }

    if (normalized > 1) {
      normalized = 1;
    }

    final int maxIndex =
        count - 1;

    int index =
    (normalized * maxIndex).round();

    if (index < 0) {
      index = 0;
    }

    if (index > maxIndex) {
      index = maxIndex;
    }

    if (index != _selectedActivityIndex) {
      setState(() {
        _selectedActivityIndex = index;
      });
    }
  }

  Widget _buildActivityProgressCard() {
    final int dayIndex = _selectedHistoryIndex.clamp(0, _activityHistoryValues.length - 1);
    final double progress = _activityHistoryValues[dayIndex];
    final String selectedDay = _activityHistoryLabels[dayIndex];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DAILY GOAL', style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.8, color: brownLight)),
        const SizedBox(height: 5),
        Text('Activity Progress • $selectedDay', style: GoogleFonts.playfairDisplay(fontSize: 16, fontWeight: FontWeight.bold, color: brown)),
        const SizedBox(height: 8),
        Center(child: SizedBox(width: 124, height: 124, child: Stack(alignment: Alignment.center, children: [
          SizedBox.expand(child: CircularProgressIndicator(value: progress, strokeWidth: 10, backgroundColor: greenLight, valueColor: const AlwaysStoppedAnimation<Color>(green), strokeCap: StrokeCap.round)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${(progress * 100).round()}%', style: GoogleFonts.dmSans(fontSize: 27, fontWeight: FontWeight.w800, color: brown)),
            Text('of goal', style: GoogleFonts.dmSans(fontSize: 11, color: brownLight)),
          ]),
        ]))),
        const SizedBox(height: 8),
        const Divider(color: border),
        const SizedBox(height: 7),
        Row(children: [
          _activityMetric('12,500', 'Steps'),
          _activityMetricDivider(),
          _activityMetric('6.8', 'km'),
          _activityMetricDivider(),
          _activityMetric('482', 'kcal'),
        ]),
        const SizedBox(height: 7),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 6, backgroundColor: greenLight, valueColor: const AlwaysStoppedAnimation<Color>(green))),
        const SizedBox(height: 7),
        Row(children: [
          const Icon(Icons.pets_outlined, size: 15, color: brownLight),
          const SizedBox(width: 7),
          Expanded(child: Text('${selectedDay == 'Sat' ? 'Today’s goal reached' : '${((1 - progress) * 12_500).round()} steps remaining for $selectedDay.'}', style: GoogleFonts.dmSans(fontSize: 10, color: brownLight))),
        ]),
      ]),
    );
  }

  Widget _activityMetric(String value, String label) {
    return Expanded(child: Column(children: [
      Text(value, style: GoogleFonts.dmSans(fontSize: 17, fontWeight: FontWeight.w800, color: brown)),
      const SizedBox(height: 3),
      Text(label, style: GoogleFonts.dmSans(fontSize: 10, color: brownLight)),
    ]));
  }

  Widget _activityMetricDivider() => Container(width: 1, height: 38, color: border);

  // ============================================================
  // ACTIVITY HISTORY
  // ============================================================

  Widget _buildActivityHistoryCard() {
    int selectedIndex = _selectedHistoryIndex;

    if (selectedIndex < 0) {
      selectedIndex = 0;
    }

    if (selectedIndex >=
        _activityHistoryValues.length) {
      selectedIndex =
          _activityHistoryValues.length - 1;
    }

    final double selectedValue =
    _activityHistoryValues[selectedIndex];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACTIVITY HISTORY',
                      style: GoogleFonts.dmSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: brownLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_activityHistoryLabels[selectedIndex]} • ${(selectedValue * 100).round()}% activity',
                      style: GoogleFonts.dmSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: brown,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tan.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Past 7 days',
                  style: GoogleFonts.dmSans(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: brownLight,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          Text(
            'Daily comparison across the previous week.',
            style: GoogleFonts.dmSans(
              fontSize: 9,
              color: brownLight,
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 135,
            width: double.infinity,
            child: MouseRegion(
              onHover: (event) => _selectHistoryFromPosition(event.localPosition.dx),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _selectHistoryFromPosition(details.localPosition.dx),
                onPanStart: (details) => _selectHistoryFromPosition(details.localPosition.dx),
                onPanUpdate: (details) => _selectHistoryFromPosition(details.localPosition.dx),
                child: CustomPaint(
                  painter: _ActivityHistoryPainter(
                    values: _activityHistoryValues,
                    labels: _activityHistoryLabels,
                    selectedIndex: selectedIndex,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Selected day: ${_activityHistoryLabels[selectedIndex]}',
            style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w700, color: green),
          ),
        ],
      ),
    );
  }

  void _selectHistoryFromPosition(
      double dx,
      ) {
    final double width =
        MediaQuery.of(context).size.width;

    double chartWidth =
        width - 64;

    if (chartWidth < 100) {
      chartWidth = 100;
    }

    double normalized = dx / chartWidth;

    if (normalized < 0) {
      normalized = 0;
    }

    if (normalized > 1) {
      normalized = 1;
    }

    final int maxIndex =
        _activityHistoryValues.length - 1;

    int index =
    (normalized * maxIndex).round();

    if (index < 0) {
      index = 0;
    }

    if (index > maxIndex) {
      index = maxIndex;
    }

    if (index != _selectedHistoryIndex) {
      setState(() {
        _selectedHistoryIndex = index;
      });
    }
  }

  // ============================================================
  // DAILY STORY
  // ============================================================

  Widget _buildDailyStory() {
    final events = <_StoryEvent>[
      _StoryEvent('Healthy breakfast', 'Meal completed', '08:00', Icons.restaurant, const Color(0xFFF2E4D0)),
      _StoryEvent('Morning walk', '3.0 km • 4,120 steps', '10:30', Icons.directions_walk, const Color(0xFFF2E4D0)),
      _StoryEvent('Hydration', 'Water reminder completed', '12:45', Icons.water_drop_outlined, const Color(0xFFE7F2F5)),
      _StoryEvent('High activity', 'Play session detected', '03:00', Icons.monitor_heart_outlined, const Color(0xFFEAF2E5)),
      _StoryEvent('Afternoon nap', 'Resting for 52 minutes', '05:30', Icons.nightlight_round, const Color(0xFFF0EAF5)),
    ];
    return _sectionCard(
      eyebrow: 'TODAY', title: 'Daily Story', trailing: _statusPill('Preview', true),
      child: Column(children: List.generate(events.length, (index) {
        final event = events[index];
        return _storyTimelineItem(event, index != events.length - 1);
      })),
    );
  }

  Widget _storyTimelineItem(_StoryEvent event, bool showConnector) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Container(
          width: 25, height: 25,
          decoration: BoxDecoration(color: event.tint, shape: BoxShape.circle),
          child: Icon(event.icon, size: 13, color: brownLight),
        ),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w800, color: brown)),
          Text(event.description, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 9, color: brownLight)),
        ])),
        const SizedBox(width: 6),
        Text(event.time, style: GoogleFonts.dmSans(fontSize: 9, color: brownLight)),
        const SizedBox(width: 5),
        const Icon(Icons.check_circle, size: 13, color: green),
      ]),
    );
  }

  // ============================================================
  // SENSOR FEED
  // ============================================================

  Widget _buildSensorFeed(bool desktop) {
    final sensors = <_SensorItem>[
      _SensorItem('MQ-135 Air Quality', '210 PPM', Icons.air_rounded),
      _SensorItem('MPU6050 Motion', 'Moderate', Icons.monitor_heart_outlined),
      _SensorItem('GPS Location', 'Accurate  ±4 m', Icons.near_me_outlined),
      _SensorItem('Collar Fit', 'Secure  •  Good', Icons.pets_outlined),
      _SensorItem('AI Health Guard', 'Enabled  •  Monitoring', Icons.shield_outlined),
    ];
    return _sectionCard(
      eyebrow: 'ENVIRONMENT', title: 'Collar Sensor Feed', trailing: _statusPill('Sample data', true),
      child: Column(children: [
        ...sensors.map((sensor) => _sensorFeedRow(sensor)),
        const SizedBox(height: 3),
        Align(alignment: Alignment.centerLeft, child: Text('Illustrative values for UI preview — not live collar readings.', style: GoogleFonts.dmSans(fontSize: 9, color: brownLight))),
      ]),
    );
  }

  Widget _sensorFeedRow(_SensorItem sensor) {
    return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
      Icon(sensor.icon, size: 21, color: brownLight),
      const SizedBox(width: 12),
      Expanded(child: Text(sensor.name, style: GoogleFonts.dmSans(fontSize: 11, color: brownLight))),
      const SizedBox(width: 8),
      Flexible(child: Text(sensor.value, textAlign: TextAlign.right, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w800, color: brown))),
      const SizedBox(width: 8),
      Container(width: 7, height: 7, decoration: const BoxDecoration(color: green, shape: BoxShape.circle)),
    ]));
  }

  // ============================================================
  // ALERTS
  // ============================================================

  Widget _buildAlerts() {
    final alerts = <_AlertPreview>[
      _AlertPreview('Heart rate returned to normal', 'Rocky’s heart rate is now within the normal resting range.', '10 min ago', Icons.check_circle_outline, greenLight),
      _AlertPreview('Air quality changed', 'MQ-135 detected a moderate air-quality level.', '25 min ago', Icons.info_outline, const Color(0xFFF8EFCF)),
    ];
    return _sectionCard(
      eyebrow: 'SMART NOTIFICATIONS', title: 'Recent Alerts',
      trailing: TextButton(onPressed: () {}, child: Text('View all  ›', style: GoogleFonts.dmSans(fontSize: 11, color: brownLight))),
      child: Column(children: alerts.map(_alertPreviewCard).toList()),
    );
  }

  Widget _alertPreviewCard(_AlertPreview alert) {
    return Container(
      width: double.infinity, margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFFAF6EF), borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: alert.tint, borderRadius: BorderRadius.circular(11)), child: Icon(alert.icon, color: brownLight, size: 20)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(alert.title, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w800, color: brown)),
          const SizedBox(height: 3),
          Text(alert.description, style: GoogleFonts.dmSans(fontSize: 9, color: brownLight)),
          const SizedBox(height: 5),
          Text(alert.time, style: GoogleFonts.dmSans(fontSize: 9, color: brownLight)),
        ])),
      ]),
    );
  }

  // ============================================================
  // PET REPORTS
  // ============================================================

  Widget _buildGenerateReportCard() {
    return _sectionCard(
      eyebrow: 'PET WELLNESS SUMMARY',
      title: 'Generate Report',
      trailing: const Icon(Icons.picture_as_pdf_outlined, color: green, size: 21),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create a shareable report of your pet’s activity and collar summary.',
            style: GoogleFonts.dmSans(fontSize: 10, color: brownLight),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _reportPeriodButton('Daily', Icons.today_outlined),
              _reportPeriodButton('Weekly', Icons.date_range_outlined),
              _reportPeriodButton('Monthly', Icons.calendar_month_outlined),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _reportPeriodButton(String period, IconData icon) {
    return OutlinedButton.icon(
      onPressed: () => _showReportPreview(period),
      icon: Icon(icon, size: 15),
      label: Text(period),
      style: OutlinedButton.styleFrom(
        foregroundColor: brown,
        side: const BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        textStyle: GoogleFonts.dmSans(fontSize: 10, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _showReportPreview(String period) async {
    final String petName = widget.petState.name;
    final String today = _formatReportDate(DateTime.now());
    final List<String> reportLines = _reportLinesFor(period);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('$period Report Preview', style: GoogleFonts.playfairDisplay(color: brown, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(petName, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w800, color: brown)),
              Text('Generated on $today', style: GoogleFonts.dmSans(fontSize: 10, color: brownLight)),
              const Divider(height: 20, color: border),
              ...reportLines.map((line) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• $line', style: GoogleFonts.dmSans(fontSize: 11, color: brown)),
              )),
              const SizedBox(height: 4),
              Text('This is a wellness summary, not a veterinary diagnosis.', style: GoogleFonts.dmSans(fontSize: 10, color: brownLight, fontStyle: FontStyle.italic)),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text('Close', style: GoogleFonts.dmSans(color: brownLight))),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _generatePetReportPdf(period);
            },
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
            label: const Text('Generate PDF'),
            style: ElevatedButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }

  List<String> _reportLinesFor(String period) {
    final double averageActivity = _activityHistoryValues.reduce((a, b) => a + b) / _activityHistoryValues.length;
    final int averageHeartRate = (_heartRateValues.reduce((a, b) => a + b) / _heartRateValues.length).round();
    final String periodLabel = period == 'Daily' ? 'Today' : period == 'Weekly' ? 'Last 7 days' : 'Last 30 days';
    final String activitySummary = period == 'Daily'
        ? '12,500 steps | 6.8 km | 482 kcal'
        : period == 'Weekly'
        ? 'Weekly activity goal progress: ${(averageActivity * 100).round()}%'
        : 'Monthly activity goal progress: ${(averageActivity * 100).round()}%';
    return [
      'Report period: $periodLabel',
      'Pet profile: ${widget.petState.name}, ${widget.petState.breed}, ${widget.petState.age}',
      'Activity: $activitySummary',
      'Average heart rate: $averageHeartRate bpm',
      'Rest and sleep: 8 hours 20 minutes',
      'Hydration: 5 water breaks',
      'Collar battery: $_batteryLevel%',
      'GPS tracking: ${_locationTrackingOn ? 'Enabled' : 'Disabled'}',
      'Air quality: ${_airSensorOn ? 'Good' : 'Monitoring paused'}',
      'AI Health Guard: ${_wellnessScore >= 80 ? 'Good wellness status' : 'Attention recommended'}',
      'Recent alerts: No critical alerts',
      'Wellness score: $_wellnessScore/100',
    ];
  }

  Future<void> _generatePetReportPdf(String period) async {
    final document = pw.Document();
    final String petName = widget.petState.name;
    final String generatedDate = _formatReportDate(DateTime.now());
    final List<String> lines = _reportLinesFor(period);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => [
          pw.Text('PawSense Pet Report', style: pw.TextStyle(fontSize: 23, fontWeight: pw.FontWeight.bold, color: PdfColor(0.29, 0.21, 0.17))),
          pw.SizedBox(height: 8),
          pw.Text('$period Wellness Summary', style: pw.TextStyle(fontSize: 16, color: PdfColor(0.44, 0.60, 0.41))),
          pw.SizedBox(height: 16),
          pw.Text('Pet: $petName', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.Text('Generated: $generatedDate', style: const pw.TextStyle(fontSize: 10)),
          pw.Divider(height: 24),
          pw.Text('Activity, health and collar summary', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          ...lines.map((line) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Text('• $line', style: const pw.TextStyle(fontSize: 11)),
          )),
          pw.SizedBox(height: 16),
          pw.Text('PawSense wellness summary. For health concerns, consult a qualified veterinarian.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        ],
      ),
    );

    try {
      await Printing.layoutPdf(
        onLayout: (_) async => document.save(),
        name: 'PawSense_${petName.replaceAll(' ', '_')}_${period}_Report.pdf',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not generate the PDF. Please try again.')),
      );
    }
  }

  String _formatReportDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _sectionCard({required String eyebrow, required String title, Widget? trailing, required Widget child}) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(eyebrow, style: GoogleFonts.dmSans(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.8, color: brownLight)),
            const SizedBox(height: 5),
            Text(title, style: GoogleFonts.playfairDisplay(fontSize: 17, fontWeight: FontWeight.bold, color: brown)),
          ])),
          if (trailing != null) trailing,
        ]),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}


class _StoryEvent {
  final String title; final String description; final String time; final IconData icon; final Color tint;
  const _StoryEvent(this.title, this.description, this.time, this.icon, this.tint);
}

class _AlertPreview {
  final String title; final String description; final String time; final IconData icon; final Color tint;
  const _AlertPreview(this.title, this.description, this.time, this.icon, this.tint);
}

// ================================================================
// VACCINATION ENTRY
// ================================================================

/// Immutable vaccination item used by the dashboard presentation layer.
///
/// For completed entries, [date] represents the administration date. For
/// pending entries, [date] represents the veterinarian-confirmed due date.
class _VaccinationEntry {
  final String vaccineName;
  final DateTime date;
  final bool isCompleted;

  const _VaccinationEntry({
    required this.vaccineName,
    required this.date,
    required this.isCompleted,
  });
}

// ================================================================
// VITAL DATA
// ================================================================

class _VitalData {
  final String title;
  final String value;
  final String unit;
  final String status;
  final IconData icon;
  final Color iconColor;

  const _VitalData({
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
    required this.iconColor,
  });
}

// ================================================================
// SENSOR DATA
// ================================================================

class _SensorItem {
  final String name;
  final String value;
  final IconData icon;

  const _SensorItem(
      this.name,
      this.value,
      this.icon,
      );
}

// ================================================================
// HEART RATE PAINTER
// ================================================================

class _HeartRatePainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final int selectedIndex;

  _HeartRatePainter({
    required this.values,
    required this.labels,
    required this.selectedIndex,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    if (values.isEmpty) return;

    const double left = 8;
    const double right = 8;
    const double top = 15;
    const double bottom = 30;

    final double chartWidth =
        size.width - left - right;

    final double chartHeight =
        size.height - top - bottom;

    final Paint gridPaint = Paint()
      ..color = const Color(0xFFEFE6DA)
      ..strokeWidth = 1;

    final Paint linePaint = Paint()
      ..color = const Color(0xFF709A68)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint fillPaint = Paint()
      ..color = const Color(0xFF709A68).withValues(alpha: 0.10)
      ..style = PaintingStyle.fill;

    final Paint dotPaint = Paint()
      ..color = const Color(0xFF709A68)
      ..style = PaintingStyle.fill;

    final Paint selectedPaint = Paint()
      ..color = const Color(0xFF4B362C)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 4; i++) {
      final double y =
          top + chartHeight * (i / 3);

      canvas.drawLine(
        Offset(left, y),
        Offset(
          size.width - right,
          y,
        ),
        gridPaint,
      );
    }

    final List<Offset> points = [];

    double minValue = values.first;
    double maxValue = values.first;

    for (final double value in values) {
      if (value < minValue) {
        minValue = value;
      }

      if (value > maxValue) {
        maxValue = value;
      }
    }

    minValue -= 5;
    maxValue += 5;

    if (maxValue - minValue < 10) {
      maxValue += 5;
      minValue -= 5;
    }

    for (int i = 0; i < values.length; i++) {
      final double x =
          left +
              chartWidth *
                  (i / (values.length - 1));

      final double normalized =
          (values[i] - minValue) /
              (maxValue - minValue);

      final double y =
          top +
              chartHeight *
                  (1 - normalized);

      points.add(
        Offset(
          x,
          y,
        ),
      );
    }

    final Path fillPath = Path();

    fillPath.moveTo(
      points.first.dx,
      size.height - bottom,
    );

    for (final Offset point in points) {
      fillPath.lineTo(
        point.dx,
        point.dy,
      );
    }

    fillPath.lineTo(
      points.last.dx,
      size.height - bottom,
    );

    fillPath.close();

    canvas.drawPath(
      fillPath,
      fillPaint,
    );

    final Path linePath = Path();

    linePath.moveTo(
      points.first.dx,
      points.first.dy,
    );

    for (int i = 1; i < points.length; i++) {
      final Offset previous =
      points[i - 1];

      final Offset current =
      points[i];

      final double controlX =
          (previous.dx + current.dx) / 2;

      linePath.cubicTo(
        controlX,
        previous.dy,
        controlX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    canvas.drawPath(
      linePath,
      linePaint,
    );

    for (int i = 0; i < points.length; i++) {
      final Offset point = points[i];

      canvas.drawCircle(
        point,
        i == selectedIndex ? 5 : 3,
        i == selectedIndex
            ? selectedPaint
            : dotPaint,
      );

      if (i == selectedIndex) {
        final TextPainter textPainter =
        TextPainter(
          text: TextSpan(
            text:
            '${values[i].toStringAsFixed(0)} bpm',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4B362C),
            ),
          ),
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();

        double labelX =
            point.dx -
                textPainter.width / 2;

        if (labelX < 0) {
          labelX = 0;
        }

        if (labelX +
            textPainter.width >
            size.width) {
          labelX =
              size.width -
                  textPainter.width;
        }

        textPainter.paint(
          canvas,
          Offset(
            labelX,
            point.dy - 22,
          ),
        );
      }
    }

    for (int i = 0; i < labels.length; i++) {
      final double x =
          left +
              chartWidth *
                  (i / (labels.length - 1));

      final TextPainter textPainter =
      TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF8B6B55),
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      double labelX =
          x - textPainter.width / 2;

      if (labelX < 0) {
        labelX = 0;
      }

      if (labelX +
          textPainter.width >
          size.width) {
        labelX =
            size.width -
                textPainter.width;
      }

      textPainter.paint(
        canvas,
        Offset(
          labelX,
          size.height - 18,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _HeartRatePainter oldDelegate,
      ) {
    return oldDelegate.selectedIndex !=
        selectedIndex ||
        oldDelegate.values != values;
  }
}

// ================================================================
// ACTIVITY PAINTER
// ================================================================

class _ActivityPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final int selectedIndex;

  _ActivityPainter({
    required this.values,
    required this.labels,
    required this.selectedIndex,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    if (values.isEmpty) return;

    const double left = 8;
    const double right = 8;
    const double top = 12;
    const double bottom = 30;

    final double chartWidth =
        size.width - left - right;

    final double chartHeight =
        size.height - top - bottom;

    final Paint gridPaint = Paint()
      ..color = const Color(0xFFEFE6DA)
      ..strokeWidth = 1;

    final Paint barPaint = Paint()
      ..color = const Color(0xFF709A68)
      ..style = PaintingStyle.fill;

    final Paint selectedPaint = Paint()
      ..color = const Color(0xFF4B362C)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 4; i++) {
      final double y =
          top + chartHeight * (i / 3);

      canvas.drawLine(
        Offset(left, y),
        Offset(
          size.width - right,
          y,
        ),
        gridPaint,
      );
    }

    final double slotWidth =
        chartWidth / values.length;

    for (int i = 0; i < values.length; i++) {
      final double value =
      values[i]
          .clamp(0.0, 1.0)
          .toDouble();

      final double barWidth =
      (slotWidth * 0.46)
          .clamp(18.0, 44.0)
          .toDouble();

      final double x =
          left +
              slotWidth * i +
              (slotWidth - barWidth) / 2;

      final double barHeight =
          chartHeight * value;

      final double y =
          top +
              chartHeight -
              barHeight;

      final Rect rect = Rect.fromLTWH(
        x,
        y,
        barWidth,
        barHeight,
      );

      final RRect roundedRect =
      RRect.fromRectAndRadius(
        rect,
        const Radius.circular(7),
      );

      canvas.drawRRect(
        roundedRect,
        i == selectedIndex
            ? selectedPaint
            : barPaint,
      );

      if (i == selectedIndex) {
        final TextPainter textPainter =
        TextPainter(
          text: TextSpan(
            text:
            '${(value * 100).round()}%',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4B362C),
            ),
          ),
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();

        textPainter.paint(
          canvas,
          Offset(
            x +
                barWidth / 2 -
                textPainter.width / 2,
            y - 18,
          ),
        );
      }

      final TextPainter labelPainter =
      TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF8B6B55),
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      labelPainter.layout();

      labelPainter.paint(
        canvas,
        Offset(
          x +
              barWidth / 2 -
              labelPainter.width / 2,
          size.height - 18,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _ActivityPainter oldDelegate,
      ) {
    return oldDelegate.selectedIndex !=
        selectedIndex ||
        oldDelegate.values != values;
  }
}

// ================================================================
// ACTIVITY HISTORY PAINTER
// ================================================================

class _ActivityHistoryPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final int selectedIndex;

  _ActivityHistoryPainter({
    required this.values,
    required this.labels,
    required this.selectedIndex,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    if (values.isEmpty) return;

    const double left = 8;
    const double right = 8;
    const double top = 12;
    const double bottom = 30;

    final double chartWidth =
        size.width - left - right;

    final double chartHeight =
        size.height - top - bottom;

    final Paint gridPaint = Paint()
      ..color = const Color(0xFFEFE6DA)
      ..strokeWidth = 1;

    final Paint barPaint = Paint()
      ..color = const Color(0xFFE0C7A9)
      ..style = PaintingStyle.fill;

    final Paint selectedPaint = Paint()
      ..color = const Color(0xFF709A68)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 4; i++) {
      final double y =
          top + chartHeight * (i / 3);

      canvas.drawLine(
        Offset(left, y),
        Offset(
          size.width - right,
          y,
        ),
        gridPaint,
      );
    }

    final double slotWidth =
        chartWidth / values.length;

    for (int i = 0; i < values.length; i++) {
      final double value =
      values[i]
          .clamp(0.0, 1.0)
          .toDouble();

      final double barWidth =
      (slotWidth * 0.48)
          .clamp(20.0, 48.0)
          .toDouble();

      final double x =
          left +
              slotWidth * i +
              (slotWidth - barWidth) / 2;

      final double barHeight =
          chartHeight * value;

      final double y =
          top +
              chartHeight -
              barHeight;

      final RRect rect =
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x,
          y,
          barWidth,
          barHeight,
        ),
        const Radius.circular(7),
      );

      canvas.drawRRect(
        rect,
        i == selectedIndex
            ? selectedPaint
            : barPaint,
      );

      if (i == selectedIndex) {
        final TextPainter textPainter =
        TextPainter(
          text: TextSpan(
            text:
            '${(value * 100).round()}%',
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4B362C),
            ),
          ),
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();

        textPainter.paint(
          canvas,
          Offset(
            x +
                barWidth / 2 -
                textPainter.width / 2,
            y - 18,
          ),
        );
      }

      final TextPainter labelPainter =
      TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF8B6B55),
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      labelPainter.layout();

      labelPainter.paint(
        canvas,
        Offset(
          x +
              barWidth / 2 -
              labelPainter.width / 2,
          size.height - 18,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _ActivityHistoryPainter oldDelegate,
      ) {
    return oldDelegate.selectedIndex !=
        selectedIndex ||
        oldDelegate.values != values;
  }
}
