import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void main() {
  runApp(const PhotoGalleryApp());
}

class PhotoGalleryApp extends StatelessWidget {
  const PhotoGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo Gallery App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const GalleryScreen(),
    );
  }
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final ImagePicker _picker = ImagePicker();
  List<File> _images = []; // Danh sách ảnh đã chụp

  @override
  void initState() {
    super.initState();
    _loadSavedImages(); // Tải ảnh đã lưu khi khởi động app
  }

  // Hàm tải ảnh đã lưu từ bộ nhớ cục bộ
  Future<void> _loadSavedImages() async {
    // Chỉ tải ảnh đã lưu trên mobile
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final dir = Directory('${directory.path}/photos');
      if (await dir.exists()) {
        final files = dir.listSync().where((file) => file.path.endsWith('.jpg') || file.path.endsWith('.png'));
        setState(() {
          _images = files.map((file) => File(file.path)).toList();
        });
      }
    } catch (e) {
      print('Lỗi khi tải ảnh: $e');
    }
  }

  // Hàm xin quyền truy cập camera
  Future<bool> _requestCameraPermission() async {
    // Trên web, camera permission có thể không cần thiết
    if (kIsWeb) return true;

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  // Hàm xin quyền truy cập bộ nhớ
  Future<bool> _requestStoragePermission() async {
    // Trên desktop/web, không cần quyền storage
    if (!Platform.isAndroid && !Platform.isIOS) return true;

    final status = await Permission.storage.request();
    return status.isGranted;
  }

  // Hàm chụp ảnh từ camera
  Future<void> _takePhoto() async {
    // Kiểm tra và xin quyền camera
    if (!await _requestCameraPermission()) {
      _showErrorDialog('Không có quyền truy cập camera. Vui lòng cấp quyền trong cài đặt.');
      return;
    }

    // Kiểm tra và xin quyền bộ nhớ (chỉ trên mobile)
    if (!await _requestStoragePermission()) {
      _showErrorDialog('Không có quyền truy cập bộ nhớ. Vui lòng cấp quyền trong cài đặt.');
      return;
    }

    try {
      // Thử camera trước, nếu không được thì dùng gallery
      XFile? photo;
      try {
        photo = await _picker.pickImage(source: ImageSource.camera);
      } catch (e) {
        // Nếu camera không khả dụng, thử gallery
        photo = await _picker.pickImage(source: ImageSource.gallery);
      }

      if (photo != null) {
        final File imageFile = File(photo.path);
        // Lưu ảnh vào bộ nhớ cục bộ (chỉ trên mobile)
        if (Platform.isAndroid || Platform.isIOS) {
          await _saveImageToLocal(imageFile);
        }
        setState(() {
          _images.add(imageFile);
        });
      } else {
        _showErrorDialog('Không thể chọn ảnh. Vui lòng thử lại.');
      }
    } catch (e) {
      _showErrorDialog('Lỗi khi chọn ảnh: $e\n\nGợi ý: Trên web/desktop, hãy thử chọn ảnh từ gallery.');
    }
  }

  // Hàm lưu ảnh vào bộ nhớ cục bộ
  Future<void> _saveImageToLocal(File imageFile) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final dir = Directory('${directory.path}/photos');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedImage = await imageFile.copy('${dir.path}/$fileName');
      print('Ảnh đã lưu: ${savedImage.path}');
    } catch (e) {
      print('Lỗi khi lưu ảnh: $e');
    }
  }

  // Hàm hiển thị dialog lỗi
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lỗi'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Gallery'),
        centerTitle: true,
      ),
      body: _images.isEmpty
          ? const Center(
              child: Text(
                'Chưa có ảnh nào. Nhấn nút camera để chụp ảnh đầu tiên!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, // 3 cột trên mỗi hàng
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                ),
                itemCount: _images.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      // Có thể thêm chức năng xem ảnh lớn hơn ở đây
                      _showFullImage(_images[index]);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.file(
                        _images[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _takePhoto,
        tooltip: 'Chọn ảnh từ camera hoặc gallery',
        child: const Icon(Icons.add_a_photo),
      ),
    );
  }

  // Hàm hiển thị ảnh lớn
  void _showFullImage(File imageFile) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.file(imageFile),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Đóng'),
            ),
          ],
        ),
      ),
    );
  }
}