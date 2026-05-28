import 'package:get/get.dart';

import 'package:bandpath/data/models/timer_config_model.dart';
import 'package:bandpath/data/repositories/timer_config_repository.dart';

class AdminTimerConfigsController extends GetxController {
  AdminTimerConfigsController(this._timerConfigRepository);

  final TimerConfigRepository _timerConfigRepository;

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString actionMessage = ''.obs;
  final RxList<TimerConfigModel> timerConfigs = <TimerConfigModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadTimerConfigs();
  }

  Future<void> loadTimerConfigs() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final loaded = await _timerConfigRepository.getTimerConfigs();
      timerConfigs.assignAll(loaded);
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createTimerConfig(TimerConfigModel model) async {
    await _runAction(
      () => _timerConfigRepository.createTimerConfig(_normalizedModel(model)),
      'Timer config created.',
    );
  }

  Future<void> updateTimerConfig(TimerConfigModel model) async {
    await _runAction(
      () => _timerConfigRepository.updateTimerConfig(
        model.id,
        _normalizedModel(model),
      ),
      'Timer config updated.',
    );
  }

  Future<void> toggleTimerConfigActive(String id, bool isActive) async {
    await _runAction(
      () => _timerConfigRepository.toggleTimerConfigActive(id, isActive),
      isActive ? 'Timer config activated.' : 'Timer config disabled.',
    );
  }

  Future<void> archiveTimerConfig(String id) async {
    await _runAction(
      () => _timerConfigRepository.archiveTimerConfig(id),
      'Timer config archived.',
    );
  }

  TimerConfigModel _normalizedModel(TimerConfigModel model) {
    final seconds = model.durationSeconds.clamp(0, 59);
    final minutes = model.durationMinutes < 0 ? 0 : model.durationMinutes;
    if (model.name.trim().isEmpty) {
      throw StateError('Timer config needs a name.');
    }
    if (minutes == 0 && seconds == 0) {
      throw StateError('Timer config needs a duration.');
    }
    return model.copyWith(
      name: model.name.trim(),
      durationMinutes: minutes,
      durationSeconds: seconds,
    );
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String message,
  ) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      actionMessage.value = '';
      await action();
      actionMessage.value = message;
      await loadTimerConfigs();
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
