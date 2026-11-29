---
title: "[급여 계산기 개발기 #22] 9일 동안 혼자(+AI 7명) 만들어 보고 — 숫자로 보는 회고"
description: "급여 계산기 리뉴얼 연재 1부 마지막 글. 커밋 688개, PR 24개, 내가 내린 승인 100건 넘게. 9일 동안의 숫자와, AI 에이전트 팀으로 1인 개발을 해 보며 느낀 점, 연재 전체 목차."
date: 2026-12-09 20:16:52 +0900
categories: [급여 계산기 개발기]
tags: [회고, 1인개발, ai, claude-code, 사이드프로젝트]
image:
  path: /assets/img/posts/salary-calc/commits-by-day.png
  alt: 11월 20일부터 28일까지 날짜별 커밋 수 막대 그래프
---

연재 1부 마지막 글이다. [#1](/posts/series-01-why-rebuild/)에서 "잘 돌아가던 걸 왜 다시 만드냐"로 시작했는데, 이제 출시 직전까지 왔다.

## 숫자로 보면

![날짜별 커밋](/assets/img/posts/salary-calc/commits-by-day.png)

11월 20일 킥오프부터 28일까지 9일.

| 항목 | 숫자 |
|---|---|
| 커밋 (main, 머지 포함) | **688개** |
| PR | **24개** (전부 합침) |
| 단계 | 0~9단계, 10개 |
| 내 승인 기록 | B-0001 ~ **B-0111** |
| 작업 보고서 | 91개 |
| 서버 ↔ 웹·앱 약속 문서 | 24개 |
| DB 마이그레이션 파일 | 44개 |
| DB 테스트(pgTAP) 파일 | 50개 |
| 화면 시안 | 155장 |
| 계산 정답표 | 59건 + 무작위 대조 1,000건 |

몇 개 눈에 띄는 거.

- **11월 23일 192개, 25일 171개.** 23일은 4·5·6단계(달력, 명세서, 내 정보) PR이 하루에 다 합쳐진 날이고, 25일은 7·8·9단계(결제, 관리자, 이전·탈퇴)가 하루에 합쳐진 날이다. 이틀 동안 단계 6개.
- 커밋 시각으로 보면 오후 4시대가 101개로 제일 많다. 근데 **새벽 0시~6시 사이 커밋도 117개**다. 정답표 대조를 새벽 1시 20분에 끝낸 것도 그중 하나 ㅋㅋ

## AI 팀으로 1인 개발 해 보니까

[#4](/posts/series-04-ai-team/)에서 팀장 1 + 팀원 7로 나눴다고 썼다. 9일 해 보고 느낀 것.

**1. 코드는 거의 안 짰는데, 결정은 엄청 했다.**
승인 기록이 B-0111까지 갔다. 9일 동안 내가 백 번 넘게 "이걸로 가자"를 정했다는 뜻이다. 계산 규칙, 화면 문구, 시안이랑 달라지는 것, 돈 드는 것, 합치기. AI는 빠르게 만드는데, **뭘 만들지는 결국 내가 정해야** 한다.

**2. 문서가 없으면 AI도 없다.**
5일 동안 문서만 만든 게([#2](/posts/series-02-spec-first/)) 9일 개발의 전제였다. "SPEC 4-4대로"라고 하면 그대로 만든다. 문서에 없는 걸 시키면 그럴듯하게 **추측**한다. 그래서 규칙 맨 위에 "추측 금지"를 박았다.

**3. 말보다 훅.**
"이 폴더 건드리지 마"는 말로 하면 언젠가 잊는다. 훅으로 막아 두면 안 잊는다. 정답표를 승인 없이 못 바꾸게 한 게 제일 잘한 일이다([#7](/posts/salary-calc-one-fixture-two-engines/)). 그래도 셸 스크립트로 돌아가는 구멍은 있어서, 단계 끝날 때 커밋별 경로 검사를 따로 했다.

**4. 실수는 규칙이 된다.**
CI를 같은 커밋으로 두 번 돌린 날([#5](/posts/github-actions-draft-pr-ready-race/)), 대기 중인 qa를 "확인 중"이라고 보고한 날, 테스트를 전체로 몇 번씩 돌린 날. 지적할 때마다 날짜 붙여서 규칙 문서에 적었다. 같은 실수가 두 번 나오면 규칙이 부족한 거다.

**5. 테스트는 많이보다 "필요한 것만, 한 번".**
CI가 보는 전체 테스트는 합치기 전에 딱 한 번. PC에선 새로 쓰거나 고친 것만. 이렇게 정하고 나서 기다리는 시간이 확 줄었다.

**6. 그래도 직접 눌러 봐야 한다.**
테스트가 다 초록이어도, 미리보기에서 직접 써 보니까 고칠 게 계속 나왔다([#18](/posts/series-18-maintenance-preview-docs/)). 에뮬레이터가 멈춘 범인이 내 PC의 AdGuard였던 것([#15](/posts/android-emulator-freeze-adguard/))처럼, 코드 밖에서 터지는 일도 있다.

## 아직 남은 것

- PG·본인인증 심사 ([#20](/posts/series-20-pg-paperwork/))
- 정식 도메인으로 옮기기
- 출시일 전환 (옛 앱 사용자는 업데이트로 넘어오게)

9일 만에 "다 만들었다"고 했지만, 출시까지는 코드 밖의 일이 더 남았다. 출시까지 남은 이야기는 2부로 이어서 쓴다.

## 연재 전체 목차

**시작**
1. [잘 돌아가던 급여 계산기를 처음부터 다시 만들기로 했다](/posts/series-01-why-rebuild/)
2. [코딩 전에 화면 155장이랑 SPEC 문서부터](/posts/series-02-spec-first/)
3. [Expo냐 Kotlin이냐, 그리고 서버는 계산을 안 한다](/posts/series-03-tech-stack/)
4. [AI 에이전트 7명한테 일을 나눠 줬다](/posts/series-04-ai-team/)
5. [초안 PR과 CI — Ready 누르자 둘 다 취소된 이야기](/posts/github-actions-draft-pr-ready-race/)

**단계별 개발**

6. [1단계 DB: RLS와 pgTAP](/posts/series-06-db-rls-pgtap/)
7. [2단계 계산: 정답표 하나로 웹·앱 1원 맞추기](/posts/salary-calc-one-fixture-two-engines/)
8. [3단계 로그인·가입](/posts/series-08-login-signup/)
9. [4단계 달력·입력·오프라인 동기화](/posts/series-09-calendar-offline-sync/)
10. [5단계 명세서 공유: 카카오톡 카드에 금액을 안 넣은 이유](/posts/kakao-share-card-no-amount/)
11. [6단계 내 정보·알림](/posts/series-11-profile-notifications/)
12. [7단계 결제·광고·환불](/posts/series-12-payment-ads-refund/)
13. [8단계 관리자 화면](/posts/series-13-admin/)
14. [9단계 이전·탈퇴·출시 준비](/posts/series-14-migration-withdraw/)

**출시 전 다듬기**

15. [에뮬레이터 멈춤, 범인은 AdGuard](/posts/android-emulator-freeze-adguard/)
16. [Sentry로 오류 모으기](/posts/series-16-sentry/)
17. [로그인 점검 4곳과 디스코드 알림](/posts/series-17-login-fixes-discord/)
18. [점검 모드, 뒤로 가기, 약관 화면 고치기](/posts/series-18-maintenance-preview-docs/)
19. [약관 끝까지 읽어야 동의되는 화면](/posts/terms-scroll-to-end-agree/)

**출시 준비**

20. [개인사업자 PG 심사 서류와 간인](/posts/series-20-pg-paperwork/)
21. [심사용 계정 만들었더니 저장이 안 됐다](/posts/review-account-missing-rows/)
22. 이 글

**2부 (12월 10일부터)**

23. 본인인증은 공짜가 아니다 — 켜고 끄는 가입 승인제
24. 로그인 방식 스위치와 팝업 공지
25. robots.txt, 보안 머리말, 설명서 주소 나누기
26. 이 블로그의 예약 글 자동화
27. 마지막 5%에서 생긴 일

여기까지 읽어 줘서 고맙다. 같은 계산을 웹·앱 두 군데 넣어야 하거나, AI 에이전트로 혼자 큰 걸 만들어 보려는 사람한테 조금이라도 도움이 됐으면 좋겠다.
