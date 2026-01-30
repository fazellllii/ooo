import 'package:get/get.dart';
import 'package:my_project/models/validated_sortie.dart';
import 'package:my_project/utils/resources/history/history_strings.dart';
import '../enums/visit_type_enum.dart';
import '../services/api_service/commands_service.dart';
import '../widgets/loading_dialog.dart';

class HistoryController extends GetxController {
  RxList<ValidatedSortie> validatedSorties = <ValidatedSortie>[].obs;
  RxBool isOrdinaireSelected = true.obs;

  List<ValidatedSortie> get getValidatedSortieByType => validatedSorties
      .where((element) =>
          element.visitType ==
          (isOrdinaireSelected.value
              ? VisitTypeEnum.ordinary
              : VisitTypeEnum.take_attachment))
      .toList();

  Future<void> fillHistory() async {
    Get.dialog(
        LoadingDialog(
          text: HistoryStrings.loadingText + '...',
        ),
        barrierDismissible: false);

    try {
      // DEBUG:
      print('🔍 [HistoryController] fillHistory called');

      validatedSorties.clear();
      final fetched = await CommandsService.getAllValidatedSorties();
      print('🔍 [HistoryController] Fetched ${fetched.length} sorties');

      validatedSorties.addAll(fetched);

      // DEBUG Filtering
      final ord = validatedSorties
          .where((e) => e.visitType == VisitTypeEnum.ordinary)
          .length;
      final att = validatedSorties
          .where((e) => e.visitType == VisitTypeEnum.take_attachment)
          .length;
      print('🔍 [HistoryController] Ordinary: $ord, Attachment: $att');

      // TODO: Temporary solution to sort the validatedSorties by realDate
      _sortValidatedSortiesByDate();
    } catch (e) {
      print('Error filling history: $e');
    } finally {
      // Ensure dialog is closed even if error occurs
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> refresh() async {
    validatedSorties.clear();
    validatedSorties.addAll(await CommandsService.getAllValidatedSorties());
    _sortValidatedSortiesByDate();
    validatedSorties.refresh();
  }

  void _sortValidatedSortiesByDate() {
    validatedSorties.sort((a, b) {
      DateTime? dateA = DateTime.tryParse(a.reelDate);
      DateTime? dateB = DateTime.tryParse(b.reelDate);
      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1; // Put invalid dates at the end
      if (dateB == null) return -1;
      return dateB.compareTo(dateA); // Sort in descending order (recent first)
    });
  }
}
