// QYENOS — Marketplace Presentation: PhotoGalleryManager
// Loops 243 & 267: Multi-photo gallery uploader with educational photo quality overlay guidance.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class PhotoGalleryManager extends StatefulWidget {
  const PhotoGalleryManager({
    super.key,
    required this.photoUrls,
    required this.onPhotosChanged,
    this.maxPhotos = 5,
  });

  final List<String> photoUrls;
  final ValueChanged<List<String>> onPhotosChanged;
  final int maxPhotos;

  @override
  State<PhotoGalleryManager> createState() => _PhotoGalleryManagerState();
}

class _PhotoGalleryManagerState extends State<PhotoGalleryManager> {
  bool _showTooltip = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Produce Photos (${widget.photoUrls.length}/${widget.maxPhotos})',
              style: QyTextStyles.labelLarge,
            ),
            IconButton(
              icon: const Icon(Icons.help_outline, size: 18),
              onPressed: () => setState(() => _showTooltip = !_showTooltip),
            ),
          ],
        ),

        // Educational Overlay Guidance (Loop 267)
        if (_showTooltip)
          Container(
            margin: const EdgeInsets.only(bottom: QySpacing.sm),
            padding: const EdgeInsets.all(QySpacing.sm),
            decoration: BoxDecoration(
              color: QyColors.primary50,
              borderRadius: QyRadius.smAll,
              border: Border.all(color: QyColors.primary200),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: QyColors.primary700, size: 18),
                const SizedBox(width: QySpacing.xs),
                Expanded(
                  child: Text(
                    'Tip: High-quality photos taken in natural daylight get 3x more buyer inquiries.',
                    style: QyTextStyles.bodySmall.copyWith(color: QyColors.primary900),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 14),
                  onPressed: () => setState(() => _showTooltip = false),
                ),
              ],
            ),
          ),

        // Photo Grid
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: widget.photoUrls.length + (widget.photoUrls.length < widget.maxPhotos ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(width: QySpacing.sm),
            itemBuilder: (ctx, i) {
              if (i == widget.photoUrls.length) {
                return _AddPhotoButton(onTap: _addSamplePhoto);
              }
              return _PhotoTile(
                url: widget.photoUrls[i],
                onRemove: () => _removePhoto(i),
              );
            },
          ),
        ),
      ],
    );
  }

  void _addSamplePhoto() {
    final sampleUrl = 'https://picsum.photos/seed/crop_${DateTime.now().millisecondsSinceEpoch}/400/300';
    final updated = List<String>.from(widget.photoUrls)..add(sampleUrl);
    widget.onPhotosChanged(updated);
  }

  void _removePhoto(int index) {
    final updated = List<String>.from(widget.photoUrls)..removeAt(index);
    widget.onPhotosChanged(updated);
  }
}

class _AddPhotoButton extends StatelessWidget {
  const _AddPhotoButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: QyRadius.smAll,
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          color: QyColors.neutral100,
          borderRadius: QyRadius.smAll,
          border: Border.all(color: QyColors.neutral300, style: BorderStyle.solid),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, color: QyColors.neutral600),
            SizedBox(height: 4),
            Text('Add Photo', style: TextStyle(fontSize: 11, color: QyColors.neutral700)),
          ],
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.url, required this.onRemove});

  final String url;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: QyRadius.smAll,
          child: Image.network(
            url,
            width: 90,
            height: 90,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 90,
              height: 90,
              color: QyColors.neutral200,
              child: const Icon(Icons.broken_image, size: 24, color: QyColors.neutral500),
            ),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: GestureDetector(
            onTap: onRemove,
            child: const CircleAvatar(
              radius: 10,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
