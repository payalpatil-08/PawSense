
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class PetState extends ChangeNotifier {
  String name = 'Rocky';
  String breed = 'Golden Retriever';
  String color = 'Golden';
  String location = 'Kolhapur';
  String age = '3 years';
  String gender = 'Male';

  Uint8List? imageBytes;

  // Load Rocky's previously saved photo when the app starts.
  Future<void> loadSavedPetPhoto() async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final imageFile = File('${directory.path}/rocky_profile_photo.jpg');

      if (await imageFile.exists()) {
        imageBytes = await imageFile.readAsBytes();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Unable to load pet photo: $e');
    }
  }

  // Save the selected photo permanently on the device.
  Future<void> _savePetPhoto(Uint8List? bytes) async {
    try {
      final directory = await getApplicationDocumentsDirectory();

      final imageFile = File('${directory.path}/rocky_profile_photo.jpg');

      if (bytes == null) {
        if (await imageFile.exists()) {
          await imageFile.delete();
        }
        return;
      }

      await imageFile.writeAsBytes(bytes, flush: true);
    } catch (e) {
      debugPrint('Unable to save pet photo: $e');
      rethrow;
    }
  }

  void updatePet({
    String? name,
    String? breed,
    String? color,
    String? location,
    String? age,
    String? gender,
    Uint8List? imageBytes,
    bool updateImage = false,
  }) {
    if (name != null) this.name = name;
    if (breed != null) this.breed = breed;
    if (color != null) this.color = color;
    if (location != null) this.location = location;
    if (age != null) this.age = age;
    if (gender != null) this.gender = gender;

    if (updateImage) {
      this.imageBytes = imageBytes;

      // Save the photo without blocking the UI.
      _savePetPhoto(imageBytes).catchError((error) {
        debugPrint('Pet photo persistence failed: $error');
      });
    }

    notifyListeners();
  }
}
