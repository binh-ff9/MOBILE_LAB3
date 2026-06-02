import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/database_helper.dart';

class ExperienceWidget extends StatefulWidget {
  final VoidCallback onDataChanged;

  const ExperienceWidget({
    super.key,
    required this.onDataChanged,
  });

  @override
  State<ExperienceWidget> createState() => _ExperienceWidgetState();
}

class _ExperienceWidgetState extends State<ExperienceWidget> {
  List<Map<String, dynamic>> _experiences = [];
  bool _isLoading = true;

  // Form State
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  int? _editingId; // null khi thêm mới, có giá trị khi đang chỉnh sửa

  @override
  void initState() {
    super.initState();
    _loadExperiences();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _loadExperiences() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getExperiences();
    setState(() {
      _experiences = data;
      _isLoading = false;
    });
  }

  void _clearForm() {
    setState(() {
      _editingId = null;
      _titleController.clear();
      _companyController.clear();
      _durationController.clear();
    });
  }

  void _startEditing(Map<String, dynamic> exp) {
    setState(() {
      _editingId = exp['id'];
      _titleController.text = exp['title'] ?? '';
      _companyController.text = exp['company'] ?? '';
      _durationController.text = exp['duration'] ?? '';
    });
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'title': _titleController.text.trim(),
      'company': _companyController.text.trim(),
      'duration': _durationController.text.trim(),
    };

    if (_editingId == null) {
      // Thêm mới
      await DatabaseHelper.instance.addExperience(data);
    } else {
      // Cập nhật
      await DatabaseHelper.instance.updateExperience(_editingId!, data);
    }

    _clearForm();
    await _loadExperiences();
    widget.onDataChanged(); // Thông báo để trang chính load lại
  }

  Future<void> _deleteExperience(int id) async {
    // Để giữ tính ổn định cho cả in-memory fallback, database helper sẽ tự xóa
    final db = await DatabaseHelper.instance.database;
    if (db == null) {
      // In-memory fallback delete
      DatabaseHelper.instance.getExperiences().then((list) {
        list.removeWhere((item) => item['id'] == id);
        _loadExperiences();
        widget.onDataChanged();
      });
    } else {
      await db.delete('experiences', where: 'id = ?', whereArgs: [id]);
      await _loadExperiences();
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
                    _editingId == null ? "Add Experience" : "Edit Experience",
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
                    _buildTextField("Job Title", _titleController, "e.g. Manager"),
                    const SizedBox(height: 12),
                    _buildTextField("Company", _companyController, "e.g. Amazon Inc"),
                    const SizedBox(height: 12),
                    _buildTextField("Duration", _durationController, "e.g. Jan 2015 - Feb 2022 • 5 Years"),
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
                        _editingId == null ? "ADD EXPERIENCE" : "UPDATE EXPERIENCE",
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
                "Your Experiences",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF150B3D),
                ),
              ),
              const SizedBox(height: 8),

              // Danh sách kinh nghiệm hiện có
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF130160)))
                  : _experiences.isEmpty
                      ? const Text("No experiences added yet.", style: TextStyle(color: Colors.grey, fontSize: 13))
                      : Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _experiences.length,
                            itemBuilder: (context, index) {
                              final exp = _experiences[index];
                              return Card(
                                color: const Color(0xFFF8F9FE),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  title: Text(
                                    exp['title'] ?? '',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF150B3D)),
                                  ),
                                  subtitle: Text(
                                    "${exp['company']} | ${exp['duration']}",
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF524B6B)),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 18),
                                        onPressed: () => _startEditing(exp),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                                        onPressed: () => _deleteExperience(exp['id']),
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
