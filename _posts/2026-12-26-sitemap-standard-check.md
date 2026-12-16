---
title: "사이트맵 국제 표준(sitemaps.org)대로 되어 있을까 — 형식은 맞았는데 넣으면 안 되는 페이지가 들어 있었다"
description: "블로그 sitemap.xml을 sitemaps.org 0.9 규격에 맞춰 하나씩 점검했다. XML 선언, 이름공간, 전체 주소, lastmod 날짜 형식, 크기 제한, robots.txt 등록은 다 맞았다. 문제는 형식이 아니라 내용이었다. noindex를 붙인 태그 페이지 120개가 사이트맵에 남아 있었다."
date: 2026-12-26 11:05:00 +0900
categories: [블로그 운영기]
tags: [사이트맵, sitemap, seo, 검색엔진, jekyll, 블로그운영]
---

[Bing 권장 사항을 고치다가](/posts/bing-webmaster-recommendations/) 사이트맵에 태그 페이지가 잔뜩 남아 있는 걸 봤다. 태그 페이지는 [검색에서 빼도록 noindex를 붙여 둔](/posts/tag-pages-noindex/) 페이지다. 그걸 보고 나니 궁금해졌다. 사이트맵 자체는 표준대로 만들어지고 있는 걸까?

사이트맵은 테마가 쓰는 jekyll-sitemap 플러그인이 알아서 만든다. 내가 직접 만든 적이 없으니, 한 번은 규격과 맞춰 봐야 할 것 같았다.

## 사이트맵 표준은 하나다

사이트맵 형식은 구글, Bing, 야후가 함께 정한 **sitemaps.org 프로토콜 0.9**가 사실상 국제 표준이다. 네이버 서치어드바이저도 같은 형식을 받는다. 핵심 규칙은 이렇다.

| 규칙 | 내용 |
|---|---|
| 인코딩 | UTF-8 |
| 뿌리 요소 | `<urlset>`, 이름공간 `http://www.sitemaps.org/schemas/sitemap/0.9` |
| 주소 | `<url><loc>`에 **프로토콜부터 시작하는 전체 주소** |
| 날짜 | `<lastmod>`는 W3C 날짜 형식(예: `2026-12-16` 또는 `2026-12-16T10:38:05+09:00`) |
| 크기 | 파일 하나에 주소 5만 개, 50MB까지 |
| 알리기 | `robots.txt`에 `Sitemap:` 줄, 또는 각 검색엔진 도구에 제출 |

`<changefreq>`, `<priority>`는 규격에 있지만 선택이다. 구글은 이 두 값을 쓰지 않는다고 밝히고 있어서 없어도 상관없다.

## 실제 사이트맵을 받아서 확인

```bash
curl -s https://leejuhyeong.pe.kr/sitemap.xml -o sitemap.xml
head -c 300 sitemap.xml
```

맨 앞은 이렇게 시작한다.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.sitemaps.org/schemas/sitemap/0.9 http://www.sitemaps.org/schemas/sitemap/0.9/sitemap.xsd"
  xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
<url>
<loc>https://leejuhyeong.pe.kr/posts/series-01-why-rebuild/</loc>
<lastmod>2026-11-29T11:40:28+09:00</lastmod>
</url>
```

나머지는 파이썬으로 하나씩 셌다. XML로 읽히는지, 주소가 전부 내 도메인으로 시작하는지, 날짜 형식이 맞는지를 봤다.

| 확인 | 결과 |
|---|---|
| 맨 앞 XML 선언, UTF-8, BOM 없음 | 맞음 |
| 이름공간 | 맞음 |
| 주소 | 161개 전부 `https://leejuhyeong.pe.kr/`로 시작 |
| `lastmod` | 36개 있음, 전부 W3C 형식 |
| 크기 | 161개, 약 14KB |
| `robots.txt`의 `Sitemap:` 줄 | 있음 |

**형식은 흠잡을 데가 없었다.** 플러그인이 표준대로 잘 만들고 있었다.

`lastmod`가 161개 중 36개에만 있는 것도 문제는 아니다. 선택 항목이고, 글과 탭처럼 날짜를 알 수 있는 페이지에만 붙는다. 글의 `lastmod`는 git 기록에서 마지막 수정 시각을 뽑아 넣는 플러그인 덕분에 실제로 고친 날짜다. 구글은 `lastmod`가 **꾸준히 정확할 때만** 참고한다고 하니, 날짜를 억지로 매일 바꾸지 않는 게 중요하다.

## 문제는 내용이었다

주소를 종류별로 나눠 보니 이랬다.

| 종류 | 수 |
|---|---:|
| 태그 페이지 | 120 |
| 글 | 31 |
| 탭·첫 화면 | 5 |
| 카테고리 | 2 |
| 목록 2~4쪽 | 3 |

사이트맵의 3분의 2 이상이 **noindex를 붙인 태그 페이지**였다. 구글은 사이트맵에 **검색 결과에 나오기를 바라는 대표 주소만** 넣으라고 안내한다. 사이트맵에 넣는 건 "이 페이지 봐 주세요"라는 뜻인데, 페이지를 열면 "검색에 넣지 마세요"라고 적혀 있으니 신호가 서로 부딪친다.

| 페이지 | 페이지 안 신호 | 사이트맵 신호 |
|---|---|---|
| 태그 | noindex | 봐 주세요 |
| 목록 2쪽부터 | noindex | 봐 주세요 |

## 고친 것

빌드할 때 태그 페이지와 목록 2쪽부터에 `sitemap: false`를 붙이는 작은 플러그인을 넣었다. 자세한 코드는 Bing 글에 적었다. 이렇게 하면 사이트맵에는 글, 탭, 첫 화면, 카테고리만 남는다.

사이트맵 주소는 그대로라서 검색엔진에 다시 제출할 필요는 없다. 구글, Bing, 네이버 모두 등록된 사이트맵을 주기적으로 다시 읽어 간다. 다만 네이버는 RSS만 등록하고 사이트맵은 등록하지 않았다면, 서치어드바이저에서 사이트맵을 한 번 제출해 두는 게 좋다.

## 확인 방법

배포 뒤에 이렇게 세어 보면 된다.

```bash
curl -s https://leejuhyeong.pe.kr/sitemap.xml | grep -c "<loc>"
curl -s https://leejuhyeong.pe.kr/sitemap.xml | grep -c "/tags/"
```

두 번째 숫자가 `/tags/` 탭 하나만 남으면(1) 제대로 빠진 거다.

## 해 보니까

- 사이트맵 **형식**은 플러그인이 표준대로 잘 만든다. 직접 고칠 일은 거의 없다.
- 볼 건 **내용**이다. noindex 페이지, 다른 주소로 넘어가는 페이지, 중복 페이지가 들어 있지 않은지.
- `lastmod`는 정확해야 의미가 있다. 실제로 고친 날짜만 들어가게 두자.
- 사이트맵 주소가 같으면 다시 제출할 필요는 없다. 처음 등록이 안 된 곳에만 한 번 제출하면 된다.
