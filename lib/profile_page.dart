import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_application_1/widgets/about_me_widget.dart';
import 'package:flutter_application_1/widgets/skill_widget.dart';
import 'package:flutter_application_1/widgets/language_widget.dart';
import 'package:flutter_application_1/widgets/experience_widget.dart';
import 'package:flutter_application_1/widgets/education_widget.dart';
import 'package:flutter_application_1/widgets/appreciation_widget.dart';
import 'package:flutter_application_1/services/database_helper.dart';

class ProfilePage extends StatefulWidget {
  final String? openSection;
  const ProfilePage({super.key, this.openSection});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String aboutMe = "";
  List<String> skills = [];
  List<String> languages = [];
  final TextEditingController _aboutMeController = TextEditingController(
    text: "",
  );

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final profile = await DatabaseHelper.instance.getProfile();
    final dbSkills = await DatabaseHelper.instance.getSkills();
    final dbLanguages = await DatabaseHelper.instance.getLanguages();

    setState(() {
      aboutMe = profile?['about_me'] ?? '';
      _aboutMeController.text = aboutMe;
      skills = dbSkills.map((s) => s['name'] as String).toList();
      languages = dbLanguages.map((l) => l['name'] as String).toList();
    });

    // Sau khi render giao diện, nếu được yêu cầu mở một mục chỉnh sửa cụ thể từ trang Home thì tự động kích hoạt dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.openSection != null) {
        _triggerDialog(widget.openSection!);
      }
    });
  }

  void _triggerDialog(String section) {
    if (section == 'about_me') {
      _showAboutMeDialog();
    } else if (section == 'skill') {
      _showSkillDialog();
    } else if (section == 'work_experience') {
      _showExperienceDialog();
    } else if (section == 'education') {
      _showEducationDialog();
    } else if (section == 'language') {
      _showLanguageDialog();
    } else if (section == 'appreciation') {
      _showAppreciationDialog();
    }
  }

  void _showAboutMeDialog() {
    showDialog(
      context: context,
      builder: (context) => AboutMeWidget(
        initialText: aboutMe,
        onSave: (updatedText) {
          setState(() {
            aboutMe = updatedText;
            _aboutMeController.text = aboutMe;
          });
        },
      ),
    );
  }

  void _showSkillDialog() {
    showDialog(
      context: context,
      builder: (context) => SkillWidget(
        initialSkills: skills,
        onSave: (updatedSkills) {
          setState(() {
            skills = updatedSkills;
          });
        },
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => LanguageWidget(
        initialLanguages: languages,
        onSave: (updatedLanguages) {
          setState(() {
            languages = updatedLanguages;
          });
        },
      ),
    );
  }

  void _showExperienceDialog() {
    showDialog(
      context: context,
      builder: (context) => ExperienceWidget(onDataChanged: _loadProfileData),
    );
  }

  void _showEducationDialog() {
    showDialog(
      context: context,
      builder: (context) => EducationWidget(onDataChanged: _loadProfileData),
    );
  }

  void _showAppreciationDialog() {
    showDialog(
      context: context,
      builder: (context) => AppreciationWidget(onDataChanged: _loadProfileData),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFF524B6B),
            weight: 1,
            size: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Color(0xFF150B3D),
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            // Logo UTC
            Center(
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    "assets/images/logo.png",
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Tên user
            const Text(
              'Nguyễn Duy Bình',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF150B3D),
              ),
            ),
            const SizedBox(height: 4),
            // Email user
            const Text(
              '6451071005@st.utc2.edu.vn',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF524B6E),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // Danh sách các thông tin Profile
            InfoItemWidget(
              title: "About me",
              iconUrl: "assets/icons/about_me_icon.svg",
              onTap: _showAboutMeDialog,
            ),
            InfoItemWidget(
              title: "Work experience",
              iconUrl: "assets/icons/work_experience_icon.svg",
              onTap: _showExperienceDialog,
            ),
            InfoItemWidget(
              title: "Education",
              iconUrl: "assets/icons/education_icon.svg",
              onTap: _showEducationDialog,
            ),
            InfoItemWidget(
              title: "Skill",
              iconUrl: "assets/icons/skill_icon.svg",
              onTap: _showSkillDialog,
            ),
            InfoItemWidget(
              title: "Language",
              iconUrl: "assets/icons/language_icon.svg",
              onTap: _showLanguageDialog,
            ),
            InfoItemWidget(
              title: "Appreciation",
              iconUrl: "assets/icons/appreciation_icon.svg",
              onTap: _showAppreciationDialog,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: ElevatedButton(
            onPressed: () async {
              // Lưu cập nhật thay đổi vào SQLite trước khi quay về Home
              await DatabaseHelper.instance.updateProfile({
                'about_me': aboutMe,
              });
              await DatabaseHelper.instance.saveSkills(skills);
              await DatabaseHelper.instance.saveLanguages(languages);
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF130160),
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: const Text(
              'UPDATE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class InfoItemWidget extends StatelessWidget {
  final String title;
  final String iconUrl;
  final VoidCallback onTap;
  const InfoItemWidget({
    super.key,
    required this.title,
    required this.iconUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            SvgPicture.asset(iconUrl, width: 24, height: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF150B3D),
                ),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF2EC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Icon(Icons.add, color: Color(0xFFFF9228), size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
