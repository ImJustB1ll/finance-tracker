import 'package:material_ui/material_ui.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.userName = 'Pengguna',
    this.profileImageUrl,
    required this.onNotificationsTap,
  });

  final String userName;
  final String? profileImageUrl;
  final VoidCallback onNotificationsTap;

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 11) {
      return 'Selamat pagi,';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat siang,';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat sore,';
    } else {
      return 'Selamat malam,';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildProfilePicture(),
        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting,
                style: const TextStyle(
                  color: Color(0xFFD1D1D1),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        IconButton(
          onPressed: onNotificationsTap,
          tooltip: 'Notifikasi',
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePicture() {
    return CircleAvatar(
      radius: 27,
      backgroundColor: const Color(0xFFE5E7EB),
      backgroundImage: profileImageUrl != null && profileImageUrl!.isNotEmpty
          ? NetworkImage(profileImageUrl!)
          : null,
      onBackgroundImageError:
          profileImageUrl != null && profileImageUrl!.isNotEmpty
          ? (exception, stackTrace) {}
          : null,
      child: profileImageUrl == null || profileImageUrl!.isEmpty
          ? const Icon(Icons.person_rounded, color: Color(0xFF6B7280), size: 30)
          : null,
    );
  }
}
