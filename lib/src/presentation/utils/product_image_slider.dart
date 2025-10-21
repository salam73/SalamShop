import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ProductImageSlider extends StatefulWidget {
  final List<String> imageURLs;
  final void Function(int)? onImageTap;

  const ProductImageSlider({
    super.key,
    required this.imageURLs,
    this.onImageTap,
  });

  @override
  State<ProductImageSlider> createState() => _ProductImageSliderState();
}

class _ProductImageSliderState extends State<ProductImageSlider> {
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // Pre-cache images for smoother sliding
    if (widget.imageURLs.length > 1) {
      for (int i = 1; i < widget.imageURLs.length; i++) {
        final imageUrl = widget.imageURLs[i];
        CachedNetworkImageProvider(
          imageUrl,
        ).resolve(const ImageConfiguration());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageURLs.isEmpty) {
      return const AspectRatio(
        aspectRatio: 1,
        child: Center(
          child: Icon(Icons.broken_image, color: Colors.grey, size: 50),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            itemCount: widget.imageURLs.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: widget.onImageTap != null
                    ? () => widget.onImageTap!(index)
                    : null,
                child: CachedNetworkImage(
                  imageUrl: widget.imageURLs[index],
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2.0),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
                ),
              );
            },
          ),
          if (widget.imageURLs.length > 1)
            Positioned(
              bottom: 8,
              left: 0,
              right: 0,
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      widget.imageURLs.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentPage == index
                              ? Colors.orange
                              : Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
