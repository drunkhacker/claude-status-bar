# ClaudeStatusBar

macOS 메뉴바에서 [Claude 서비스 상태](https://status.claude.com)를 실시간으로 확인하는 앱.

![ClaudeStatusBar Screenshot](docs/screenshot.png)

## 기능

- 메뉴바에 Claude 로고 아이콘으로 상태 표시
  - <img src="docs/icon-operational.svg" width="16" height="16" valign="middle"> **주황색** — 모든 시스템 정상
  - <img src="docs/icon-degraded.svg" width="16" height="16" valign="middle"> **빨간색** — 장애 또는 성능 저하 발생
  - <img src="docs/icon-error.svg" width="16" height="16" valign="middle"> **회색** — 상태 확인 불가 (네트워크 오류 등)
- 60초마다 자동 갱신, Last checked 실시간 카운트
- 클릭 시 드롭다운에서 서비스별 상태 확인
  - claude.ai, Claude API, Claude Code, Console, Gov
- "Refresh Now"로 즉시 갱신 (스피너 표시)
- "Open Status Page"로 브라우저에서 상세 확인

## 설치 방법

### 요구사항

- macOS 14 (Sonoma) 이상
- Apple Silicon 또는 Intel Mac

### 설치

1. [Releases](../../releases/latest) 페이지에서 `ClaudeStatusBar.zip` 다운로드
2. 압축 해제 후 `ClaudeStatusBar.app`을 `/Applications` 폴더로 이동
3. **첫 실행 시**: Finder에서 앱을 **우클릭 → 열기 → 열기** 클릭

> **왜 우클릭이 필요한가요?**
> Apple 공식 서명(유료)이 없는 앱은 macOS Gatekeeper가 차단합니다.
> 우클릭→열기로 한 번만 허용하면 이후부터는 정상 실행됩니다.
>
> 또는 터미널에서 아래 명령어로 해제할 수도 있습니다:
> ```bash
> xattr -cr /Applications/ClaudeStatusBar.app
> ```

### 로그인 시 자동 실행 설정

앱 메뉴 → **Launch at Login** 토글로 설정 가능합니다.

## 직접 빌드

```bash
git clone https://github.com/drunkhacker/claude-status-bar.git
cd claude-status-bar
bash package-app.sh
open ClaudeStatusBar.app
```

Xcode 없이 Swift 툴체인만 있으면 빌드 가능합니다.

## 기술 스택

- Swift + SwiftUI + MenuBarExtra (macOS 14+)
- 외부 의존성 없음
- 데이터 소스: `status.claude.com` API
