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

    if (hour >= 5 && hour < 11) return 'Selamat pagi';
    if (hour >= 11 && hour < 15) return 'Selamat siang';
    if (hour >= 15 && hour < 18) return 'Selamat sore';

    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildProfilePicture(),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Halo, $userName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(width: 5),

                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFFB8C2E0),
                    size: 19,
                  ),
                ],
              ),

              const SizedBox(height: 5),

              Text(
                '$_greeting, ${userName.toLowerCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFB9BBC5),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        _HeaderActionButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          onTap: onNotificationsTap,
          showNotificationDot: true,
        ),
      ],
    );
  }

  Widget _buildProfilePicture() {
    final hasImage =
        profileImageUrl != null && profileImageUrl!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF9BA5C2),
          width: 1.5,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: const Color(0xFFE5E7EB),
            backgroundImage: hasImage
                ? NetworkImage(profileImageUrl!)
                : null,
            onBackgroundImageError: hasImage
                ? (exception, stackTrace) {}
                : null,
            child: hasImage
                ? null
                : const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF687080),
                    size: 31,
                  ),
          ),

          Positioned(
            right: -1,
            bottom: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFB8C2E0),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF17181D),
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showNotificationDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showNotificationDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  color: const Color(0xFFDDE0EA),
                  size: 23,
                ),

                if (showNotificationDot)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF05E66),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}