# Herdr
Herdr 앱의 레이아웃·단축키·설정·mod를 바꿀 때 쓰는 스킬을 제공합니다.

Herdr가 안내하는 `Read ~/.config/herdr-app/AGENTS.md, then tell me what you can change in Herdr.`를 대신하고, `AGENTS.md`에 없는 작업 흐름을 더합니다.

## Skills
### `/herdr:herdr [바꾸고 싶은 것]`
- Herdr 홈의 `AGENTS.md`와 `AGENTS.local.md`를 읽습니다. 바꿀 것을 적지 않으면 무엇을 바꿀 수 있는지 알려 줍니다.
- Herdr가 업데이트됐으면 복제한 레이아웃·mod를 원본과 비교하고, `keys.json`에 빠진 새 기본 단축키를 제안합니다. 점검한 버전은 `AGENTS.local.md`에 남깁니다.

Herdr 화면을 고쳐 달라고 하면 이름을 부르지 않아도 스킬이 쓰입니다.

## Requirements
- Herdr 앱 (`herdr-app`가 PATH에 있어야 합니다)
