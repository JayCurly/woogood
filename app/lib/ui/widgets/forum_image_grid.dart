import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../services/forum_models.dart';

/// 帖子照片三宫格/单图缩略展示，点击可全屏查看并缩放。
/// 加载失败的图片（例如原帖清理后失效的收藏快照）会自动隐藏，不显示裂图。
class ForumImageGrid extends StatefulWidget {
  const ForumImageGrid({super.key, required this.images, this.maxWidth = 460});

  final List<ForumImage> images;
  final double maxWidth;

  @override
  State<ForumImageGrid> createState() => _ForumImageGridState();
}

class _ForumImageGridState extends State<ForumImageGrid> {
  final _failedPaths = <String>{};

  void _markFailed(String path) {
    if (!mounted || _failedPaths.contains(path)) return;
    setState(() => _failedPaths.add(path));
  }

  @override
  Widget build(BuildContext context) {
    final valid = [
      for (final image in widget.images)
        if (!image.isEmpty && !_failedPaths.contains(image.path)) image,
    ];
    if (valid.isEmpty) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = valid.length;
          final spacing = 6.0;
          final single = count == 1;
          final tileWidth = single
              ? math.min(constraints.maxWidth, 380.0)
              : (constraints.maxWidth - spacing * 2) / 3;
          final tileHeight = single ? tileWidth * 0.68 : tileWidth;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (var index = 0; index < count; index++)
                _Thumb(
                  key: ValueKey(valid[index].path),
                  image: valid[index],
                  width: tileWidth,
                  height: tileHeight,
                  onFailed: () => _markFailed(valid[index].path),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _ForumImageViewerPage(
                        images: valid,
                        initialIndex: index,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    super.key,
    required this.image,
    required this.width,
    required this.height,
    required this.onFailed,
    required this.onTap,
  });

  final ForumImage image;
  final double width;
  final double height;
  final VoidCallback onFailed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          color: scheme.surfaceContainerHighest,
          child: Image.network(
            image.url,
            width: width,
            height: height,
            fit: BoxFit.cover,
            cacheWidth: (width * 2).round(),
            errorBuilder: (_, _, _) {
              WidgetsBinding.instance.addPostFrameCallback((_) => onFailed());
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _ForumImageViewerPage extends StatefulWidget {
  const _ForumImageViewerPage({
    required this.images,
    required this.initialIndex,
  });

  final List<ForumImage> images;
  final int initialIndex;

  @override
  State<_ForumImageViewerPage> createState() => _ForumImageViewerPageState();
}

class _ForumImageViewerPageState extends State<_ForumImageViewerPage> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} / ${widget.images.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (value) => setState(() => _index = value),
        itemBuilder: (context, index) => InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Center(
            child: Image.network(
              widget.images[index].url,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
              errorBuilder: (_, _, _) => const Text(
                '图片已失效',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
