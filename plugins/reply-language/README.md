# Reply-Language
사용자가 프롬프트를 보낼 때마다 응답 언어 지침을 넣어, Claude가 사용자가 입력한 언어로 답하도록 합니다.

`UserPromptSubmit` 훅으로 매 프롬프트마다 지침을 넣으므로, 영어 도구 결과나 문서를 많이 읽은 긴 세션에서도 응답 언어가 바뀌지 않습니다.

## Additional Contexts
### [Reply-Language](hooks/contexts/reply-language.md)
사용자가 입력한 언어로 응답하게 합니다. 도구 결과나 문서의 언어는 따르지 않습니다. 코드나 로그만 붙여 넣은 경우에는 이전 메시지의 언어를 유지하고, 코드·명령어·경로·식별자는 원래 언어 그대로 둡니다.

## Requirements
- bash (Windows에서는 Git Bash가 PATH에 있어야 합니다)
