# 저장소 구조

이 저장소는 Claude Code 플러그인 마켓플레이스(`RuyNarah-market`)다. 사용자는 `/plugin` → `Marketplaces` → `Add Marketplace`에서 이 저장소를 추가한 뒤 개별 플러그인을 설치한다.

플러그인을 추가하거나 업데이트하는 절차는 [plugin-maintenance.md](plugin-maintenance.md)를 본다.

## 전체 레이아웃

```
claude.market/
├── .claude-plugin/
│   └── marketplace.json        # 마켓플레이스 매니페스트: 플러그인 이름·위치·카테고리만
├── .claude/
│   └── settings.json           # 이 저장소에서 작업할 때의 Claude 권한 (git push 금지)
├── README.md                   # 사람이 보는 카탈로그: 설치 방법 + 카테고리별 플러그인 목록
├── docs/                       # 저장소 관리 문서
└── plugins/
    └── <plugin-name>/          # 플러그인 하나 = 디렉터리 하나
        ├── .claude-plugin/
        │   └── plugin.json     # 플러그인 매니페스트: 이름·버전·설명 등 메타데이터
        ├── README.md           # 플러그인 설명
        ├── .mcp.json           # MCP 서버 (선택)
        ├── commands/           # 슬래시 명령 (선택)
        ├── skills/             # 스킬 (선택)
        └── hooks/              # 훅 (선택)
            ├── hooks.json
            ├── inject_context.sh
            ├── contexts/*.md
            ├── scripts/
            └── assets/
```

## 메타데이터를 어디에 두는가

| 파일 | 역할 | 들어가는 내용 |
|---|---|---|
| `plugins/<name>/.claude-plugin/plugin.json` | 플러그인 매니페스트. **메타데이터의 기준** | `name`, `version`, `description`, `author`, `homepage`, `repository` |
| `.claude-plugin/marketplace.json` | 마켓플레이스 매니페스트. 어떤 플러그인이 어디 있는지 | 최상위 `name`, `owner`, `plugins[]`. 각 항목은 `name`, `source`, `category`만 |
| `README.md` (루트) | 사람이 보는 카탈로그 | 설치 방법, 카테고리별 플러그인 링크와 한국어 한 줄 설명 |
| `plugins/<name>/README.md` | 사람이 보는 플러그인 설명 | 구성 요소(MCP, 컨텍스트, 명령, 스킬)와 요구 사항 |

메타데이터는 plugin.json에만 둔다.

- 플러그인이 자기 메타데이터를 스스로 가지므로 다른 마켓플레이스에 올리거나 `--plugin-dir`로 바로 로드해도 그대로 쓰인다.
- marketplace 항목에 `description`이 없어도 설치 전 목록(`/plugin`, `claude plugin list --available`)에는 plugin.json의 `description`이 표시된다. 설치 버전도 plugin.json의 `version`으로 잡힌다(둘 다 직접 확인함).
- marketplace 항목에 `version`을 적으면 plugin.json과 이중 관리가 된다. 둘 다 적으면 plugin.json이 이기고 validate가 경고한다. 그래서 적지 않는다.

marketplace.json의 규칙:

- `source`는 항상 `./plugins/<name>`이다.
- `category`는 `development` 또는 `productivity` 둘 중 하나를 쓴다. 루트 `README.md`의 섹션(Development / Productivity)과 일치해야 한다.
- 항목 `name`, 디렉터리 이름, plugin.json의 `name`은 같아야 한다. 설치는 항목 이름으로 하고, 명령·스킬은 plugin.json의 이름 아래에 들어간다.

## 플러그인 목록

| 플러그인 | 카테고리 | 버전 | 구성 요소 | 하는 일 |
|---|---|---|---|---|
| dev-common | development | 1.0.0 | MCP(`context7`, stdio/npx) | 라이브러리 버전별 문서 조회 |
| dev-csharp | development | 1.0.0 | MCP(`microsoft-learn`, http), SessionStart 컨텍스트 | MS Learn 조회, `.sln`에서 프로젝트 경로를 찾게 하는 지침 |
| test-creator | development | 1.0.0 | 스킬 2개(`unit-test-creator`, `integration-test-creator`) | 단위/통합 테스트 작성 |
| sonarqube | development | 1.0.0 | MCP(`sonarqube`, stdio/cmd → Java JAR) | SonarQube 이슈·품질 게이트 조회. Windows 전용, Java 21+ 필요 |
| notify-await | productivity | 1.0.1 | Notification 훅(`permission_prompt`), PowerShell | 응답 대기 시 Windows 토스트 |
| notify-done | productivity | 1.0.1 | Stop 훅, PowerShell | 응답 완료 시 Windows 토스트 |
| smart-git | productivity | 1.0.0 | SessionStart 컨텍스트 3개, 명령 `git/review` | 브랜치 범위·해시 표기 지침, 브랜치 리뷰 |
| atlassian | productivity | 1.1.0 | MCP(`atlassian`), SessionStart 컨텍스트, 명령 `jira/comment` | Jira 이슈 키 추출, 작업 내용을 Jira 댓글로 |
| no-nul | productivity | 1.0.0 | SessionStart 컨텍스트 | Git Bash에서 `> nul` 대신 `/dev/null` 사용 |
| reply-language | productivity | 1.0.0 | UserPromptSubmit 컨텍스트 | 프롬프트마다 사용자가 입력한 언어로 답하게 함 |
| herdr | productivity | 1.0.0 | 스킬 1개(`herdr`) | Herdr 앱 수정: AGENTS.md 읽기, 업데이트 후 복제본·단축키 점검 |

## 구성 요소 패턴

### 1. 컨텍스트 주입 훅 (SessionStart)

이 저장소에서 가장 많이 쓰는 패턴이다(dev-csharp, smart-git, atlassian, no-nul, reply-language).

```json
{
  "hooks": {
    "SessionStart": [
      { "hooks": [ { "type": "command",
        "command": "${CLAUDE_PLUGIN_ROOT}/hooks/inject_context.sh ${CLAUDE_PLUGIN_ROOT}/hooks/contexts <plugin-name>" } ] }
    ]
  }
}
```

- `inject_context.sh`는 첫 번째 인자로 받은 디렉터리의 `*.md`를 파일명 순서로 이어 붙이고, JSON 이스케이프를 한 뒤 `hookSpecificOutput.additionalContext`로 출력한다. 두 번째 인자(플러그인 이름)는 쓰이지 않는다.
- 지침을 추가하려면 `hooks/contexts/`에 `.md` 파일만 넣으면 된다. 스크립트는 고칠 필요가 없다.
- 5개 플러그인의 `inject_context.sh`는 **모두 같은 파일이다**(같은 git blob). 플러그인은 따로따로 캐시에 복사되므로 플러그인끼리 파일을 공유할 수 없다. 그래서 각 플러그인에 복사해 둔다.
- bash가 필요하다. Windows에서는 Git Bash가 PATH에 있어야 한다.

reply-language는 같은 스크립트를 `UserPromptSubmit` 이벤트에 건다. 출력의 `hookEventName`은 이벤트 이름과 같아야 하므로, 이 플러그인의 `inject_context.sh`만 그 한 줄(`"UserPromptSubmit"`)이 다르다. 프롬프트마다 주입되므로 지침은 짧게 유지한다.

### 2. 알림 훅 (PowerShell)

notify-await, notify-done이 이 패턴을 쓴다. `powershell -NoProfile -ExecutionPolicy Bypass -File ${CLAUDE_PLUGIN_ROOT}/hooks/scripts/notify.ps1`가 stdin의 훅 JSON에서 `message`를 읽어 토스트를 띄운다. 아이콘은 `hooks/assets/icon.png`다. 두 플러그인의 `notify.ps1`도 같은 파일이다.

### 3. MCP 서버

플러그인 루트의 `.mcp.json`에 `mcpServers`를 정의한다. 원격 서버는 `type`(`http`/`sse`/`ws`) + `url`, 로컬 서버는 `command` + `args`로 쓴다. 설치된 MCP 도구 이름은 `mcp__plugin_<plugin>_<server>__<tool>` 형태가 된다. 알 수 없는 `type`을 쓰면 로더가 오류 없이 그 서버를 버린다.

sonarqube는 실행 스크립트로 서버를 띄운다. `.mcp.json`이 `cmd /d /c ${CLAUDE_PLUGIN_ROOT}\scripts\start.cmd`를 실행하면, `start.cmd`는 `prepare.ps1`에게서 Java 경로, JAR 경로, 설정값을 `KEY=VALUE`로 받아 `java -jar`로 서버를 시작한다.

- stdout은 MCP 통신 채널이다. 그래서 스크립트의 메시지는 모두 stderr로 보낸다.
- 처음 실행할 때 내려받은 JAR은 `${CLAUDE_PLUGIN_DATA}`에 둔다. 이 경로는 플러그인을 업데이트해도 유지된다.
- `.cmd`는 CRLF여야 cmd.exe가 제대로 읽는다. 그래서 플러그인 안의 `.gitattributes`에 `*.cmd text eol=crlf`를 둔다.
- `prepare.ps1`은 Windows PowerShell 5.1에서 돌아가야 하므로 ASCII로만 작성한다.

### 4. 명령

`commands/<group>/<name>.md`처럼 하위 폴더를 쓴다. 하위 폴더는 이름에 한 단계로 붙고, 플러그인 이름이 앞에 붙는다.

- `plugins/smart-git/commands/git/review.md` → `/smart-git:git:review`
- `plugins/atlassian/commands/jira/comment.md` → `/atlassian:jira:comment`

### 5. 스킬

`skills/<skill-name>/SKILL.md`에 frontmatter(`name`, `description`)를 둔다. 상세 지침은 `references/`로 나누어 둔다(progressive disclosure). 호출 이름은 `/<plugin>:<skill-name>`이다(예: `/test-creator:unit-test-creator`).

## 커밋 관례

| 작업 | 커밋 메시지 예 |
|---|---|
| 플러그인 추가 | `feat: <name> Plugin 추가` |
| 플러그인 기능 변경 | `feat: Atlassian MCP 버전 업데이트`, `feat: Toast 알림에 Icon 추가` |
| 버전 반영 | `feat: 1.2.3` (저장소 전체 릴리스 번호. 태그나 파일로는 남기지 않는다) |
| 구조 정리 | `refactor: ...` |
| 문서 | `doc: ...` |
| 설정/기타 | `chore: ...` |

push는 저장소 소유자가 직접 한다. `.claude/settings.json`에서 Claude의 `git push`를 막아 두었다.

## 알려진 문제

`claude plugin validate` 결과와 파일을 직접 확인해 찾은 것들이다. 아직 고치지 않았다.

| 문제 | 영향 | 권장 조치 |
|---|---|---|
| `atlassian/.mcp.json`의 `"type": "https"` | **로더가 atlassian MCP 서버를 오류 없이 버린다.** `claude plugin validate plugins/atlassian` 실패 | `"type": "http"`로 고치고 patch 버전을 올린다 |
| hooks.json에서 `${CLAUDE_PLUGIN_ROOT}`를 따옴표로 감싸지 않음(경고 7건) | 설치 경로에 공백이 있으면 명령이 깨짐 | `"\"${CLAUDE_PLUGIN_ROOT}/hooks/...\""`처럼 감싼다 |
| `inject_context.sh`의 git 모드가 100644(실행 권한 없음) | macOS/Linux에서 직접 실행하면 Permission denied가 날 수 있음 | `git update-index --chmod=+x`를 하거나, 명령을 `bash "<path>"` 형태로 바꾼다 |
| 명령 파일(`git/review.md`, `jira/comment.md`)에 frontmatter가 없음 | 명령 목록에 설명이 표시되지 않음(validate 경고) | `description`이 있는 frontmatter를 추가 |
| marketplace `description` 없음 | 검증 경고 | 최상위에 `description`을 추가 |
| 루트 `README.md`(카탈로그)에 test-creator가 빠짐 | 카탈로그 누락 | Development 섹션에 추가 |
| `plugins/test-creator/README.md` 제목이 `# Smart-Git` | 복사 실수 | `# Test-Creator`로 수정 |
| README의 명령·스킬 이름에 플러그인 접두사가 없음(`/jira:comment`, `/git:review`, `/unit-test-creator`) | 실제 이름과 다름 | `/atlassian:jira:comment`처럼 실제 이름으로 고친다 |
| plugin.json의 `homepage`/`repository` URL과 README 설치 경로는 `RuyNarah/claude.market`인데, git remote는 `Rukebox/claude.market` | 리다이렉트가 끊기면 링크가 깨짐 | 현재 저장소 경로로 맞출지 확인 |
