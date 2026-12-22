# Git Rules

## Commit Message 상세히 작성하기

- PR 검토에는 구두 설명이 없고, PR 내용에 모든 내용을 적을 수도 없다. 작업 내용은 Commit Message로 설명한다.
- 각 Commit에 적절한 설명이 있으면 Commit이 많아도 전체 내용을 이해할 수 있다.

## Commit 잘 나누기

- [commit-conventions.md](commit-conventions.md)에 따라 Type과 Subject로 표현할 수 있는 범위로 Commit을 나눈다. 한 Commit이 너무 많은 작업을 담으면 Message를 잘 써도 이해하기 어렵다.
- 작업할 때부터 나뉘어야 할 작업이 섞이지 않게 한다.

## 이미 Push한 Commit은 수정 금지

- Amend나 Interactive Rebase는 이전 Commit을 버리고 새 Commit을 만든다. 다른 팀원이 이미 Pull 받았다면 불필요한 Conflict와 혼란이 생긴다.
- 개인만 작업하는 Branch라도 이미 PR에 포함된 범위를 수정하면 Commit 목록이 바뀌어 검토자가 혼란을 겪는다.
- Push가 필요한 경우가 아니면 Push하지 않고, Push 전에 충분히 검토하고 Commit을 정리한 뒤 Push한다.
- 기존 Commit 수정이 꼭 필요하면, 수정 후 이를 알아야 하는 사람들에게 충분히 알린다.

## Push 전 Commit 정리하기

- 작업 중에는 흐름에 따라 편하게 Commit하고, 작업이 끝나면 수정·순서 변경·합치기·나누기로 정리한 뒤 Push한다. 뒤섞인 Commit 목록은 검토자가 이해하기 어렵다.

## 처음 Push 전 Base 최신화하기

- Branch를 처음 Push하기 전 항상 Base Branch의 최신 Commit으로 Rebase 해야 한다. 오래된 Base 위의 Branch는 검토자와 자동 리뷰가 최근 변경이 빠진 코드를 보고 검토하게 된다.
- Rebase했으면 빌드와 Test를 다시 실행한다. 이전 결과는 옛 Base 기준이다.
- 이미 Push한 Branch는 Rebase하지 않는다(이미 Push한 Commit은 수정 금지). Conflict가 있거나 Base의 변경이 필요하면 [pull-request-rules.md](pull-request-rules.md)의 Merge 절에 따라 Base를 병합한다.

## 항상 병합 Commit 만들기

- Squash와 Fast Forward 병합은 쓰지 않는다. 의미별로 나눈 Commit을 Squash로 합칠 필요가 없고, Fast Forward는 Base Branch의 Commit 목록을 어지럽힌다.
