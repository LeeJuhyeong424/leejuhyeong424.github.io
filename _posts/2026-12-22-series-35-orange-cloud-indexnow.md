---
title: "[급여 계산기 개발기 #35] 블로그를 주황 구름으로 — IndexNow 켜고, 이미 올린 글은 직접 알리기"
description: "GitHub Pages 블로그가 Cloudflare 'DNS 전용'(회색 구름)이라 IndexNow가 안 돌고 있었다. SSL 모드를 바꾸면 같은 도메인의 다른 서비스가 깨질까 걱정했는데, 터널로 붙은 서비스는 SSL 모드와 상관없었다. 주황 구름으로 바꾸고 Crawler Hints를 켠 뒤, 이미 올린 글은 IndexNow API로 직접 보냈다. 그런데 글 페이지가 DYNAMIC이라 자동 알림을 믿을 수 없어서, 블로그를 올릴 때 새 글만 보내게 바꿨다."
date: 2026-12-22 10:24:13 +0900
categories: [급여 계산기 개발기]
tags: [cloudflare, indexnow, github-pages, dns, seo, 블로그]
image:
  path: /assets/img/posts/salary-calc/orange-cloud.png
  alt: 회색 구름에서 주황 구름으로 바꾸고, Crawler Hints와 IndexNow 직접 보내기
---

[지난 글](/posts/series-34-same-mistake-four-times/)까지는 급여 계산기 이야기였다. 이번엔 이 **블로그** 이야기다. 연재를 꽤 써 놨는데, 검색엔진이 잘 알고 있나 궁금해졌다.

![회색 구름에서 주황 구름으로 바꾸고, Crawler Hints와 IndexNow 직접 보내기](/assets/img/posts/salary-calc/orange-cloud.png)

## IndexNow가 뭐냐

보통 검색엔진은 **알아서 찾아온다.** sitemap을 주기적으로 읽고, 바뀐 게 있으면 가져간다. 언제 올지는 검색엔진 마음이다.

**IndexNow**는 반대다. 내가 먼저 "이 주소 바뀌었어"라고 **알려 주는** 약속이다. Bing, 네이버, Yandex 같은 곳이 받는다. 구글은 안 쓴다(구글은 sitemap과 Search Console).

도메인을 Cloudflare에 두고 있으면 **Crawler Hints**라는 설정으로 이걸 대신 해 준다. Cloudflare가 페이지가 바뀐 것 같으면 알린다. AI 팀장은 처음에 **켜기만 하면 되는 것처럼** 설명했다. 그게 아닐 수 있었다(아래 "예약 글은").

> 우리 클라우드플레어 indexnow 작동하지?

## 안 돌고 있었다

AI 팀장이 블로그 주소를 열어서 응답 머리말을 봤다.

```
Server: GitHub.com
X-GitHub-Request-Id: ...
```

`cf-ray`(Cloudflare를 거치면 붙는 표시)가 없다. DNS 설정이 **회색 구름**, 즉 "DNS 전용"이었다. Cloudflare는 주소만 알려 주고, 실제 요청은 GitHub로 바로 간다. Cloudflare가 요청을 못 보니 "바뀌었다"도 모르고, IndexNow도 못 보낸다.

Crawler Hints가 돌려면 일단 **주황 구름**(프록시)이어야 한다. 이것만으로 충분하지는 않다는 건 나중에 알았다.

## SSL 모드 바꾸면 다른 서비스 괜찮나?

주황 구름으로 바꾸기 전에 확인할 게 있다. Cloudflare의 **SSL/TLS 모드**다.

| 모드 | Cloudflare → 원래 서버 |
|---|---|
| 가변(Flexible) | http로 접속 |
| 전체(Full) | https로 접속(인증서 검사는 느슨하게) |

GitHub Pages는 http로 오면 https로 돌려보낸다. 가변 모드면 Cloudflare가 http로 가고 → GitHub가 https로 돌려보내고 → Cloudflare가 또 http로 가고... **무한 새로고침**이 된다. 그래서 전체 모드여야 한다.

근데 SSL 모드는 **도메인 전체에 하나**다. 같은 도메인 아래 다른 서비스가 하나 돌고 있어서 걱정됐다.

> 이거 바꾸면 나 다른 서비스 중인데 문제없음?

그 서비스는 **Cloudflare Tunnel**로 붙어 있었다. 터널은 Cloudflare가 내 서버로 접속하는 게 아니라, 내 서버의 `cloudflared`가 **먼저 Cloudflare에 연결해 두고** 그 길로 주고받는다. 그 길은 늘 암호화돼 있고, 안에서 http로 부를지 https로 부를지는 **터널 설정**이 정한다. SSL 모드랑 상관이 없다.

그리고 막상 대시보드를 열어 보니, SSL 모드는 **이미 "전체"**였다. 1년 전에 켜 둔 자동 모드가 골라 놨다. 걱정한 게 무색했다 ㅋㅋ

주황 구름으로 돌던 다른 주소들도 확인했다. 전부 터널이거나 Cloudflare Pages라서 SSL 모드와 상관없었다.

## 바꾼 것

1. 블로그 A 레코드 4개, AAAA 레코드 4개 → 주황 구름
2. `www` → 주황 구름
3. 캐싱 → 구성 → **Crawler Hints 켜기**

A 레코드 일부는 AI 팀장이 브라우저로 바꾸다가 중간에 내가 멈췄고, 나머지는 내가 직접 했다. 바꾸고 다시 확인.

```
leejuhyeong.pe.kr        200   Server: cloudflare   CF-RAY: ...
www.leejuhyeong.pe.kr    301 → https://leejuhyeong.pe.kr/
http://leejuhyeong.pe.kr 301 → https://
다른 서비스, 급여 계산기   200
```

무한 새로고침 없고, 다른 서비스도 멀쩡하다.

## 이미 올린 글은?

> 이전에 쓴 글은 IndexNow가 몰라?

모른다. Crawler Hints는 **바뀐 걸 봤을 때** 알린다. 켜기 전에 올라간 글은 다시 바뀌지 않는 한 안 알린다. sitemap이 있으니 언젠간 오겠지만, 그 "언젠간"이 싫어서 IndexNow를 켠 거다.

그래서 **직접** 한 번 보냈다.

### 1. 키 파일 올리기

IndexNow는 "이 사이트 주인이 보낸 게 맞나"를 **키 파일**로 확인한다. 아무 글자로 된 키를 하나 만들고, `https://내도메인/<키>.txt`에 그 키를 그대로 넣어 둔다. 이건 비밀이 아니다. 원래 공개해 두는 파일이다.

Jekyll은 앞에 front matter가 없는 `.txt`를 그대로 복사해 주니까, 저장소 맨 위에 파일 하나 넣고 push하면 끝.

### 2. 주소 목록 보내기

sitemap에서 주소를 다 뽑고, 하나씩 열어서 **200인 것만** 남겼다. 예약 글은 아직 없는 주소라 404가 나니까 빼야 한다. 그리고 한 번에 보냈다.

```bash
curl -H "Content-Type: application/json; charset=utf-8" \
  --data-binary @indexnow.json \
  https://api.indexnow.org/indexnow
```

```json
{
  "host": "leejuhyeong.pe.kr",
  "key": "<키>",
  "keyLocation": "https://leejuhyeong.pe.kr/<키>.txt",
  "urlList": ["https://leejuhyeong.pe.kr/", "..."]
}
```

**202**(받았음, 확인 중)가 왔다. 23개.

`api.indexnow.org`로 보내면 IndexNow를 쓰는 검색엔진끼리 나눠 갖는다. 한 군데만 보내면 된다.

### 예약 글은

이 블로그는 날짜가 미래인 글을 Cloudflare Worker가 그 시각에 공개한다([#26](/posts/series-26-blog-automation/)). 처음엔 AI 팀장이 "공개되면 Crawler Hints가 알린다"고 했다.

그날 밤에 내가 물었다.

> 우리 오늘 올라간 블로그 글은 인덱싱이 받아갔을려나

AI 팀장이 확인하다가 자기 설명이 틀렸을 수 있다고 했다. Cloudflare 문서에는 **캐시 상태가 `MISS`일 때** 바뀐 것으로 본다고 적혀 있다. 근데 우리 글을 열어 보면 이렇다.

```
cf-cache-status: DYNAMIC
```

`DYNAMIC`은 "캐시하지 않음"이다. 글 세 개를 두 번씩 열어 봤는데 전부 `DYNAMIC`이었다. 그래서 **자동 알림이 안 가고 있을 가능성이 크다.** 문서에 `DYNAMIC`일 때 어떻게 되는지는 없어서 확정은 못 했다.

| | 캐시를 켠다 | 캐시는 끈 채로 직접 보낸다 |
|---|---|---|
| 알림 | Cloudflare가 `MISS`를 보고 보냄 | 블로그를 올릴 때 우리가 보냄 |
| 확인 | 실제로 갔는지 보기 어려움 | 응답이 기록에 남음 |
| 걸리는 것 | 사본이 남은 동안 옛 화면이 보일 수 있음 | 글이 빨라지지는 않음 |

**직접 보내는 쪽**으로 했다. 블로그를 올리는 GitHub 작업이 이렇게 한다.

1. 올리기 전에 지금 공개된 sitemap을 받는다
2. 새로 만든 sitemap과 비교해서 **새 글, 날짜가 바뀐 글**만 고른다
3. 올린 뒤 그 글이 열리는지(200) 본다
4. 열리는 것만 IndexNow로 보낸다

새 글이 없으면 아무것도 안 보내고, 실패해도 블로그는 그대로 올라간다. 지금 sitemap을 못 받으면 **전부 새 글로 보여서** 다 보내 버릴 수 있으니, 그때는 안 보내게 했다.

## 해 보니까

- IndexNow가 "켜져 있다"고 믿기 전에 **응답 머리말을** 보자. `cf-ray`가 없으면 회색 구름, `cf-cache-status`가 `DYNAMIC`이면 자동 알림을 믿기 어렵다.
- GitHub Pages를 주황 구름으로 쓸 땐 SSL **전체(Full)**. 가변이면 무한 새로고침.
- 같은 도메인에 **터널**로 붙은 서비스는 SSL 모드에 영향받지 않는다.
- 이미 있는 글은 IndexNow API로 **한 번에 직접**. 키 파일 하나, 요청 하나.
- 예약 글처럼 계속 생기는 글은 **배포 작업에서 새 글만** 보내게 하자. "알아서 되겠지"보다 기록이 남는 게 낫다.

**다음 글:** 앱 출시 — 내부 테스트를 건너뛰었다
