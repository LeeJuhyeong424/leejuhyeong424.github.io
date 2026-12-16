---
title: "Chirpy 블로그에 애드센스 붙이기 — metadata-hook.html, ads.txt, app-ads.txt 넣고 확인하기"
description: "Chirpy 테마를 고치지 않고 metadata-hook.html에 애드센스 코드를 넣고, ads.txt와 app-ads.txt를 도메인 맨 위에 올렸다. robots.txt가 광고 봇을 막지 않는지까지 curl로 확인하는 방법과, 승인 전후로 할 일을 정리했다."
date: 2027-02-11 20:30:00 +0900
categories: [블로그 운영기]
tags: [애드센스, chirpy, jekyll, ads.txt, 블로그운영]
---

이 블로그에는 첫날부터 애드센스 코드가 들어 있다. 저장소 기록을 보면 블로그를 만든 날 `metadata-hook.html`에 광고 스크립트를 넣고, 같은 날 `ads.txt`를 올렸다. 나중에 앱 광고(AdMob)를 붙이면서 `app-ads.txt`도 더했다.

애드센스 신청은 [사유 없는 정책 위반으로 한 번 거절됐고](/posts/adsense-policy-violation-checklist/), 고친 뒤 다시 심사를 요청했다. 그러면서 "코드는 제대로 들어가 있나"부터 다시 확인했다. 이번 글은 그 확인 결과를 바탕으로, Chirpy 블로그에 애드센스를 붙일 때 **어디에 무엇을 넣고, 어떻게 확인하고, 승인 전후에 무엇을 하는지** 정리한다.

## 넣는 것은 세 가지

| 무엇 | 어디에 | 왜 |
|---|---|---|
| 애드센스 스크립트 + 계정 메타 태그 | 모든 페이지 `<head>` | 사이트 소유 확인, 승인 뒤 광고 표시 |
| `ads.txt` | 도메인 맨 위(`/ads.txt`) | 이 사이트의 광고를 팔 수 있는 판매자를 공개 선언 |
| `app-ads.txt` | 도메인 맨 위(`/app-ads.txt`) | 앱 광고(AdMob)용. 앱 스토어에 적은 개발자 웹사이트에서 찾는다 |

블로그 광고만 할 거면 앞의 둘이면 된다. `app-ads.txt`는 앱이 있을 때만 필요하다.

## 1. `<head>`에 넣기: `metadata-hook.html`

애드센스는 사이트를 등록하면 `<head>`에 넣을 스크립트를 준다. Chirpy에서 `<head>`를 건드리는 방법은 두 가지다.

| 방법 | 테마를 올릴 때 |
|---|---|
| 테마의 `head.html`을 복사해 내 저장소에서 고치기 | 테마가 바뀌어도 내 복사본은 옛날 그대로라 어긋날 수 있다 |
| `_includes/metadata-hook.html`에 넣기 | 테마가 `<head>` 안에서 이 파일을 불러 준다. 테마를 올려도 그대로 |

Chirpy는 `<head>`에 무언가 더하라고 `metadata-hook.html`이라는 빈 자리를 열어 두었다. 그래서 두 번째로 했다. 지금 이 블로그 파일의 앞부분이다.

{% raw %}
```html
<meta name="google-adsense-account" content="ca-pub-3197009888055061">
<script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-3197009888055061"
     crossorigin="anonymous"></script>
{% comment %} 태그 목록 페이지는 글 1~2개만 모인 얇은 페이지라 검색에서 뺀다(링크는 따라감) {% endcomment %}
{% if page.layout == "tag" %}<meta name="robots" content="noindex, follow">{% endif %}
<meta name="naver-site-verification" content="9b998982eac1da48c1d5957ce74bf7631a549353" />
<link rel="alternate" type="application/rss+xml" title="{{ site.title | escape }}" href="{{ '/feed.xml' | absolute_url }}">
```
{% endraw %}

| 줄 | 하는 일 |
|---|---|
| `google-adsense-account` 메타 태그 | 이 사이트가 어느 애드센스 계정 것인지 알린다. 소유 확인 방법 중 하나 |
| `adsbygoogle.js` 스크립트 | 소유 확인 + 승인 뒤 광고를 띄우는 본체. `async`라 페이지 그리기를 막지 않는다 |
| 태그 페이지 `noindex` | 광고와 상관없음. [태그 페이지를 검색에서 뺀 글](/posts/tag-pages-noindex/)에서 넣었다 |
| 네이버 사이트 확인, RSS 링크 | 광고와 상관없음. 검색 등록용 |

`<head>`에 넣을 게 생길 때마다 이 파일에 한 줄씩 늘고 있다. 한 파일에 모여 있으니 무엇이 들어가 있는지 한눈에 보인다.

게시자 ID는 `ca-pub-` 뒤의 숫자다. 이 값은 비밀이 아니다. 페이지 소스와 `ads.txt`에 누구나 볼 수 있게 올라가는 값이다.

## 2. `ads.txt`

저장소 맨 위에 `ads.txt`를 만들고 한 줄을 넣었다.

```text
google.com, pub-3197009888055061, DIRECT, f08c47fec0942fa0
```

| 칸 | 값 | 뜻 |
|---|---|---|
| 1 | `google.com` | 광고 시스템 |
| 2 | `pub-3197009888055061` | 그 시스템에서의 내 게시자 ID(`ca-` 없이) |
| 3 | `DIRECT` | 내가 직접 계정을 가진 관계 |
| 4 | `f08c47fec0942fa0` | 구글 광고 시스템의 인증 기관 ID. 애드센스가 주는 줄 그대로 쓴다 |

Jekyll은 앞머리(front matter)가 없는 파일을 그대로 사이트에 복사한다. 그래서 저장소 맨 위에 두면 `https://leejuhyeong.pe.kr/ads.txt`로 그대로 열린다. 설정을 따로 건드릴 필요가 없다.

## 3. `app-ads.txt`

앱 광고(AdMob)는 앱 스토어에 등록한 **개발자 웹사이트** 도메인에서 `app-ads.txt`를 찾는다. 이 블로그 도메인을 개발자 웹사이트로 쓰고 있어서 여기에 올렸다. 애드센스와 AdMob이 같은 게시자 ID를 쓰기 때문에 내용은 `ads.txt`와 **똑같은 한 줄**이다.

## 4. 봇이 읽을 수 있게: `robots.txt`

광고 코드를 넣어도 구글 광고 봇이 페이지를 못 읽으면 심사도, 광고 맞추기도 안 된다. 이 블로그는 테마 기본 `robots.txt`를 덮어써서 일부 봇을 막고 있다. 그래서 광고 봇이 막히지 않았는지 따로 봤다.

| 막은 것 | 예 |
|---|---|
| AI 학습용 수집 봇 | `GPTBot`, `CCBot`, `Google-Extended` 등 |
| 일부 해외 검색 봇 | `Baiduspider`, `Bytespider` 등 |
| 웹 보관소 | `archive.org_bot`, `ia_archiver` |
| **그 밖의 모든 봇** | `User-agent: *` → `Allow: /` |

애드센스 봇(`Mediapartners-Google`)은 따로 적지 않았으니 마지막 `*` 규칙을 따라 **허용**된다. `Google-Extended`를 막은 건 구글의 AI 학습에 쓰지 말라는 표시라서, 검색이나 광고 봇과는 별개다. 차단 목록을 만들 때 `Googlebot`이나 `Mediapartners-Google`을 같이 넣어 버리기 쉬운데, 그러면 심사부터 막힌다.

## 확인 방법

배포한 뒤에 실제 사이트에서 하나씩 본다.

**`<head>`에 들어갔나.**

```bash
curl -s https://leejuhyeong.pe.kr/ \
  | grep -oE '<meta name="google-adsense-account"[^>]*>|adsbygoogle.js\?client=[^"]*'
```

메타 태그와 스크립트 주소가 둘 다 나와야 한다. 글 페이지 하나도 같은 방법으로 열어 본다. 레이아웃이 다른 페이지에서 빠지는 경우가 있을 수 있어서다.

**`ads.txt`, `app-ads.txt`.**

```bash
for f in ads.txt app-ads.txt; do
  curl -s -o /dev/null -w "%{http_code} %{content_type}  $f\n" https://leejuhyeong.pe.kr/$f
done
curl -s https://leejuhyeong.pe.kr/ads.txt
```

둘 다 `200`, 종류는 `text/plain`이고 내용은 한 줄이다. 이 블로그는 Cloudflare 프록시를 거치는데, 그래도 파일은 그대로 나왔다. 앞에 다른 서비스를 둔다면 이 파일이 다른 페이지로 넘어가거나(301) HTML로 바뀌지 않는지 꼭 보자.

**`robots.txt`.**

```bash
curl -s https://leejuhyeong.pe.kr/robots.txt | grep -nE "Mediapartners|Googlebot|User-agent: \*|Allow"
```

`User-agent: *` 아래 `Allow: /`가 있고, 광고 봇 이름이 `Disallow` 쪽에 없으면 된다.

애드센스 화면에도 사이트별 `ads.txt` 상태가 나온다. 파일을 막 올렸으면 애드센스가 다시 읽어 갈 때까지 며칠 걸릴 수 있으니, 내 쪽에서 `curl`로 200을 확인했으면 기다리면 된다.

## 막히기 쉬운 곳

| 증상 | 흔한 원인 |
|---|---|
| 애드센스가 코드를 못 찾는다고 함 | 코드를 특정 레이아웃이나 일부 페이지에만 넣음 |
| `ads.txt`를 못 찾음 | 파일을 하위 폴더에 둠, 또는 `www` 주소와 루트 주소가 따로 놂 |
| 게시자 ID가 안 맞음 | `ads.txt`에 `ca-pub-`를 그대로 씀(여기는 `pub-`부터) |
| 심사가 진행이 안 됨 | `robots.txt`에서 광고 봇까지 막음 |
| 사이트 소유 확인 실패 | 등록한 도메인(`www` 포함 여부)과 실제 열리는 주소가 다름 |

## 승인 전에 할 일, 승인 뒤에 할 일

**승인 전.** 코드는 넣어 두고 광고는 아직 안 나온다. 이때는 코드보다 **사이트 자체**가 중요하다. 내가 한 일은 [정책 위반 점검 글](/posts/adsense-policy-violation-checklist/)에 자세히 있다. 짧은 글 보강, 태그 페이지 검색 제외, 소개 페이지 연락처, 개인정보처리방침이다. 이 블로그의 [개인정보처리방침](/privacy/)에는 애드센스가 쓰는 쿠키와 맞춤 광고를 끄는 방법을 적어 두었다. 광고를 붙이는 사이트라면 이 안내는 미리 있어야 한다.

**승인 뒤.** 애드센스 화면에서 자동 광고를 켤지, 광고 단위를 직접 배치할지 정한다. 자동 광고는 `<head>` 스크립트 하나로 동작해서 지금 구조에 더할 게 없다. 직접 배치하려면 광고 단위 코드를 레이아웃이나 글에 넣어야 하는데, 이건 승인이 나고 실제 광고가 어떻게 붙는지 본 다음에 정할 생각이다. 승인 뒤에도 `ads.txt` 상태 경고가 없는지는 가끔 확인한다.

## 해 보니까

- 애드센스 코드는 **테마가 열어 둔 자리**(`metadata-hook.html`)에 넣자. 테마를 올려도 안 깨지고, `<head>`에 넣은 게 한 파일에 모인다.
- `ads.txt`는 저장소 맨 위에 두면 끝이다. 게시자 ID는 `pub-`로 시작하는 형태로 쓴다.
- 앱 광고를 하면 `app-ads.txt`도 같은 도메인 맨 위에. 내용은 `ads.txt`와 같은 한 줄이다.
- `robots.txt`로 봇을 막을 땐 **광고 봇이 같이 막히지 않았는지** 꼭 보자.
- 넣었다고 끝내지 말고 `curl`로 `<head>`, `ads.txt`, `robots.txt`를 실제 사이트에서 확인하자. 세 줄이면 된다.
