import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../bloc/query_bloc.dart';
import '../bloc/query_event.dart';
import '../bloc/query_state.dart';
import '../widgets/query_bubble.dart';
import '../widgets/answer_bubble.dart';
import '../widgets/typing_indicator.dart';

class QueryPage extends StatefulWidget {
  const QueryPage({super.key});

  @override
  State<QueryPage> createState() => _QueryPageState();
}

class _QueryPageState extends State<QueryPage> {
  final TextEditingController _queryController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final profileState = context.read<ProfileBloc>().state;
    if (profileState is! ProfileLoaded && profileState is! ProfileUpdated) {
      context.read<ProfileBloc>().add(ProfileFetched());
    }
  }

  String _firstNameFromProfileState(ProfileState state) {
    String name = '';
    if (state is ProfileLoaded) name = state.profile.name;
    if (state is ProfileUpdated) name = state.profile.name;

    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Doctor';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  @override
  void dispose() {
    _queryController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submitQuery() {
    if (_queryController.text.trim().isNotEmpty) {
      context.read<QueryBloc>().add(QuerySubmitted(_queryController.text.trim()));
      _queryController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<QueryBloc, QueryState>(
              builder: (context, state) {
                if (state is QueryInitial) {
                  return _buildEmptyState();
                }

                if (state is QueryLoaded) {
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: state.messages.length + (state is QueryLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < state.messages.length) {
                        final message = state.messages[index];
                        return message.isUser
                            ? QueryBubble(text: message.text, timestamp: message.timestamp)
                            : AnswerBubble(text: message.text, sources: message.sources);
                      } else {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: TypingIndicator(),
                        );
                      }
                    },
                  );
                }

                if (state is QueryError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text(state.message, style: AppTextStyles.bodyMedium),
                        TextButton(
                          onPressed: () => context.read<QueryBloc>().add(QueryCleared()),
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  );
                }

                return const Center(child: TypingIndicator());
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        final firstName = _firstNameFromProfileState(profileState);

        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.redLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.medical_services_outlined,
                    color: AppColors.primaryBrand,
                    size: 40,
                  ),
                ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .moveY(begin: -10, end: 10, duration: 2000.ms, curve: Curves.easeInOut),
                const SizedBox(height: 24),
                Text(
                  'Hello, $firstName',
                  style: AppTextStyles.h2,
                ).animate().fadeIn(duration: 600.ms),
                const SizedBox(height: 8),
                Text(
                  'How can I assist your medical research today?',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                ).animate().fadeIn(delay: 200.ms),
                const SizedBox(height: 40),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _suggestionChip('Symptoms of endocarditis'),
                      const SizedBox(width: 12),
                      _suggestionChip('Mechanism of ACE inhibitors'),
                      const SizedBox(width: 12),
                      _suggestionChip('Drug interactions for Warfarin'),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _suggestionChip(String label) {
    return GestureDetector(
      onTap: () {
        _queryController.text = label;
        _submitQuery();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primaryBrand.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.primaryBrand,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _queryController,
                decoration: const InputDecoration(
                  hintText: 'Ask a medical question...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submitQuery(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _queryController,
            builder: (context, value, child) {
              final isEmpty = value.text.trim().isEmpty;
              return GestureDetector(
                onTap: isEmpty ? null : _submitQuery,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isEmpty ? AppColors.textHint : AppColors.primaryBrand,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_upward,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ).animate(target: isEmpty ? 0 : 1)
               .scale(duration: 200.ms)
               .rotate(begin: 0, end: 0.125); // 45 degrees is 0.125 turns
            },
          ),
        ],
      ),
    );
  }
}
