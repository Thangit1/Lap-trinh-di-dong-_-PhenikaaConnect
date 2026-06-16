import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/app_provider.dart';
import '../widgets/common_widgets.dart';
import '../models/post.dart';

class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key});

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _postController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedImageBase64;
  Uint8List? _selectedImageBytes;
  late TabController _tabController;
  String? _expandedPostId; // Post đang mở để xem comments
  String? _reactionPostId; // Post đang hiển thị reaction picker

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _postController.dispose();
    _commentController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      
      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageBase64 = base64String;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi chọn ảnh: $e')),
        );
      }
    }
  }

  Future<void> _createPost() async {
    if (_postController.text.isEmpty && _selectedImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập nội dung hoặc chọn ảnh')),
      );
      return;
    }

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final success = await appProvider.createPost(
      _postController.text,
      imageBase64: _selectedImageBase64,
    );

    if (success && mounted) {
      setState(() {
        _postController.clear();
        _selectedImageBase64 = null;
        _selectedImageBytes = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng bài thành công!')),
      );
    }
  }

  void _showReactionPicker(String postId) {
    setState(() {
      _reactionPostId = _reactionPostId == postId ? null : postId;
    });
  }

  void _addReaction(String postId, String reactionType) {
    Provider.of<AppProvider>(context, listen: false).addReaction(postId, reactionType);
    setState(() {
      _reactionPostId = null;
    });
  }

  void _toggleComments(String postId) {
    setState(() {
      _expandedPostId = _expandedPostId == postId ? null : postId;
    });
  }

  Future<void> _addComment(String postId) async {
    if (_commentController.text.isEmpty) return;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    final success = await appProvider.addComment(postId, _commentController.text);

    if (success && mounted) {
      _commentController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(LucideIcons.home), text: 'Bảng tin'),
            Tab(icon: Icon(LucideIcons.lightbulb), text: 'Mẹo'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeedTab(),
          _buildTipsTab(),
        ],
      ),
    );
  }

  Widget _buildFeedTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCreatePostCard(),
          const SizedBox(height: 16),
          _buildPostsList(),
        ],
      ),
    );
  }

  Widget _buildCreatePostCard() {
    return CustomCard(
      child: Column(
        children: [
          Row(
            children: [
              CustomAvatar(
                initials: 'Bạn',
                radius: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomInput(
                  controller: _postController,
                  hintText: 'Bạn đang nghĩ gì?',
                ),
              ),
            ],
          ),
          if (_selectedImageBytes != null) ...[
            const SizedBox(height: 12),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    _selectedImageBytes!,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        _selectedImageBytes = null;
                        _selectedImageBase64 = null;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              CustomButton(
                text: 'Ảnh',
                type: ButtonType.ghost,
                size: ButtonSize.small,
                icon: LucideIcons.image,
                onPressed: _pickImage,
              ),
              const Spacer(),
              CustomButton(
                text: 'Đăng bài',
                size: ButtonSize.small,
                onPressed: _createPost,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList() {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        if (appProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        
        if (appProvider.posts.isEmpty) {
          return const Center(
            child: Text('Chưa có bài đăng nào'),
          );
        }
        
        return Column(
          children: appProvider.posts.map((post) => _buildPostCard(post)).toList(),
        );
      },
    );
  }

  Widget _buildPostCard(Post post) {
    final isExpanded = _expandedPostId == post.id;
    final showReactionPicker = _reactionPostId == post.id;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomAvatar(
                initials: post.avatar,
                radius: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.author,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${post.major} • ${post.time}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (post.content.isNotEmpty)
            Text(
              post.content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            ),
          if (post.imageBase64 != null) ...[
            if (post.content.isNotEmpty) const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(
                base64Decode(post.imageBase64!),
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          if (post.reactions.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildReactionsSummary(post),
          ],
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              GestureDetector(
                onTap: () => _addReaction(post.id, 'like'),
                onLongPress: () => _showReactionPicker(post.id),
                child: Row(
                  children: [
                    Icon(
                      post.liked ? LucideIcons.heart : LucideIcons.heart,
                      size: 20,
                      color: post.liked ? Colors.red : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${post.likes}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _toggleComments(post.id),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.messageSquare,
                      size: 20,
                      color: isExpanded ? Theme.of(context).colorScheme.primary : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${post.comments}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(
                    LucideIcons.share2,
                    size: 20,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${post.shares}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          if (showReactionPicker) ...[
            const SizedBox(height: 8),
            _buildReactionPicker(post.id),
          ],
          if (isExpanded) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _buildCommentsSection(post),
          ],
        ],
      ),
    );
  }

  Widget _buildReactionsSummary(Post post) {
    final reactionCounts = <String, int>{};
    for (var reaction in post.reactions) {
      reactionCounts[reaction.type] = (reactionCounts[reaction.type] ?? 0) + 1;
    }

    return Row(
      children: [
        ...reactionCounts.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                _getReactionIcon(entry.key),
                const SizedBox(width: 4),
                Text(
                  '${entry.value}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildReactionPicker(String postId) {
    final reactions = ['like', 'love', 'haha', 'wow', 'sad', 'angry'];
    
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: reactions.map((type) {
          return GestureDetector(
            onTap: () => _addReaction(postId, type),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _getReactionIcon(type, size: 32),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _getReactionIcon(String type, {double size = 20}) {
    switch (type) {
      case 'love':
        return Text('❤️', style: TextStyle(fontSize: size));
      case 'haha':
        return Text('😂', style: TextStyle(fontSize: size));
      case 'wow':
        return Text('😮', style: TextStyle(fontSize: size));
      case 'sad':
        return Text('😢', style: TextStyle(fontSize: size));
      case 'angry':
        return Text('😠', style: TextStyle(fontSize: size));
      default:
        return Icon(LucideIcons.heart, size: size, color: Colors.red);
    }
  }

  Widget _buildCommentsSection(Post post) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.commentList.isNotEmpty) ...[
          ...post.commentList.map((comment) => _buildCommentItem(comment)),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: CustomInput(
                controller: _commentController,
                hintText: 'Viết bình luận...',
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(LucideIcons.send),
              onPressed: () => _addComment(post.id),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCommentItem(Comment comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomAvatar(
            initials: comment.userAvatar,
            radius: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.userName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        comment.content,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      comment.time,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {},
                      child: Text(
                        'Thích',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsTab() {
    final tips = [
      {
        'title': 'Mẹo học tập hiệu quả',
        'content': 'Tạo lịch học cố định, chia nhỏ thời gian học, và nghỉ giải lao thường xuyên để tăng hiệu quả.',
        'icon': LucideIcons.bookOpen,
      },
      {
        'title': 'Quản lý thời gian',
        'content': 'Sử dụng kỹ thuật Pomodoro: 25 phút tập trung, 5 phút nghỉ. Lặp lại 4 lần rồi nghỉ dài hơn.',
        'icon': LucideIcons.clock,
      },
      {
        'title': 'Ghi chú thông minh',
        'content': 'Sử dụng mind map, highlight từ khóa quan trọng, và tóm tắt lại sau mỗi buổi học.',
        'icon': LucideIcons.fileText,
      },
      {
        'title': 'Làm việc nhóm hiệu quả',
        'content': 'Phân chia công việc rõ ràng, đặt deadline cụ thể, và giao tiếp thường xuyên với nhóm.',
        'icon': LucideIcons.users,
      },
      {
        'title': 'Chuẩn bị cho kỳ thi',
        'content': 'Bắt đầu ôn tập sớm, làm đề thi các năm trước, và tạo nhóm học tập để trao đổi.',
        'icon': LucideIcons.award,
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.lightbulb,
                      color: Colors.amber,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Mẹo hữu ích',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Những mẹo hay giúp bạn học tập và sinh hoạt hiệu quả hơn',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          tip['icon'] as IconData,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          tip['title'] as String,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tip['content'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }
}
