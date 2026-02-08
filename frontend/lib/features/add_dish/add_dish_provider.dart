import "package:flutter_riverpod/flutter_riverpod.dart";

// State class for Add Dish form
class AddDishState {
  final String dishName;
  final String description;
  final String cuisine;
  final int cookTime;
  final String difficulty;
  final int servings;
  final bool isVegetarian;
  final List<String> imagePaths;
  final List<IngredientItem> ingredients;
  final List<StepItem> steps;
  final int currentStep;
  final Set<int> completedSteps;
  final String? videoUrl;
  final String? videoLocalPath;

  const AddDishState({
    this.dishName = "",
    this.description = "",
    this.cuisine = "Italian",
    this.cookTime = 0,
    this.difficulty = "Easy",
    this.servings = 2,
    this.isVegetarian = false,
    this.imagePaths = const [],
    this.ingredients = const [],
    this.steps = const [],
    this.currentStep = 0,
    this.completedSteps = const {},
    this.videoUrl,
    this.videoLocalPath,
  });

  AddDishState copyWith({
    String? dishName,
    String? description,
    String? cuisine,
    int? cookTime,
    String? difficulty,
    int? servings,
    bool? isVegetarian,
    List<String>? imagePaths,
    List<IngredientItem>? ingredients,
    List<StepItem>? steps,
    int? currentStep,
    Set<int>? completedSteps,
    String? videoUrl,
    String? videoLocalPath,
  }) {
    return AddDishState(
      dishName: dishName ?? this.dishName,
      description: description ?? this.description,
      cuisine: cuisine ?? this.cuisine,
      cookTime: cookTime ?? this.cookTime,
      difficulty: difficulty ?? this.difficulty,
      servings: servings ?? this.servings,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      imagePaths: imagePaths ?? this.imagePaths,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      currentStep: currentStep ?? this.currentStep,
      completedSteps: completedSteps ?? this.completedSteps,
      videoUrl: videoUrl ?? this.videoUrl,
      videoLocalPath: videoLocalPath ?? this.videoLocalPath,
    );
  }
}

// Ingredient model
class IngredientItem {
  final String id;
  final String text;
  final int order;

  const IngredientItem({
    required this.id,
    required this.text,
    required this.order,
  });

  IngredientItem copyWith({String? text, int? order}) {
    return IngredientItem(
      id: id,
      text: text ?? this.text,
      order: order ?? this.order,
    );
  }
}

// Step model
class StepItem {
  final String id;
  final String instruction;
  final int order;
  final String? imagePath;

  const StepItem({
    required this.id,
    required this.instruction,
    required this.order,
    this.imagePath,
  });

  StepItem copyWith({String? instruction, int? order, String? imagePath}) {
    return StepItem(
      id: id,
      instruction: instruction ?? this.instruction,
      order: order ?? this.order,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

// State Notifier for Add Dish form
class AddDishNotifier extends StateNotifier<AddDishState> {
  AddDishNotifier() : super(const AddDishState());

  void updateDishName(String name) {
    state = state.copyWith(dishName: name);
  }

  void updateDescription(String description) {
    state = state.copyWith(description: description);
  }

  void updateCuisine(String cuisine) {
    state = state.copyWith(cuisine: cuisine);
  }

  void updateCookTime(int time) {
    state = state.copyWith(cookTime: time);
  }

  void updateDifficulty(String difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void updateServings(int servings) {
    state = state.copyWith(servings: servings);
  }

  void toggleVegetarian(bool value) {
    state = state.copyWith(isVegetarian: value);
  }

  void addImage(String imagePath) {
    state = state.copyWith(imagePaths: [...state.imagePaths, imagePath]);
  }

  void removeImage(String imagePath) {
    state = state.copyWith(
      imagePaths: state.imagePaths.where((path) => path != imagePath).toList(),
    );
  }

  void addIngredient(String text) {
    final newIngredient = IngredientItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      order: state.ingredients.length + 1,
    );
    state = state.copyWith(ingredients: [...state.ingredients, newIngredient]);
  }

  void updateIngredient(String id, String text) {
    final updatedIngredients = state.ingredients.map((ingredient) {
      if (ingredient.id == id) {
        return ingredient.copyWith(text: text);
      }
      return ingredient;
    }).toList();
    state = state.copyWith(ingredients: updatedIngredients);
  }

  void removeIngredient(String id) {
    final updatedIngredients = state.ingredients
        .where((ingredient) => ingredient.id != id)
        .toList();
    // Re-order remaining ingredients
    final reorderedIngredients = updatedIngredients.asMap().entries.map((
      entry,
    ) {
      return entry.value.copyWith(order: entry.key + 1);
    }).toList();
    state = state.copyWith(ingredients: reorderedIngredients);
  }

  void reorderIngredients(int oldIndex, int newIndex) {
    final ingredients = [...state.ingredients];
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = ingredients.removeAt(oldIndex);
    ingredients.insert(newIndex, item);
    // Re-order all ingredients
    final reorderedIngredients = ingredients.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key + 1);
    }).toList();
    state = state.copyWith(ingredients: reorderedIngredients);
  }

  void addStep(String instruction) {
    final newStep = StepItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      instruction: instruction,
      order: state.steps.length + 1,
    );
    state = state.copyWith(steps: [...state.steps, newStep]);
  }

  void updateStep(String id, String instruction) {
    final updatedSteps = state.steps.map((step) {
      if (step.id == id) {
        return step.copyWith(instruction: instruction);
      }
      return step;
    }).toList();
    state = state.copyWith(steps: updatedSteps);
  }

  void removeStep(String id) {
    final updatedSteps = state.steps.where((step) => step.id != id).toList();
    // Re-order remaining steps
    final reorderedSteps = updatedSteps.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key + 1);
    }).toList();
    state = state.copyWith(steps: reorderedSteps);
  }

  void reorderSteps(int oldIndex, int newIndex) {
    final steps = [...state.steps];
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = steps.removeAt(oldIndex);
    steps.insert(newIndex, item);
    // Re-order all steps
    final reorderedSteps = steps.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key + 1);
    }).toList();
    state = state.copyWith(steps: reorderedSteps);
  }

  void setCurrentStep(int step) {
    state = state.copyWith(currentStep: step);
  }

  void markStepCompleted(int step) {
    final updated = Set<int>.from(state.completedSteps)..add(step);
    state = state.copyWith(completedSteps: updated);
  }

  void updateVideoUrl(String? url) {
    state = state.copyWith(videoUrl: url);
  }

  void updateVideoLocalPath(String? path) {
    state = state.copyWith(videoLocalPath: path);
  }

  bool isStepValid(int step) {
    switch (step) {
      case 0: // Basic Info
        return state.dishName.trim().isNotEmpty && state.cookTime > 0;
      case 1: // Ingredients
        return state.ingredients.isNotEmpty;
      case 2: // Steps
        return state.steps.isNotEmpty;
      case 3: // Video (optional)
        return true;
      default:
        return false;
    }
  }

  void reset() {
    state = const AddDishState();
  }

  bool isValid() {
    return state.dishName.trim().isNotEmpty &&
        state.cookTime > 0 &&
        state.ingredients.isNotEmpty &&
        state.steps.isNotEmpty;
  }
}

// Provider for Add Dish form
final addDishProvider = StateNotifierProvider<AddDishNotifier, AddDishState>((
  ref,
) {
  return AddDishNotifier();
});
