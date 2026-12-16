---
title: "네이버 서치어드바이저 등록하다 'RSS 형식이 올바르지 않습니다' — Atom 피드를 RSS 2.0 본문 전체로 바꾼 이야기"
description: "네이버 서치어드바이저에 블로그를 등록하고 RSS를 제출했더니 '사이트맵/RSS 형식이 올바르지 않습니다'가 떴다. 테마 기본 피드는 요약만 담은 Atom이었다. 구글·Bing·네이버가 공통으로 읽는 RSS 2.0으로, 본문 전체와 절대 주소를 담게 새로 만들고 자동 발견 링크까지 넣었다."
date: 2027-01-07 20:30:00 +0900
categories: [블로그 운영기]
tags: [네이버, 서치어드바이저, rss, 피드, jekyll, 블로그운영]
---

솔직히 네이버 서치어드바이저는 등록할 생각이 없었다. 요즘 블로그 검색은 구글이 대부분이라고 생각했고, Bing·네이버 쪽은 [IndexNow](/posts/indexnow-not-instant-crawl/)로 새 글을 알리고 있었으니까. 그래도 한국어 블로그인데 네이버에 안 나오는 건 아깝다 싶어서 등록하기로 했다.

사이트 소유 확인까지는 금방 끝났다. 막힌 건 RSS 제출이었다.

## 1. 사이트 소유 확인

서치어드바이저에 사이트를 추가하면 소유를 확인하는 방법을 고르게 한다. 나는 **HTML 메타 태그** 방식을 골랐다. 네이버가 준 태그 한 줄을 모든 페이지 `<head>`에 넣으면 된다.

Chirpy 테마는 `<head>`에 무언가 더할 자리로 `_includes/metadata-hook.html`을 열어 두었다. 이미 애드센스 코드와 태그 페이지 noindex가 들어 있는 파일이라, 여기에 한 줄을 더 넣었다.

```html
<meta name="naver-site-verification" content="(네이버가 준 값)" />
```

배포하고 서치어드바이저에서 확인 버튼을 누르니 바로 통과했다.

## 2. RSS 제출: 형식이 올바르지 않습니다

다음은 RSS 제출이다. Chirpy는 `/feed.xml`에 피드를 만들어 준다. 그 주소를 넣었더니 이런 메시지가 떴다.

> 사이트맵/RSS 형식이 올바르지 않습니다.

피드를 직접 받아서 열어 봤다.

```bash
curl -s https://leejuhyeong.pe.kr/feed.xml | head -c 400
```

| 확인 | 테마 기본 피드 |
|---|---|
| 형식 | **Atom** (`<feed>`) |
| 맨 앞 | XML 선언(`<?xml ...?>`) 없이 바로 `<feed>`로 시작 |
| 본문 | 요약(`<summary>`)만, `<content>`는 주소만 있고 내용은 빔 |

네이버는 피드 형식에 대한 공식 상세 문서를 찾기 어려웠다. 다만 Atom 피드를 "형식이 올바르지 않다"고 거절했으니, 가장 널리 쓰이는 형식으로 바꾸는 게 맞다고 판단했다.

## 3. 어떤 형식이 '공통'인가

여러 검색엔진이 받는 형식을 정리하면 이렇다.

| 검색엔진 | 받는 피드 |
|---|---|
| 구글 | RSS 2.0, Atom 1.0 |
| Bing | RSS 2.0, Atom |
| 네이버 | RSS 2.0 (Atom은 이번에 거절됨) |

모두가 받는 건 **RSS 2.0**이다. 그래서 테마 피드를 RSS 2.0으로 덮어쓰기로 했다. 바꾸는 김에 이것들도 챙겼다.

- **맨 앞에 XML 선언**: 첫 바이트부터 `<?xml version="1.0" encoding="UTF-8"?>`
- **본문 전체**: 요약 대신 글 전체를 `<description>`에 CDATA로
- **절대 주소**: 글 안의 `/assets/...`, `/posts/...` 같은 주소를 `https://leejuhyeong.pe.kr/...`로. 피드는 다른 곳에서 읽히니 상대 주소가 깨진다
- **글마다 `pubDate`, `guid`**: 구글은 피드의 각 항목에 날짜가 있어야 바뀐 걸 잘 알아본다고 안내한다
- **최근 10편만**: 피드는 "최근에 바뀐 것"을 알리는 용도고, 전체 목록은 사이트맵이 맡는다

## 4. 새 피드

`assets/feed.xml`을 만들어 테마 피드를 덮었다. 핵심만 보면 이렇다.

{% raw %}
```liquid
---
layout: null
permalink: /feed.xml
---
{%- assign base = site.url | append: site.baseurl -%}
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
<channel>
<title>{{ site.title | xml_escape }}</title>
<link>{{ base }}/</link>
<atom:link href="{{ base }}/feed.xml" rel="self" type="application/rss+xml"/>
{%- for post in site.posts limit: 10 %}
{%- assign body = post.content
  | replace: 'src="/', 'src="__BASE__/'
  | replace: 'href="/', 'href="__BASE__/'
  | replace: '__BASE__', base
  | replace: ']]>', ']]]]><![CDATA[>' %}
<item>
<title>{{ post.title | xml_escape }}</title>
<link>{{ post.url | absolute_url }}</link>
<guid isPermaLink="true">{{ post.url | absolute_url }}</guid>
<pubDate>{{ post.date | date_to_rfc822 }}</pubDate>
<description><![CDATA[{{ body }}]]></description>
</item>
{%- endfor %}
</channel>
</rss>
```
{% endraw %}

몇 가지 신경 쓴 곳이 있다.

| 부분 | 이유 |
|---|---|
| `{%- assign -%}`의 `-` | 앞뒤 공백·줄바꿈을 지워서 XML 선언이 **첫 줄 맨 앞**에 오게 |
| `__BASE__`로 한 번 거쳐 바꾸기 | `href="/`를 바로 절대 주소로 바꾸면, 바뀐 주소 안의 `/`가 다시 바뀌는 일을 막으려고 |
| `]]>` 바꾸기 | 본문에 `]]>`가 있으면 CDATA가 중간에 끝나 버림 |

그리고 페이지 `<head>`에 피드가 어디 있는지 알려 주는 **자동 발견 링크**도 넣었다.

{% raw %}
```html
<link rel="alternate" type="application/rss+xml" title="{{ site.title | escape }}" href="{{ '/feed.xml' | absolute_url }}">
```
{% endraw %}

## 5. 확인

배포한 뒤 실제 피드를 받아서 확인했다.

| 확인 | 결과 |
|---|---|
| 첫 바이트 | `<?xml version="1.0" encoding="UTF-8"?>` |
| XML로 읽히나 | 읽힘, 뿌리는 `<rss>` |
| 항목 수 | 10 |
| 본문 | 글 전체(첫 글 기준 4천 자 넘음) |
| 앞에 `/`만 붙은 주소 | 0개 |

이 상태로 네이버에 다시 제출하니 이번에는 받아 줬다. Bing에도 같은 피드를 다시 제출했고, 구글은 사이트맵으로 충분해서 따로 손대지 않았다.

## 해 보니까

- 여러 검색엔진에 피드를 낼 거면 **RSS 2.0**이 가장 무난하다.
- XML 선언은 **첫 바이트**에 와야 한다. Liquid 템플릿이면 공백 지우기(`-`)를 꼭 챙기자.
- 피드는 다른 곳에서 읽힌다. 글 안의 상대 주소를 **절대 주소로** 바꿔야 그림과 링크가 안 깨진다.
- 전체 주소 목록은 사이트맵, 최근 변화는 피드. 둘을 같이 내는 게 좋다.
