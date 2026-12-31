import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/models.dart';
import '../services.dart';
import '../widgets/async_view.dart';

class CommentsTab extends StatefulWidget {
  const CommentsTab({super.key, required this.barId});

  final int barId;

  @override
  State<CommentsTab> createState() => _CommentsTabState();
}

class _CommentsTabState extends State<CommentsTab>
    with AutomaticKeepAliveClientMixin {
  final _text = TextEditingController();
  late Future<List<Comment>> _comments = _load();
  bool _busy = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<List<Comment>> _load() =>
      Services.of(context).api.comments(widget.barId);

  void _reload() {
    final next = _load();
    setState(() {
      _comments = next;
    });
  }

  Future<void> _post() async {
    final text = _text.text.trim();
    if (text.isEmpty) {
      showMessage(context, "Your comment can't be empty.");
      return;
    }
    setState(() => _busy = true);
    try {
      await Services.of(context).api.postComment(widget.barId, text);
      if (!mounted) return;
      _text.clear();
      _reload();
      showMessage(context, 'Comment posted');
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Expanded(
          child: AsyncView(
            future: _comments,
            onRetry: _reload,
            builder: (context, comments) => comments.isEmpty
                ? const Message('No comments yet. Leave the first one!')
                : ListView(
                    children: [
                      for (final comment in comments)
                        ListTile(
                          title: Text(
                            comment.author,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(comment.text),
                        ),
                    ],
                  ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    maxLength: 1000,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Your comment',
                      helperText: 'Posting again replaces your last one',
                    ),
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Post comment',
                  onPressed: _busy ? null : _post,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
