import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:weathor/models/user_profile.dart';
import 'package:weathor/utils/secrets.dart';

class ProfileService {
  final ImagePicker _picker = ImagePicker();
  final Box _userBox = Hive.box(Secrets.userPreferencesBox);

  // Get user profile
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final data = _userBox.get('profile_$userId');
      if (data != null) {
        return UserProfile.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Save user profile
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      await _userBox.put('profile_${profile.userId}', profile.toJson());
    } catch (e) {
      print('Error saving user profile: $e');
      throw Exception('Failed to save profile');
    }
  }

  // Request camera permission
  Future<bool> _requestCameraPermission() async {
    try {
      print('=== PERMISSION DEBUG ===');
      print('Checking camera permission...');
      
      var status = await Permission.camera.status;
      print('Camera permission status: $status');
      
      if (status.isDenied) {
        print('Requesting camera permission...');
        status = await Permission.camera.request();
        print('Camera permission after request: $status');
      }
      
      print('Final camera permission status: $status');
      print('=== END PERMISSION DEBUG ===');
      
      return status.isGranted;
    } catch (e) {
      print('Error requesting camera permission: $e');
      return false;
    }
  }

  // Pick image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      print('=== CAMERA PICKER DEBUG ===');
      print('Initializing camera picker...');
      
      // Request camera permission
      final hasPermission = await _requestCameraPermission();
      if (!hasPermission) {
        print('Camera permission denied');
        print('=== END CAMERA PICKER DEBUG ===');
        return null;
      }
      
      print('Camera permission granted, opening camera...');
      
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      print('Camera picker result: ${image?.path ?? 'null'}');
      
      if (image != null) {
        final file = File(image.path);
        print('File exists: ${await file.exists()}');
        print('File size: ${await file.length()} bytes');
        print('=== END CAMERA PICKER DEBUG ===');
        return file;
      }
      print('No image selected from camera');
      print('=== END CAMERA PICKER DEBUG ===');
      return null;
    } catch (e) {
      print('=== CAMERA PICKER ERROR ===');
      print('Error picking image from camera: $e');
      print('Error type: ${e.runtimeType}');
      print('=== END CAMERA PICKER ERROR ===');
      return null;
    }
  }

  // Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      print('=== GALLERY PICKER DEBUG ===');
      print('Initializing gallery picker...');
      
      // For modern Android versions, we don't need to request storage permission
      // The system will handle it automatically
      print('Opening gallery picker...');
      
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      
      print('Gallery picker result: ${image?.path ?? 'null'}');
      
      if (image != null) {
        final file = File(image.path);
        print('File exists: ${await file.exists()}');
        print('File size: ${await file.length()} bytes');
        print('=== END GALLERY PICKER DEBUG ===');
        return file;
      }
      print('No image selected from gallery');
      print('=== END GALLERY PICKER DEBUG ===');
      return null;
    } catch (e) {
      print('=== GALLERY PICKER ERROR ===');
      print('Error picking image from gallery: $e');
      print('Error type: ${e.runtimeType}');
      print('=== END GALLERY PICKER ERROR ===');
      return null;
    }
  }

  // Update profile image
  Future<String?> updateProfileImage(String userId, File imageFile) async {
    try {
      // In a real app, you would upload this to a cloud storage service
      // For now, we'll just store the local path
      final profile = await getUserProfile(userId);
      if (profile != null) {
        final updatedProfile = profile.copyWith(
          profileImagePath: imageFile.path,
          updatedAt: DateTime.now(),
        );
        await saveUserProfile(updatedProfile);
        return imageFile.path;
      }
      return null;
    } catch (e) {
      print('Error updating profile image: $e');
      return null;
    }
  }

  // Update profile information
  Future<UserProfile?> updateProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? location,
  }) async {
    try {
      final profile = await getUserProfile(userId);
      if (profile != null) {
        final updatedProfile = profile.copyWith(
          firstName: firstName ?? profile.firstName,
          lastName: lastName ?? profile.lastName,
          phoneNumber: phoneNumber ?? profile.phoneNumber,
          dateOfBirth: dateOfBirth ?? profile.dateOfBirth,
          location: location ?? profile.location,
          updatedAt: DateTime.now(),
        );
        await saveUserProfile(updatedProfile);
        return updatedProfile;
      }
      return null;
    } catch (e) {
      print('Error updating profile: $e');
      return null;
    }
  }

  // Create initial profile
  Future<UserProfile> createProfile({
    required String userId,
    required String email,
  }) async {
    try {
      final profile = UserProfile.create(
        userId: userId,
        email: email,
      );
      await saveUserProfile(profile);
      return profile;
    } catch (e) {
      print('Error creating profile: $e');
      throw Exception('Failed to create profile');
    }
  }
} 