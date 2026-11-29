---
title: "[급여 계산기 개발기 #25] robots.txt로 AI 봇 막고, _headers로 보안 머리말 5개 — 그리고 사용설명서 주소 분리"
description: "웹에 robots.txt를 넣어 AI 학습 봇·중국 봇·웹 보관소 봇 40개를 막고, 검색엔 첫 화면·약관·라이선스만 열었다. Cloudflare Pages _headers로 보안 머리말 5개를 붙이고 공유 주소만 Referrer-Policy를 덮어썼다. 사용설명서는 하위 도메인으로 옮기고 옛 주소는 301로 넘겼다."
date: 2026-12-12 10:08:37 +0900
categories: [급여 계산기 개발기]
tags: [robots.txt, sitemap, cloudflare-pages, 보안헤더, referrer-policy, seo]
image:
  path: /assets/img/posts/salary-calc/robots-headers.png
  alt: robots.txt, _headers 보안 머리말, 설명서 주소 분리 세 가지
---

[지난 글](/posts/series-24-login-switch/)에서 로그인 방식 막기를 만들었다. 이번엔 화면 말고 **화면 밖**이다. 검색 봇한테 뭘 보여 줄지, 브라우저한테 뭘 지키라고 할지.

![robots.txt, _headers 보안 머리말, 설명서 주소 분리 세 가지](/assets/img/posts/salary-calc/robots-headers.png)

기능은 다 만들었는데, `robots.txt`도 `sitemap.xml`도 없었다 ㅋㅋ

## 1. robots.txt — 두 번에 나눠서

PR 두 개로 했다.

| PR | 승인 | 한 것 |
|---|---|---|
| #25 | B-0112 | AI 봇 막기(봇마다 한 덩어리씩), 검색은 3곳만 허용, 사이트맵 |
| #26 | B-0115 | 최종안: 중국 봇·웹 보관소 추가, 세 묶음으로 정리 + 보안 머리말 |

### 누구를 막았나

봇을 세 묶음으로 나눴다.

| 묶음 | 수 | 예 |
|---|---|---|
| ① AI 학습·검색·비서 봇 | 30 | GPTBot, ClaudeBot, Google-Extended, CCBot, PerplexityBot |
| ② 중국 검색·AI 봇 | 8 | Baiduspider, Bytespider, PetalBot |
| ③ 웹 보관소 | 2 | archive.org_bot, ia_archiver |

세 묶음 모두 `Disallow: /`. 사이트 전체 금지다.

`Google-Extended`는 구글 검색 봇이 아니다. 구글이 **AI 학습에 쓸지 말지**를 정하는 이름표다. 이걸 막아도 구글 검색에는 그대로 나온다. 애플의 `Applebot-Extended`도 같은 방식이다.

### 나머지 봇은 3곳만

구글·빙·네이버·다음 같은 일반 검색 봇은 `User-agent: *`로 받는다.

```
User-agent: *
Allow: /$
Allow: /terms
Allow: /licenses
Disallow: /account
Disallow: /calendar
Disallow: /payroll
...
```

- **허용:** 첫 화면(`/`), 약관(`/terms`), 오픈소스 라이선스(`/licenses`)
- **금지:** 나머지 화면 30개 정도를 하나하나 적었다. 달력, 명세서, 내 정보, 관리자, 공유 화면, 결제…

`Allow: /$`의 `$`는 "여기서 끝"이라는 뜻이다. 그래서 `/$`는 첫 화면 주소 **딱 하나**만 가리킨다. `$` 없이 `Allow: /`라고 쓰면 `/`로 시작하는 모든 주소를 가리키는 줄이 된다. 글자 하나 차이다.

금지 목록은 계산기 본체 화면들이다. 대부분 로그인해야 보이는 화면이라 검색에 나와 봐야 좋을 게 없다.

### 사이트맵은 4개 주소

`sitemap.xml`에는 허용한 곳만 넣었다. 첫 화면, 약관, 개인정보처리방침(`/terms?tab=privacy`), 라이선스. 그리고 `robots.txt` 맨 끝에 `Sitemap:` 줄로 위치를 알려 줬다.

### robots.txt는 부탁이다

이건 꼭 알아 두자. `robots.txt`는 **"오지 말아 주세요"라는 부탁**이지 문이 아니다. 착한 봇은 지키고, 안 착한 봇은 무시한다. 그래서 파일 맨 위 주석에도 적어 놨다. "실제 차단은 Cloudflare가 한다." 파일은 규칙을 공개적으로 밝히는 역할, 실제로 막는 건 그 앞단이다.

## 2. _headers — 보안 머리말 5개

웹은 Cloudflare Pages에 정적 파일로 올라간다. 서버 코드가 없으니까 응답 머리말(header)을 어디서 붙이나 싶었는데, `public/_headers` 파일 하나로 된다. 경로별로 머리말을 적으면 Cloudflare가 붙여 준다.

모든 화면(`/*`)에 5개를 붙였다.

| 머리말 | 값 | 뜻 |
|---|---|---|
| X-Frame-Options | DENY | 남의 사이트가 우리 화면을 틀(iframe) 안에 못 넣음 |
| X-Content-Type-Options | nosniff | 브라우저가 파일 종류를 멋대로 추측하지 않음 |
| Referrer-Policy | strict-origin-when-cross-origin | 다른 사이트로 넘어갈 땐 도메인까지만 알려 줌 |
| Permissions-Policy | camera=(), microphone=(), geolocation=() | 카메라·마이크·위치 안 씀 |
| Strict-Transport-Security | max-age=31536000 | 1년 동안 https로만 접속 |

틀 막기는 클릭 가로채기 대비다. 남의 사이트에 우리 화면을 투명하게 깔아 놓고 버튼을 누르게 하는 수법이 있다. 우리 화면은 남의 틀 안에 들어갈 일이 없으니 그냥 다 막았다.

### 공유 주소만 Referrer-Policy를 덮어쓰기

여기서 한 번 걸렸다.

명세서 공유 주소(`/s/{토큰}`)랑 광고 수신 거부 주소(`/unsubscribe`)에는 **토큰이 주소에 들어 있다.** 이 화면에서 다른 사이트로 넘어가면, 기본 규칙으로도 도메인까지만 가긴 한다. 그래도 이 두 곳은 아예 `no-referrer`로 아무것도 안 보내고 싶었다.

처음엔 그냥 경로 규칙을 하나 더 적었다.

```
/s/*
  Referrer-Policy: no-referrer
```

근데 Cloudflare Pages는 한 주소에 규칙 여러 개가 걸리면 **머리말을 합친다.** 같은 이름이면 값을 쉼표로 이어 붙인다. `/*`의 값이랑 `/s/*`의 값이 둘 다 들어가 버리는 거다. 내가 원한 건 "덮어쓰기"였는데.

Cloudflare 문서를 보니 `!`를 붙이면 앞에서 붙은 머리말을 **떼어 낼** 수 있었다.

```
/s/*
  ! Referrer-Policy
  Referrer-Policy: no-referrer
  X-Robots-Tag: noindex
```

떼고 → 새로 붙이고 → 검색에도 안 뜨게 `noindex`. `/s`, `/unsubscribe`, `/unsubscribe/`도 똑같이 했다. 커밋 이름이 딱 이거다. "앞 규칙의 Referrer-Policy를 떼고 no-referrer만" ㅋㅋ

## 3. 사용설명서 주소 분리

사용설명서는 따로 만든 정적 사이트다. 원래는 블로그 도메인 아래 **하위 경로**에 있었다. `블로그주소/salarycalculatordocs/` 이런 식.

이걸 **전용 하위 도메인**(`salarycalculator-guide.…`)으로 옮겼다(B-0117).

| 한 것 | 어디서 |
|---|---|
| DNS에 CNAME 추가 | Cloudflare |
| 사용자 지정 도메인 연결, HTTPS 강제 켬 | GitHub Pages |
| 사용설명서 robots.txt·sitemap.xml | 사용설명서 저장소 |
| 웹 설정값 `NEXT_PUBLIC_GUIDE_URL` 새 주소로 | Cloudflare Pages (운영·미리 보기 둘 다) |

### 옛 주소는 301로

옛 주소로 들어오면 새 주소로 **301(영구 이동)**된다. 하위 경로까지 그대로 따라간다. 이건 내가 따로 만든 게 아니고, GitHub Pages가 프로젝트 사이트에 사용자 지정 도메인을 붙이면 옛 경로를 알아서 넘겨 준다. 확인만 했다.

- 새 주소 200, 인증서 정상
- 옛 주소(하위 경로 포함) → 새 주소 301
- `robots.txt`·`sitemap.xml` 200, 커밋한 파일이랑 같음

### 나눠서 좋은 점

`robots.txt`는 **도메인 맨 위에 딱 하나**만 둘 수 있다. 하위 경로에 있을 땐 설명서가 자기 규칙을 가질 수 없었다. 블로그 규칙을 같이 써야 했다. 도메인을 나누니까 설명서만의 `robots.txt`와 `sitemap.xml`을 가질 수 있게 됐다.

앱의 사용법 링크는 이번에 안 넣었다. "앱은 넣지 말고"로 정해서 웹만 바꿨다.

## 해 보니까

- `robots.txt`는 **부탁**이다. 공개 선언으로 쓰고, 진짜 막는 건 앞단에서.
- 정적 사이트도 `_headers` 한 파일이면 보안 머리말을 붙일 수 있다. 근데 **규칙이 합쳐진다**는 걸 모르면 덮어쓴 줄 알고 두 값이 같이 나간다. 경로별로 바꾸려면 `!`로 먼저 떼자.
- `Allow: /$`의 `$` 하나로 "첫 화면 하나"와 "모든 주소"가 갈린다.
- 주소를 옮길 땐 옛 주소 301부터 확인. 이미 공유된 링크가 깨지면 안 되니까.

**다음 글:** 이 블로그 자체 이야기 — 예약 글이 제시간에 안 올라와서 Cloudflare Worker를 붙인 이야기
