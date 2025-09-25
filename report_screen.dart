import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/hazard_model.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';
import '../models/user_model.dart';

class ReportScreen extends StatefulWidget {
  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  File? _image;
  final StorageService storage = StorageService();
  final LocationService locationService = LocationService();
  User? currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    User? user = await storage.getUser();
    setState(() {
      currentUser = user;
      if (user != null) {
        _nameController.text = user.name;
        _phoneController.text = user.phone;
      }
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: EdgeInsets.all(16),
          padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.black87, Colors.blueGrey.shade900],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.cyanAccent.withOpacity(0.6),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '📷 Select Image Source',
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _imagePickerOption(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                  _imagePickerOption(
                    icon: Icons.image,
                    label: 'Gallery',
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (source != null) {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
      );
      if (pickedFile != null) {
        setState(() => _image = File(pickedFile.path));
      }
    }
  }

  Widget _imagePickerOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(20),
            child: Icon(icon, color: Colors.cyanAccent, size: 32),
          ),
          SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.cyanAccent)),
        ],
      ),
    );
  }

  void _submitReport() async {
    if (_formKey.currentState!.validate() && currentUser != null) {
      final position = await locationService.getCurrentLocation();
      if (position == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('⚠️ Could not get location')));
        return;
      }

      Hazard report = Hazard(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        latitude: position.latitude,
        longitude: position.longitude,
        reportedAt: DateTime.now(),
        userName: _nameController.text,
        userEmail: currentUser!.email,
        userPhone: _phoneController.text,
        imagePath: _image?.path,
      );

      await storage.saveHazard(report);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Report submitted successfully!',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );

      _titleController.clear();
      _descriptionController.clear();
      setState(() => _image = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Hazard Report"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/neon_bg.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.blueAccent.withOpacity(0.1),
                  Colors.black.withOpacity(0.3),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Main form card with glass effect
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.cyanAccent.withOpacity(0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: 20),
                          _buildTextField(_nameController, 'Your Name'),
                          SizedBox(height: 15),
                          _buildTextField(
                            _phoneController,
                            'Phone Number',
                            keyboardType: TextInputType.phone,
                          ),
                          SizedBox(height: 15),
                          _buildTextField(_titleController, 'Report Title'),
                          SizedBox(height: 15),
                          _buildTextField(
                            _descriptionController,
                            'Description',
                            maxLines: 3,
                          ),
                          SizedBox(height: 20),
                          _image == null
                              ? Text(
                                  '📌 No image selected',
                                  style: TextStyle(
                                    color: Colors.cyanAccent,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(_image!, height: 150),
                                ),
                          SizedBox(height: 15),
                          _buildButton(
                            "Upload Image",
                            _pickImage,
                            icon: Icons.image,
                          ),
                          SizedBox(height: 20),
                          _buildButton(
                            "Submit Report",
                            _submitReport,
                            isPrimary: true,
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
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(color: Colors.cyanAccent),
      cursorColor: Colors.cyanAccent,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.cyanAccent),
        filled: true,
        fillColor: Colors.black.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.cyanAccent),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.cyanAccent.withOpacity(0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.cyanAccent, width: 2),
        ),
      ),
      validator: (val) => val!.isEmpty ? 'Enter $label' : null,
    );
  }

  Widget _buildButton(
    String text,
    VoidCallback onPressed, {
    IconData? icon,
    bool isPrimary = false,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(
        icon ?? Icons.check,
        color: isPrimary ? Colors.black : Colors.cyanAccent,
      ),
      label: Text(
        text,
        style: TextStyle(
          color: isPrimary ? Colors.black : Colors.cyanAccent,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary ? Colors.cyanAccent : Colors.transparent,
        side: isPrimary
            ? null
            : BorderSide(color: Colors.cyanAccent, width: 1.5),
        padding: EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: isPrimary ? 6 : 0,
      ),
    );
  }
}
