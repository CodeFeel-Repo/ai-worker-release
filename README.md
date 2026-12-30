# CodeFeel AI Worker — Windows x64 로컬 AI 채팅방 & 워크플로우 자동화 도구

**CodeFeel AI Worker**는 API 키 없이 로컬 계정 로그인 기반으로 **Gemini(Antigravity)**와 **ChatGPT(Codex)**를 한 화면에서 동시에 연결해 대화하고, **n8n 스타일 시각적 노드 워크플로우**로 데이터 검증·업데이트 작업을 수행할 수 있는 **경량 Windows x64 JavaFX 데스크톱 앱**입니다.

> Java 런타임(JRE)을 포함하지 않은 경량 EXE 런처로 배포되며, 실행 시 PC에 설치된 Java 17+ 환경을 자동으로 탐색합니다.

---

## 주요 기능

- **멀티 AI 채팅방 (단톡방 & 1:1)**
  - `Gemini` · `ChatGPT` 동시 연결 및 **전체 단톡방 병렬/교대 자동 대화**
  - 호명한 AI 우선 응답(`챗지피티`, `제미나이` 등), `대화 종료` 선언 시 안전 종료
  - **상세 모델 ID 선택** (Codex `models_cache.json` 자동 감지 + 직접 입력) 및 **추론 강도(`Low` / `Medium` / `High` / `Extra High`)** 개별 설정
  - **이미지 / 문서 파일 업로드** (인라인 썸네일 미리보기) · **첨부 다운로드** · **대화 내역 `.md`/`.txt` 저장**
  - `Enter` 전송 / `Shift + Enter` 줄바꿈 / 자동 스크롤 / 응답 대기 회전 표시
- **n8n 스타일 데이터 업데이트 워크플로우**
  - `로또 번호`, `AI 에이전트 스킬`, `세계사 타임라인` 3개 독립 워크플로우 (`workflows/*.json`)
  - **드래그 이동 노드**, **상·하·좌·우 4방향 포트**, **드래그 & 클릭 연결선**, **곡선 드래그 이동**, **`Delete` 키 삭제**
  - 연결선 가운데 **`진행 O` / `진행 X`** 토글 버튼
  - **병렬 실행(Fan-out) 및 결과 병합(Fan-in)** DAG 엔진
  - 노드별 **`AI 사용`** 체크박스(사용 시 빨간 `AI` 배지), **`기능` 레이어 팝업(`DB 연결`)**, **`DB` 배지 클릭 → SQLite 설정 창 열기**
  - **`사람 승인` 단계** 미리보기·수정 후 계속 진행
- **독립 SQLite 저장 공간**
  - DB 접속 정보는 웹 프로젝트와 완전히 분리된 `%LOCALAPPDATA%\CodeFeel\web-ai\web-ai.db`에 안전하게 보관됩니다.
- **작업표시줄 고정 & 안전 자동 업데이트**
  - 네이티브 Windows x64 EXE 런처(`AI Worker.exe`)와 `AppUserModelID(CodeFeel.AIWorker)` 일치 바로가기(`AI Worker.lnk`) 제공
  - GitHub Releases `update-manifest.json` 기반 **SHA-256 무결성 검증 자동 업데이트**
  - 업데이트 이후에도 **작업표시줄 고정, 바로가기, SQLite 설정, 워크플로우 JSON 유지**

---

## 시스템 요구 사항

- **OS**: Windows 10 / 11 (x64)
- **Java**: Java 17 이상 (Eclipse Adoptium Temurin 17+ 권장 — 미설치 시 안내 창 표시, [Adoptium 다운로드](https://adoptium.net/))
- **선택 CLI 도구**:
  - Gemini 사용 시: Antigravity CLI (`agy.exe`)
  - ChatGPT 사용 시: Codex CLI (`codex`)

---

## 설치 및 실행 방법

1. [Releases (최신 버전)](https://github.com/CodeFeel-Repo/ai-worker-release/releases/latest)에서 **`AI-Worker-Release-<버전>-windows-x64.zip`** 다운로드
2. 원하는 폴더에 압축 해제 (예: `C:\Apps\AI-Worker\`)
3. **`AI Worker.exe`** (또는 **`AI Worker.lnk`**) 실행
4. 필요 시 작업표시줄 아이콘을 우클릭해 **작업표시줄에 고정**

> 배치 파일(`.bat`)이나 `javaw.exe` 직접 실행 없이 네이티브 **`AI Worker.exe`**로 바로 실행됩니다.

---

## 자동 업데이트 안내

- 상단 바 **`업데이트 확인`** 버튼을 누르면 최신 `update-manifest.json`을 확인합니다.
- 새 버전이 있으면 ZIP을 다운로드하고 **SHA-256 체크섬**을 검증한 뒤 앱 파일만 안전하게 교체 후 재시작합니다.
- 사용자 데이터(`%LOCALAPPDATA%\CodeFeel\web-ai\web-ai.db`, `workflows/*.json`) 및 **작업표시줄 고정 상태**는 그대로 유지됩니다.

---

## 배포 빌드 방법 (`Build-Release.ps1`)

```powershell
powershell -ExecutionPolicy Bypass -File .\Build-Release.ps1
```

실행 결과:
- `AI Worker.exe` (Java 런타임 미포함 Windows x64 런처)
- `AI Worker.lnk` (AppUserModelID 일치 바로가기)
- `AI-Worker.jar` 및 `lib/`
- `update-manifest.json` (SHA-256 포함)
- `AI-Worker-Release-<버전>-windows-x64.zip`

---

## 라이선스 및 안내

- 본 프로젝트는 **CodeFeel**에서 배포하는 로컬 데스크톱 유틸리티입니다.
- **키워드**: CodeFeel AI Worker, Windows AI 채팅방, Gemini, ChatGPT, Antigravity, Codex, JavaFX, 로컬 AI 워크플로우, n8n 스타일, API 키 없는 AI 클라이언트, 자동 업데이트
