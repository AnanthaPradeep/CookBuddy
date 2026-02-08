import "package:flutter/material.dart";
import "../add_dish_provider.dart";

class StepsListWidget extends StatefulWidget {
  const StepsListWidget({
    required this.steps,
    required this.onAdd,
    required this.onUpdate,
    required this.onRemove,
    required this.onReorder,
    super.key,
  });

  final List<StepItem> steps;
  final ValueChanged<String> onAdd;
  final void Function(String id, String instruction) onUpdate;
  final ValueChanged<String> onRemove;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  State<StepsListWidget> createState() => _StepsListWidgetState();
}

class _StepsListWidgetState extends State<StepsListWidget> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Cooking Steps *",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              "${widget.steps.length} steps",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (widget.steps.isEmpty)
          _buildEmptyState(context, scheme)
        else
          _buildStepsList(context, scheme),
        const SizedBox(height: 12),
        _buildAddField(context, scheme),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.list_alt, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              "No cooking steps added yet",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepsList(BuildContext context, ColorScheme scheme) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.steps.length,
      onReorder: widget.onReorder,
      itemBuilder: (context, index) {
        final step = widget.steps[index];
        return _buildStepItem(context, scheme, step, index);
      },
    );
  }

  Widget _buildStepItem(
    BuildContext context,
    ColorScheme scheme,
    StepItem step,
    int index,
  ) {
    return Container(
      key: ValueKey(step.id),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.drag_handle, color: scheme.onSurfaceVariant, size: 20),
          const SizedBox(width: 12),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              "${index + 1}",
              style: TextStyle(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.instruction,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (step.imagePath != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.image, size: 14, color: scheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          "Image attached",
                          style: TextStyle(color: scheme.primary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () => _showEditDialog(context, step),
                icon: Icon(
                  Icons.edit,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 8),
              IconButton(
                onPressed: () => widget.onRemove(step.id),
                icon: Icon(Icons.delete_outline, size: 18, color: scheme.error),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddField(BuildContext context, ColorScheme scheme) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: "e.g., Preheat oven to 375°F",
            prefixIcon: const Icon(Icons.add),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          maxLines: 3,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _addStep(_controller.text),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text("Add Step"),
          ),
        ),
      ],
    );
  }

  void _addStep(String text) {
    if (text.trim().isNotEmpty) {
      widget.onAdd(text.trim());
      _controller.clear();
    }
  }

  Future<void> _showEditDialog(BuildContext context, StepItem step) async {
    final controller = TextEditingController(text: step.instruction);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit Step ${step.order}"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter instruction"),
          autofocus: true,
          maxLines: 4,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                widget.onUpdate(step.id, controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}
