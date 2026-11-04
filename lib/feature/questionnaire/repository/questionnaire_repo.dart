import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class QuestionnaireRepo {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;

  QuestionnaireRepo({
    required this.apiClient,
    required this.sharedPreferences,
  });

  Future<Response> getQuestionnaire() {
    return apiClient.getData(AppConstants.providerQuestionnaireUri);
  }

  Future<Response> saveQuestionnaire({
    required Map<String, dynamic> answers,
    required Map<String, dynamic> appUi,
  }) {
    return apiClient.putData(AppConstants.providerQuestionnaireUri, {
      'answers': answers,
      'app_ui': appUi,
    });
  }

  bool isPromptDismissed() {
    return sharedPreferences.getBool(AppConstants.questionnairePromptDismissed) ?? false;
  }

  Future<void> dismissPrompt() async {
    await sharedPreferences.setBool(AppConstants.questionnairePromptDismissed, true);
  }

  Future<void> clearPromptDismissed() async {
    await sharedPreferences.remove(AppConstants.questionnairePromptDismissed);
  }
}
