import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ErrorState extends StatelessWidget {
  final Function() onRetry;

  const ErrorState({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Lottie.asset(
          'assets/lottie/lottieError.json',
          width: 200,
          height: 200,
          fit: BoxFit.fill,
        ),
        Text(
          'Something went wrong!',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox.square(dimension: 16.0),
        ElevatedButton(
          onPressed: onRetry,
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(const Size(120, 40)),
          ),
          child: const Text('Retry'),
        ),
      ],
    );
  }
}
