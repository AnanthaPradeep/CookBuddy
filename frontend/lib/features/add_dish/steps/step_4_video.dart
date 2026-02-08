import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../add_dish_provider.dart";

class Step4Video extends ConsumerStatefulWidget {
  const Step4Video({super.key});

  @override
  ConsumerState<Step4Video> createState() => _Step4VideoState();
}

class _Step4VideoState extends ConsumerState<Step4Video> {
  final _videoUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final dishState = ref.read(addDishProvider);
    if (dishState.videoUrl != null) {
      _videoUrlController.text = dishState.videoUrl!;
    }
  }

  @override
  void dispose() {
    _videoUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dishState = ref.watch(addDishProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Video (Optional)",
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Add a video to showcase your recipe",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),

          // Video URL Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Video URL",
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _videoUrlController,
                  decoration: InputDecoration(
                    labelText: "YouTube or Video URL",
                    hintText: "https://youtube.com/watch?v=...",
                    prefixIcon: const Icon(Icons.video_library),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: scheme.surface,
                  ),
                  onChanged: (value) {
                    ref
                        .read(addDishProvider.notifier)
                        .updateVideoUrl(value.isEmpty ? null : value);
                  },
                ),
                const SizedBox(height: 12),

                // Save URL Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final url = _videoUrlController.text.trim();
                      if (url.isNotEmpty) {
                        ref.read(addDishProvider.notifier).updateVideoUrl(url);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Video URL saved")),
                        );
                      }
                    },
                    icon: const Icon(Icons.save),
                    label: const Text("Save Video URL"),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B35),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Video Preview (if URL is provided)
          if (dishState.videoUrl != null && dishState.videoUrl!.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Color(0xFFFF6B35)),
                      const SizedBox(width: 8),
                      Text(
                        "Video Added",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dishState.videoUrl!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      ref.read(addDishProvider.notifier).updateVideoUrl(null);
                      _videoUrlController.clear();
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text("Remove Video"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                    ),
                  ),
                ],
              ),
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.videocam_outlined,
                        size: 64,
                        color: const Color(0xFFFF6B35),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No video added",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Videos are optional but help showcase your recipe",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 24),

          // Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: scheme.onPrimaryContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "You can skip this step and publish your recipe without a video",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
