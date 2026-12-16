---
title: "GitHub Pages에 개인 도메인(.pe.kr) 붙이기 — CNAME, Cloudflare 네임서버·DNS·HTTPS, DNSSEC까지"
description: "GitHub Pages 블로그에 .pe.kr 도메인을 연결했다. GitHub 사용자 지정 도메인 설정, Cloudflare 네임서버와 DNS 기록, 주황 구름과 SSL 모드, DNSSEC, 그리고 nslookup·curl로 확인하는 방법을 지금 이 블로그 설정 그대로 정리했다."
date: 2027-02-04 20:30:00 +0900
categories: [블로그 운영기]
tags: [github-pages, cloudflare, dns, dnssec, https, 도메인]
---

[지난 글](/posts/chirpy-github-pages-blog-start/)에서 GitHub Pages에 Chirpy 블로그를 세웠다. 그대로 두면 주소가 `https://<아이디>.github.io/`다. 이 블로그는 `https://leejuhyeong.pe.kr/`로 열린다. 이번 글은 그 사이에 한 일, 즉 **개인 도메인을 사서 GitHub Pages에 붙이고, Cloudflare를 앞에 세우고, DNSSEC까지 켠 과정**을 정리한다.

## 왜 개인 도메인인가

`github.io` 주소로도 블로그는 잘 돌아간다. 그래도 도메인을 따로 산 이유는 하나다. **주소를 내가 쥐고 있기 위해서**다.

- 나중에 호스팅을 GitHub Pages에서 다른 곳으로 옮겨도 주소는 그대로 둘 수 있다. 검색엔진에 쌓인 주소, 다른 곳에 걸린 링크가 안 깨진다.
- 검색엔진 등록, 애드센스 같은 서비스는 **사이트 단위로 소유 확인**을 한다. 내 도메인이면 그 확인을 내가 다 관리할 수 있다.
- 같은 도메인 아래에 다른 서비스를 붙일 수 있다. 실제로 이 도메인 아래에는 블로그 말고 다른 서비스도 하나 돌고 있다.

## 도메인: `.pe.kr`

| 항목 | 값 |
|---|---|
| 도메인 | `leejuhyeong.pe.kr` |
| 등록일 | 2025-09-13 |
| 처음 산 곳 | 호스팅KR |
| 지금 등록대행자(whois 기준) | 아이티이지 |
| 1년 요금 | 8,500원(부가세 별도), 부가세 포함 9,350원 |
| 네임서버 | Cloudflare (`zod.ns.cloudflare.com`, `grace.ns.cloudflare.com`) |
| DNSSEC | 켜짐 |

`.pe.kr`은 개인용 한국 도메인이다. `.com`이나 `.kr`보다 짧고 싸서 개인 블로그에 쓰기 좋다. 비싼 건 도메인 값보다 **매년 갱신을 잊지 않는 것**이다. 도메인이 만료되면 블로그뿐 아니라 그 도메인에 걸린 모든 게 같이 멈춘다.

## 전체 그림

요청이 지나가는 길은 이렇다.

| 순서 | 어디 | 하는 일 |
|---|---|---|
| 1 | 등록대행자 | "이 도메인의 네임서버는 Cloudflare"라고 등록 |
| 2 | Cloudflare DNS | 도메인을 GitHub Pages 주소로 연결, 프록시(주황 구름)로 요청을 대신 받음 |
| 3 | Cloudflare → GitHub Pages | 실제 페이지를 가져와 방문자에게 전달 |
| 4 | GitHub Pages | 요청의 도메인 이름을 보고 내 저장소 사이트를 돌려줌 |

네 칸 중 하나라도 틀리면 사이트가 안 열린다. 아래는 칸마다 한 일이다.

## 1. GitHub 쪽: 사용자 지정 도메인

저장소 설정의 Pages 화면에 사용자 지정 도메인(Custom domain) 칸이 있다. 여기에 `leejuhyeong.pe.kr`을 넣고 저장한다. 저장소 맨 위에는 `CNAME` 파일도 있다. 내용은 도메인 한 줄이다.

```text
leejuhyeong.pe.kr
```

여기서 헷갈리기 쉬운 게 있다. 브랜치에서 바로 배포하는 방식에서는 이 `CNAME` 파일이 도메인 설정 역할을 한다. 그런데 이 블로그처럼 **GitHub Actions로 배포하면 GitHub는 `CNAME` 파일을 보지 않는다.** 설정 화면에 저장한 값이 기준이다. 파일이 있어도 해는 없어서 그대로 두었지만, 도메인이 풀렸을 때 파일만 다시 만들어서는 안 고쳐진다는 건 알아 둬야 한다.

설정 화면에 무엇이 저장됐는지는 명령으로 볼 수 있다.

```bash
gh api repos/<아이디>/<아이디>.github.io/pages --jq '.cname, .https_enforced'
```

이 블로그는 `leejuhyeong.pe.kr`, `true`가 나온다. 도메인이 저장돼 있고 HTTPS 강제(Enforce HTTPS)도 켜져 있다는 뜻이다.

저장소 기록을 보면 블로그를 처음 만든 날 `CNAME` 파일을 만들고, 지우고, 다시 만든 커밋이 연달아 있다. 설정 화면에서 도메인을 넣었다 뺐다 하면 이런 커밋이 생기기 쉽다.

## 2. 등록대행자 쪽: 네임서버를 Cloudflare로

Cloudflare에 사이트(도메인)를 추가하면 네임서버 두 개를 알려 준다. 이 도메인은 `zod`, `grace` 두 개였다. 등록대행자 관리 화면에서 네임서버를 이 두 개로 바꾼다. 그때부터 이 도메인의 DNS 기록은 전부 Cloudflare에서 관리한다.

네임서버 변경은 바로 반영되지 않는다. 몇 분에서 길게는 하루쯤 걸릴 수 있다. 바뀌었는지는 아래 "확인 방법"의 명령으로 본다.

## 3. Cloudflare 쪽: DNS 기록

GitHub Pages는 도메인 맨 앞(루트, `@`)을 연결할 때 쓸 주소를 공개해 두고 있다. 이 블로그는 IPv4 A 기록 4개와 IPv6 AAAA 기록 4개를 넣었다.

| 종류 | 이름 | 값 |
|---|---|---|
| A | `@` | `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153` |
| AAAA | `@` | `2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153` |
| `www` | `www` | GitHub Pages로 가게(보통 `<아이디>.github.io`를 가리키는 CNAME) |

4개를 다 넣는 이유는 하나가 막혀도 나머지로 가게 하려는 거다. 그리고 `www.leejuhyeong.pe.kr`로 들어오면 `https://leejuhyeong.pe.kr/`로 넘어가게 되어 있다(아래 확인 결과).

### 주황 구름과 SSL 모드

Cloudflare DNS 기록에는 구름 모양 스위치가 있다. 회색이면 "DNS만" 알려 주고 요청은 GitHub로 바로 간다. 주황이면 Cloudflare가 요청을 **대신 받아서** GitHub에 전달한다(프록시). 이 블로그는 처음엔 회색이었고, IndexNow 자동 알림을 쓰려고 주황으로 바꿨다. 그 이야기는 [주황 구름으로 바꾼 글](/posts/series-35-orange-cloud-indexnow/)에 자세히 있다.

주황 구름으로 쓸 때 꼭 맞춰야 하는 게 **SSL/TLS 모드**다.

| 모드 | Cloudflare가 GitHub에 붙는 방식 | GitHub Pages와 함께 쓰면 |
|---|---|---|
| 가변(Flexible) | http | GitHub가 https로 돌려보내고 Cloudflare가 또 http로 가서 **무한 새로고침** |
| 전체(Full) | https, 인증서는 엄격히 안 봄 | 정상 |
| 전체(엄격) | https, 인증서까지 검사 | GitHub 쪽 인증서가 정상이어야 함(아래) |

이 블로그는 **전체(Full)**다.

## 4. DNSSEC

DNSSEC은 DNS 응답에 서명을 붙여서, 중간에서 누가 가짜 주소를 끼워 넣지 못하게 하는 장치다. 켜는 건 두 군데에서 한다.

1. Cloudflare에서 DNSSEC을 켠다. 그러면 **DS 기록** 값(키 번호, 알고리즘, 다이제스트)을 보여 준다.
2. 그 값을 **등록대행자**에 등록한다. 등록대행자가 `.kr` 레지스트리에 올려 줘야 실제로 켜진다.

1번만 하고 2번을 빼먹으면 Cloudflare 화면에서는 켠 것처럼 보여도 실제로는 꺼져 있다. 반대로 나중에 네임서버를 다른 곳으로 옮길 때는 **DS 기록을 먼저 지우고** 옮겨야 한다. DS가 남아 있는데 서명하는 쪽이 바뀌면 검증하는 DNS 서버에서 도메인이 아예 안 풀릴 수 있다.

이 도메인은 레지스트리에 DS 기록이 올라가 있다. 알고리즘 번호는 13(ECDSA P-256)이다.

## 확인 방법

화면만 믿지 않고 명령으로 하나씩 본다.

**네임서버.**

```bash
nslookup -type=NS leejuhyeong.pe.kr 1.1.1.1
```

`zod.ns.cloudflare.com`, `grace.ns.cloudflare.com` 두 개가 나오면 된다.

**주소.** 주황 구름이면 GitHub 주소(185.199.x.x)가 아니라 **Cloudflare 주소**가 나온다.

```bash
nslookup leejuhyeong.pe.kr 1.1.1.1
```

지금은 `104.21.79.141`, `172.67.146.14`와 IPv6 두 개가 나온다. 여기서 185.199.x.x가 보이면 아직 회색 구름이다.

**응답 머리말.**

```bash
curl -sI https://leejuhyeong.pe.kr/ | grep -iE "^HTTP|^server|x-github-request-id"
curl -sI http://leejuhyeong.pe.kr/ | grep -iE "^HTTP|location"
curl -sI https://www.leejuhyeong.pe.kr/ | grep -iE "^HTTP|location"
```

`Server: cloudflare`와 `x-github-request-id`가 같이 있으면 Cloudflare를 거쳐 GitHub에서 온 응답이다. http 주소와 `www` 주소는 둘 다 `301`로 `https://leejuhyeong.pe.kr/`에 넘어갔다.

**DNSSEC.** 구글 공개 DNS의 웹 조회로 보면 편하다.

```bash
curl -s "https://dns.google/resolve?name=leejuhyeong.pe.kr&type=DS"
```

DS 기록이 나오고, 응답의 `"AD":true`는 "서명 검증을 통과했다"는 뜻이다.

**인증서.** 방문자가 보는 인증서와 GitHub가 가진 인증서는 다르다.

```bash
# 방문자가 보는 인증서 (Cloudflare)
echo | openssl s_client -connect leejuhyeong.pe.kr:443 -servername leejuhyeong.pe.kr 2>/dev/null \
  | openssl x509 -noout -issuer -enddate
# GitHub Pages가 가진 인증서
echo | openssl s_client -connect 185.199.108.153:443 -servername leejuhyeong.pe.kr 2>/dev/null \
  | openssl x509 -noout -issuer -enddate
```

이 블로그는 방문자 쪽이 Google Trust Services, GitHub 쪽이 Let's Encrypt 발급이었다. 주황 구름이면 방문자는 Cloudflare 인증서를 보고, GitHub 인증서는 Cloudflare와 GitHub 사이에서만 쓰인다.

## 막히기 쉬운 곳

| 증상 | 흔한 원인 |
|---|---|
| 사이트가 계속 새로고침만 함 | 주황 구름 + SSL 가변(Flexible) |
| GitHub 설정 화면에서 DNS 확인이 안 끝남 | 네임서버 변경이 아직 퍼지는 중이거나 A 기록이 틀림 |
| 도메인을 넣었는데 저장소 페이지가 404 | Actions 배포인데 `CNAME` 파일만 만들고 설정 화면에 저장 안 함 |
| 주소가 아예 안 풀림 | DNSSEC DS가 예전 서명 정보로 남아 있음 |
| `_config.yml`의 `url`이 옛 주소 | 사이트맵·canonical·피드가 옛 주소를 가리킴 |

하나 더 있다. GitHub Pages는 사용자 지정 도메인의 인증서를 직접 받아서 갱신한다. 그런데 주황 구름이면 도메인이 Cloudflare 주소로 보이기 때문에 **GitHub가 갱신 확인을 못 할 수 있다.** 실제로 이 블로그의 Pages 정보를 조회했을 때 인증서 상태가 `bad_authz`로 나왔다.

```bash
gh api repos/<아이디>/<아이디>.github.io/pages --jq '.https_certificate.state'
```

SSL 모드가 전체(Full)라서 Cloudflare가 GitHub 쪽 인증서를 엄격히 따지지 않기 때문에, 방문자 입장에서는 지금 아무 문제가 없다. 대신 **전체(엄격)로 바꾸면** 그 순간 문제가 될 수 있다. 엄격 모드로 가고 싶다면 GitHub 쪽 인증서부터 정상으로 만들어야 한다.

## 해 보니까

- 도메인 연결은 **등록대행자 → Cloudflare → GitHub** 세 군데 설정이 다 맞아야 한다. 안 열리면 칸을 나눠서 하나씩 보자.
- Actions로 배포하면 `CNAME` 파일보다 **Pages 설정 화면 값**이 기준이다.
- 주황 구름을 쓰면 SSL은 **전체(Full)**. 가변은 무한 새로고침이다.
- DNSSEC은 Cloudflare에서 켜고 **DS를 등록대행자에 넣어야** 끝난다. 네임서버를 옮길 땐 DS부터 지운다.
- 확인은 `nslookup`, `curl -sI`, DNS 웹 조회 세 가지면 충분하다. 화면이 "됐다"고 해도 응답으로 한 번 더 보자.
- 마지막으로 `_config.yml`의 `url`을 새 도메인으로 바꾸는 걸 잊지 말자. 사이트맵과 피드 주소가 다 여기서 나온다.
