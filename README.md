<p align="center">
  <img src="docs/readme-logo.png" width="108" alt="제주 AI Lab 앱 아이콘">
</p>

<h1 align="center">제주 AI Lab</h1>

<p align="center">사진에서 마음에 드는 분위기를 찾고, 제주에서 원하는 구도로 촬영하는 iPhone 여행 앱</p>

제주 AI Lab은 제주 관광지 검색, 사진 기반 장소 추천, 촬영 구도 가이드를 하나의 SwiftUI 앱에 담았습니다. 관광지 600곳이 담긴 데이터를 앱에 포함하고 있어 별도 설정 없이 목적지를 탐색하고 즐겨찾기에 모을 수 있습니다. 추천 서버를 연결하면 사진과 검색어를 함께 보내 닮은 장소를 찾을 수 있습니다.

이 저장소에는 네이티브 iOS 클라이언트와 앱에 포함되는 관광 데이터·촬영 가이드가 있습니다. 웹 애플리케이션, 이미지 추천 서버, 장소 설명 서버는 별도로 구성합니다.

## 앱 화면

| 홈 | 촬영 구도 선택 |
| :---: | :---: |
| <img src="docs/home.png" width="270" alt="사진 검색 진입과 오늘의 제주 카드가 있는 홈 화면"> | <img src="docs/camera-guide.png" width="270" alt="두 가지 촬영 구도를 고르는 카메라 화면"> |
| 사진으로 찾기, 오늘의 제주, 내 주변 인기 장소 | 구도 예시를 고르고 카메라로 전환 |

홈 화면은 관광지와 배너 이미지가 로드된 상태입니다.

## 주요 기능

### 여행지 탐색과 사진 추천

- **오늘의 제주**는 관광 데이터의 방문 지표로 상위 12곳을 고른 뒤 5곳을 홈 카드에 표시합니다. 나머지 후보 중 좌표를 확인할 수 있는 장소를 현재 위치와 가까운 순으로 앞에 배치합니다.
- **텍스트 검색**은 장소명·주소·읍면동·카테고리를 앱에서 검색합니다. 입력한 단어의 일치 개수로 정렬하고, 동점이면 방문 지표가 높은 장소를 먼저 표시합니다.
- **사진 추천**은 보관함에서 고르거나 카메라로 찍은 사진과 선택적으로 입력한 검색어를 추천 서버로 전송합니다. 기본 요청 개수는 5개이고, 결과 카드에서는 대표 사진과 분류, 장소 설명 요약을 볼 수 있습니다.
- **비짓제주 연동**을 설정하면 홈의 인기 장소에 대표 이미지, 소개, 좌표를 보강합니다. 현재 위치와 장소 좌표가 모두 있으면 주변 카드에 거리를 표시합니다.

### 장소 상세와 저장

- 장소 상세에서 카테고리와 지역, 데이터가 있는 경우 방문 건수를 확인할 수 있습니다. 장소 설명 서버를 연결하면 장소 특징, 추천 방문 포인트, 사진 팁을 담은 한국어 설명을 불러옵니다.
- Apple 지도는 좌표가 있으면 해당 지점을 열고, 좌표가 없으면 장소 이름으로 검색합니다. 공유 버튼은 장소 이름이 포함된 웹 링크를 iOS 공유 시트로 전달합니다.
- 상세 화면에서 하트를 누르면 **저장** 탭에 추가됩니다. 즐겨찾기는 `UserDefaults`에 기기별로 저장하며 앱을 다시 실행해도 유지됩니다.

### 구도 카메라와 사진 보정

- **카메라** 탭에서 `제주 감성 구도`와 `두 번째 인생샷` 중 하나를 고릅니다. 반투명 PNG를 카메라 미리보기 위에 겹쳐 피사체의 위치를 맞추고 슬라이더로 가이드 투명도를 조절합니다. 가이드는 카메라 미리보기에서만 사용합니다.
- 후면 카메라를 사용하며 1×와 2×를 제공하고, 초광각 카메라를 지원하는 기기에는 0.5×도 표시합니다.
- 촬영 후 원본·화사하게·선명하게·따뜻하게·청량하게 중에서 고릅니다. Core Image로 보정한 사진을 사진 앱에 저장하거나 공유할 수 있고, 같은 구도로 다시 촬영할 수도 있습니다.

### 관광 인사이트

**통계** 탭에서 최근 14일 방문객 추이, 월간 방문객, 평균 체류, 소비 피크 시간, 주요 여행 목적과 지역을 확인할 수 있습니다. 화면은 앱 버전에 포함된 고정 집계를 표시합니다. 저장소의 `stats.json`에는 더 상세한 집계가 함께 들어 있습니다.

## 실행하기

### 준비 환경

- macOS와 Xcode 26 이상. iOS 26 SDK의 Liquid Glass API로 빌드합니다.
- iOS 17 이상을 실행하는 iPhone 또는 iPhone 시뮬레이터. iOS 17~25에서는 SwiftUI 소재 효과로 표시합니다.
- 실제 카메라 촬영을 확인하려면 카메라가 있는 iPhone이 필요합니다. 위치와 사진 저장 권한은 해당 기능을 사용할 때 허용합니다.

```bash
git clone https://github.com/yiseowon/jeju-ai-lab-ios.git
cd jeju-ai-lab-ios
open JejuFlow.xcodeproj
```

1. Xcode의 스킴 메뉴에서 `JejuFlow`를 선택합니다.
2. 홈·텍스트 검색·즐겨찾기·통계와 구도 선택을 보려면 설치된 iPhone 시뮬레이터를 선택합니다.
3. 실기기에서 촬영을 확인하려면 iPhone을 연결하고 타깃의 **Signing & Capabilities**에서 자신의 Team을 지정합니다. 필요하면 Bundle Identifier를 자신의 고유 값으로 바꿉니다.
4. **Product → Run** 또는 `⌘R`로 실행합니다.

시뮬레이터가 실행 대상에 보이지 않으면 Xcode의 **Settings → Components**에서 iOS 시뮬레이터 런타임을 설치합니다. [Apple 설치 안내](https://developer.apple.com/documentation/Xcode/downloading-and-installing-additional-xcode-components)

첫 실행 후 **검색**에서 `함덕`을 입력하고 결과를 눌러 장소 상세를 엽니다. 하트를 누른 뒤 **저장** 탭에서 해당 장소를 확인할 수 있습니다. 실기기에서는 **카메라 → 제주 감성 구도 → 촬영 → 사진 저장** 순서로 촬영 흐름을 확인합니다.

### 외부 데이터와 AI 설정

키나 서버가 필요한 기능을 사용하려면 예제 파일을 복사하고 연결할 항목을 채웁니다.

```bash
cp JejuFlow/Secrets.example.plist JejuFlow/Secrets.plist
```

| 키 | 연결 대상 | 사용하는 기능 |
| --- | --- | --- |
| `VisitJejuAPIKey` | 비짓제주 Open API 키 | 홈 인기 장소의 대표 사진·좌표·소개 보강 |
| `RecommendationServerURL` | 사진 추천 서비스의 기본 URL | 사진 추천과 홈 배너 이미지 |
| `LLMServerURL` | 장소 설명 서비스의 기본 URL | 상세 화면의 AI 장소 이야기 |

서버 URL에는 엔드포인트 앞까지 입력합니다. 예를 들어 `https://recommend.example.com`을 설정하면 사진 추천은 `https://recommend.example.com/recommend`로 전송됩니다. 실기기에서는 iPhone에서 접속할 수 있는 서버 주소를 사용합니다. `Secrets.plist`는 Git에서 제외되며 개발용 설정 파일입니다. 배포용 비밀 값은 서버에 보관합니다. 앱은 HTTP 데모 서버를 허용하도록 ATS를 설정해 두었으며, 운영 서버에는 HTTPS를 사용합니다.

#### 서버 연동 규격

| 기능 | 요청 | 응답 |
| --- | --- | --- |
| 사진 추천 | `POST /recommend`, multipart의 `image`·`top_k`·선택적 `text` | `results` 배열. 장소 이름 `spot_name`과 선택적 `category`, `address`, `image_urls`, `description` |
| 장소 설명 | `POST /v1/chat`, JSON의 `messages`·`max_new_tokens`·`temperature`·`top_p` | JSON의 `generated_text` |

사진 추천을 사용하면 선택한 사진이 설정된 서버로 전송됩니다. 텍스트 검색과 구도 카메라 보정은 기기에서 처리합니다.

## 데이터 흐름

```text
관광지 JSON → 홈 인기 장소와 텍스트 검색
비짓제주 → 홈 인기 장소의 사진·좌표·소개 보강
사진·검색어 → 이미지 추천 서버 → 추천 카드 → 장소 상세
장소 정보 → 설명 서버 → 장소 이야기
카메라 → Core Image 보정 → iOS 사진 앱 또는 공유 시트
```

## 프로젝트 구조

```text
JejuFlow.xcodeproj/         Xcode 프로젝트, JejuFlow 앱 타깃
JejuFlow/
├── JejuFlowApp.swift       앱 진입점과 전역 즐겨찾기 상태
├── RootView.swift          홈·검색·저장·통계, 장소 상세와 설명 요청
├── PlaceService.swift      관광 데이터, 검색, 비짓제주·추천 서비스 연결
├── Models.swift            관광지 모델과 예비 장소 데이터
├── AppState.swift          즐겨찾기 저장 및 복원
├── AppConfig.swift         앱 번들의 로컬 설정 읽기
├── LocationService.swift   위치 권한, 현재 위치명, 장소까지의 거리
├── CameraPicker.swift      추천 탭에서 사용하는 기본 카메라
├── PhotoGuideCamera.swift  구도 카메라, 보정, 저장과 공유
├── Theme.swift             SwiftUI 스타일과 iOS 버전별 유리 효과
└── Resources/              관광지·통계 JSON과 촬영 구도 이미지
docs/                       홈·카메라 앱 화면과 로고
```

| 영역 | 구성 |
| --- | --- |
| 앱과 UI | Swift, SwiftUI, iOS 26 Liquid Glass |
| 카메라와 사진 | AVFoundation, UIKit, PhotosUI, Core Image, Photos |
| 위치와 지도 | Core Location, MapKit |
| 데이터와 상태 | 번들 JSON, `URLSession`, `Codable`, `UserDefaults` |

## 데이터 출처

- 제주 관광 CSV를 가공한 번들 관광지·통계 데이터
- 장소 대표 사진·좌표·설명 보강에 사용하는 [비짓제주](https://www.visitjeju.net/) Open API

## 만든 사람

- [이서원](https://github.com/yiseowon)
- [hyeonseop7838](https://github.com/hyeonseop7838)
- [yangjoon03](https://github.com/yangjoon03)
- [Nubco](https://github.com/Nubco)
