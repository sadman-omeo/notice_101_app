import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class SwipeNotice extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final ValueChanged<bool> onSwipe;

  const SwipeNotice({
    super.key,
    required this.child,
    required this.enabled,
    required this.onSwipe,
  });

  @override
  State<SwipeNotice> createState() => _SwipeNoticeState();
}

class _SwipeNoticeState extends State<SwipeNotice> {
  double offset = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onHorizontalDragUpdate: !widget.enabled
          ? null
          : (details) {
              setState(() {
                offset = (offset + details.delta.dx)
                    .clamp(-120.0, 120.0)
                    .toDouble();
              });
            },

      onHorizontalDragEnd: !widget.enabled
          ? null
          : (details) {
              final distance = offset;

              setState(() {
                offset = 0;
              });

              if (distance >= 70) {
                widget.onSwipe(true);
              } else if (distance <= -70) {
                widget.onSwipe(false);
              }
            },

      onHorizontalDragCancel: () {
        setState(() {
          offset = 0;
        });
      },

      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                alignment: offset >= 0
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spacing,
                ),
                color: offset >= 0 ? colors.primary : colors.secondary,
                child: Icon(
                  offset >= 0
                      ? Icons.mark_email_read_outlined
                      : Icons.mark_email_unread_outlined,
                  color: offset >= 0 ? colors.onPrimary : colors.onSecondary,
                  size: 28,
                ),
              ),
            ),

            Transform.translate(
              offset: Offset(widget.enabled ? offset : 0, 0),
              child: widget.child,
            ),
          ],
        ),
      ),
    );
  }
}
