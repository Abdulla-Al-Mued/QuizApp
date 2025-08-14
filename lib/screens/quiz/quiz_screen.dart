import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/latex_text.dart';
import 'QuizController.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get arguments if any
    final args = Get.arguments as Map<String, dynamic>?;
    final category = args?['category'] as String?;

    // Initialize controller with parameters
    final controller = Get.put(QuizController(category: category));

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading questions...'),
              ],
            ),
          );
        }

        if (controller.error.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading questions',
                    style: Get.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.error.value!,
                    style: Get.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          );
        }

        final question = controller.questions[controller.currentQuestionIndex.value];

        return Scaffold(
          appBar: AppBar(
            title: Text('Question ${controller.currentQuestionIndex.value + 1}/${controller.questions.length}'),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(8),
              child: AnimatedBuilder(
                animation: controller.progressController,
                builder: (context, child) {
                  return LinearProgressIndicator(
                    value: controller.progressController.value,
                    backgroundColor: Colors.grey.withOpacity(0.3),
                  );
                },
              ),
            ),
          ),
          body: SlideTransition(
            position: controller.slideAnimation,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Timer
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: controller.timeLeft.value <= 5
                          ? Colors.red
                          : Get.theme.primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Time: ${controller.timeLeft.value}s',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Question
                  Expanded(
                    flex: 3,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Get.theme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SingleChildScrollView(
                          child: LatexText(
                            text: question.question,
                            style: Get.textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Answer Options
                  Expanded(
                    flex: 4,
                    child: ListView.builder(
                      itemCount: question.options.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            child: InkWell(
                              onTap: () => controller.selectAnswer(index),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: controller.getAnswerColor(index),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: controller.selectedAnswerIndex.value == index
                                        ? Get.theme.primaryColor
                                        : Colors.grey.withOpacity(0.3),
                                    width: controller.selectedAnswerIndex.value == index ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: controller.selectedAnswerIndex.value == index
                                            ? Get.theme.primaryColor
                                            : Colors.grey.withOpacity(0.3),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(65 + index), // A, B, C, D
                                          style: TextStyle(
                                            color: controller.selectedAnswerIndex.value == index
                                                ? Colors.white
                                                : Get.textTheme.bodyLarge?.color,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: LatexText(
                                        text: question.options[index],
                                        style: Get.textTheme.bodyLarge,
                                      ),
                                    ),
                                    if (controller.showAnswer.value &&
                                        index == question.correctAnswerIndex)
                                      const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 24,
                                      ),
                                    if (controller.showAnswer.value &&
                                        index == controller.selectedAnswerIndex.value &&
                                        index != question.correctAnswerIndex)
                                      const Icon(
                                        Icons.cancel,
                                        color: Colors.red,
                                        size: 24,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}