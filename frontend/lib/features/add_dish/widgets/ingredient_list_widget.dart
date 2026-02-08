import "package:flutter/material.dart";
import "../add_dish_provider.dart";

class IngredientListWidget extends StatefulWidget {
  const IngredientListWidget({
    required this.ingredients,
    required this.onAdd,
    required this.onUpdate,
    required this.onRemove,
    required this.onReorder,
    super.key,
  });

  final List<IngredientItem> ingredients;
  final ValueChanged<String> onAdd;
  final void Function(String id, String text) onUpdate;
  final ValueChanged<String> onRemove;
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  State<IngredientListWidget> createState() => _IngredientListWidgetState();
}

class _IngredientListWidgetState extends State<IngredientListWidget> {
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
              "Ingredients *",
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              "${widget.ingredients.length} items",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (widget.ingredients.isEmpty)
          _buildEmptyState(context, scheme)
        else
          _buildIngredientsList(context, scheme),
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
            Icon(
              Icons.restaurant_menu,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              "No ingredients added yet",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientsList(BuildContext context, ColorScheme scheme) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.ingredients.length,
      onReorder: widget.onReorder,
      itemBuilder: (context, index) {
        final ingredient = widget.ingredients[index];
        return _buildIngredientItem(context, scheme, ingredient, index);
      },
    );
  }

  Widget _buildIngredientItem(
    BuildContext context,
    ColorScheme scheme,
    IngredientItem ingredient,
    int index,
  ) {
    return Container(
      key: ValueKey(ingredient.id),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.drag_handle, color: scheme.onSurfaceVariant, size: 20),
          const SizedBox(width: 12),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              "${index + 1}",
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              ingredient.text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton(
            onPressed: () => _showEditDialog(context, ingredient),
            icon: Icon(Icons.edit, size: 18, color: scheme.onSurfaceVariant),
          ),
          IconButton(
            onPressed: () => widget.onRemove(ingredient.id),
            icon: Icon(Icons.delete_outline, size: 18, color: scheme.error),
          ),
        ],
      ),
    );
  }

  Widget _buildAddField(BuildContext context, ColorScheme scheme) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: "e.g., Chicken breast - 500g",
              prefixIcon: const Icon(Icons.add),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: _addIngredient,
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () => _addIngredient(_controller.text),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text("Add"),
        ),
      ],
    );
  }

  void _addIngredient(String text) {
    if (text.trim().isNotEmpty) {
      widget.onAdd(text.trim());
      _controller.clear();
    }
  }

  Future<void> _showEditDialog(
    BuildContext context,
    IngredientItem ingredient,
  ) async {
    final controller = TextEditingController(text: ingredient.text);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Ingredient"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter ingredient"),
          autofocus: true,
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                widget.onUpdate(ingredient.id, controller.text.trim());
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
