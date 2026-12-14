import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/feedback_model.dart';
import '../../services/feedback_service.dart';

class ProviderFeedbackScreen extends StatelessWidget {
  ProviderFeedbackScreen({super.key});

  final FeedbackService _feedbackService = FeedbackService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colors = Theme.of(context).colorScheme;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: const Text('Customer Feedback'),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
      ),
      body: StreamBuilder<List<FeedbackModel>>(
        stream: _feedbackService.getProviderFeedback(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: TextStyle(color: colors.onSurface),
              ),
            );
          }

          final feedbackList = snapshot.data ?? [];

          if (feedbackList.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No customer feedback received yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                  ),
                ),
              ),
            );
          }

          // Calculate average rating.
          int totalRating = 0;

          for (final feedback in feedbackList) {
            totalRating += feedback.rating;
          }

          double averageRating = totalRating / feedbackList.length;

          return Column(
            children: [
              // Rating summary.
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      'Average Rating',
                      style: TextStyle(
                        fontSize: 16,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      averageRating.toStringAsFixed(1),
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Icon(
                          index < averageRating.round()
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 25,
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${feedbackList.length} customer reviews',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // Feedback list.
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  itemCount: feedbackList.length,
                  itemBuilder: (context, index) {
                    final feedback = feedbackList[index];

                    return Card(
                      color: colors.surfaceContainer,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Customer Review',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: colors.onSurface,
                                  ),
                                ),
                                Text(
                                  '${feedback.rating}/5',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: List.generate(5, (index) {
                                return Icon(
                                  index < feedback.rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: Colors.amber,
                                  size: 21,
                                );
                              }),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              feedback.comment.isEmpty
                                  ? 'No written comment.'
                                  : feedback.comment,
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              feedback.createdAt == null
                                  ? 'Date unavailable'
                                  : feedback.createdAt!
                                  .toLocal()
                                  .toString()
                                  .substring(0, 16),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}