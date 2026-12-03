import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account_scoped_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 로그인한 상태가 끝나면 이전 계정의 데이터를 비웁니다.
    ref.watch(accountScopedResetProvider);
    return MaterialApp.router(
      title: 'MOAMOA',
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
