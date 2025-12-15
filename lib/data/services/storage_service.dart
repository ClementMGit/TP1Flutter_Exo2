import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadAvatar(File file, String userId) async {
    final ref = FirebaseStorage.instance.ref().child('avatars/$userId.png');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }


  Future<String> getSoundUrl(String name) async {
    return await _storage.ref('sounds/$name').getDownloadURL();
  }
}
