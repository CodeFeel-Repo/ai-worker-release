# CodeFeel AI Worker — Windows x64 로컬 AI 채팅방 & 워크플로우 자동화 도구

**CodeFeel AI Worker**는 API 키 없이 로컬 계정 로그인 기반으로 **Gemini(Antigravity)**와 **ChatGPT(Codex)**를 한 화면에서 동시에 연결해 대화하고, **n8n 스타일 시각적 노드 워크플로우**로 데이터 검증·업데이트 작업을 수행할 수 있는 **경량 Windows x64 JavaFX 데스크톱 앱**입니다.

> 최신 버전: **v1.0.59** · Java 런타임(JRE)을 포함하지 않은 경량 네이티브 Windows x64 EXE 런처로 배포되며, 실행 시 다른 PC에 설치된 Java 17+ 환경을 자동으로 탐색합니다.

---

## 주요 기능

- **멀티 AI 채팅방 (단톡방 & 1:1)**
  - `Gemini` · `ChatGPT` 동시 연결 및 **전체 단톡방 병렬/교대 자동 대화**
  - 호명한 AI 우선 응답(`챗지피티`, `제미나이` 등), `대화 종료` 선언 시 안전 종료
  - **상세 모델 ID 동적 선택** (Gemini `agy.exe models` 실시간 조회 · Codex `models_cache.json` 자동 감지 + 직접 입력) 및 **추론 강도(`Low` / `Medium` / `High` / `Extra High`)** 개별 설정
  - **이미지 / 문서 파일 업로드** (인라인 썸네일 미리보기) · **첨부 다운로드** · **대화 내역 `.md`/`.txt` 저장**
  - `Enter` 전송 / `Shift + Enter` 줄바꿈 / 자동 스크롤 / 응답 대기 회전 표시
- **n8n 스타일 데이터 업데이트 워크플로우**
  - 배포판 최초 실행 시 필수 구성(`기본 워크플로우`)으로 깔끔하게 시작하며, **`+ 워크플로우`** / **`복사`** / **`삭제`** 버튼으로 사용자 정의 워크플로우를 무제한 관리 (`workflows/*.json` 자동 저장·복원 및 선택 워크플로우 전체 삭제)
  - **드래그 이동 노드**, **상·하·좌·우 4방향 포트**, **드래그 & 클릭 연결선(방향성 화살표 표시)**, **곡선 드래그 이동**, **`Delete` 키 삭제**
  - 연결선 가운데 **`진행 O` / `진행 X`** 토글 버튼
  - **`AI-DB` 노드 타입 (전체 CRUD)**: AI가 실제 DB 스키마를 참고해 SQL을 작성하고, Java JDBC가 `INSERT`/`UPDATE`/`DELETE`(WHERE 필수·트랜잭션) 및 `SELECT`/`SHOW`/`DESC`(최대 100행 마크다운 표)를 비밀번호 노출 없이 직접 실행, 팝업 설정(`⚙`)에서도 AI/모델/추론 선택 지원
  - **로컬 공용 MCP 서버 (`127.0.0.1:3847/mcp`)**: 상단바 `재실행` 우측 **`MCP 서버`** 버튼(`MCP ● ON`), 7개 표준 도구(`db_list_tables`, `db_describe_table`, `db_query`, `db_execute`, `workflow_list`, `workflow_get`, `node_db_list_scopes`), Bearer 인증 토큰 선택, **`AI 연동 안내`** 매뉴얼(Codex TOML · Gemini CLI · Cursor · Antigravity · Claude Desktop) 내장
  - **노드별 독립 DB 연결 (`DB*`) & 보안 분리**: SQLite `mini_db_settings` 기반으로 공통 기본 DB 상속 없이 사용자 직접 설정만 사용, 도서관(`LIB`)의 `featureItems`(`DB_CONNECT`)도 `{{lib}}` / `{{lib:노드ID}}` 참조로 자동 연동
  - **실시간 자동 감지 & 캔버스 UX**: `workflows/*.json` 변경 자동 감지(`WatchService`), 노드 **`[⚡][⚙][▶]`** 아이콘 배치, 3행 배지 클릭 전용, `42px` 드래그 연결 스냅, 캔버스 확장(`2000×1400`) 및 **중지/재렌더 시 스크롤 위치 유지**, `DB_SAVE` 완료 후 **3초 자동 대기**, 마지막 실행 출력 **1건 SQLite 저장/덮어쓰기**(`workflow_last_output`)
  - **마크다운 뷰어(`MarkdownView`)**: 표(`| col |`), 코드블록, 제목, 목록, 인용을 순수 JavaFX로 렌더링하며 **마우스 드래그 선택 및 `Ctrl+C` 복사**, `원문 보기` 전환, `사람에게 확인·요청할 내용` 카드(`워크플로우 완료` · `마지막 실행 출력 보기` 공용) 지원
  - **`LIB` 도서관 (공유 참조) 노드**: 선 없이 어디서나 `{{lib}}` / `{{lib:노드ID}}`로 참조 가능, 클릭 시 방향성 없는 보라색 점선으로 참조 노드 동적 표시, 동일 기능 복수 추가·제목 지정 지원
  - **통일된 3행 노드 카드 & 안정된 포트 고정**: `[노드ID][AI][타입][⚙][▶]` / `title` / 세로 기능 목록 구조, `layoutChildren()` 기반 포트 좌표 고정, 우측 하단 `◢` 리사이즈 핸들, 휠 버튼 캔버스 이동
  - **노드 ID 배지 & 순번 자동 부여**: 각 노드 좌측 상단에 ID 배지(`n1`, `n2`…)를 표시하며, 신규 추가 노드는 `n1`, `n2`, `n3`… 순번 ID로 자동 생성
  - **노드별 부분 실행**: 노드 제목 우측 하단 **`▶` 플레이 버튼** 및 우측 `노드설정` 패널 **`▶ 여기서 실행`** 버튼으로 선택한 노드부터 후속 워크플로우만 실행 (이전 단계 캐시 출력 자동 전달)
  - **순환(루프) 노드 실행**: 후속 노드에서 이전 노드로 연결선을 되돌려 연결하면 DFS 자동 탐지로 검수/반려 재시도 및 순차 반복 실행 (`maxLoops` 안전 제한)
  - **자동 DB 저장 & 스키마 주입**: `DB 연결` 미니기능 활성화 시 실제 테이블 스키마(`SHOW COLUMNS`)를 AI에 자동 전달하며, **`AI 사용` 해제 + `DB 연결`** 노드는 이전 단계의 ```` ```sql ````(`INSERT`/`UPDATE`) 문을 트랜잭션으로 MariaDB에 직접 실행
  - **시작 노드(`START`) AI 실행**: 첫 번째 노드에서도 `AI 사용` 체크 시 선택한 AI·모델·추론 강도로 바로 실행
  - **마크다운 뷰어(`MarkdownView`)**: AI 채팅 말풍선 및 실행 결과 팝업에서 표(`| col |`), 코드블록, 제목, 목록, 인용을 순수 JavaFX로 깔끔하게 렌더링 (`원문 보기` 전환 지원)
  - **워크플로우 내보내기 / 가져오기**: 구조·연결선(`maxLoops`)·프롬프트·미니기능 설정을 단일 `.json`으로 백업/복원 (DB 비밀번호·실행 출력 제외)
  - **병렬 실행(Fan-out) 및 결과 병합(Fan-in)** DAG 엔진
  - 노드별 **`AI 사용`** 체크박스(사용 시 빨간 `AI` 배지), **`기능` 레이어 팝업(`DB 연결` / `프로젝트 폴더(DIR)` 다중 등록 / `개발툴(TOOL)` / `GitHub` 연동 설정)**, 각 배지 클릭 → **SQLite 설정 창 열기**
  - 워크플로우별 설정 데이터 일괄 삭제 및 안전한 복원 지원
  - **`사람 승인` 단계** 미리보기·수정 후 계속 진행
  - 우측 패널 **`노드설정` / `CLI` 탭** 분리: 워크플로우 컨텍스트 포함 AI CLI 대화(`stdin` 전송), 노드 추가·수정·연결 및 **`build_workflow` 전체 일괄 구성 `제안 적용`** 지원
- **독립 SQLite 저장 공간**
  - 배포판 DB 접속 정보와 노드 설정은 앱 폴더 내 `data/web-ai.db`(쓰기 불가 시 `%LOCALAPPDATA%\CodeFeel\ai-worker\web-ai.db`)에 초기화된 상태로 안전하게 분리 보관됩니다.
- **Windows 11/10 작업표시줄 고정 & 중복 방지**
  - 네이티브 Windows x64 EXE 런처(`AI Worker.exe`), 내장 **`windows-taskbar.dll` JNI**로 실행 프로세스(`javaw.exe`) 내부에 `SetCurrentProcessExplicitAppUserModelID` 선행 호출 및 창 `HWND` 속성 일치 처리
  - 상대경로 기반 바로가기(`AI Worker.lnk`), 시작 메뉴 등록, `AppUserModelID(CodeFeel.AIWorker)` 및 아이콘 일치로 중복 아이콘 방지
  - 배치 파일(`.bat`)이나 `javaw.exe` 직접 실행 바로가기 미사용
- **Java 실행 전 네이티브 자동 업데이트 (AI-Office 방식)**
  - `AI Worker.exe` 실행 시 JavaFX를 띄우기 전에 먼저 어두운 테마의 업데이트 창(`최신 업데이트 확인 중...`)으로 GitHub Releases 최신 `update-manifest.json` 자동 조회
  - 새 버전 감지 시 선택 팝업 없이 **즉시 실시간 `ProgressBar` 다운로드 + 받은 용량 / 전체 용량 (%) + SHA-256 무결성 검증 + 네이티브 도우미 교체** 후 새 버전으로 바로 진입
  - 오프라인/API 오류 또는 **`이번에는 건너뛰기`** 클릭 시 현재 버전으로 바로 실행
  - 업데이트 이후에도 **작업표시줄 고정, 바로가기, SQLite 설정, 워크플로우 JSON 그대로 유지**
  - 상단 바 **`재실행`** 버튼으로 원클릭 프로그램 재시작 지원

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

- **자동 확인**: 앱 실행 시 **`최신 업데이트 확인 중...` 창**이 표시되며 GitHub에서 최신 버전을 확인합니다.
- **안전 교체**: 새 버전 감지 시 선택 팝업 없이 바로 실시간 **`ProgressBar`** 창으로 다운로드하고 **SHA-256 체크섬**을 검증한 뒤 앱 파일만 안전하게 교체·재시작합니다.
- **데이터 유지**: 사용자 데이터(`data/web-ai.db`, `workflows/*.json`)와 **작업표시줄 고정 상태**는 그대로 유지됩니다.

---

## 배포 빌드 방법 (`Build-Release.ps1`)

```powershell
powershell -ExecutionPolicy Bypass -File .\Build-Release.ps1
```

실행 결과:
- `AI Worker.exe` (Java 런타임 미포함 Windows x64 네이티브 런처)
- `AI Worker.lnk` (상대경로 기반, `AppUserModelID=CodeFeel.AIWorker` 일치 바로가기)
- `AI-Worker.jar` (`windows-taskbar.dll` 내장) 및 `lib/`
- `app.ico`
- `update-manifest.json` (UTF-8 BOM 없음, SHA-256 포함)
- `AI-Worker-Release-<버전>-windows-x64.zip`

---

## 라이선스 및 SEO 키워드

- 본 프로젝트는 **CodeFeel**에서 배포하는 로컬 데스크톱 유틸리티입니다.
- **키워드**: CodeFeel AI Worker, Windows AI 채팅방, 멀티 AI 클라이언트, Gemini, ChatGPT, Antigravity, Codex, MCP 서버, Model Context Protocol, Streamable HTTP, JavaFX 데스크톱 앱, 로컬 AI 워크플로우, n8n 스타일 노드 에디터, AI-DB CRUD 자동 실행, 노드별 독립 DB 연결, 도서관 공유 참조 노드, 순환 루프 워크플로우, 워크플로우 파일 자동 감지, 워크플로우 내보내기 가져오기, 자동 DB INSERT 트랜잭션, 마크다운 표 렌더링, 드래그 복사, 워크플로우 부분 실행, 노드별 실행, GitHub 연동 워크플로우, API 키 없는 AI, 작업표시줄 고정 AppUserModelID, 자동 업데이트 ProgressBar, SHA-256 무결성 검증, SQLite, JRE 미포함 Windows EXE
