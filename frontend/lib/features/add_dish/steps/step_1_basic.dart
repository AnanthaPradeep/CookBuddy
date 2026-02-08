import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../add_dish_provider.dart";
import "../widgets/image_picker_section.dart";

class Step1BasicInfo extends ConsumerStatefulWidget {
  const Step1BasicInfo({super.key});

  @override
  ConsumerState<Step1BasicInfo> createState() => _Step1BasicInfoState();
}

class _Step1BasicInfoState extends ConsumerState<Step1BasicInfo> {
  final _dishNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _difficulties = ["Easy", "Medium", "Hard"];
  final List<String> _cuisines = [
    "Italian",
    "Indian",
    "Chinese",
    "Mexican",
    "Japanese",
    "Thai",
    "French",
    "Mediterranean",
  ];
  final List<int> _cookTimeOptions = [15, 30, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    final dishState = ref.read(addDishProvider);
    _dishNameController.text = dishState.dishName;
    _descriptionController.text = dishState.description;
  }

  @override
  void dispose() {
    _dishNameController.dispose();
    _descriptionController.dispose();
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
            "Basic Information",
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tell us about your recipe",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),

          // Recipe Image
          ImagePickerSection(
            imagePaths: dishState.imagePaths,
            onAddImage: (path) {
              ref.read(addDishProvider.notifier).addImage(path);
            },
            onRemoveImage: (path) {
              ref.read(addDishProvider.notifier).removeImage(path);
            },
          ),
          const SizedBox(height: 24),

          // Recipe Name
          TextFormField(
            controller: _dishNameController,
            decoration: InputDecoration(
              labelText: "Recipe Name *",
              hintText: "e.g., Chocolate Chip Cookies",
              prefixIcon: const Icon(Icons.restaurant_menu),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              ref.read(addDishProvider.notifier).updateDishName(value);
            },
          ),
          const SizedBox(height: 16),

          // Category (Cuisine)
          DropdownButtonFormField<String>(
            initialValue: dishState.cuisine,
            decoration: InputDecoration(
              labelText: "Category",
              prefixIcon: const Icon(Icons.category),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _cuisines.map((String cuisine) {
              return DropdownMenuItem(value: cuisine, child: Text(cuisine));
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                ref.read(addDishProvider.notifier).updateCuisine(newValue);
              }
            },
          ),
          const SizedBox(height: 16),

          // Cook Time Dropdown
          DropdownButtonFormField<int>(
            initialValue: dishState.cookTime > 0 ? dishState.cookTime : null,
            decoration: InputDecoration(
              labelText: "Cook Time (minutes) *",
              prefixIcon: const Icon(Icons.timer),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _cookTimeOptions.map((int minutes) {
              return DropdownMenuItem(
                value: minutes,
                child: Text("$minutes min"),
              );
            }).toList(),
            onChanged: (int? newValue) {
              if (newValue != null) {
                ref.read(addDishProvider.notifier).updateCookTime(newValue);
              }
            },
          ),
          const SizedBox(height: 16),

          // Description
          TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: "Description",
              hintText: "Describe your recipe...",
              prefixIcon: const Icon(Icons.description),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            maxLines: 4,
            onChanged: (value) {
              ref.read(addDishProvider.notifier).updateDescription(value);
            },
          ),
          const SizedBox(height: 16),

          // Difficulty
          DropdownButtonFormField<String>(
            initialValue: dishState.difficulty,
            decoration: InputDecoration(
              labelText: "Difficulty",
              prefixIcon: const Icon(Icons.speed),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: _difficulties.map((String difficulty) {
              return DropdownMenuItem(
                value: difficulty,
                child: Text(difficulty),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                ref.read(addDishProvider.notifier).updateDifficulty(newValue);
              }
            },
          ),
          const SizedBox(height: 16),

          // Servings
          TextFormField(
            initialValue: dishState.servings.toString(),
            decoration: InputDecoration(
              labelText: "Servings",
              prefixIcon: const Icon(Icons.people),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final servings = int.tryParse(value) ?? 2;
              ref.read(addDishProvider.notifier).updateServings(servings);
            },
          ),
          const SizedBox(height: 16),

          // Vegetarian Toggle
          SwitchListTile(
            title: const Text("Vegetarian"),
            subtitle: const Text("Is this a vegetarian recipe?"),
            value: dishState.isVegetarian,
            onChanged: (bool value) {
              ref.read(addDishProvider.notifier).toggleVegetarian(value);
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
        ],
      ),
    );
  }
}
