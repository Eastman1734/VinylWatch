# VinylWatch — 손목 위의 턴테이블

[Русский](README.md) · [English](README.en.md) · **한국어**

**둥근 시계는 이미 레코드판입니다. 바늘과 손만 더하면 됩니다.**

VinylWatch는 Wear OS 시계(Galaxy Watch Ultra)를 작은 턴테이블로 바꿔 줍니다. 레코드는 음악에 맞춰 돌고, 톤암은 트랙의 현재 위치를 보여 주며, 진짜 턴테이블처럼 손가락으로 디스크를 스크래치할 수 있습니다.

<p>
  <img src="docs/screenshots/screen5.png" width="220" alt="라벨에 커버 아트가 있는 레코드">
  <img src="docs/screenshots/screen6.png" width="220" alt="스크래치: 손가락으로 돌린 디스크">
</p>

## 형태가 디자인을 만든다

"음악 플레이어를 그려 보자"로 시작한 프로젝트가 아닙니다. 둥근 유리 화면이 먼저 있었고, 나머지는 거기서 자연스럽게 따라 나왔습니다.

- **화면 = 레코드.** 디스크가 시계 화면 전체를 채우고, 커버 아트는 중앙의 둥근 라벨 위에 놓입니다.
- **베젤 = 레코드의 가장자리.** 원은 회전을 부르는 형태입니다. 그래서 제스처는 새로 만든 것이 아니라 바이닐에서 빌려 온 것입니다.
- **톤암 = 진행 막대.** 직선 슬라이더 대신, 트랙이 재생될수록 중심을 향해 움직이는 암이 있습니다.
- **그림은 거짓말을 하지 않는다.** 디스크의 각도는 재생 위치에서 계산합니다(오디오 1.8초당 한 바퀴). 그래서 눈에 보이는 것과 귀에 들리는 것이 항상 일치합니다.

## DJ처럼 연주하기

- **라벨** — 재생/일시정지.
- **레코드 위에 손가락** — 레코드가 멈춥니다. 앞뒤로 돌려 보세요. 스크래치이고, 역재생도 실제로 거꾸로 재생됩니다.
- **톤암** — 암의 아무 곳이나 잡고 옮기면 탐색(되감기/빨리감기)이 됩니다. 바늘을 옮기는 동안은 소리가 꺼지고, 손을 떼면 바늘이 내려앉으며 새 위치에서 재생됩니다.
- **왼쪽 가장자리** — 호를 따라 위아래로 움직이면 볼륨이 바뀝니다.
- **탐색** — 목록과 레코드는 하나의 축 위에 있습니다. 오른쪽으로 스와이프하거나 Back을 누르면 플레이리스트로, 왼쪽으로 스와이프하면 다시 디스크로 돌아옵니다. 음악은 끊기지 않습니다.

## 설치

필요한 것: `PATH`에 등록된 `adb`(Android platform-tools), PowerShell, 그리고 시계의 "Wi-Fi 디버깅"(설정 → 시계 정보 → 소프트웨어 → 버전을 7번 탭 → 개발자 옵션).

빌드할 필요는 없습니다. 작성자가 서명한 완성된 APK가 [Releases](https://github.com/Eastman1734/VinylWatch/releases/latest) 페이지에 있습니다. 스크립트가 최신 릴리스를 직접 내려받고, 시계와 페어링하고, 앱을 설치하고, 권한을 부여하고, 음악을 복사합니다.

```powershell
# 처음: 페어링 + 설치 + 음악 복사
.\install.ps1 -Pair 192.168.1.50:37123 -Code 123456 -Watch 192.168.1.50:41234 -Music D:\Music

# 이후 — 앱만 업데이트
.\install.ps1 -Watch 192.168.1.50:41234
```

지원 형식: mp3, m4a, ogg, flac, wav, opus. 새 트랙이 목록에 보이지 않으면 목록 하단의 "새로고침"을 누르세요.

공식 빌드는 Releases에만 게시됩니다. 이전에 시계에 디버그 빌드를 설치했다면 먼저 삭제하세요: `adb uninstall app.vinylwatch` (삭제 전에 `files/covers`의 커버는 `adb pull`로 백업해 두세요).

## 커버 아트

앱은 다음 순서로 커버를 찾습니다. 파일 태그 → 파일 옆의 `cover.jpg` / `folder.jpg` / `<트랙 이름>.jpg` → MediaStore 썸네일 → 자동 생성되는 색상 라벨. Galaxy Wearable이 내장 이미지를 옮기지 못했다면 `<트랙 이름>.jpg`(256×256)를 `/sdcard/Android/data/app.vinylwatch/files/covers/`에 넣어 주세요.

"커버 받아오기" 버튼(Wi-Fi 전용)은 없는 커버를 MusicBrainz와 Cover Art Archive에서 찾습니다. 찾지 못하면 14일 이후에야 다시 시도합니다.

## 내부 구조

- `Library` — MediaStore와 앱 전용 폴더의 트랙. `Covers` — 추출, 캐시, 원형 마스크.
- `audio/PcmDecoder` — MediaExtractor + MediaCodec → 메모리 상의 스테레오 PCM16.
- `audio/ScratchEngine` — 소수 단위 읽기 속도를 가진 AudioTrack. 1은 재생, 0은 정지, 0 미만은 역재생입니다. 모터 가속과 제동은 지수 함수로 부드럽게 처리해 실제 턴테이블처럼 느껴집니다.
- `ui/Geo` — 디스크와 톤암의 기하(트랙 진행률 ↔ 암 각도).
- `ui/PlayerScreen` — 그리기와 제스처.
- `PlaybackService` — 포그라운드 서비스 + `MediaSession`. 일시정지 5분 후 모든 자원을 해제합니다.

### 배터리 아끼기

- 출력 모드 두 가지: 일반 재생에는 DEEP(~46ms 블록, 초당 약 21회 깨어남), 디스크에 손가락이 닿아 있는 동안과 그 후 4초에는 FAST(~6ms 블록).
- 일시정지 상태에서는 0.5초간 무음이 이어지면 스레드가 잠들어 깨어남이 0회입니다.
- UI: 터치 중에만 60fps, 재생 중 ~30fps, 일시정지 중 ~7Hz. 상시 표시(ambient) 모드에서는 얇은 회색 윤곽선을 1분에 한 번 이동시킵니다.

<details>
<summary>전력 소모 측정 방법</summary>

1. 기준: 삼성 기본 플레이어로 같은 파일을 30분간, 화면을 끈 채 재생한 뒤 VinylWatch로 같은 측정을 합니다.
2. `adb shell dumpsys batterystats --reset` → 재생 → `adb shell dumpsys batterystats app.vinylwatch`. 깨어남 횟수는 Perfetto(`sched`, `power`)로 확인합니다.
3. 화면이 꺼진 상태에서 소리가 끊기지 않는지 확인합니다(DEEP 버퍼 ~140ms). CPU가 잠들어 끊긴다면 재생 중 `PARTIAL_WAKE_LOCK`을 추가하세요.

</details>

## 스크린샷

<p>
  <img src="docs/screenshots/screen1.jpg" width="160">
  <img src="docs/screenshots/screen2.jpg" width="160">
  <img src="docs/screenshots/screen3.jpg" width="160">
  <img src="docs/screenshots/screen4.jpg" width="160">
</p>

## 라이선스

[PolyForm Noncommercial 1.0.0](LICENSE): 비상업적 용도는 무료입니다. 상업적 사용은 GitHub를 통해 작성자에게 문의하세요.
