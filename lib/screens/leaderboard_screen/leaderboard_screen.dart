import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quiz/screens/leaderboard_screen/widgets/leaderboard_widgets.dart';
import 'leaderboard_controller.dart';

class LeaderboardScreen extends GetView<LeaderboardController> {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        centerTitle: true,
        actions: [
          Obx(() {
            if (controller.scores.isNotEmpty) {
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'clear') {
                    controller.showClearDialog();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(Icons.clear_all, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Clear All'),
                      ],
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.scores.isEmpty) {
          return buildEmptyState(controller);
        }

        return Column(
          children: [
            // Stats Header
            buildStatsHeader(controller),

            // Leaderboard List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => controller.loadScores(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.scores.length,
                  itemBuilder: (context, index) {
                    final score = controller.scores[index];
                    final rank = index + 1;

                    return buildLeaderboardItem(controller, score, rank);
                  },
                ),
              ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.goToHome,
        child: const Icon(Icons.home),
      ),
    );
  }

}
