import 'package:flutter/material.dart';

class SkillWidget extends StatefulWidget {
  final List<String> initialSkills;
  final Function(List<String>) onSave;

  const SkillWidget({
    super.key,
    required this.initialSkills,
    required this.onSave,
  });

  @override
  State<SkillWidget> createState() => _SkillWidgetState();
}

class _SkillWidgetState extends State<SkillWidget> {
  late final List<String> _allSkills;
  late final List<String> _selectedSkills;
  final TextEditingController _inputController = TextEditingController();

  @override
  void initState() {
    _allSkills = [
      "Leadership",
      "Teamwork",
      "Visioner",
      "Target oriented",
      "Consistent",
      "Good communication skills",
      "English",
      "Responsibility",
    ];

    // Đảm bảo các kỹ năng ban đầu đều nằm trong danh sách gợi ý
    for (var skill in widget.initialSkills) {
      if (!_allSkills.contains(skill)) {
        _allSkills.add(skill);
      }
    }

    _selectedSkills = List.from(widget.initialSkills);

    // Nếu ban đầu rỗng, chọn mặc định "Responsibility" để giống ảnh mockup
    if (_selectedSkills.isEmpty) {
      _selectedSkills.add("Responsibility");
    }

    super.initState();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Add Skill",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF150B3D),
              ),
            ),
            const SizedBox(height: 20),

            // Chip grid (Wrap)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _allSkills.map((skill) {
                    final isSelected = _selectedSkills.contains(skill);
                    return _buildChip(
                      skill,
                      isSelected,
                      // Click vào chip để chọn / bỏ chọn
                      () {
                        setState(() {
                          if (isSelected) {
                            _selectedSkills.remove(skill);
                          } else {
                            _selectedSkills.add(skill);
                          }
                        });
                      },
                      // Click vào nút x để xoá hẳn khỏi danh sách
                      () {
                        setState(() {
                          _allSkills.remove(skill);
                          _selectedSkills.remove(skill);
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nhập kỹ năng tuỳ chỉnh mới
            TextField(
              controller: _inputController,
              style: const TextStyle(color: Color(0xFF150B3D), fontSize: 14),
              onSubmitted: (value) {
                _addCustomSkill(value);
              },
              decoration: InputDecoration(
                hintText: "Type custom skill & press enter...",
                hintStyle: const TextStyle(color: Color(0xFF95969D), fontSize: 13),
                filled: true,
                fillColor: const Color(0xFFF8F9FE),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFFFF9228)),
                  onPressed: () {
                    _addCustomSkill(_inputController.text);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nút bấm SAVE và CLOSE
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onSave(_selectedSkills);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF130160),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      "SAVE",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF130160), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "CLOSE",
                      style: TextStyle(
                        color: Color(0xFF130160),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addCustomSkill(String value) {
    final skill = value.trim();
    if (skill.isNotEmpty) {
      setState(() {
        if (!_allSkills.contains(skill)) {
          _allSkills.add(skill);
        }
        if (!_selectedSkills.contains(skill)) {
          _selectedSkills.add(skill);
        }
        _inputController.clear();
      });
    }
  }

  Widget _buildChip(String label, bool isSelected, VoidCallback onToggle, VoidCallback onDelete) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF9228) : const Color(0xFFF1F2F6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF524B6B),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () {
                // Ngăn chặn sự kiện chạm kích hoạt onToggle của cha
                onDelete();
              },
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Icon(
                  Icons.close,
                  size: 14,
                  color: isSelected ? Colors.white : const Color(0xFF524B6B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
