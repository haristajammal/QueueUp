
import 'package:flutter/material.dart';

import '../../models/ticket_model.dart';
import '../../models/queue_model.dart';
import '../../models/feedback_model.dart';
import '../../services/feedback_service.dart';

class FeedbackScreen extends StatefulWidget {
  final TicketModel ticket;
  final QueueModel queue;

  const FeedbackScreen({
    super.key,
    required this.ticket,
    required this.queue,
  });

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final FeedbackService _feedbackService = FeedbackService();

  final TextEditingController _commentController =
  TextEditingController();

  int _rating = 5;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    if (widget.ticket.status != 'Served') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You can rate only after your service is completed.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await _feedbackService.submitFeedback(
        ticket: widget.ticket,
        providerId: widget.queue.providerId,
        rating: _rating,
        comment: _commentController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you for your feedback!'),
        ),
      );

      Navigator.pop(context);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to submit feedback: $e',
          ),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Service'),
      ),

      body: StreamBuilder<FeedbackModel?>(
        stream: _feedbackService.watchTicketFeedback(
          widget.ticket.ticketId,
        ),

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load feedback: ${snapshot.error}',
                style: TextStyle(
                  color: colors.onSurface,
                ),
              ),
            );
          }

          final existingFeedback = snapshot.data;

          // Already submitted.
          if (existingFeedback != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    Icon(
                      Icons.check_circle,
                      color: colors.tertiary,
                      size: 65,
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Feedback Already Submitted',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Your rating: ${existingFeedback.rating}/5',
                      style: TextStyle(
                        fontSize: 17,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      existingFeedback.comment.isEmpty
                          ? 'No written comment.'
                          : existingFeedback.comment,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Feedback is allowed only after service.
          if (widget.ticket.status != 'Served') {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'You can submit feedback after your ticket has been served.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                  ),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [

                const SizedBox(height: 25),

                Icon(
                  Icons.rate_review_outlined,
                  size: 65,
                  color: colors.primary,
                ),

                const SizedBox(height: 20),

                Text(
                  'Rate Your Experience',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  widget.queue.serviceName,
                  style: TextStyle(
                    fontSize: 16,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  'How was your service?',
                  style: TextStyle(
                    fontSize: 16,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 15),

                // Star rating.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: List.generate(5, (index) {

                    int starNumber = index + 1;

                    return IconButton(
                      onPressed: () {
                        setState(() {
                          _rating = starNumber;
                        });
                      },

                      icon: Icon(
                        starNumber <= _rating
                            ? Icons.star
                            : Icons.star_border,

                        color: Colors.amber,
                        size: 40,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 8),

                Text(
                  _rating == 5
                      ? 'Excellent'
                      : _rating == 4
                      ? 'Very Good'
                      : _rating == 3
                      ? 'Good'
                      : _rating == 2
                      ? 'Fair'
                      : 'Poor',

                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                Align(
                  alignment: Alignment.centerLeft,

                  child: Text(
                    'Write your feedback (optional)',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                TextField(
                  controller: _commentController,
                  maxLines: 5,
                  maxLength: 500,

                  decoration: InputDecoration(
                    hintText: 'Share your experience...',
                    filled: true,
                    fillColor: colors.surfaceContainerHighest,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed: _isSubmitting
                        ? null
                        : _submitFeedback,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: _isSubmitting
                        ? CircularProgressIndicator(
                      color: colors.onPrimary,
                    )
                        : const Text(
                      'Submit Feedback',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
