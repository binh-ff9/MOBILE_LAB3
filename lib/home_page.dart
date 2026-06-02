import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_application_1/services/database_helper.dart';
import 'package:flutter_application_1/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _experiences = [];
  List<Map<String, dynamic>> _educations = [];
  List<Map<String, dynamic>> _skills = [];
  List<Map<String, dynamic>> _languages = [];
  List<Map<String, dynamic>> _appreciations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await DatabaseHelper.instance.getProfile();
      final experiences = await DatabaseHelper.instance.getExperiences();
      final educations = await DatabaseHelper.instance.getEducations();
      final skills = await DatabaseHelper.instance.getSkills();
      final languages = await DatabaseHelper.instance.getLanguages();
      final appreciations = await DatabaseHelper.instance.getAppreciations();

      setState(() {
        _profile = profile;
        _experiences = experiences;
        _educations = educations;
        _skills = skills;
        _languages = languages;
        _appreciations = appreciations;
      });
    } catch (e) {
      debugPrint("Error loading data from DatabaseHelper: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToProfile({String? section}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(openSection: section),
      ),
    );
    _loadData(); // Tự động load lại dữ liệu từ SQLite khi quay lại Home
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF130160)),
        ),
      );
    }

    final String name = _profile?['name'] ?? 'Nguyễn Duy Bình DEMO';
    final String email = _profile?['email'] ?? 'orlando.diggs@email.com';
    final String location = _profile?['location'] ?? 'California, USA';
    final String followers = _profile?['followers'] ?? '120k';
    final String following = _profile?['following'] ?? '23k';
    final String aboutMe =
        _profile?['about_me'] ?? 'Lorem ipsum dolor sit amet...';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Top Panel / Header (Gradient + Info)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2E2E6A), Color(0xFF130160)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Share & Settings
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.share_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.settings_outlined,
                              color: Colors.white,
                              size: 24,
                            ),
                            onPressed: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Avatar & Basic Info
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withAlpha(50),
                                width: 3,
                              ),
                            ),
                            child: const CircleAvatar(
                              radius: 36,
                              backgroundColor: Colors.white,
                              backgroundImage: NetworkImage(
                                'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200&h=200&fit=crop',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  location,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withAlpha(200),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Followers, Following & Edit Button
                      Row(
                        children: [
                          Text(
                            followers,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Follower',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withAlpha(180),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            following,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Following',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withAlpha(180),
                            ),
                          ),
                          const Spacer(),
                          // Edit Profile Button
                          ElevatedButton.icon(
                            onPressed: () => _navigateToProfile(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white.withAlpha(30),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Colors.white.withAlpha(60),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            icon: const Text(
                              'Edit profile',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            label: const Icon(Icons.edit_outlined, size: 16),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 2. Sections (About me, Work experience, etc.)
            // About me
            _buildSectionCard(
              title: "About me",
              iconUrl: "assets/icons/about_me_icon.svg",
              isEditable: true,
              onHeaderActionTap: () => _navigateToProfile(section: 'about_me'),
              child: Text(
                aboutMe,
                style: const TextStyle(
                  color: Color(0xFF524B6B),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),

            // Work Experience
            _buildSectionCard(
              title: "Work experience",
              iconUrl: "assets/icons/work_experience_icon.svg",
              isEditable: false,
              onHeaderActionTap: () =>
                  _navigateToProfile(section: 'work_experience'),
              child: _experiences.isEmpty
                  ? const Text(
                      "No work experience added.",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Column(
                      children: _experiences.map((exp) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      exp['title'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF150B3D),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      exp['company'] ?? '',
                                      style: const TextStyle(
                                        color: Color(0xFF524B6B),
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      exp['duration'] ?? '',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFFFF9228),
                                  size: 20,
                                ),
                                onPressed: () => _navigateToProfile(
                                  section: 'work_experience',
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // Education
            _buildSectionCard(
              title: "Education",
              iconUrl: "assets/icons/education_icon.svg",
              isEditable: false,
              onHeaderActionTap: () => _navigateToProfile(section: 'education'),
              child: _educations.isEmpty
                  ? const Text(
                      "No education added.",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Column(
                      children: _educations.map((edu) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      edu['degree'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF150B3D),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      edu['school'] ?? '',
                                      style: const TextStyle(
                                        color: Color(0xFF524B6B),
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      edu['duration'] ?? '',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFFFF9228),
                                  size: 20,
                                ),
                                onPressed: () =>
                                    _navigateToProfile(section: 'education'),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // Skill
            _buildSectionCard(
              title: "Skill",
              iconUrl: "assets/icons/skill_icon.svg",
              isEditable: true,
              onHeaderActionTap: () => _navigateToProfile(section: 'skill'),
              child: _skills.isEmpty
                  ? const Text(
                      "No skills added.",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _skills.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F2F6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                skill['name'] ?? '',
                                style: const TextStyle(
                                  color: Color(0xFF524B6B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
            ),

            // Language
            _buildSectionCard(
              title: "Language",
              iconUrl: "assets/icons/language_icon.svg",
              isEditable: true,
              onHeaderActionTap: () => _navigateToProfile(section: 'language'),
              child: _languages.isEmpty
                  ? const Text(
                      "No languages added.",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _languages.map((lang) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F2F6),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            lang['name'] ?? '',
                            style: const TextStyle(
                              color: Color(0xFF524B6B),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),

            // Appreciation
            _buildSectionCard(
              title: "Appreciation",
              iconUrl: "assets/icons/appreciation_icon.svg",
              isEditable: false,
              onHeaderActionTap: () =>
                  _navigateToProfile(section: 'appreciation'),
              child: _appreciations.isEmpty
                  ? const Text(
                      "No appreciations added.",
                      style: TextStyle(color: Colors.grey),
                    )
                  : Column(
                      children: _appreciations.map((app) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app['title'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF150B3D),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    app['recipient'] ?? '',
                                    style: const TextStyle(
                                      color: Color(0xFF524B6B),
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    app['year'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Color(0xFFFF9228),
                                size: 20,
                              ),
                              onPressed: () =>
                                  _navigateToProfile(section: 'appreciation'),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
            ),

            // Resume Card (Dummy matching screenshot)
            _buildSectionCard(
              title: "Resume",
              iconUrl: "assets/icons/about_me_icon.svg",
              isEditable: false,
              onHeaderActionTap: () {},
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FE),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF1F2F6)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.red.withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.picture_as_pdf,
                          color: Colors.red,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Jamet kudasi - CV - UI/UX Designer",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF150B3D),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Text(
                            "867 Kb • 14 Feb 2022 at 11:30 am",
                            style: TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_outlined,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(
                Icons.home_outlined,
                color: Color(0xFF130160),
                size: 28,
              ),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(
                Icons.blur_circular_outlined,
                color: Colors.grey,
                size: 28,
              ),
              onPressed: () {},
            ),
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF130160),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 24),
            ),
            IconButton(
              icon: const Icon(
                Icons.chat_bubble_outline,
                color: Colors.grey,
                size: 24,
              ),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(
                Icons.bookmark_outline_outlined,
                color: Colors.grey,
                size: 24,
              ),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String iconUrl,
    required bool isEditable,
    required VoidCallback onHeaderActionTap,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header of Section
          Row(
            children: [
              SvgPicture.asset(iconUrl, width: 24, height: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF150B3D),
                ),
              ),
              const Spacer(),
              // Action Button (Pencil or Plus)
              GestureDetector(
                onTap: onHeaderActionTap,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF2EC),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Icon(
                      isEditable ? Icons.edit_outlined : Icons.add,
                      color: const Color(0xFFFF9228),
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Child content
          child,
        ],
      ),
    );
  }
}
