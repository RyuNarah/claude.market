# SonarQube
## MCP Servers
### sonarqube
SonarQube에 접근할 수 있습니다.  
공식 [SonarQube MCP Server](https://github.com/SonarSource/sonarqube-mcp-server)를 사용합니다.

> **Note**  
> SonarQube 서버 주소(`URL`)와 사용자 토큰(`TOKEN`)이 필요하며, 둘 중 하나라도 없으면 실행되지 않습니다.  
> SonarQube에서 `My Account > Security`로 이동해 **User Token**을 발급한 뒤, 서버 주소와 함께 아래 중 한 곳에 저장하세요.
>
> | 위치 | 적용 범위 |
> | --- | --- |
> | `<프로젝트>/.claude/sonarqube.env` | 해당 프로젝트 (우선 적용) |
> | `~/.claude/sonarqube.env` | 모든 프로젝트 |
>
> ``` text
> TOKEN=squ_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
> URL=http://sonarqube.example.com
> ```
>
> `sonarqube.env`를 만들거나 수정한 뒤에는 `/mcp`에서 sonarqube를 다시 연결하거나 Claude를 다시 시작하세요.  
> 프로젝트의 `sonarqube.env`는 개인 토큰이므로 Git에 커밋하지 않도록 `.gitignore`에 추가하세요.

## Requirements
Windows 환경에서만 사용할 수 있습니다.

**Java 21 이상**이 필요합니다. `JAVA_HOME` 또는 `PATH`의 `java.exe`를 사용합니다.

## How it works
처음 실행할 때 SonarQube MCP Server JAR(약 80MB)을 [SonarSource](https://binaries.sonarsource.com/?prefix=Distribution/sonarqube-mcp-server/)에서 받아 `~/.claude/plugins/data/` 아래에 저장합니다. SHA256으로 검증하며, 이후에는 저장된 파일을 사용합니다.

MCP Server 버전을 올리려면 [prepare.ps1](scripts/prepare.ps1)의 `$Version`과 `$Sha256`을 수정하세요. SHA256은 `<JAR URL>.sha256`에서 확인할 수 있습니다.

## Troubleshooting
`/mcp`에서 sonarqube가 실패로 표시되면 로그에서 `[sonarqube]`로 시작하는 메시지를 확인하세요.
- `Settings file not found`: 위 위치에 `sonarqube.env`가 없습니다.
- `No 'TOKEN=<value>' line` / `No 'URL=<value>' line`: `sonarqube.env`에 해당 값이 없습니다.
- `Java 21 or later is required`: Java를 설치하거나 `JAVA_HOME`을 새 버전으로 지정하세요.
- `Not authorized`: 토큰이 잘못되었거나 만료되었습니다.
- 연결 오류: `URL`이 올바른지 확인하세요.
