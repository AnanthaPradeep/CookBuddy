import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../add_dish_provider.dart";

class Step2Ingredients extends ConsumerStatefulWidget {
  const Step2Ingredients({super.key});

  @override
  ConsumerState<Step2Ingredients> createState() => _Step2IngredientsState();
}

class _Step2IngredientsState extends ConsumerState<Step2Ingredients> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedUnit = "cups";

  final List<String> _units = [
    "cups",
    "tbsp",
    "tsp",
    "oz",
    "lb",
    "g",
    "kg",
    "ml",
    "L",
    "pinch",
    "dash",
    "piece",
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _addIngredient() {
    final name = _nameController.text.trim();
    final quantity = _quantityController.text.trim();

    if (name.isEmpty || quantity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    // Combine into single text for now (will update model later)
    final ingredientText = "$quantity $_selectedUnit $name";
    ref.read(addDishProvider.notifier).addIngredient(ingredientText);

    _nameController.clear();
    _quantityController.clear();
    setState(() {
      _selectedUnit = "cups";
    });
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
            "Ingredients",
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Add your recipe ingredients",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),

          // Add Ingredient Form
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
                  "Add New Ingredient",
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                // Ingredient Name
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Ingredient Name",
                    hintText: "e.g., All-purpose flour",
                    prefixIcon: const Icon(Icons.shopping_basket),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: scheme.surface,
                  ),
                ),
                const SizedBox(height: 12),

                // Quantity and Unit Row
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _quantityController,
                        decoration: InputDecoration(
                          labelText: "Quantity",
                          hintText: "2",
                          prefixIcon: const Icon(Icons.numbers),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: scheme.surface,
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        decoration: InputDecoration(
                          labelText: "Unit",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: scheme.surface,
                        ),
                        items: _units.map((String unit) {
                          return DropdownMenuItem(
                            value: unit,
                            child: Text(unit),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedUnit = newValue;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Add Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _addIngredient,
                    icon: const Icon(Icons.add),
                    label: const Text("Add Ingredient"),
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

          // Ingredients List
          if (dishState.ingredients.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Added Ingredients (${dishState.ingredients.length})",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dishState.ingredients.length,
              onReorder: (oldIndex, newIndex) {
                ref
                    .read(addDishProvider.notifier)
                    .reorderIngredients(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final ingredient = dishState.ingredients[index];
                return _buildIngredientItem(ingredient, index, scheme);
              },
            ),
          ] else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_basket_outlined,
                      size: 64,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No ingredients added yet",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIngredientItem(
    IngredientItem ingredient,
    int index,
    ColorScheme scheme,
  ) {
    return Container(
      key: ValueKey(ingredient.id),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ListTile(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.drag_handle, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFFF6B35).withValues(alpha: 0.2),
              child: Text(
                "${index + 1}",
                style: const TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        title: Text(
          ingredient.text,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _showEditDialog(ingredient),
              color: scheme.primary,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                ref
                    .read(addDishProvider.notifier)
                    .removeIngredient(ingredient.id);
              },
              color: scheme.error,
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(IngredientItem ingredient) {
    final controller = TextEditingController(text: ingredient.text);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Ingredient"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: "Ingredient",
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              ref
                  .read(addDishProvider.notifier)
                  .updateIngredient(ingredient.id, controller.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
