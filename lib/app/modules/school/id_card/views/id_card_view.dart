import 'dart:io';

import 'package:citron_id_card/app/config/network/api_constants.dart';
import 'package:citron_id_card/app/core/components/background_gradient.dart';
import 'package:citron_id_card/app/core/constants/asset_constant.dart';
import 'package:citron_id_card/app/core/utils/common_utils.dart';
import 'package:citron_id_card/app/modules/school/id_card/model/editable_student_model.dart';
import 'package:citron_id_card/app/modules/school/id_card/model/record_model.dart';
import 'package:citron_id_card/app/modules/shared/home/controllers/home_controller.dart';
import 'package:citron_id_card/app/modules/shared/home/model/school_user_res.dart';
import 'package:citron_id_card/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../controllers/id_card_controller.dart';

class IdCardView extends GetView<IdCardController> {
  const IdCardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BackgroundGradient(
        child: Column(
          children: [
            _header(context),
            Expanded(
              child: GetBuilder<IdCardController>(
                id: "idCard",
                builder: (controller) {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final fields = controller.schoolIds;
                  if (fields == null ||
                      fields.isEmpty ||
                      fields.first.data.isEmpty) {
                    return _emptyState();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 20),
                    itemCount: controller.studentCount,
                    itemBuilder: (_, index) {
                      return _StudentIdCard(
                        fields: fields,
                        studentIndex: index,
                        onEdit: (student) async {
                          final result = await Get.toNamed(
                            AppRoutes.addIdCard,
                            arguments: student,
                          );
                          if (result == true) {
                            controller.getIdCards();
                          }
                        },
                        onDelete: (student) async {
                          controller.deleteIdCard(student.stdId);
                        },
                        onExpand: () => controller.expandCard(index),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Compact top bar: back button, title + count, filter action.
  Widget _header(BuildContext context) {
    return GetBuilder<IdCardController>(
      id: "idCard",
      builder: (controller) {
        final count = controller.studentCount;
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              _HeaderButton(
                icon: Icons.arrow_back_ios_new,
                onTap: () => Get.back(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Student ID Cards",
                      style: AppTextStyle.title.large.textColor,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "$count ${count == 1 ? 'card' : 'cards'} found",
                      style: AppTextStyle.body.small.mutedTextColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _HeaderButton(
                asset: AssetConstant.filter,
                onTap: () => _showFilterBottomSheet(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.credit_card_off_outlined,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text("No ID cards found", style: AppTextStyle.title.medium.textColor),
        ],
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    // Track the selected filters (Map or List of booleans)
    final Map<String, bool> filterOptions = {
      "ID cards with Photo": false,
      "Generated ID Cards": false,
      "Printed ID Cards": false,
      "Accepted ID Cards": false,
      "Rejected ID Cards": false,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Filter ID Cards",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            filterOptions.updateAll((key, value) => false);
                          });
                        },
                        child: const Text(
                          "Reset All",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),

                  // Filter Options List
                  ...filterOptions.keys.map((String key) {
                    return CheckboxListTile(
                      title: Text(
                        key,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: filterOptions[key],
                      activeColor: AppColors.primaryColor,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.trailing,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      onChanged: (bool? value) {
                        setState(() {
                          filterOptions[key] = value ?? false;
                        });
                      },
                    );
                  }),

                  const SizedBox(height: 20),

                  // Apply Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close bottom sheet
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Apply Filters",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Circular translucent action used in the header.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({this.icon, this.asset, required this.onTap});

  final IconData? icon;
  final String? asset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.55),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: icon != null
              ? Icon(icon, size: 20, color: AppColors.textPrimary)
              : Image.asset(asset!, height: 22, width: 22),
        ),
      ),
    );
  }
}

class _StudentIdCard extends GetView<IdCardController> {
  const _StudentIdCard({
    required this.fields,
    required this.studentIndex,
    required this.onEdit,
    required this.onDelete,
    required this.onExpand,
  });

  final List<RecordModel> fields;
  final int studentIndex;
  final void Function(EditableStudentModel student) onEdit;
  final void Function(StudentRecord student) onDelete;
  final VoidCallback onExpand;

  /// This student's value for every field, in field (sequence) order.
  List<MapEntry<String, String>> get _entries => fields
      .map((f) => MapEntry(f.fieldName, f.data[studentIndex].fieldValue))
      .toList();

  /// Convenience accessor for the current student's id / photo.
  StudentRecord get _student => fields.first.data[studentIndex];

  /// Full student payload (id, photo, every field value) for the edit screen.
  EditableStudentModel get _editable => EditableStudentModel(
    stdId: _student.stdId,
    photo: _student.photo,
    data: {
      for (final f in fields) f.fieldName: f.data[studentIndex].fieldValue,
    },
  );

  /// Formats a field value for display (dates get a UI-friendly format).
  String _displayValue(MapEntry<String, String> e) =>
      e.key.toLowerCase() == "dob"
      ? CommonUtils.formatDateForUI(e.value)
      : e.value;

  @override
  Widget build(BuildContext context) {
    final schoolUser = Get.find<HomeController>().schoolUser.value;
    final expanded = controller.expandedCards[studentIndex];

    return GestureDetector(
      onTap: onExpand,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.generateGradientColors().first,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _cardHeader(schoolUser),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: expanded
                  ? _expandedBody(schoolUser)
                  : _collapsedBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardHeader(SchoolUserRes? schoolUser) {
    final canEdit = schoolUser?.canEdit ?? false;
    final canDelete = schoolUser?.canDelete ?? false;

    return Container(
      width: double.infinity,
      color: AppColors.primaryColor,
      padding: const EdgeInsets.fromLTRB(16, 4, 6, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              schoolUser?.schoolName ?? "",
              style: AppTextStyle.title.medium.textOnGradient.bold.ellipsis,
            ),
          ),
          if (canEdit || canDelete)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white, size: 22),
              padding: EdgeInsets.zero,
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit.call(_editable);
                } else if (value == 'delete') {
                  onDelete.call(_student);
                }
              },
              itemBuilder: (context) => [
                if (canEdit)
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.primaryColor,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Edit',
                          style: AppTextStyle.title.small.primaryColor,
                        ),
                      ],
                    ),
                  ),
                if (canDelete)
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: AppColors.red,
                        ),
                        const SizedBox(width: 10),
                        Text('Delete', style: AppTextStyle.title.small.red),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// Collapsed: avatar + top fields, with a chevron hinting it can expand.
  Widget _collapsedBody() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: [
              UserAvatar(
                file: controller.studentImages[studentIndex],
                imageUrl: _student.photo,
                radius: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final e in _entries.take(3))
                      _infoRow(
                        label: e.key,
                        value: _displayValue(e),
                        compact: true,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
        _divider(),
        _actionButtons(),
      ],
    );
  }

  /// Expanded: large avatar, full field list, school footer, then actions.
  Widget _expandedBody(SchoolUserRes? schoolUser) {
    return Column(
      children: [
        const SizedBox(height: 18),
        Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              UserAvatar(
                radius: 46,
                iconSize: 56,
                imageUrl: _student.photo,
                file: controller.studentImages[studentIndex],
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: InkWell(
                  onTap: () =>
                      controller.pickImage(_student.stdId, studentIndex),
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (final e in _entries)
                _infoRow(label: e.key, value: _displayValue(e)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _schoolFooter(schoolUser),
        _divider(),
        _actionButtons(),
      ],
    );
  }

  Widget _schoolFooter(SchoolUserRes? schoolUser) {
    final address = [
      schoolUser?.address1,
      schoolUser?.address2,
      schoolUser?.address3,
    ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

    final mobile = schoolUser?.contactNo?.trim().isNotEmpty == true
        ? schoolUser!.contactNo
        : 'NA';
    final website = schoolUser?.website?.trim().isNotEmpty == true
        ? schoolUser!.website
        : 'NA';

    return Container(
      width: double.infinity,
      color: AppColors.primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          if (address.isNotEmpty) ...[
            Text(
              address,
              textAlign: TextAlign.center,
              style: AppTextStyle.body.small.textOnGradient,
            ),
            const SizedBox(height: 4),
          ],
          Text(
            "Mob: $mobile",
            style: AppTextStyle.body.small.textOnGradient.italic.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            "Website: $website",
            style: AppTextStyle.body.small.textOnGradient.italic.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButtons() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => controller.acceptOrRejectCard(
                status: "Rejected",
                id: _student.stdId,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red,
                side: BorderSide(color: AppColors.red, width: 1.4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              child: const Text("Reject"),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () => controller.acceptOrRejectCard(
                status: "Correct",
                id: _student.stdId,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              child: const Text("Accept"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      Divider(height: 1, thickness: 1, color: AppColors.borderColor);
}

/// A single label / value row. Compact = fixed label column & single line.
Widget _infoRow({
  required String label,
  required String value,
  bool compact = false,
}) {
  final labelStyle = compact
      ? AppTextStyle.body.small.regular
      : AppTextStyle.body.medium.regular;
  final valueStyle = compact
      ? AppTextStyle.body.small.textColor.semiBold
      : AppTextStyle.body.medium.textColor.semiBold;

  return Padding(
    padding: EdgeInsets.symmetric(vertical: compact ? 2 : 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: compact ? 90 : Get.size.width * 0.34,
          child: labelStyle.ellipsis.text(label, maxLines: 1),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: compact
              ? valueStyle.ellipsis.text(value, maxLines: 1)
              : valueStyle.text(value),
        ),
      ],
    ),
  );
}

class UserAvatar extends StatelessWidget {
  final File? file;
  final String? imageUrl;
  final double radius;
  final double? iconSize;

  const UserAvatar({
    super.key,
    this.file,
    this.imageUrl,
    this.radius = 35,
    this.iconSize = 50,
  });

  @override
  Widget build(BuildContext context) {
    final double size = radius * 2;

    return ClipOval(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.generateGradientColors().last.withValues(
            alpha: 0.7,
          ),
        ),
        child: _buildImage(),
      ),
    );
  }

  Widget _buildImage() {
    if (file != null) {
      return ClipOval(child: Image.file(file!, fit: BoxFit.cover));
    }

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          "${ApiConstants.baseUrl}${imageUrl!}",
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _placeholderIcon();
          },
        ),
      );
    }

    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return ClipOval(
      child: Center(
        child: Icon(
          Icons.person,
          size: iconSize,
          color: AppColors.generateGradientColors().first,
        ),
      ),
    );
  }
}
