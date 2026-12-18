# 🍳 자취생 레시피 북 & 식단 관리 웹앱
> **배포 링크:** https://cdhdh00.github.io/recipe_app/

---

## 1. 프로젝트 주제
- **선정 공공데이터 Open API:** 식품의약품안전처_조리식품의 레시피 DB
- **서비스 기획 의도:** 자취생과 1인 가구가 가진 재료, 선호하는 조리법, 영양성분에 맞춰 건강한 레시피를 탐색하고, 마음에 드는 요리를 즐겨찾기와 한줄 메모·별점으로 기록하며 관리할 수 있는 개인화 레시피 북 웹앱입니다.

---

## 2. 기능 및 구성

### 기본 기능 (회원 관리 - Firebase 연동)
- **회원가입:** 이메일(ID), 비밀번호(PW, 6자 이상), 이름 입력 및 유효성 검사
- **로그인 / 로그아웃:** Firebase Authentication 기반 인증 및 `authStateChanges()`를 통한 자동 화면 분기
- **회원 정보 저장:** 가입 시 입력한 이름을 Firebase Auth `displayName` 및 Cloud Firestore `users` 컬렉션에 저장해 상단 앱바와 마이페이지에 표시

<div align="center">

<table>
  <tr>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/2a8d4548-d34b-4fe0-b7d3-22ea3c87f8d2" width="360" alt="회원가입" /><br />
      <sub>회원가입</sub>
    </td>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/9f22472f-b962-44df-853c-7891fe0e21b4" width="380" alt="로그인" /><br />
      <sub>로그인</sub>
    </td>
  </tr>
</table>

</div>

### 자율 선택 기능
1. **레시피 탐색·필터링·정렬**
   - 식약처 레시피 DB에서 메뉴명, 재료, 조리법, 열량·영양성분(탄수화물·단백질·지방·나트륨), 건강 조리 팁, 단계별 조리 순서 및 이미지 조회
   - 메뉴명·재료 실시간 키워드 검색, 조리방법별(`전체`, `찌기`, `끓이기`, `볶기`, `굽기`, `튀기기`, `기타`) 필터링, 영양 기준별(`기본순`, `저칼로리순`, `고단백순`, `저나트륨순`) 정렬
<div align="center">

<table>
  <tr>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/16886ec3-1cca-4145-8159-ae9c76b17cbf" width="760" alt="레시피 탐색 및 필터 화면" /><br />
      <sub>레시피 탐색 및 필터·정렬</sub>
    </td>
  </tr>
</table>

</div>

2. **개인화 북마크 및 한줄 메모&별점**
   - 관심 레시피 즐겨찾기(북마크) 추가·삭제 및 마이페이지 실시간 조회
   - 레시피 상세 화면에서 직접 별점(1~5점)과 한줄 메모를 작성·수정하여 사용자 UID별 Firestore 문서에 저장

<div align="center">

<table>
  <tr>
    <td align="center">
      <img src="https://github.com/user-attachments/assets/d3817a26-208c-47db-a41d-4c05bcea552a" width="760" alt="레시피 상세 및 마이페이지 화면" /><br />
      <sub>마이페이지</sub>
    </td>
  </tr>
</table>

</div>

### 기술 스택 및 폴더 구조
- **Frontend:** Flutter Web
- **Backend / BaaS:** Firebase Authentication, Cloud Firestore
- **API:** 식품의약품안전처 조리식품의 레시피 DB (JSON)
- **Deploy:** GitHub Pages

```text
lib/
├── main.dart                     # 앱 진입점, 로그인/회원가입, 메인 탭, 레시피 탐색·필터
├── firebase_options.dart         # Firebase Web 설정
├── models/
│   └── recipe.dart               # 레시피 JSON 파싱 모델 (조리순서 정렬 및 이미지 URL 변환)
├── services/
│   ├── recipe_service.dart       # 식약처 Open API 호출 및 CORS 대응
│   └── firebase_service.dart     # Auth 회원가입/로그인 및 Firestore 북마크·메모 CRUD
└── screens/
    └── detail_mypage.dart        # 레시피 상세(영양성분·조리순서·별점/메모) 및 마이페이지
```

---

## 3. 트러블 슈팅
1. **Firebase 패키지 클래스명 충돌 오류**
   - **문제:** 최신 `firebase_core` 패키지에 내장된 `FirebaseService` 클래스와 직접 작성한 서비스 클래스 이름이 충돌하여 웹 컴파일이 실패했습니다.
   - **해결:** 사용자 정의 클래스 이름을 `AppFirebaseService`로 변경하고, Firestore 제네릭 타입(`Map<String, dynamic>`)을 `typedef JsonMap`으로 정리해 컴파일 오류를 해결했습니다.
2. **Flutter Web 요리 이미지 미출력 (Mixed Content & CORS 차단)**
   - **문제:** 식약처 API가 반환하는 요리 이미지 URL이 `http://`로 제공되고 이미지 서버에 CORS 헤더가 없어, Flutter Web(CanvasKit) 환경에서 모든 이미지가 로드 실패(아이콘 대체) 처리되었습니다.
   - **해결:** `Recipe` 모델 파싱 단계의 URL 변환 함수에서 이미지 주소를 HTTPS 및 CORS 지원 프록시(`wsrv.nl`) 경로로 치환해 목록과 상세 화면의 모든 요리 사진이 정상 출력되도록 수정했습니다.
3. **웹 환경 한글 `ChoiceChip` 글자 잘림 현상**
   - **문제:** Flutter Web에서 조리법 필터용 `ChoiceChip` 위젯이 한글 텍스트 폭을 좁게 계산해 버튼 글자가 잘려 표시되었습니다.
   - **해결:** `ChoiceChip`을 `InkWell`과 `Container` 기반의 커스텀 필터 버튼으로 교체해 모든 한글 라벨이 깔끔하게 표시되도록 개선했습니다.
4. **GitHub Pages 배포 경로 및 API CORS 대응**
   - **문제:** 웹 브라우저에서 공공데이터 API 직접 호출 시 CORS 차단 가능성이 있고, GitHub Pages 서브 경로 배포 시 기본 루트(`/`) 설정으로 빈 화면이 발생할 수 있습니다.
   - **해결:** API 호출 서비스에 CORS 프록시 폴백(fallback) 로직을 추가하고, `flutter build web --release --base-href "/레포지토리명/"` 옵션으로 빌드한 뒤 `docs` 폴더를 통해 정상 배포했습니다.

---

## 4. 회고
- **배운 점:** Flutter Web으로 공공데이터 API 비동기 파싱, Firebase 인증·Firestore 실시간 스트림 연동, GitHub Pages 배포까지 전체 웹앱 개발 사이클을 직접 완주할 수 있었습니다. 특히 웹 환경 특유의 CORS·Mixed Content 문제와 라이브러리 이름 충돌을 로그 분석을 통해 직접 디버깅하며 실전 문제 해결 감각을 익혔습니다.
- **개선하고 싶은 부분:** 현재는 초기 60개 레시피를 불러와 클라이언트에서 필터링하고 있는데, 향후 페이지네이션(무한 스크롤)을 적용해 전체 1,100여 건의 레시피를 탐색할 수 있게 확장하고, 오늘 먹은 레시피를 체크해 일일 칼로리·나트륨 섭취량을 집계하는 식단 캘린더 기능을 추가하고 싶습니다.
