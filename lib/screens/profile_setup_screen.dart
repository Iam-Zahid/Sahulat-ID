import 'package:flutter/material.dart';
import '../models/emergency_profile.dart';
import '../services/profile_store.dart';
import 'qr_card_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _fatherController = TextEditingController();
  final _phoneController = TextEditingController();
  final _conditionController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _emergencyController = TextEditingController();

  String? _selectedBloodGroup;
  bool _isGenerating = false;

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-'
  ];

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fatherController.dispose();
    _phoneController.dispose();
    _conditionController.dispose();
    _allergiesController.dispose();
    _emergencyController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _generateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    // Simulate "Creating Secure Profile..." spinner matching HTML transition of 1.8s
    await Future.delayed(const Duration(milliseconds: 1800));

    final profile = EmergencyProfile(
      fullName: _nameController.text.trim(),
      fatherName: _fatherController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      bloodGroup: _selectedBloodGroup,
      medicalConditions: _conditionController.text.trim().isEmpty
          ? null
          : _conditionController.text.trim(),
      allergies: _allergiesController.text.trim().isEmpty
          ? null
          : _allergiesController.text.trim(),
      backupContact: _emergencyController.text.trim(),
    );

    // Save profile offline
    await ProfileStore.saveProfile(profile);

    if (!mounted) return;

    // Navigate to QR Card screen and clear backstack
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const QRCardScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color surfaceContainerLowest = Color(0xFF070D1F);
    const Color primaryColor = Color(0xFFB2C5FF);
    const Color secondaryColor = Color(0xFFE6C364);

    return Scaffold(
      backgroundColor: surfaceContainerLowest,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Stack(
            children: [
              // Main Scrollable Canvas
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: 20.0,
                    right: 20.0,
                    top: 150.0, // Space for the top header
                    bottom: 120.0, // Space for bottom CTA
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // REQUIRED INFORMATION SECTION
                      _buildSectionHeader('Required Information', primaryColor),
                      const SizedBox(height: 12),
                      _buildGlassCard(
                        children: [
                          _buildTextField(
                            label: 'FULL NAME',
                            controller: _nameController,
                            icon: Icons.person_outline,
                            placeholder: 'Enter your full name',
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Full name is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          _buildTextField(
                            label: "FATHER'S NAME",
                            controller: _fatherController,
                            icon: Icons.people_outline,
                            placeholder: "Enter father's name",
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return "Father's name is required";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          _buildTextField(
                            label: 'PHONE NUMBER',
                            controller: _phoneController,
                            icon: Icons.call_outlined,
                            placeholder: '03XX-XXXXXXX',
                            keyboardType: TextInputType.phone,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Phone number is required';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // MEDICAL INFORMATION SECTION (OPTIONAL)
                      _buildSectionHeader('Medical Information', secondaryColor,
                          trailing: 'OPTIONAL'),
                      const SizedBox(height: 12),
                      _buildGlassCard(
                        borderHighlight: Border(
                          top: BorderSide(
                              color: secondaryColor.withOpacity(0.8),
                              width: 2.0),
                        ),
                        children: [
                          // Blood Group Dropdown Selector
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding:
                                    EdgeInsets.only(left: 4.0, bottom: 6.0),
                                child: Text(
                                  'BLOOD GROUP',
                                  style: TextStyle(
                                    fontFamily: 'DM Sans',
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white60,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: surfaceContainerLowest.withOpacity(0.5),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.08),
                                  ),
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 4.0),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.water_drop,
                                      color: Color(0xFFFFA9A9),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedBloodGroup,
                                          hint: const Text(
                                            'Select Blood Group',
                                            style: TextStyle(
                                              fontFamily: 'DM Sans',
                                              fontSize: 15,
                                              color: Colors.white30,
                                            ),
                                          ),
                                          dropdownColor: const Color(0xFF191F32),
                                          icon: const Icon(
                                            Icons.expand_more,
                                            color: Colors.white30,
                                          ),
                                          isExpanded: true,
                                          items: _bloodGroups.map((group) {
                                            return DropdownMenuItem<String>(
                                              value: group,
                                              child: Text(
                                                group,
                                                style: const TextStyle(
                                                  fontFamily: 'DM Sans',
                                                  fontSize: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (val) {
                                            setState(() {
                                              _selectedBloodGroup = val;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    if (_selectedBloodGroup != null) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFA9A9)
                                              .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(6.0),
                                        ),
                                        child: Text(
                                          _selectedBloodGroup!,
                                          style: const TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFFFA9A9),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _buildTextField(
                            label: 'MEDICAL CONDITION',
                            controller: _conditionController,
                            icon: Icons.monitor_heart_outlined,
                            placeholder:
                                'List chronic conditions, e.g., Diabetes, Hypertension',
                            maxLines: 2,
                          ),
                          const SizedBox(height: 18),
                          _buildTextField(
                            label: 'ALLERGIES',
                            controller: _allergiesController,
                            icon: Icons.warning_amber_outlined,
                            placeholder:
                                'Food, medication, or environmental allergies',
                            maxLines: 2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // EMERGENCY CONTACT SECTION
                      _buildSectionHeader('Emergency Contact', const Color(0xFFFFA9A9)),
                      const SizedBox(height: 12),
                      _buildGlassCard(
                        children: [
                          _buildTextField(
                            label: 'BACKUP CONTACT NUMBER',
                            controller: _emergencyController,
                            icon: Icons.person_add_outlined,
                            placeholder: "Guardian or relative's number",
                            keyboardType: TextInputType.phone,
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Backup contact is required';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Fixed Beautiful Header
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.only(
                    left: 20.0,
                    right: 20.0,
                    top: 16.0,
                    bottom: 16.0,
                  ),
                  decoration: BoxDecoration(
                    color: surfaceContainerLowest.withOpacity(0.85),
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withOpacity(0.04),
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.menu,
                              color: Colors.white,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 12),
                          const Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.shield,
                                size: 28,
                                color: Colors.white10,
                              ),
                              Icon(
                                Icons.shield_outlined,
                                size: 26,
                                color: primaryColor,
                              ),
                              Icon(
                                Icons.favorite,
                                size: 10,
                                color: Color(0xFFFFA9A9),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Sahulat ID',
                            style: TextStyle(
                              fontFamily: 'Nunito Sans',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Emergency Profile Setup',
                        style: TextStyle(
                          fontFamily: 'Nunito Sans',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _pulseAnimation.value,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFF5B8CFF),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'This information is stored only on your device',
                            style: TextStyle(
                              fontFamily: 'DM Sans',
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF5B8CFF),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom CTA Button
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        surfaceContainerLowest,
                        surfaceContainerLowest.withOpacity(0.95),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.7, 1.0],
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Container(
                        height: 56,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.0),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF5B8CFF).withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isGenerating ? null : _generateProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5B8CFF),
                            foregroundColor: const Color(0xFF001848),
                            disabledBackgroundColor:
                                const Color(0xFF5B8CFF).withOpacity(0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.0),
                            ),
                          ),
                          child: _isGenerating
                              ? const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Color(0xFF001848),
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Creating Secure Profile...',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.qr_code_2,
                                      size: 22,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Generate My QR Code',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_forward,
                                      size: 18,
                                    ),
                                  ],
                                ),
                        ),
                      ),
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

  Widget _buildSectionHeader(String title, Color accentColor,
      {String? trailing}) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white70,
            letterSpacing: 1.2,
          ),
        ),
        if (trailing != null) ...[
          const Spacer(),
          Text(
            trailing,
            style: const TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Colors.white38,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGlassCard({List<Widget>? children, Border? borderHighlight}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF191F32).withOpacity(0.65),
        border: borderHighlight ??
            Border.all(
              color: Colors.white.withOpacity(0.04),
              width: 1.0,
            ),
        borderRadius: BorderRadius.circular(24.0),
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children ?? [],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String placeholder,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white60,
              letterSpacing: 1.0,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF070D1F).withOpacity(0.5),
            border: Border.all(
              color: Colors.white.withOpacity(0.08),
            ),
            borderRadius: BorderRadius.circular(16.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            crossAxisAlignment: maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: maxLines > 1 ? 16.0 : 0.0),
                child: Icon(
                  icon,
                  color: const Color(0xFFB2C5FF),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  maxLines: maxLines,
                  keyboardType: keyboardType,
                  validator: validator,
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 15,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: placeholder,
                    hintStyle: const TextStyle(
                      fontFamily: 'DM Sans',
                      fontSize: 15,
                      color: Colors.white30,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                        vertical: maxLines > 1 ? 14.0 : 16.0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
