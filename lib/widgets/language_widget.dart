import 'package:flutter/material.dart';

class LanguageWidget extends StatefulWidget {
  final List<String> initialLanguages;
  final Function(List<String>) onSave;

  const LanguageWidget({
    super.key,
    required this.initialLanguages,
    required this.onSave,
  });

  @override
  State<LanguageWidget> createState() => _LanguageWidgetState();
}

class _LanguageWidgetState extends State<LanguageWidget> {
  late final List<String> _allLanguages;
  late final List<String> _selectedLanguages;
  final TextEditingController _inputController = TextEditingController();

  @override
  void initState() {
    _allLanguages = [
      "English",
      "German",
      "Spanish",
      "Mandarin",
      "Italy",
      "Vietnamese",
      "Japanese",
      "Korean",
      "French",
    ];

    for (var lang in widget.initialLanguages) {
      if (!_allLanguages.contains(lang)) {
        _allLanguages.add(lang);
      }
    }

    _selectedLanguages = List.from(widget.initialLanguages);

    if (_selectedLanguages.isEmpty) {
      _selectedLanguages.addAll(["English", "German"]);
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
              "Add Language",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF150B3D),
              ),
            ),
            const SizedBox(height: 20),

            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _allLanguages.map((lang) {
                    final isSelected = _selectedLanguages.contains(lang);
                    return _buildChip(
                      lang,
                      isSelected,
                      () {
                        setState(() {
                          if (isSelected) {
                            _selectedLanguages.remove(lang);
                          } else {
                            _selectedLanguages.add(lang);
                          }
                        });
                      },
                      () {
                        setState(() {
                          _allLanguages.remove(lang);
                          _selectedLanguages.remove(lang);
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _inputController,
              style: const TextStyle(color: Color(0xFF150B3D), fontSize: 14),
              onSubmitted: (value) {
                _addCustomLanguage(value);
              },
              decoration: InputDecoration(
                hintText: "Type custom language & press enter...",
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
                    _addCustomLanguage(_inputController.text);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onSave(_selectedLanguages);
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

  void _addCustomLanguage(String value) {
    final lang = value.trim();
    if (lang.isNotEmpty) {
      setState(() {
        if (!_allLanguages.contains(lang)) {
          _allLanguages.add(lang);
        }
        if (!_selectedLanguages.contains(lang)) {
          _selectedLanguages.add(lang);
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
