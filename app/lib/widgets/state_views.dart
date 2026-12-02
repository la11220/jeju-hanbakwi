import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../scene.dart';
import '../theme.dart';

/// 불러오는 중.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = '서버에서 촬영지를 불러오는 중이에요…'});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message, style: const TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

/// 불러오기 실패. 서버가 꺼져 있어도 앱이 죽지 않고 이 화면과 "다시 시도" 버튼을 보여 줍니다.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}

/// 넓은 화면(크롬)에서 내용이 너무 퍼지지 않게 가운데로 모아 줍니다.
class CenteredBody extends StatelessWidget {
  const CenteredBody({super.key, required this.child, this.maxWidth = 720});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// 화면 머리: 큰 제목 + 한 줄 설명
class ViewHead extends StatelessWidget {
  const ViewHead({super.key, required this.title, required this.sub});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(sub, style: const TextStyle(color: AppColors.muted, height: 1.5)),
        ],
      ),
    );
  }
}

/// 촬영지 목록이 필요한 화면의 문지기: 불러오는 중 · 오류(다시 시도) 상태를 대신 그리고,
/// 목록이 오면 [builder] 로 화면을 그립니다. (결과 없음은 화면마다 문구가 달라 각 화면이 그립니다)
class SpotsGate extends StatelessWidget {
  const SpotsGate({super.key, required this.builder});
  final Widget Function(BuildContext context, List<SceneSpot> spots) builder;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).spots;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loaded) return builder(context, controller.spots);
        if (controller.error != null && !controller.loading) {
          return ErrorView(message: controller.error!, onRetry: controller.load);
        }
        return const LoadingView();
      },
    );
  }
}
