import 'package:flutter/material.dart';

import '../../data/review_repository.dart';
import '../../domain/entities/visitor_review.dart';
import '../controller/review_controller.dart';

class ReviewsDialog extends StatefulWidget {
  const ReviewsDialog({
    this.repository,
    this.openComposer = false,
    this.onOpenLogin,
    super.key,
  });

  final ReviewRepository? repository;
  final bool openComposer;
  final VoidCallback? onOpenLogin;

  @override
  State<ReviewsDialog> createState() => _ReviewsDialogState();
}

class _ReviewsDialogState extends State<ReviewsDialog> {
  static const _brown = Color(0xFF4B291F);
  static const _gold = Color(0xFFC99B45);
  static const _cream = Color(0xFFFFF7EA);
  static const _terracotta = Color(0xFFA44132);

  late final ReviewController _controller;
  final _commentController = TextEditingController();
  int _rating = 5;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = ReviewController(repository: widget.repository);
    _isEditing = widget.openComposer;
    _loadReviews();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    await _controller.load();
    if (!mounted || !widget.openComposer) return;
    final review = _controller.myReview;
    if (review != null) {
      _commentController.text = review.comment;
      _rating = review.rating;
    }
    setState(() {});
  }

  void _editReview() {
    final review = _controller.myReview;
    if (review == null) return;
    setState(() {
      _commentController.text = review.comment;
      _rating = review.rating;
      _isEditing = true;
    });
  }

  Future<void> _saveReview() async {
    final result = await _controller.saveReview(
      rating: _rating,
      comment: _commentController.text,
    );
    if (!mounted) return;
    _showMessage(result.message);
    if (result.success) {
      setState(() => _isEditing = false);
      _commentController.clear();
    }
  }

  Future<void> _deleteReview() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus ulasan?'),
        content: const Text('Ulasan Anda akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;
    final result = await _controller.deleteMyReview();
    if (!mounted) return;
    _showMessage(result.message);
    if (result.success) {
      setState(() {
        _isEditing = false;
        _commentController.clear();
        _rating = 5;
      });
    }
  }

  void _login() {
    Navigator.of(context).pop();
    widget.onOpenLogin?.call();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final availableHeight = MediaQuery.sizeOf(context).height * 0.82;
    return Dialog(
      backgroundColor: _cream,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 620,
          maxHeight: availableHeight,
          minHeight: 240,
        ),
        child: SizedBox(
          height: availableHeight,
          child: Column(
            children: [
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => _buildHeader(),
              ),
              const Divider(height: 1, color: Color(0xFFE8DDD0)),
              Expanded(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => _buildBody(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 10, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SUARA PENGUNJUNG',
                  style: TextStyle(
                    color: _terracotta,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ulasan pengunjung',
                  style: TextStyle(
                    color: Color(0xFF302F2B),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                if (_controller.isLoading)
                  const Text(
                    'Memuat ringkasan ulasan...',
                    style: TextStyle(color: _brown, fontSize: 11),
                  )
                else
                  Text(
                    '${_controller.summary.averageRating.toStringAsFixed(1)} / 5 '
                    'dari ${_controller.summary.reviewCount} ulasan',
                    style: const TextStyle(color: _brown, fontSize: 11),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _terracotta),
      );
    }
    if (_controller.error != null) {
      return _buildError(_controller.error!);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_controller.accountError != null)
          _buildInlineError(_controller.accountError!),
        _buildMyReviewSection(),
        const SizedBox(height: 18),
        if (_controller.reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Center(
              child: Text(
                'Belum ada ulasan dari pengunjung.',
                style: TextStyle(color: _brown),
              ),
            ),
          )
        else ...[
          for (final review in _controller.reviews) _buildReviewCard(review),
          const SizedBox(height: 10),
          if (_controller.loadMoreError != null)
            _buildInlineError(_controller.loadMoreError!),
          if (_controller.hasMore)
            Center(
              child: OutlinedButton(
                onPressed:
                    _controller.isLoadingMore ? null : _controller.loadMore,
                child: _controller.isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Muat lebih banyak'),
              ),
            ),
          if (_controller.loadMoreError != null)
            Center(
              child: TextButton(
                onPressed: _controller.loadMore,
                child: const Text('Coba lagi'),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildMyReviewSection() {
    if (!_controller.isLoggedIn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Masuk untuk memberi rating dan ulasan.',
            style: TextStyle(color: _brown),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _login,
            style: FilledButton.styleFrom(backgroundColor: _terracotta),
            child: const Text('Login untuk memberi ulasan'),
          ),
        ],
      );
    }

    final ownReview = _controller.myReview;
    if (ownReview != null && !_isEditing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'ULASAN ANDA',
            style: TextStyle(
              color: _terracotta,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          _buildReviewCard(ownReview),
          Row(
            children: [
              TextButton.icon(
                onPressed: _editReview,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: _controller.isDeleting ? null : _deleteReview,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ],
      );
    }

    if (ownReview == null && !_isEditing) {
      return Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.icon(
          onPressed: () => setState(() => _isEditing = true),
          style: FilledButton.styleFrom(backgroundColor: _terracotta),
          icon: const Icon(Icons.rate_review_outlined, size: 17),
          label: const Text('Beri ulasan'),
        ),
      );
    }

    return _buildReviewForm();
  }

  Widget _buildReviewForm() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _controller.myReview == null ? 'Tulis ulasan' : 'Edit ulasan',
            style: const TextStyle(
              color: _brown,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(
              5,
              (index) => IconButton(
                tooltip: 'Beri rating ${index + 1}',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                onPressed: _controller.isSubmitting
                    ? null
                    : () => setState(() => _rating = index + 1),
                icon: Icon(
                  index < _rating ? Icons.star : Icons.star_border,
                  color: _gold,
                ),
              ),
            ),
          ),
          TextField(
            controller: _commentController,
            maxLength: 2000,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Ceritakan pengalaman Anda',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_controller.myReview != null)
                TextButton(
                  onPressed: _controller.isSubmitting
                      ? null
                      : () => setState(() => _isEditing = false),
                  child: const Text('Batal'),
                ),
              FilledButton(
                onPressed: _controller.isSubmitting ? null : _saveReview,
                style: FilledButton.styleFrom(backgroundColor: _terracotta),
                child: _controller.isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _controller.myReview == null
                            ? 'Kirim ulasan'
                            : 'Simpan perubahan',
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(VisitorReview review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE8DDD0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: const Color(0xFFE8DDD0),
            backgroundImage: review.avatarUrl == null
                ? null
                : NetworkImage(review.avatarUrl!),
            child: review.avatarUrl == null
                ? const Icon(Icons.person, color: _brown, size: 21)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF302F2B),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < review.rating
                              ? Icons.star
                              : Icons.star_border,
                          color: _gold,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  review.formattedDate,
                  style: const TextStyle(color: _brown, fontSize: 9),
                ),
                const SizedBox(height: 8),
                Text(
                  review.comment,
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _controller.load,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineError(String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: const TextStyle(color: _terracotta, fontSize: 11),
      ),
    );
  }
}
