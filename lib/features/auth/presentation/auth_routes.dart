import 'package:go_router/go_router.dart';

import 'pages/login_page.dart';

/// 회원·인증 route 목록. `app/router/app_router.dart` 의 `_featureRoutes` 에 추가합니다.
///
/// - /login                       로그인
final List<RouteBase> authRoutes = [
  GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
];
