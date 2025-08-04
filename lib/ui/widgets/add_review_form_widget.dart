import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/providers/detail/add_review_provider.dart';
import 'package:restaurant_app/providers/detail/review_form_validation_provider.dart';
import 'package:restaurant_app/static/result_state.dart';

class AddReviewForm extends StatefulWidget {
  final String restaurantId;

  const AddReviewForm({super.key, required this.restaurantId});

  @override
  State<AddReviewForm> createState() => _AddReviewFormState();
}

class _AddReviewFormState extends State<AddReviewForm> {
  final _nameController = TextEditingController();
  final _reviewController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  void _submitReview() async {
    final provider = context.read<ReviewFormValidationProvider>();

    final name = _nameController.text;
    final review = _reviewController.text;

    if (provider.validateForm(name, review)) {
      final bool isSuccess = await context.read<AddReviewProvider>().addReview(
        widget.restaurantId,
        name,
        review,
      );

      if (context.mounted && isSuccess == true) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formProvider = context.watch<ReviewFormValidationProvider>();
    final addReviewState = context.watch<AddReviewProvider>().resultState;

    final bool isLoading = addReviewState is RestaurantLoadingState;

    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How was your experience?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            enabled: !isLoading,
            decoration: InputDecoration(
              labelText: 'Your Name',
              border: OutlineInputBorder(),
              errorText: formProvider.nameErrorText,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reviewController,
            enabled: !isLoading,
            decoration: InputDecoration(
              labelText: 'Your Review',
              border: OutlineInputBorder(),
              errorText: formProvider.reviewErrorText,
            ),
            maxLines: 4,
          ),

          if (addReviewState is RestaurantErrorState)
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Center(
                child: Text(
                  addReviewState.error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Submit Review'),
            ),
          ),
        ],
      ),
    );
  }
}
