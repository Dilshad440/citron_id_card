import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:citron_id_card/app/core/utils/dialog_utils.dart';
import 'package:citron_id_card/app/modules/school/id_card/model/record_model.dart';
import 'package:citron_id_card/app/services/api_service.dart';
import 'package:get/get.dart';

import '../../../../core/utils/common_utils.dart' show CommonUtils;

class IdCardController extends GetxController {
  ApiService source;

  IdCardController({required this.source});

  List<RecordModel>? schoolIds;
  Map<String, dynamic> data = {};
  RxBool isLoading = false.obs;

  /// Per-student expansion state, indexed by student position.
  final List<bool> expandedCards = [];

  /// Locally picked photo per student, indexed by student position.
  final Map<int, File> studentImages = {};

  /// Number of students (id cards) in the current response.
  int get studentCount =>
      (schoolIds?.isNotEmpty ?? false) ? schoolIds!.first.data.length : 0;

  @override
  void onInit() {
    data = Get.arguments ?? {};
    getIdCards();
    super.onInit();
  }

  Future<void> getIdCards() async {
    isLoading.value = true;
    update(["idCard"]);

    try {
      final response = await source.getSchoolId(data);

      final List<dynamic> fieldConfigs = response['fieldConfigs'] ?? [];
      final List<dynamic> records = response['records'] ?? [];

      final List<RecordModel> recordList = fieldConfigs.map((field) {
        final String fieldName = field['fieldName'] ?? '';

        return RecordModel(
          fieldId: field['fieldId'],
          fieldName: fieldName,
          fieldType: field['fieldType'] ?? '',
          isRequired: field['isRequired'] ?? false,
          isEnforced: field['enforceType'] ?? false,
          sequence: field['sequenceNo'] ?? 0,
          data: records.map((record) {
            final Map<String, dynamic> studentData =
            Map<String, dynamic>.from(record['data'] ?? {});

            return StudentRecord(
              stdId: record['id'],
              photo: record['photo'] ?? '',
              fieldValue: studentData[fieldName]?.toString() ?? '',
              fieldName: fieldName,
            );
          }).toList(),
        );
      }).toList();

      // Sort fields by sequence number (ascending).
      recordList.sort((a, b) => a.sequence.compareTo(b.sequence));

      schoolIds = recordList;

      // Reset per-student UI state to match the freshly loaded students.
      expandedCards
        ..clear()
        ..addAll(List<bool>.filled(studentCount, false));
      studentImages.clear();
    } catch (e, stackTrace) {
      log("Error fetching ID Cards: $e");
      log(stackTrace.toString());
    } finally {
      isLoading.value = false;
      update(["idCard"]);
    }
  }
  void expandCard(int studentIndex) {
    if (studentIndex < 0 || studentIndex >= expandedCards.length) return;
    expandedCards[studentIndex] = !expandedCards[studentIndex];
    update(['idCard']);
  }

  void deleteIdCard(int idCard) async {
    try {
      DialogUtils.showLoading();
      final response = await source.deleteCard(idCard);
      if (response.statusCode == 200) {
        AppSnackBar.show(error: "Id card deleted successfully");
        getIdCards();
      }
      DialogUtils.hideLoading();
    } catch (e) {
      DialogUtils.hideLoading();
      AppSnackBar.show(error: e, type: SnackBarType.error);
    }
  }

  void pickImage(int stdId, int studentIndex) {
    CommonUtils.showImagePickerBottomSheet(
      context: Get.context!,
      onImageSelected: (file) async {
        try {
          isLoading.value = true;
          update(["idCard"]);
          final pickedFile = File(file.path);
          final base64 = await _fileToBase64(pickedFile);
          final response = await source.uploadPhoto(
            stdId: stdId,
            base64: base64,
          );
          if (response.statusCode == 200) {
            studentImages[studentIndex] = pickedFile;
          }

          isLoading.value = false;
          update(["photo"]);
          update(["idCard"]);
        } catch (e) {
          isLoading.value = false;
          update(["idCard"]);
          AppSnackBar.show(error: e, type: SnackBarType.error);
        }
      },
    );
  }

  Future<String> _fileToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  Future<void> acceptOrRejectCard({
    required String status,
    required int id,
  }) async {
    try {
      DialogUtils.showLoading();
      final response = await source.acceptOrRejectCard(id: id, status: status);
      if (response.statusCode == 200) {
        AppSnackBar.show(
          error: "Id card ${response.data['correct']} successfully",
        );
        getIdCards();
      }
      DialogUtils.hideLoading();
    } catch (e) {
      DialogUtils.hideLoading();
      AppSnackBar.show(error: e, type: SnackBarType.error);
    }
  }
}
