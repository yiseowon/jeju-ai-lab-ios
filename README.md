<p align="center">
  <img src="JejuFlow/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="120" alt="제주 AI Lab 앱 아이콘">
</p>

<h1 align="center">제주 AI Lab</h1>

<p align="center">
  사진 한 장으로 취향에 맞는 제주를 찾고, 현장에서 같은 구도의 인생샷을 촬영하는 iOS 여행 앱
</p>

> 이 저장소는 **제주 AI Lab의 네이티브 iOS 앱**입니다. 웹 애플리케이션은 별도 저장소에서 관리합니다.

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17.0%2B-111111?logo=apple" alt="iOS 17 이상">
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Swift 5">
  <img src="https://img.shields.io/badge/UI-SwiftUI-0D96F6?logo=swift&logoColor=white" alt="SwiftUI">
</p>

## 소개

제주 AI Lab은 사진의 분위기를 분석해 비슷한 제주 관광지를 추천하고, 관광 실데이터와 현재 위치를 바탕으로 여행지를 탐색할 수 있는 네이티브 iOS 앱입니다. 장소에 도착한 뒤에는 투명 구도 가이드를 카메라 위에 겹쳐 원하는 구도의 사진을 촬영하고 iOS 기본 이미지 처리로 바로 보정할 수 있습니다.

<p align="center">
  <img src="docs/home.png" width="300" alt="제주 AI Lab 홈 화면">
  &nbsp;&nbsp;
  <img src="docs/camera-guide.png" width="300" alt="촬영 구도 선택 화면">
</p>

## 주요 기능

- 사진·텍스트 기반 유사 관광지 검색
- 제주 관광 데이터 기반 인기 장소 및 현재 위치 주변 추천
- LLM이 생성하는 장소 특징·방문 포인트·촬영 팁
- Apple 지도 연동과 장소 공유
- 로그인 없이 사용하는 로컬 즐겨찾기
- 방문객·체류·소비 패턴 인사이트
- 두 가지 반투명 촬영 구도와 0.5×·1×·2× 카메라
- Core Image 기반 화사함·선명함·색온도 보정
- 사진 저장·공유·재촬영
- Liquid Glass 인터페이스와 좌우 탭 전환 애니메이션

## 기술 구성

| 영역 | 기술 |
| --- | --- |
| UI | SwiftUI, Liquid Glass |
| 카메라·사진 | AVFoundation, Core Image, Photos, PhotosUI |
| 위치·지도 | Core Location, MapKit |
| 데이터 | 제주 관광 CSV 가공 데이터, Visit Jeju API |
| AI | 이미지 유사도 추천 API, Qwen 기반 장소 설명 API |
| 로컬 상태 | UserDefaults, Codable |

## 시작하기

### 요구 사항

- macOS와 Xcode 26 이상
- iOS 17 이상을 실행하는 iPhone
- 카메라·위치·사진 저장 권한

### 설정

1. 저장소를 복제합니다.

   ```bash
   git clone https://github.com/yiseowon/jeju-ai-lab-ios.git
   cd jeju-ai-lab-ios
   ```

2. 로컬 설정 파일을 만듭니다.

   ```bash
   cp JejuFlow/Secrets.example.plist JejuFlow/Secrets.plist
   ```

3. `Secrets.plist`에 다음 값을 입력합니다.

   | 키 | 설명 |
   | --- | --- |
   | `VisitJejuAPIKey` | 비짓제주 Open API 키 |
   | `RecommendationServerURL` | 이미지 추천 서버 주소 |
   | `LLMServerURL` | 장소 설명 LLM 서버 주소 |

4. `JejuFlow.xcodeproj`를 열고 `Signing & Capabilities`에서 자신의 Team을 선택합니다.
5. 실행할 iPhone을 선택한 뒤 `Product > Run`을 실행합니다.

API 설정이 없어도 로컬 관광 데이터, 즐겨찾기, 통계, 지도와 구도 카메라는 사용할 수 있습니다. 이미지 추천과 LLM 장소 설명에는 별도 서버가 필요합니다.

## 프로젝트 구조

```text
JejuFlow/
├── AppConfig.swift          # 로컬 설정 로딩
├── AppState.swift           # 즐겨찾기 상태
├── Models.swift             # 관광지 모델
├── PlaceService.swift       # 검색·추천·관광 API
├── RootView.swift           # 홈·검색·저장·통계·상세 UI
├── PhotoGuideCamera.swift   # 구도 카메라와 사진 보정
├── LocationService.swift    # 현재 위치와 거리 계산
├── Theme.swift              # 색상과 Liquid Glass 스타일
└── Resources/               # 관광·통계 데이터와 구도 이미지
```

## 보안 및 운영 참고

- API 키와 서버 주소는 `Secrets.plist`에만 저장하며 Git에 커밋하지 않습니다.
- 데모 서버는 운영 상태에 따라 응답하지 않을 수 있습니다.
- 현재 HTTP 데모 서버를 허용하기 위해 ATS 예외가 적용되어 있습니다. 실제 배포 환경에서는 HTTPS 사용을 권장합니다.

## 만든 사람

- [이서원](https://github.com/yiseowon)
- [hyeonseop7838](https://github.com/hyeonseop7838)
- [yangjoon03](https://github.com/yangjoon03)
- [Nubco](https://github.com/Nubco)

## 데이터 출처

- [비짓제주](https://www.visitjeju.net/)
- 제주 관광 관련 공개 데이터
