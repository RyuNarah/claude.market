---
name: herdr
description: >-
  Herdr 앱(터미널과 코딩 에이전트용 데스크톱 앱)의 레이아웃·단축키·설정·mod를 바꾼다. 시작할 때 Herdr 홈의
  AGENTS.md와 AGENTS.local.md를 읽고, Herdr가 업데이트됐으면 복제한 레이아웃·mod와 keys.json을 점검한다.
  사용자가 "Herdr 바꿔줘", "Herdr 레이아웃/단축키/패널/mod/테마", "herdr-app", "~/.config/herdr-app"를
  말하거나 Herdr 화면을 고치려 하면, 이 스킬을 이름으로 부르지 않았어도 쓴다.
argument-hint: "[바꾸고 싶은 것]"
---

# Herdr

Herdr를 고치는 방법(파일 구조, 레이아웃, `keys.json`, mod, 검증, 복제 규칙, 되돌리기, `AGENTS.local.md`)은 모두
Herdr 홈의 `AGENTS.md`에 있다. Herdr가 시작할 때마다 설치된 버전에 맞게 다시 쓰므로 그 문서가 기준이다. 이
스킬은 그 내용을 반복하지 않고, `AGENTS.md`가 시키지 않는 작업 흐름만 더한다.

Herdr 홈: 환경 변수 `HERDR_APP_HOME`이 있으면 그 폴더, 없으면 `~/.config/herdr-app`.

## 1. 읽기

1. `AGENTS.md`를 끝까지 읽는다. 길어서 한 번에 안 읽히면 나눠 읽되 건너뛰지 않는다.
2. `AGENTS.local.md`가 있으면 읽는다.
3. `herdr-app --version`을 `AGENTS.local.md`의 `Herdr version:` 줄과 비교한다. 그 줄이 없으면 `layouts/*.json`의
   `cloned_from.version`과 비교한다. 다르면 2절의 업데이트 점검을 먼저 할지 사람에게 묻는다.

요청이 없으면(`$ARGUMENTS`가 비어 있으면), `AGENTS.md`와 지금 설정(`AGENTS.local.md`, `layouts/`, `mods/`)을
바탕으로 이 사람이 Herdr에서 무엇을 바꿀 수 있는지 설명하고 멈춘다.

## 2. Herdr 업데이트 뒤 점검

1절에서 버전이 바뀐 것을 발견했고 사람이 동의했을 때 한다.

1. **복제한 레이아웃:** `cloned_from`이 있는 `layouts/*.json`마다 원본 `layouts/<cloned_from.name>.json`과
   비교한다. `AGENTS.local.md`에 적힌, 이 사람이 바꾼 점을 뺀 나머지 차이가 업데이트로 원본에 생긴 변화다.
   가져올 만한 것을 요약해 묻고, 동의한 것만 반영한 뒤 `cloned_from.version`을 현재 버전으로 바꾼다.
2. **복제한 mod:** `AGENTS.local.md`에 원본이 적힌 mod도 같은 방법으로 원본 `mods/<원본>/`과 비교한다.
3. **`keys.json`:** 새 `AGENTS.md`가 기본 단축키로 소개하는 키 중 `keys.json`에 없는 것을 찾아 제안한다.
   그 키를 이미 다른 동작에 쓰고 있으면 바꾸기 전에 묻는다.
4. 반영한 것을 검증하고, `AGENTS.local.md` 맨 위의 `Herdr version: <herdr-app --version 값>` 줄을 현재 버전으로
   쓴다(없으면 만든다). 1절이 다음에 비교하는 값이다.

## 3. 끝낼 때 보고

- 바꾼 파일
- 무엇으로 검증했고 결과가 어땠는지(`AGENTS.md`의 검증 절차 기준). 못 한 검증은 못 했다고 적는다.
