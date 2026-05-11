import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../domain/entities/query_entity.dart';

class HistoryListTile extends StatelessWidget {
  final QueryEntity query;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const HistoryListTile({
    super.key,
    required this.query,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.primaryBrand,
            shape: BoxShape.circle,
          ),
        ),
        title: Text(
          query.question,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              query.answer,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, h:mm a').format(query.createdAt),
              style: AppTextStyles.bodySmall.copyWith(fontSize: 10, color: AppColors.textHint),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.textHint, size: 20),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
