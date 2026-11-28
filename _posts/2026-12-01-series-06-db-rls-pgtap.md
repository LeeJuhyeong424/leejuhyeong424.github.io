---
title: "[급여 계산기 개발기 #6] DB는 권한표부터 — RLS를 pgTAP로 칸마다 확인하기"
description: "1단계 DB 작업 정리. SPEC의 권한(RLS) 표를 칸마다 pgTAP 테스트로 옮기고, Supabase 흉내 스크립트로 PC PostgreSQL에서 사용자를 바꿔 가며 확인했다. PC는 PG18, 운영은 PG17이라 생긴 정렬 문제와 마이그레이션 규칙까지."
date: 2026-12-01 20:37:14 +0900
categories: [급여 계산기 개발기]
tags: [postgresql, supabase, rls, pgtap, 테스트, 마이그레이션]
image:
  path: /assets/img/posts/salary-calc/db-rls-pgtap.png
  alt: 권한표의 칸마다 pgTAP 테스트로 사용자를 바꿔 가며 확인하는 그림
---

[#5](/posts/github-actions-draft-pr-ready-race/)에서 CI 뼈대를 만들었다. 이제 진짜 첫 작업, **1단계 DB**다.

Supabase를 쓰면 웹이랑 앱이 DB에 **직접** 붙는다. 중간에 내 서버가 없다. 그러면 "이 사람이 이 행을 봐도 되나?"를 DB가 직접 판단해야 한다. 그게 **RLS**(Row Level Security, 행 단위 보안)다.

RLS 하나 잘못 걸면 남의 근무 기록이 보인다. 급여 앱에서 이건 끝이다. 그래서 1단계는 **권한표부터** 시작했다.

## 권한표

SPEC에 이런 표를 먼저 박아 뒀다(줄임).

| 데이터 | 본인 | 관리자 | 로그인 안 한 사람 |
|---|---|---|---|
| 근무·근태·월 입력 | 읽기·쓰기 | **불가** | 불가 |
| 계정·로그인 연결·동의 | 읽기(쓰기는 서버 함수) | 읽기, 차단·해제 | 불가 |
| 기준값·공휴일·공지·정책 문서 | 읽기 | 쓰기 | 공지·정책 문서 읽기 |
| 결제·광고 제거 기간 | 내 것 읽기 | 읽기, 수동 지급·회수 | 불가 |

제일 신경 쓴 줄은 첫 줄이다. **관리자도 남의 근태를 못 본다.** 관리자 규칙을 "조건부로" 거는 게 아니라, 근태 테이블에는 관리자 규칙 자체를 **아예 안 만들었다.** 관리자 화면을 만들 때 실수로 근태를 끌어오는 코드를 짜도 DB가 0행을 준다.

## 표 한 칸 = 테스트 한 건

![권한표와 pgTAP](/assets/img/posts/salary-calc/db-rls-pgtap.png)

이 표를 **pgTAP**(PostgreSQL 안에서 돌리는 테스트 도구)로 옮겼다. 칸마다 한 건 이상. 사용자를 바꿔 가면서 "몇 행 보이나"를 센다.

```sql
-- 본인: 내 것만
select tests.as_user('00000000-0000-0000-0000-00000000000a');
select is((select count(*)::int from app.day_entries), 4,
  'day_entries 본인: 내 것만(지운 행 포함 — 동기화 받기)');

-- 남: A의 근태 안 보임
select tests.as_user('00000000-0000-0000-0000-00000000000b');
select is((select count(*)::int from app.day_entries where workplace_id = :'wa'), 0,
  'day_entries 남: A 근태 안 보임');

-- 관리자: 근태 테이블 0행
select tests.as_user('00000000-0000-0000-0000-00000000000c');
select is((select count(*)::int from app.day_entries), 0, 'day_entries 관리자: 0행');
```

테스트 이름에 "본인", "남", "관리자"를 붙여 두니까 실패했을 때 표의 어느 칸이 깨졌는지 바로 보인다.

## Supabase 없이 PC에서 돌리기: _shim.sql

문제는 내 PC에 Supabase가 없다는 거다. Docker도 안 깔았다. 그냥 PC에 깔린 **PostgreSQL 18**에 테스트용 DB를 하나 만들었다.

근데 RLS 정책은 Supabase에만 있는 것들을 쓴다. `auth.uid()`, `anon`·`authenticated` 역할 같은 것. 그래서 **흉내 스크립트**(`_shim.sql`)를 하나 짰다.

- 역할 `anon`, `authenticated`, `service_role` 만들기
- `auth` 스키마랑 `auth.users`, `auth.uid()` 같은 함수 흉내
- 사용자 바꾸는 도우미 `tests.as_user()`, `tests.as_anon()`

사용자 바꾸는 건 Supabase가 실제로 하는 방식이랑 똑같이 했다. 트랜잭션 안에서 JWT 내용을 설정에 넣고 역할을 바꾼다(줄임).

```sql
create or replace function tests.as_user(p_id uuid, p_claims jsonb default '{}'::jsonb)
returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims',
    (jsonb_build_object('sub', p_id::text, 'role', 'authenticated', 'aud', 'authenticated') || p_claims)::text, true);
  execute 'set local role authenticated';
end
$$;
```

이 파일은 **테스트 DB 전용**이다. 운영엔 절대 안 들어간다. 파일 첫 줄에도 그렇게 적어 놨다.

## PC는 18, 운영은 17

여기서 함정이 하나 있다. 운영 Supabase는 **PostgreSQL 17**이다. PC는 18. 그래서 규칙을 정했다.

- 18에만 있는 문법·기능은 안 쓴다.
- CI는 `postgres:17` 이미지로 똑같은 테스트를 돌린다. 둘 다 통과해야 합친다.

그리고 실제로 걸렸다. 1단계 동기화 함수 테스트에서 **PC에선 통과, CI(PG17)에선 실패.** 원인은 **글자 정렬 순서**였다. 결과를 정렬해서 비교하는 테스트였는데, PC(윈도우, PG18)랑 CI(리눅스, PG17)가 정렬 순서가 달랐다. 비교를 순서 상관없는 `set_eq`로 바꾸거나 `collate "C"`(바이트 순서로 정렬)를 붙여서 고쳤다.

웃긴 건 이걸 **11월 25일 9단계에서 또** 밟았다는 거다. 새로 쓴 테스트 파일들이 같은 모양으로 정렬 비교를 해서 CI에서 깨졌고, 같은 모양인 파일들까지 한꺼번에 `collate "C"`를 붙였다. 한 번 겪은 건 체크리스트에 넣어야 한다 ㅋㅋ

## 마이그레이션은 앞으로만

DB 바꾸는 규칙도 박아 뒀다.

- **이미 운영에 들어간 마이그레이션 파일은 안 고친다.** 고칠 게 있으면 고치는 **새 파일**을 만든다. `main`에 합쳐진 마이그레이션을 고치려고 하면 훅이 막는다.
- **칸(column) 삭제는 두 번에 나눈다.** ① 코드가 그 칸을 안 쓰게 먼저 배포 → ② 다음 배포에서 칸 삭제. 앱은 사람들이 업데이트를 바로 안 하니까, 옛 버전 앱이 아직 그 칸을 쓰고 있을 수 있다.
- `pg_cron` 예약 등록 같은 건 마이그레이션이랑 분리했다. 테스트 DB에서 마이그레이션 돌릴 때마다 예약이 생기면 곤란하니까.

## 검토에서 나온 것들

1단계가 끝나고 검토 담당(reviewer)이 본 뒤 고칠 게 **11개** 나왔다. 몇 개만.

- **외래키 인덱스 17개 빠짐.** Supabase가 쓰는 DB 점검 규칙(splinter)을 테스트 DB에 돌렸더니 인덱스 없는 외래키가 17개 나왔다. 전부 추가하고, "인덱스 없는 외래키 0개"를 테스트로 박았다. 앞으로 테이블 추가하다 빠뜨리면 테스트가 잡는다.
- **기본 실행 권한.** PostgreSQL은 함수를 만들면 기본으로 `public`이 실행할 수 있다. 그래서 스키마 단위로 기본 권한을 빼고, 로그인 안 한 사람이 부를 수 있는 함수는 **허용 목록**에 있는 것만 남겼다.
- **이상한 입력에 서버 오류.** OT 칸에 `[1]`처럼 객체 아닌 값이 들어오면, 검사 조건을 끝까지 계산하다가 숫자에 JSON 키 함수를 불러서 오류가 날 수 있었다. 검사를 나눠서 "객체인지"부터 먼저 보게 고쳤다.

검토 반영하고 나니까 DB 테스트가 **409개 통과, 0개 실패**였다. 4단계 끝날 때는 891개까지 늘었다.

## 해 보니까

- RLS는 **표로 먼저 정하고 칸마다 테스트**하는 게 답이다. 정책 SQL만 보고 맞는지 판단하는 건 사람도 AI도 자주 틀린다.
- Docker 없이도 흉내 스크립트 하나면 RLS 테스트는 충분히 된다. 대신 진짜 Supabase 로컬 환경에 마이그레이션이 들어가는지는 CI에서 따로 확인했다.
- PC랑 운영 DB 버전이 다르면 **정렬** 조심. 결과 순서에 기대는 테스트는 `collate "C"`부터 붙이고 시작하자.

**다음 글:** 2단계 계산 — 웹이랑 앱 금액이 1원 달라서 정답표부터 만든 이야기
