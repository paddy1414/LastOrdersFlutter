import 'package:material_ui/material_ui.dart';

/// Shows a spinner, an error with a retry button, or the loaded data.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.future,
    required this.onRetry,
    required this.builder,
  });

  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      final retrying =
          snapshot.hasError &&
          snapshot.connectionState == ConnectionState.waiting;
      if (snapshot.hasError && !retrying) {
        return Message(
          '${snapshot.error}',
          action: FilledButton(
            onPressed: onRetry,
            child: const Text('Try again'),
          ),
        );
      }
      final data = snapshot.data;
      if (data == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return builder(context, data);
    },
  );
}

/// A centred message for empty and error states.
class Message extends StatelessWidget {
  const Message(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(text, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    ),
  );
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
