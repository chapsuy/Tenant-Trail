import 'package:material_ui/material_ui.dart';

import '../../../backend/models/issue_note.dart';
import '../../../core/theme/issue_details_colors.dart';
import '../utils/detail_format.dart';

class NotesTab extends StatefulWidget {
  const NotesTab({super.key, required this.notes, required this.onAdd});

  final List<IssueNote> notes;

  /// Returns true when the note was saved, so the field is cleared only then.
  final Future<bool> Function(String text) onAdd;

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab> {
  final _controller = TextEditingController();
  bool _sending = false;

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final saved = await widget.onAdd(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (saved) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final note in widget.notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: note.byLandlord
                            ? DetailColors.primary
                            : DetailColors.inProgress,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        note.authorName ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: DetailColors.neutral,
                        ),
                      ),
                    ),
                    Text(
                      '${fmtDate(note.createdAt)}, ${fmtTime(note.createdAt)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: DetailColors.tertiary,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15, top: 4),
                  child: Text(
                    note.body,
                    style: const TextStyle(
                      fontSize: 13,
                      color: DetailColors.neutral,
                    ),
                  ),
                ),
              ],
            ),
          ),
        TextField(
          controller: _controller,
          onSubmitted: (_) => _send(),
          decoration: InputDecoration(
            hintText: 'Add a note',
            hintStyle: const TextStyle(
              fontSize: 13,
              color: DetailColors.tertiary,
            ),
            suffixIcon: IconButton(
              onPressed: _sending ? null : _send,
              icon: const Icon(Icons.send_outlined, color: DetailColors.primary),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: DetailColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: DetailColors.line),
            ),
          ),
        ),
      ],
    );
  }
}