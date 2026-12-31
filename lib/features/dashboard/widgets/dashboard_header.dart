import 'package:finance_tracker/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/providers/finance_provider.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    this.userName = 'Pengguna',
    this.profileImageUrl,
    required this.onNotificationsTap,
    this.hasUnreadNotifications = true,
    this.onSyncPillTap,
  });

  final String userName;
  final String? profileImageUrl;
  final VoidCallback onNotificationsTap;
  final bool hasUnreadNotifications;
  final VoidCallback? onSyncPillTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();
    final pending = provider.pendingCount;
    final failed = provider.failedCount;
    final showPill = pending > 0 || failed > 0;

    return Row(
      children: [
        Expanded(
          child: Text(
            'Hello, $userName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.inkMuted,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (showPill) ...[
          _SyncPill(pending: pending, failed: failed, onTap: onSyncPillTap),
          const SizedBox(width: 6),
        ],
        _CircularButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          onTap: onNotificationsTap,
          showDot: hasUnreadNotifications,
        ),
        const SizedBox(width: 10),
        _Avatar(profileImageUrl: profileImageUrl, userName: userName),
      ],
    );
  }
}

class _SyncPill extends StatelessWidget {
  const _SyncPill({required this.pending, required this.failed, this.onTap});

  final int pending;
  final int failed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasFailed = failed > 0;
    final color = hasFailed ? palette.expense : palette.warning;
    final bgColor = color.withValues(alpha: 0.14);
    final count = hasFailed ? failed : pending;
    final label = count > 9 ? '9+' : '$count';

    return SizedBox(
      height: 44,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Center(
            child: Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularButton extends StatelessWidget {
  const _CircularButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.border, width: 1),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(icon, color: palette.ink, size: 20),
                    if (showDot)
                      Positioned(
                        top: 9,
                        right: 9,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: palette.expense,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.profileImageUrl, required this.userName});

  final String? profileImageUrl;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasImage = profileImageUrl != null && profileImageUrl!.isNotEmpty;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(shape: BoxShape.circle, color: palette.border),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? Image.network(
              profileImageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(palette),
            )
          : _fallback(palette),
    );
  }

  Widget _fallback(AppPalette palette) {
    return Center(
      child: Text(
        userName.isNotEmpty ? userName[0].toUpperCase() : '?',
        style: TextStyle(
          color: palette.inkMuted,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
