---
title: "[급여 계산기 개발기 #5] 초안 PR에선 CI 안 돌게 해 놨더니, Ready 누르자마자 CI가 둘 다 취소된 이야기"
description: "GitHub Actions를 초안(Draft) PR에서는 건너뛰고 Ready for review 때 한 번만 돌게 만들었다. 그런데 push 직후 바로 ready를 누르면 실행 두 개가 겹쳐 둘 다 취소됐다. 원인과 지금 쓰는 순서를 정리했다."
date: 2026-12-01 09:23:29 +0900
categories: [급여 계산기 개발기]
tags: [github-actions, ci, pull-request, concurrency]
image:
  path: /assets/img/posts/salary-calc/ci-ready-race.png
  alt: push 직후 ready를 누르면 실행 두 개가 겹쳐 취소되고, push 실행이 끝난 뒤 ready를 누르면 정상으로 도는 흐름
---

급여 계산기 프로젝트 CI에는 일이 꽤 많다. 계산 테스트, 웹 빌드랑 단위 테스트, PostgreSQL 17로 DB 테스트(pgTAP), Supabase 로컬 환경 띄워 보기, 웹 화면 테스트(Playwright), 안드로이드 빌드랑 단위 테스트, 비밀값 검사(gitleaks). 한 번 돌면 작업이 6개다.

이걸 커밋할 때마다 돌리면 시간도 아깝고 무료 사용량도 금방 녹는다. 그래서 규칙을 이렇게 정했다.

- 작업하는 동안은 PR을 **초안(Draft)**으로 둔다 → CI 안 돎
- 다 끝나고 합치기 직전에 **Ready for review**로 바꾼다 → 그때 한 번에 전부 돎

## 설정은 이렇게 했다

{% raw %}
```yaml
on:
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]
    paths-ignore:
      - "docs/**"
      - "**/*.md"
  workflow_dispatch:

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:
  node:
    if: github.event_name == 'workflow_dispatch' || github.event.pull_request.draft == false
```
{% endraw %}

포인트는 세 개다.

1. `ready_for_review`를 트리거에 넣는다. 초안에서 Ready로 바꾸는 순간 실행된다.
2. 각 job에 `draft == false` 조건을 건다. 초안일 때 push하면 실행은 생기지만 job은 다 **skipped**로 끝난다.
3. 문서(`docs/**`, `*.md`)만 바뀐 커밋은 아예 안 돈다.

`concurrency`는 같은 브랜치에서 실행이 여러 개 쌓이면 예전 걸 취소하라는 설정이다. 커밋 연달아 올렸을 때 옛날 실행이 쓸데없이 도는 걸 막으려고 넣었다.

## 근데 Ready 눌렀는데 아무것도 안 돎

![push 직후 ready를 누르면 생긴 일](/assets/img/posts/salary-calc/ci-ready-race.png)

11월 21일에 실제로 겪었다. 마지막 커밋 push하고 **바로** `gh pr ready`를 쳤다. CI 6개 기다리고 있었는데 Actions 화면 가 보니까 **둘 다 취소**돼 있었다.

순서를 보면 이렇다.

1. `git push` → `synchronize` 이벤트로 실행 A가 생김(초안이라 job은 건너뛸 예정)
2. 몇 초 뒤 `gh pr ready` → `ready_for_review` 이벤트로 실행 B가 생김(진짜 CI)
3. 둘이 **같은 concurrency 그룹**이라 서로 겹침 → 결과적으로 둘 다 취소

`cancel-in-progress` 넣은 게 여기서 발목을 잡았다. 평소엔 고마운 설정인데, "건너뛸 실행"이랑 "진짜 실행"이 동시에 들어오는 이 순간에만 문제가 된다.

## 지금 쓰는 순서

1. 마지막 커밋 `git push`
2. `gh run list`로 방금 push로 생긴 실행이 **끝났는지(skipped)** 확인
3. 그다음에 `gh pr ready`
4. 그래도 취소됐으면 새로 돌리지 말고 `gh run rerun <ready 실행 번호>`로 **그 실행을 다시** 돌린다

4번이 은근 중요하다. 새로 `workflow_dispatch`로 돌리면 같은 커밋을 두 번 돌리는 셈이라 시간만 버린다.

## 하나 더: 같은 커밋 두 번 돌리지 않기

전날(11월 20일)에도 비슷한 일이 있었다. 이 프로젝트는 AI 에이전트들한테 역할 나눠서 일을 시키고 있는데, 단계 마지막에 "혹시 모르니까" 수동 실행(`gh workflow run`)을 한 번 돌리고 끝나자마자 ready까지 눌러서 **같은 커밋을 CI 두 번** 돌렸다. 보자마자 그러지 말라고 했다 ㅋㅋ

그래서 규칙을 하나 더 붙였다.

- 중간 확인용 수동 실행은 **단계당 최대 한 번, 뒤에 남은 작업이 있을 때만**
- 단계 마지막 작업이 끝나면 수동 실행 금지 → 바로 ready 한 번으로 끝

## 정리

- 초안 PR에서 CI 건너뛰기: `ready_for_review` 트리거 + job마다 `draft == false` 조건
- `concurrency` + `cancel-in-progress` 쓰면 **push 직후 바로 ready 금지**. push 실행이 끝난 거 보고 누르기
- 취소되면 `gh run rerun`으로 그 실행만 다시

혼자 하는 프로젝트라도 CI 한 번 도는 데 시간이 꽤 걸리니까, 이런 거 하나하나 아끼는 게 쌓이면 크다.
