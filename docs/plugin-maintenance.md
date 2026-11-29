# 플러그인 추가·업데이트 가이드

이 저장소에서 플러그인을 추가하거나 고칠 때 해야 할 일을 정리한다. 저장소 구조와 각 플러그인 설명은 [structure.md](structure.md)를 본다.

## 꼭 알아야 할 규칙

1. **메타데이터는 `plugins/<name>/.claude-plugin/plugin.json`에만 둔다.** `marketplace.json` 항목에는 `name`, `source`, `category`만 적는다. 버전·설명을 marketplace 항목에 다시 적지 않는다.
2. **`version`을 올리지 않으면 사용자는 업데이트를 받지 못한다.** plugin.json에 `version`이 고정돼 있으면, Claude Code는 그 문자열이 바뀔 때만 새 버전으로 판단한다. 커밋을 아무리 해도 버전이 같으면 사용자는 캐시된 이전 버전을 계속 쓴다.
3. **플러그인을 추가하거나 갱신하면 README 두 개를 반드시 함께 갱신한다.**
   - `plugins/<name>/README.md`: 플러그인 설명. 구성 요소나 사용법이 바뀌면 반영한다.
   - 루트 `README.md`: 이 마켓플레이스의 **카탈로그**. 플러그인 목록, 카테고리, 한 줄 설명이 항상 `marketplace.json`·plugin.json과 일치해야 한다.
4. **구성 요소는 플러그인 루트의 기본 위치에 둔다.** `commands/`, `skills/<name>/SKILL.md`, `agents/`, `hooks/hooks.json`, `.mcp.json`. `.claude-plugin/` 안에는 `plugin.json`만 둔다.
5. **플러그인 디렉터리 밖의 파일은 참조할 수 없다.** 설치하면 플러그인 디렉터리만 `~/.claude/plugins/cache/...`로 복사된다. 공통 스크립트도 플러그인마다 복사해 두어야 한다.

## 새 플러그인 추가

### 체크리스트

- [ ] `plugins/<name>/` 생성 + 구성 요소 작성
- [ ] `plugins/<name>/.claude-plugin/plugin.json` 작성
- [ ] `.claude-plugin/marketplace.json`에 항목 추가
- [ ] `plugins/<name>/README.md` 작성
- [ ] **루트 `README.md` 카탈로그에 추가**
- [ ] 검증 (`claude plugin validate .`, `claude plugin validate plugins/<name>`)
- [ ] 커밋 `feat: <name> Plugin 추가`

### 1. 디렉터리와 구성 요소

```
plugins/<name>/
├── .claude-plugin/
│   └── plugin.json
├── README.md
└── (필요한 구성 요소)
```

- `<name>`은 kebab-case로 짓는다. `claude-`, `anthropic-`으로 시작하는 이름은 쓸 수 없다.
- 디렉터리 이름, marketplace 항목의 `name`, plugin.json의 `name`을 모두 같게 한다. 명령·스킬은 이 이름 아래에 들어간다(`/<name>:...`).

| 넣을 것 | 위치 | 참고할 기존 플러그인 |
|---|---|---|
| 세션 시작 시 지침 주입 | `hooks/hooks.json` + `hooks/inject_context.sh` + `hooks/contexts/*.md` | no-nul (가장 단순함) |
| 이벤트 훅 스크립트 | `hooks/hooks.json` + `hooks/scripts/` | notify-done |
| MCP 서버 | `.mcp.json` | dev-csharp(원격 http), dev-common(npx) |
| 슬래시 명령 | `commands/<group>/<name>.md` → `/<plugin>:<group>:<name>` | smart-git |
| 스킬 | `skills/<skill>/SKILL.md` (+ `references/`) → `/<plugin>:<skill>` | test-creator |

작성할 때 지킬 것:

- 컨텍스트 주입 훅은 다른 플러그인의 `inject_context.sh`를 **그대로 복사**한다. 지침은 `contexts/`에 `.md`로만 추가한다.
- 훅·MCP의 경로는 반드시 `${CLAUDE_PLUGIN_ROOT}`로 쓴다. 새로 쓰는 훅 명령에서는 공백이 있는 경로에 대비해 따옴표로 감싼다.
  ```json
  "command": "bash \"${CLAUDE_PLUGIN_ROOT}/hooks/inject_context.sh\" \"${CLAUDE_PLUGIN_ROOT}/hooks/contexts\""
  ```
- `hooks.json`은 최상위를 `"hooks"`로 감싼다. 감싸지 않으면 로드에 실패한다.
- `.mcp.json`의 원격 `type`은 `http`, `sse`, `ws` 중 하나다. 다른 값을 쓰면 서버가 오류 없이 버려진다.
- 명령 파일에는 `description`이 있는 frontmatter를 넣는다.
- `${CLAUDE_PLUGIN_ROOT}`는 버전이 바뀔 때마다 경로가 달라진다. 계속 남겨야 하는 상태는 `${CLAUDE_PLUGIN_DATA}`에 저장한다.
- 플랫폼에 의존하는 경우(PowerShell, bash 등)는 README의 Requirements에 적는다.

### 2. `plugins/<name>/.claude-plugin/plugin.json`

```json
{
  "name": "<name>",
  "description": "<영문 한 문장>",
  "version": "1.0.0",
  "author": {
    "name": "Gukhyeon Ryu",
    "email": "rgh4806@gmail.com",
    "url": "https://github.com/rgh4806"
  },
  "homepage": "https://github.com/RuyNarah/claude.market/blob/main/plugins/<name>/README.md",
  "repository": "https://github.com/RuyNarah/claude.market/blob/main/plugins/<name>"
}
```

`description`은 설치 전 목록에도 그대로 표시된다.

### 3. `.claude-plugin/marketplace.json`에 항목 추가

```json
{
  "name": "<name>",
  "source": "./plugins/<name>",
  "category": "development | productivity"
}
```

- `source`는 반드시 `./`로 시작한다.
- 배열 안의 순서는 카테고리끼리 묶는다(development 먼저, productivity 뒤). 루트 README 카탈로그의 순서와 맞춘다.
- `version`, `description` 등은 적지 않는다(이중 관리 방지).

### 4. 플러그인 README (`plugins/<name>/README.md`)

기존 형식을 따른다. 제목 → 한 줄 설명 → `## MCP Servers` / `## Additional Contexts` / `## Commands` / `## Skills` / `## Requirements` 중 해당하는 것. 명령·스킬은 실제 이름(`/<plugin>:...`)으로 적는다.

### 5. 루트 README 카탈로그 (`README.md`)

`## Plugins` 아래, marketplace 항목의 `category`와 같은 섹션(Development / Productivity)에 추가한다.

```markdown
[**Name**](plugins/<name>/README.md)  
한국어 한 줄 설명.
```

한 줄 설명은 plugin.json `description`의 한국어 버전이다. 새 카테고리를 쓰면 섹션도 새로 만든다.

## 기존 플러그인 업데이트

### 체크리스트

- [ ] 플러그인 파일 수정
- [ ] `plugins/<name>/.claude-plugin/plugin.json`의 `version` 올리기
- [ ] 여러 플러그인에 복사된 파일을 고쳤다면 복사본을 모두 같게 맞추기(각 플러그인의 버전도 올린다)
  - `inject_context.sh`: atlassian, dev-csharp, no-nul, smart-git, reply-language(`hookEventName`만 `UserPromptSubmit`)
  - `notify.ps1`, `assets/icon.png`: notify-await, notify-done
- [ ] **`plugins/<name>/README.md` 갱신**: 구성 요소, 명령·스킬 이름, 요구 사항이 바뀐 내용 반영
- [ ] **루트 `README.md` 카탈로그 갱신**: 설명·카테고리·이름이 바뀌었으면 반영하고, 그렇지 않더라도 카탈로그가 현재 상태와 일치하는지 확인
- [ ] 검증
- [ ] 커밋 (`feat: <변경 내용>`)

### 버전 규칙 (SemVer, 기존 이력 기준)

| 변경 | 올리는 자리 | 이 저장소의 예 |
|---|---|---|
| 버그 수정, 작은 개선 | patch `x.y.Z` | 토스트 아이콘 추가: notify-* 1.0.0 → 1.0.1 |
| 기능 추가·변경, 외부 연동 변경 | minor `x.Y.0` | Atlassian MCP v1/sse → v2: 1.0.0 → 1.1.0 |
| 기존 동작이 깨지는 변경, 플러그인 이름·구조 변경 | major `X.0.0` | — |

README만 고친 경우처럼 사용자 동작에 영향이 없으면 버전을 올리지 않아도 된다. 다만 버전을 올리지 않으면 이미 설치한 사용자의 캐시에는 반영되지 않는다.

### 플러그인 이름을 바꾸거나 없앨 때

- 이름 변경: 디렉터리, marketplace 항목, plugin.json, 플러그인 README, 루트 README 카탈로그의 링크와 명령 접두사를 모두 바꾼다. 이미 설치한 사용자에게는 다른 플러그인으로 보인다.
- 삭제: marketplace 항목, 디렉터리, **루트 README 카탈로그 항목**을 지운다.
- 카테고리 변경: marketplace 항목의 `category`와 루트 README 카탈로그의 섹션을 함께 옮긴다.

## 검증

저장소 루트에서 실행한다.

```bash
claude plugin validate .                    # 마켓플레이스 + 모든 플러그인의 훅·구성 요소
claude plugin validate plugins/<name>       # 플러그인 하나 (매니페스트, MCP, 명령, 스킬)
```

- 결과가 `Validation passed` 또는 `passed with warnings`면 통과다. 현재 남아 있는 경고는 [structure.md의 알려진 문제](structure.md#알려진-문제)에 정리돼 있다. **새 경고가 늘지 않게** 한다.
- 플러그인 단위 검증은 `.mcp.json`의 잘못된 서버 타입처럼 로더가 조용히 버리는 문제도 잡는다. 바꾼 플러그인은 꼭 돌린다.
- 출력 끝의 "Plugin directory checks"(README 길이, LICENSE, icon)는 공식 디렉터리에 제출할 때만 따지는 항목이다. 이 마켓플레이스에는 해당하지 않는다.

### 로컬에서 동작 확인

push하기 전에 로컬 경로로 마켓플레이스를 추가해 확인한다. 로컬 경로 마켓플레이스는 파일을 복사하지 않고 그 자리에서 로드하므로, 수정하고 `/reload-plugins`만 하면 바로 반영된다.

```bash
claude plugin marketplace add ./          # 저장소 루트 (세션 안에서는 /plugin marketplace add ./)
claude plugin list --available --json     # 설치 전 목록: 이름·설명 확인
claude plugin install <name>@RuyNarah-market
claude plugin details <name>              # 구성 요소가 인식됐는지 확인
```

평소 쓰는 설정을 건드리지 않으려면 `CLAUDE_CONFIG_DIR`를 임시 디렉터리로 지정한 뒤 위 명령을 실행한다. 플러그인 하나만 이번 세션에서 잠깐 써 보려면 `claude --plugin-dir ./plugins/<name>`을 쓴다.

확인할 것:

- 훅: 새 세션을 시작했을 때 컨텍스트가 주입되는지, 알림이 뜨는지
- MCP: `/mcp`에 서버가 보이고 연결되는지(인증이 필요하면 인증까지)
- 명령·스킬: `/<plugin>:`를 입력했을 때 자동완성에 나오는지

### 배포 후 사용자 반영

push는 저장소 소유자가 직접 한다. 사용자는 다음 중 하나로 새 버전을 받는다.

- `/plugin marketplace update RuyNarah-market` 후 `/reload-plugins`
- `claude plugin update <name>`
- 자동 업데이트: 공식이 아닌 마켓플레이스는 기본으로 꺼져 있다

## 참고 문서

- 매니페스트: https://code.claude.com/docs/en/plugins/manifest-reference.md
- 마켓플레이스: https://code.claude.com/docs/en/plugins/marketplace-reference.md
- 버전 계산·업데이트: https://code.claude.com/docs/en/plugins/loading.md
- 구성 요소: https://code.claude.com/docs/en/plugins/components.md
- CLI: https://code.claude.com/docs/en/plugins/cli-reference.md
