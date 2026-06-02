import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/database_helper.dart';

class EducationWidget extends StatefulWidget {
  final VoidCallback onDataChanged;

  const EducationWidget({
    super.key,
    required this.onDataChanged,
  });

  @override
  State<EducationWidget> createState() => _EducationWidgetState();
}

class _EducationWidgetState extends State<EducationWidget> {
  List<Map<String, dynamic>> _educations = [];
  bool _isLoading = true;

  // Form State
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _degreeController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  int? _editingId; // null khi thêm mới, có giá trị khi đang chỉnh sửa

  @override
  void initState() {
    super.initState();
    _loadEducations();
  }

  @override
  void dispose() {
    _degreeController.dispose();
    _schoolController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _loadEducations() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getEducations();
    setState(() {
      _educations = data;
      _isLoading = false;
    });
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _degreeController.clear();
      _schoolController.clear();
      _durationController.clear();
    });
  }

  void _startEditing(Map<String, dynamic> edu) {
    setState(() {
      _editingId = edu['id'];
      _degreeController.text = edu['degree'] ?? '';
      _schoolController.text = edu['school'] ?? '';
      _durationController.text = edu['duration'] ?? '';
    });
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'degree': _degreeController.text.trim(),
      'school': _schoolController.text.trim(),
      'duration': _durationController.text.trim(),
    };

    if (_editingId == null) {
      // Thêm mới
      await DatabaseHelper.instance.addEducation(data);
    } else {
      // Cập nhật
      await DatabaseHelper.instance.updateEducation(_editingId!, data);
    }

    _clearForm();
    await _loadEducations();
    widget.onDataChanged(); // Thông báo để trang chính load lại
  }

  Future<void> _deleteEducation(int id) async {
    final db = await DatabaseHelper.instance.database;
    if (db == null) {
      // In-memory fallback delete
      DatabaseHelper.instance.getEducations().then((list) {
        list.removeWhere((item) => item['id'] == id);
        _loadEducations();
        widget.onDataChanged();
      });
    } else {
      await db.delete('educations', where: 'id = ?', whereArgs: [id]);
      await _loadEducations();
      widget.onDataChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _editingId == null ? "Add Education" : "Edit Education",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF150B3D),
                    ),
                  ),
                  if (_editingId != null)
                    TextButton(
                      onPressed: _clearForm,
                      child: const Text("Add New", style: TextStyle(color: Color(0xFFFF9228))),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Form nhập liệu
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField("Degree", _degreeController, "e.g. Information Technology"),
                    const SizedBox(height: 12),
                    _buildTextField("School/University", _schoolController, "e.g. University of Oxford"),
                    const SizedBox(height: 12),
                    _buildTextField("Duration", _durationController, "e.g. Sep 2010 - Aug 2013 • 5 Years"),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Nút lưu form
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF130160),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _editingId == null ? "ADD EDUCATION" : "UPDATE EDUCATION",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              const Text(
                "Your Education",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF150B3D),
                ),
              ),
              const SizedBox(height: 8),

              // Danh sách giáo dục hiện có
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF130160)))
                  : _educations.isEmpty
                      ? const Text("No education added yet.", style: TextStyle(color: Colors.grey, fontSize: 13))
                      : Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _educations.length,
                            itemBuilder: (context, index) {
                              final edu = _educations[index];
                              return Card(
                                color: const Color(0xFFF8F9FE),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  title: Text(
                                    edu['degree'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF150B3D)),
                                  ),
                                  subtitle: Text(
                                    "${edu['school']} | ${edu['duration']}",
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF524B6B)),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 18),
                                        onPressed: () => _startEditing(edu),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                                        onPressed: () => _deleteEducation(edu['id']),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("CLOSE", style: TextStyle(color: Color(0xFF130160), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Color(0xFF150B3D), fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF524B6B), fontSize: 13),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFFF8F9FE),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Please enter $label";
        }
        return null;
      },
    );
  }
}
