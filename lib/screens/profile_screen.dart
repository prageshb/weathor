import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:weathor/blocs/auth/auth_bloc.dart';
import 'package:weathor/blocs/theme/theme_bloc.dart';
import 'package:weathor/models/user_profile.dart';
import 'package:weathor/services/profile_service.dart';
import 'package:weathor/utils/app_theme.dart';
import 'package:weathor/widgets/theme_switcher.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();
  UserProfile? _userProfile;
  bool _isLoading = true;
  bool _localDarkMode = false; // Local fallback state

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    // Load theme on init
    context.read<ThemeBloc>().add(LoadTheme());
  }

  Future<void> _loadUserProfile() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final profile = await _profileService.getUserProfile(authState.userId);
      if (profile != null) {
        setState(() {
          _userProfile = profile;
          _isLoading = false;
        });
      } else {
        // Create new profile
        final newProfile = await _profileService.createProfile(
          userId: authState.userId,
          email: authState.email,
        );
        setState(() {
          _userProfile = newProfile;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      print('=== IMAGE PICKER DEBUG ===');
      print('Attempting to pick image from: ${source.toString()}');
      
      File? imageFile;
      if (source == ImageSource.camera) {
        print('Opening camera...');
        imageFile = await _profileService.pickImageFromCamera();
      } else {
        print('Opening gallery...');
        imageFile = await _profileService.pickImageFromGallery();
      }

      print('Image file result: ${imageFile?.path ?? 'null'}');

      if (imageFile != null && _userProfile != null) {
        print('Image selected successfully, updating profile...');
        final authState = context.read<AuthBloc>().state;
        if (authState is Authenticated) {
          final imagePath = await _profileService.updateProfileImage(
            authState.userId,
            imageFile,
          );
          if (imagePath != null) {
            setState(() {
              _userProfile = _userProfile!.copyWith(
                profileImagePath: imagePath,
                updatedAt: DateTime.now(),
              );
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile image updated successfully!')),
            );
          } else {
            print('Failed to update profile image');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to update profile image')),
            );
          }
        }
      } else {
        print('No image selected or user profile is null');
        if (imageFile == null) {
          // Check if it's a permission issue
          if (source == ImageSource.camera) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Camera permission denied. Please grant camera permission in settings.'),
                duration: Duration(seconds: 3),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No image selected from gallery. Please try again.'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        }
      }
      print('=== END IMAGE PICKER DEBUG ===');
    } catch (e) {
      print('=== IMAGE PICKER ERROR ===');
      print('Error updating profile image: $e');
      print('Error type: ${e.runtimeType}');
      print('=== END IMAGE PICKER ERROR ===');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating profile image: $e'),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showImagePickerDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choose Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditProfileDialog() {
    final firstNameController = TextEditingController(
      text: _userProfile?.firstName ?? '',
    );
    final lastNameController = TextEditingController(
      text: _userProfile?.lastName ?? '',
    );
    final phoneController = TextEditingController(
      text: _userProfile?.phoneNumber ?? '',
    );
    final locationController = TextEditingController(
      text: _userProfile?.location ?? '',
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'First Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Last Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final authState = context.read<AuthBloc>().state;
                if (authState is Authenticated) {
                  final updatedProfile = await _profileService.updateProfile(
                    userId: authState.userId,
                    firstName: firstNameController.text.isNotEmpty
                        ? firstNameController.text
                        : null,
                    lastName: lastNameController.text.isNotEmpty
                        ? lastNameController.text
                        : null,
                    phoneNumber: phoneController.text.isNotEmpty
                        ? phoneController.text
                        : null,
                    location: locationController.text.isNotEmpty
                        ? locationController.text
                        : null,
                  );
                  if (updatedProfile != null) {
                    setState(() {
                      _userProfile = updatedProfile;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated successfully!')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDarkMode 
        ? const Color(0xFF121212) 
        : const Color(0xFF4A90E2);
    final secondaryColor = isDarkMode 
        ? const Color(0xFF1E1E1E) 
        : const Color(0xFF87CEEB);
    
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                backgroundColor,
                secondaryColor,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Thor-themed App Bar for Loading
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Mini lightning effects
                            ...List.generate(4, (index) {
                              return Transform.rotate(
                                angle: (index * 90) * (3.14159 / 180),
                                child: Container(
                                  width: 1,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.blue.withOpacity(0.6),
                                        Colors.white.withOpacity(0.4),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                            
                            // Mini Thor's Hammer
                            Container(
                              width: 20,
                              height: 20,
                              child: CustomPaint(
                                painter: MiniThorHammerPainter(),
        ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Thor\'s Profile',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Thor's Hammer Loading
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Lightning effects
                              ...List.generate(6, (index) {
                                return Transform.rotate(
                                  angle: (index * 60) * (3.14159 / 180),
                                  child: Container(
                                    width: 2,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.blue.withOpacity(0.6),
                                          Colors.white.withOpacity(0.4),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              
                              // Thor's Hammer
                              Container(
                                width: 50,
                                height: 50,
                                child: CustomPaint(
                                  painter: ThorHammerPainter(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Loading Thor\'s Profile...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontFamily: 'Inter',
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
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              backgroundColor,
              secondaryColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Thor-themed App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
                    const SizedBox(width: 12),
                    Container(
                      width: 35,
                      height: 35,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Mini lightning effects
                          ...List.generate(4, (index) {
                            return Transform.rotate(
                              angle: (index * 90) * (3.14159 / 180),
                              child: Container(
                                width: 1,
                                height: 20,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.blue.withOpacity(0.6),
                                      Colors.white.withOpacity(0.4),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          
                          // Mini Thor's Hammer
                          Container(
                            width: 20,
                            height: 20,
                            child: CustomPaint(
                              painter: MiniThorHammerPainter(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Thor\'s Profile',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const Spacer(),
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              if (themeState is ThemeLoaded) {
                          _localDarkMode = themeState.isDarkMode;
                return ThemeSwitcher(
                  isDarkMode: themeState.isDarkMode,
                  onThemeChanged: (isDark) {
                    print('Theme switcher toggled to: $isDark');
                    setState(() {
                                _localDarkMode = isDark;
                    });
                    context.read<ThemeBloc>().add(SetTheme(isDark: isDark));
                  },
                );
              }
              return ThemeSwitcher(
                isDarkMode: _localDarkMode,
                onThemeChanged: (isDark) {
                  print('Theme switcher fallback toggled to: $isDark');
                  setState(() {
                              _localDarkMode = isDark;
                  });
                  context.read<ThemeBloc>().add(SetTheme(isDark: isDark));
                },
              );
            },
          ),
        ],
      ),
              ),
              
              // Profile Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
        child: Column(
          children: [
                      // Profile Image Section with Thor theme
            Center(
              child: Stack(
                children: [
                  Container(
                              width: 130,
                              height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                                  color: Colors.blue,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.3),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                      ),
                                ],
                    ),
                    child: ClipOval(
                      child: _userProfile?.profileImagePath != null
                          ? Image.file(
                              File(_userProfile!.profileImagePath!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.person,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showImagePickerDialog,
                      child: Container(
                                  width: 40,
                                  height: 40,
                        decoration: BoxDecoration(
                                    color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(0.4),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                          ),
                                    ],
                        ),
                                  child: const Icon(
                          Icons.camera_alt,
                                    color: Colors.white,
                                    size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
                      const SizedBox(height: 30),

                      // User Info Section with Thor theme
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                              _buildThorInfoRow('Warrior Name', _userProfile?.displayName ?? 'Not set'),
                              const Divider(color: Colors.white24),
                              _buildThorInfoRow('Warrior Email', _userProfile?.email ?? ''),
                              const Divider(color: Colors.white24),
                              _buildThorInfoRow('Communication', _userProfile?.phoneNumber ?? 'Not set'),
                              const Divider(color: Colors.white24),
                              _buildThorInfoRow('Realm Location', _userProfile?.location ?? 'Not set'),
                              const Divider(color: Colors.white24),
                              _buildThorInfoRow(
                                'Joined Weathor',
                      _userProfile?.createdAt != null
                          ? '${_userProfile!.createdAt.day}/${_userProfile!.createdAt.month}/${_userProfile!.createdAt.year}'
                          : 'Not available',
                    ),
                  ],
                ),
              ),
            ),
                      const SizedBox(height: 30),

                      // Action Buttons with Thor theme
            Row(
              children: [
                Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.blue.withOpacity(0.8),
                                    Colors.blue.withOpacity(0.6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                  child: ElevatedButton.icon(
                    onPressed: _showEditProfileDialog,
                                icon: const Icon(Icons.edit, color: Colors.white),
                                label: const Text(
                                  'Edit Profile',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                    style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                                  ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<AuthBloc>().add(SignOut());
                    },
                                icon: const Icon(Icons.logout, color: Colors.white),
                                label: const Text(
                                  'Leave Asgard',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                    style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThorInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Thor's Hammer (Mjölnir) Custom Painter for Profile Screen
class ThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Hammer head (rectangular)
    final hammerHeadWidth = size.width * 0.6;
    final hammerHeadHeight = size.height * 0.3;
    final hammerHeadRect = Rect.fromCenter(
      center: Offset(centerX, centerY - size.height * 0.15),
      width: hammerHeadWidth,
      height: hammerHeadHeight,
    );
    
    // Rounded corners for hammer head
    final hammerHeadRRect = RRect.fromRectAndRadius(
      hammerHeadRect,
      const Radius.circular(8),
    );
    
    // Hammer handle
    final handleWidth = size.width * 0.08;
    final handleHeight = size.height * 0.6;
    final handleRect = Rect.fromCenter(
      center: Offset(centerX, centerY + size.height * 0.2),
      width: handleWidth,
      height: handleHeight,
    );
    
    // Draw hammer head
    canvas.drawRRect(hammerHeadRRect, paint);
    canvas.drawRRect(hammerHeadRRect, strokePaint);
    
    // Draw hammer handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(4)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(4)),
      strokePaint,
    );
    
    // Add metallic shine effect
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final shineRect = Rect.fromLTWH(
      hammerHeadRect.left + hammerHeadWidth * 0.1,
      hammerHeadRect.top + hammerHeadHeight * 0.1,
      hammerHeadWidth * 0.3,
      hammerHeadHeight * 0.8,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(shineRect, const Radius.circular(4)),
      shinePaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Mini Thor's Hammer (Mjölnir) Custom Painter for Profile Screen App Bar
class MiniThorHammerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;
    
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Hammer head (rectangular)
    final hammerHeadWidth = size.width * 0.6;
    final hammerHeadHeight = size.height * 0.3;
    final hammerHeadRect = Rect.fromCenter(
      center: Offset(centerX, centerY - size.height * 0.15),
      width: hammerHeadWidth,
      height: hammerHeadHeight,
    );
    
    // Rounded corners for hammer head
    final hammerHeadRRect = RRect.fromRectAndRadius(
      hammerHeadRect,
      const Radius.circular(4),
    );
    
    // Hammer handle
    final handleWidth = size.width * 0.08;
    final handleHeight = size.height * 0.6;
    final handleRect = Rect.fromCenter(
      center: Offset(centerX, centerY + size.height * 0.2),
      width: handleWidth,
      height: handleHeight,
    );
    
    // Draw hammer head
    canvas.drawRRect(hammerHeadRRect, paint);
    canvas.drawRRect(hammerHeadRRect, strokePaint);
    
    // Draw hammer handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(2)),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, const Radius.circular(2)),
      strokePaint,
    );
    
    // Add metallic shine effect
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final shineRect = Rect.fromLTWH(
      hammerHeadRect.left + hammerHeadWidth * 0.1,
      hammerHeadRect.top + hammerHeadHeight * 0.1,
      hammerHeadWidth * 0.3,
      hammerHeadHeight * 0.8,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(shineRect, const Radius.circular(2)),
      shinePaint,
    );
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 