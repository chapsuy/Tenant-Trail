import 'package:material_ui/material_ui.dart';
import '../../../core/theme/issue_details_colors.dart';

/// A photo, or a grey placeholder when the url is empty or fails to load.
class PhotoBox extends StatelessWidget {
  const PhotoBox(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: const Color(0xFFDCE2DC),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 32,
        color: DetailColors.tertiary,
      ),
    );
    if (url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class PhotosTab extends StatelessWidget {
  const PhotosTab({
    super.key,
    required this.photoUrls,
    required this.onAddPhoto,
  });

  final List<String> photoUrls;
  final VoidCallback onAddPhoto;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final url in photoUrls)
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: PhotoBox(url),
          ),
        GestureDetector(
          onTap: onAddPhoto,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: DetailColors.line, width: 1.5),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined, color: DetailColors.primary),
                SizedBox(height: 6),
                Text(
                  'Add Photo',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: DetailColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
