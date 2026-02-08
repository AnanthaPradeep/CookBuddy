import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/services/providers.dart";
import "../home/home_provider.dart";
import "add_dish_provider.dart";
import "steps/step_1_basic.dart";
import "steps/step_2_ingredients.dart";
import "steps/step_3_steps.dart";
import "steps/step_4_video.dart";
import "widgets/progress_indicator_widget.dart";

class AddDishScreen extends ConsumerStatefulWidget {
  const AddDishScreen({super.key});

  @override
  ConsumerState<AddDishScreen> createState() => _AddDishScreenState();
}

class _AddDishScreenState extends ConsumerState<AddDishScreen> {
  final _pageController = PageController();
  bool _isPublishing = false;

  final List<Widget> _steps = const [
    Step1BasicInfo(),
    Step2Ingredients(),
    Step3Steps(),
    Step4Video(),
  ];

  final List<String> _stepTitles = const [
    "Basic Info",
    "Ingredients",
    "Steps",
    "Video",
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dishState = ref.watch(addDishProvider);
    final currentStep = dishState.currentStep;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        title: Text(_stepTitles[currentStep]),
        centerTitle: true,
        elevation: 0,
        backgroundColor: scheme.surface,
      ),
      body: Column(
        children: [
          // Progress Indicator
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: StepProgressIndicator(
              currentStep: currentStep,
              totalSteps: 4,
              completedSteps: dishState.completedSteps,
            ),
          ),

          // PageView for Steps
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: _steps,
            ),
          ),

          // Navigation Buttons
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (currentStep > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _previousStep,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text("Back"),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  if (currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isPublishing ? null : _handleNextOrPublish,
                      icon: _isPublishing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Icon(
                              currentStep == 3
                                  ? Icons.publish
                                  : Icons.arrow_forward,
                            ),
                      label: Text(
                        _isPublishing
                            ? "Publishing..."
                            : currentStep == 3
                            ? "Publish"
                            : "Next",
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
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

  void _previousStep() {
    final currentStep = ref.read(addDishProvider).currentStep;
    if (currentStep > 0) {
      ref.read(addDishProvider.notifier).setCurrentStep(currentStep - 1);
      _pageController.animateToPage(
        currentStep - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleNextOrPublish() {
    final notifier = ref.read(addDishProvider.notifier);
    final currentStep = ref.read(addDishProvider).currentStep;

    // Validate current step
    if (!notifier.isStepValid(currentStep)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getValidationMessage(currentStep)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // Mark step as completed
    notifier.markStepCompleted(currentStep);

    // If last step, publish; otherwise go to next step
    if (currentStep == 3) {
      _publishRecipe();
    } else {
      notifier.setCurrentStep(currentStep + 1);
      _pageController.animateToPage(
        currentStep + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  String _getValidationMessage(int step) {
    switch (step) {
      case 0:
        return "Please enter recipe name and cook time";
      case 1:
        return "Please add at least one ingredient";
      case 2:
        return "Please add at least one cooking step";
      default:
        return "Please complete this step";
    }
  }

  Future<void> _publishRecipe() async {
    final notifier = ref.read(addDishProvider.notifier);
    if (!notifier.isValid()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "Please complete all required steps before publishing",
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);

    try {
      final dishState = ref.read(addDishProvider);
      final dishRepository = ref.read(dishRepositoryProvider);

      // For MVP: Use first region/country/cuisine from seeded data
      // In production, these would be selected by user from dropdowns
      const defaultRegionId = "region-south-asia";
      const defaultCountryId = "country-india";
      final cuisineId = "cuisine-${dishState.cuisine.toLowerCase()}";

      await dishRepository.createDish(
        name: dishState.dishName,
        description: dishState.description,
        cuisine: dishState.cuisine,
        difficulty: dishState.difficulty,
        cookTime: dishState.cookTime,
        servings: dishState.servings,
        isVegetarian: dishState.isVegetarian,
        regionId: defaultRegionId,
        countryId: defaultCountryId,
        cuisineId: cuisineId,
        ingredients: dishState.ingredients.map((i) => i.text).toList(),
        steps: dishState.steps.map((s) => s.instruction).toList(),
        imagePaths: dishState.imagePaths,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Recipe published successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // Refresh home screen dishes to show new recipe
      ref.invalidate(popularDishesProvider);

      // Reset form and navigate to first step
      notifier.reset();
      _pageController.jumpToPage(0);

      // Navigate back
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to publish recipe: ${e.toString()}"),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPublishing = false);
      }
    }
  }
}
