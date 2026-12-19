## 프로젝트 아키텍처

MOAMOA 프로젝트는 **MVVM 패턴**을 기반으로 하여, 프로젝트 규모의 확장을 고려하여 **Feature First + Layered Architecture** 구조를 사용합니다.

각 Feature 내부는 다음 3개의 Layer로 구분합니다.

```text
presentation
domain
data
```

### 1. Layers

UI 및 화면 상태를 담당합니다.

주요 구성 요소:

- Page / Screen
- Widget
- ViewModel
- Riverpod Provider
- UI State

```text
presentation/
├── pages/
├── widgets/
├── providers/
└── viewmodels/
```

#### Domain Layer

비즈니스 규칙과 핵심 인터페이스를 담당합니다.

주요 구성 요소:

- Entity
- Repository Interface
- UseCase

```text
domain/
├── entities/
├── repositories/
└── usecases/
```

#### Data Layer

API, Local Storage 등 외부 데이터 접근을 담당합니다.

주요 구성 요소:

- DTO / Model
- DataSource
- Repository Implementation

DataSource 규칙:

- 공통 응답 `{ success, data, error, timestamp }` 의 `data` 는 공통 Dio(`dioProvider`)의 `ApiResponseInterceptor` 가 꺼내 줍니다. DataSource 는 `response.data` 를 바로 쓰고, 데이터소스마다 `_data` 를 따로 만들지 않습니다.
- 인터셉터는 공통 응답인지(`success == true`)만 보고 `data` 는 있는 그대로 넘깁니다. 공통 응답이 아니면 badResponse `DioException` 으로 바꿉니다. 실패 응답(4xx·5xx)의 본문은 그대로라 Repository 가 `error` 를 읽을 수 있습니다.
- `data` 안의 값이 기대와 다르면(예: id 가 정수가 아님) `response.badResponse()`(`core/network/api_response_x.dart`)를 던집니다. DataSource 는 예외를 잡지 않고, Repository 가 도메인 예외로 바꿉니다.
- 테스트에서 Dio 를 직접 만들면 `ApiResponseInterceptor` 를 붙여 실제와 같은 응답을 받게 합니다.

```text
data/
├── datasources/
├── models/
└── repositories/
```

### 2. Folder Structure

기본 `lib/` 구조는 다음과 같이 구성합니다.

```text
lib/
├── main.dart
│
├── app/
│   ├── app.dart
│   └── router/
│       └── app_router.dart
│
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   │   ├── dio_provider.dart
│   │   └── api_client.dart
│   ├── storage/
│   │   ├── secure_storage.dart
│   │   └── shared_preferences.dart
│   ├── utils/
│   └── widgets/
│
└── features/
    ├── auth/
    │   ├── presentation/
    │   │   ├── pages/
    │   │   ├── widgets/
    │   │   ├── providers/
    │   │   └── viewmodels/
    │   │
    │   ├── domain/
    │   │   ├── entities/
    │   │   ├── repositories/
    │   │   └── usecases/
    │   │
    │   └── data/
    │       ├── datasources/
    │       ├── models/
    │       └── repositories/
    │
    ├── group/
    ├── schedule/
    ├── notice/
    └── settlement/
```

#### 2-1. Feature First 원칙

기능 단위로 코드를 분리합니다.

예:

```text
features/
├── auth/
├── group/
├── schedule/
├── notice/
└── settlement/
```

새로운 기능을 추가할 때는 가능한 한 해당 Feature 내부에서 구현을 완료합니다.

여러 Feature에서 공통으로 사용하는 코드는 `core/`에 배치합니다.