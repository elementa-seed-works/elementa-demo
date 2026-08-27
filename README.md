# Elementa — Quest 빌드 v1.0

Meta Quest에서 돌리는 **VR 빌드**다. 브라우저에서 도는 평면 데모는 이 저장소의 `main`
([웹 데모](https://elementa-seed-works.github.io/elementa-demo/))을 본다.

| 항목 | 값 |
|---|---|
| 대상 기기 | Quest 2 · Quest 3 · Quest 3S · Quest Pro |
| 배포 방식 | 사이드로드(스토어 미등록) |
| 파일 크기 | 890 MB |
| 소스 커밋 | `11a6f78d` |
| 엔진 | Unity 6000.5.4f1 · URP 17.5.0 · OpenXR |

## 설치

이 브랜치를 통째로 받은 뒤, 운영체제에 맞는 스크립트를 실행한다. 조각난 APK를 합치고
무결성을 확인한 다음 헤드셋에 설치까지 한다.

```
git clone -b deploy/quest-v1.0 --depth 1 https://github.com/elementa-seed-works/elementa-demo.git
cd elementa-demo
```

- **Windows**: `설치.bat` 을 더블클릭
- **macOS · Linux**: `bash 설치.sh`

미리 헤드셋에서 **개발자 모드**를 켜고(모바일 Meta Horizon 앱 → 기기 → 개발자 모드) USB로
연결한 뒤, 헤드셋 안에서 뜨는 **USB 디버깅 허용**을 수락해 둔다.

`adb`가 없으면 스크립트가 합치기까지만 하고 멈춘다. 그렇게 나온 `Elementa.apk` 를
[SideQuest](https://sidequestvr.com/)로 끌어다 놓아도 된다.

설치한 앱은 헤드셋 라이브러리 우상단 필터를 **알 수 없는 출처**로 바꿔야 보인다. 스토어를
거치지 않은 앱은 기본 목록에 뜨지 않는다.

### 왜 조각나 있나

GitHub은 파일 하나가 100 MB를 넘으면 받지 않고, 이 저장소는 Pages가 LFS 객체를 포인터
텍스트로 서빙하는 문제 때문에 LFS를 쓰지 않는다. 그래서 890 MB APK를 90 MB씩 열 조각
(`Build/Elementa.apk.part0`~`part9`)으로 나눠 두었다. 웹 데모가 400 MB WebGL 데이터를
다섯 조각으로 나눠 담는 것과 같은 방식이다.

조각 목록과 원본 해시는 `Build/Elementa.apk.manifest.json` 에 있다. 손으로 합치려면:

```
# Windows
copy /b Build\Elementa.apk.part0 + Build\Elementa.apk.part1 + ... Elementa.apk

# macOS · Linux
cat Build/Elementa.apk.part[0-9] > Elementa.apk
```

## 조작

실제 VR 컨트롤러를 쓴다. 웹 데모의 키보드 대체 조작은 여기 해당하지 않는다.

| 동작 | 조작 |
|---|---|
| 이동 | 왼손 스틱 |
| 시야 회전 | 오른손 스틱(스냅 회전) |
| 집기 · 돌리기 | 그립 버튼 |
| 누르기 | 손가락으로 직접 접촉 |

물의 방 판·밸브·도르래처럼 돌리는 물체는 **잡은 채로 손을 돌린다**. 소금 결정 같은 것은
집어서 옮긴다.

## 담긴 것

중앙홀 · 불의 방 · 빛의 방 · 물의 방 네 개다. 물의 방 급류 프로토타입은 들어 있지 않다.

빌드 구조는 확인했다 — 네이티브 ABI `arm64-v8a`, Quest 라이브러리 노출
(`com.oculus.intent.category.VR`), 지원 기기 `quest|quest2|cambria|eureka|quest3s`,
OpenXR 권한과 헤드트래킹 선언, 씬 4개(`level0`~`level3`), 유효한 서명.

## 알려진 제약

- **패키지 ID가 `com.DefaultCompany.VRTemplate`다** — 유니티 템플릿 기본값이 그대로 남았다.
  다음 빌드에서 고유 ID로 바꿀 예정이고, 그때 이 버전과 별개 앱으로 설치된다.
- 디버그 키로 서명돼 있다. 사이드로드에는 문제가 없지만 스토어 제출에는 쓸 수 없다.
- **실기 검증 전이다.** 위의 빌드 구조는 확인했으나 헤드셋에서 실제로 실행한 기록은 아직 없다.
- 890 MB로 크다. 받는 데도 설치하는 데도 시간이 걸리고 헤드셋 저장공간도 그만큼 쓴다.
