import 'package:material_ui/material_ui.dart';

const issueBackground = Color(0xFFFAF8F4);
const issueGreen = Color(0xFF21643D);
const issueSage = Color(0xFFE9EFE7);
const issueText = Color(0xFF252525);
const issueMuted = Color(0xFF77746C);
const issueBorder = Color(0xFFB7C7B9);
const issueError = Color(0xFFC62828);
const issueErrorBackground = Color(0xFFFDECEC);

const issueLabelStyle = TextStyle(
  color: issueText,
  fontSize: 16,
  fontWeight: FontWeight.w600,
);

class IssueLabel extends StatelessWidget {
  const IssueLabel(this.label, {super.key, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: label,
      children: [
        if (required)
          const TextSpan(
            text: ' *',
            semanticsLabel: ' (required)',
            style: TextStyle(color: issueError, fontWeight: FontWeight.bold),
          ),
      ],
    ),
    style: issueLabelStyle,
  );
}

class IssueNotice extends StatelessWidget {
  const IssueNotice(this.message, {super.key, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: isError ? issueErrorBackground : issueSage,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.info_outline,
            size: 20,
            color: isError ? issueError : issueGreen,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: issueText, fontSize: 14),
            ),
          ),
        ],
      ),
    ),
  );
}

class IssuePhotos extends StatelessWidget {
  const IssuePhotos({
    super.key,
    required this.previews,
    required this.onAddPreview,
    required this.onRemove,
  });

  static const maxPhotos = 3;

  final List<IconData> previews;
  final ValueChanged<IconData> onAddPreview;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final full = previews.length == maxPhotos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const IssueLabel('Photos'),
        const SizedBox(height: 4),
        Text(
          'Optional  |  ${previews.length} of $maxPhotos added',
          style: const TextStyle(color: issueMuted, fontSize: 14),
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _PhotoAction(
                  icon: Icons.photo_library_outlined,
                  label: 'Upload Image',
                  onPressed: full
                      ? null
                      : () => onAddPreview(Icons.photo_outlined),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PhotoAction(
                  icon: Icons.photo_camera_outlined,
                  label: 'Capture Photo',
                  onPressed: full
                      ? null
                      : () => onAddPreview(Icons.camera_alt_outlined),
                ),
              ),
            ],
          ),
        ),
        if (previews.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Sample previews',
            style: TextStyle(color: issueMuted, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var index = 0; index < maxPhotos; index++) ...[
                if (index != 0) const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: index < previews.length
                        ? DecoratedBox(
                            decoration: BoxDecoration(
                              color: issueSage,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Icon(
                                    previews[index],
                                    color: issueGreen,
                                    size: 28,
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.topRight,
                                  child: IconButton(
                                    tooltip: 'Remove preview ${index + 1}',
                                    onPressed: () => onRemove(index),
                                    color: issueGreen,
                                    icon: const Icon(Icons.cancel_outlined),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _PhotoAction extends StatelessWidget {
  const _PhotoAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: const _DashedBorder(),
    child: Material(
      color: issueSage,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: onPressed == null ? issueMuted : issueGreen),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: onPressed == null ? issueMuted : issueGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(11),
        ),
      );
    final paint = Paint()
      ..color = issueGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var offset = 0.0; offset < metric.length; offset += 8) {
        canvas.drawPath(metric.extractPath(offset, offset + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => false;
}

class IssueNavigation extends StatelessWidget {
  const IssueNavigation({super.key, required this.onUnavailable});

  final ValueChanged<String> onUnavailable;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Material(
          color: Colors.white,
          elevation: 3,
          shape: const StadiumBorder(side: BorderSide(color: issueBorder)),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              _destination('Home', Icons.home_outlined),
              _destination('Timeline', Icons.show_chart),
              Semantics(
                selected: true,
                child: IconButton.filled(
                  tooltip: 'Log Issue',
                  onPressed: () => FocusScope.of(context).unfocus(),
                  style: IconButton.styleFrom(
                    backgroundColor: issueGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.square(48),
                  ),
                  icon: const Icon(Icons.add),
                ),
              ),
              _destination('Profile', Icons.person_outline),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _destination(String label, IconData icon) => Expanded(
    child: InkWell(
      onTap: () => onUnavailable(label),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: issueMuted),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: issueMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    ),
  );
}
