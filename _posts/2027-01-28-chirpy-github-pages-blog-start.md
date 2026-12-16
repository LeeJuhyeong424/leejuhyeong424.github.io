---
title: "Chirpy 테마로 GitHub 블로그 시작하기 — 저장소 만들기부터 첫 글까지, 지금 이 블로그 설정 그대로"
description: "chirpy-starter 템플릿으로 저장소를 만들고, _config.yml에서 꼭 바꿔야 하는 항목을 고치고, GitHub Actions로 배포하고, 첫 글을 쓰는 순서를 정리했다. 예시는 전부 지금 이 블로그에서 실제로 쓰는 파일이다."
date: 2027-01-28 20:30:00 +0900
categories: [블로그 운영기]
tags: [jekyll, chirpy, github-pages, github-actions, 블로그운영]
---

이 블로그는 GitHub Pages에 Jekyll, 테마는 Chirpy로 돌아간다. 지금까지 [예약 글 링크 때문에 빌드가 멈춘 일](/posts/scheduled-post-link-htmlproofer/)이나 [태그 페이지를 검색에서 뺀 일](/posts/tag-pages-noindex/)처럼 이미 돌아가는 블로그를 손본 이야기를 주로 썼다. 그런데 정작 **처음 어떻게 세웠는지**는 적어 둔 게 없었다.

그래서 처음부터 다시 정리한다. 남의 예시 대신 **지금 이 저장소에 실제로 있는 파일**을 기준으로 쓴다. 나중에 내가 블로그를 하나 더 만들 때 이 글만 보고 따라 할 수 있게 하는 게 목표다.

## 왜 GitHub Pages + Chirpy인가

이 블로그에서 실제로 쓰고 있는 것을 기준으로 보면 이유는 이렇다.

| 이유 | 이 블로그에서 실제로 쓰는 곳 |
|---|---|
| 글이 파일이다 | 글마다 마지막 수정일을 git 기록에서 뽑는다(`_plugins/posts-lastmod-hook.rb`) |
| `<head>`를 내가 고칠 수 있다 | 애드센스 코드, 네이버 사이트 확인 태그, 태그 페이지 noindex를 `_includes/metadata-hook.html` 한 파일에 넣었다 |
| 배포 과정을 내가 바꿀 수 있다 | 배포 파일에 예약 실행과 IndexNow 알림 단계를 붙였다 |
| 호스팅비가 없다 | 돈이 드는 건 도메인뿐이다 |

대신 빌드와 배포를 내가 이해해야 한다. 오류가 나면 Actions 로그를 직접 읽어야 한다.

Chirpy는 그 위에 얹는 Jekyll 테마다. 사이드바의 카테고리·태그·보관함 탭(`_tabs/`), 글 오른쪽 목차(`toc: true`), 앱처럼 설치되는 PWA(`pwa.enabled`)가 다 테마 기능이라 설정 한 줄로 켜고 끈다. 스타터 템플릿에 배포 파일까지 들어 있어서 배포 과정을 처음부터 짤 필요도 없다.

## 1. 저장소 만들기: 스타터 템플릿

Chirpy는 테마 저장소를 통째로 포크하는 방법과 **스타터(chirpy-starter)** 템플릿으로 시작하는 방법이 있다. 스타터 쪽이 훨씬 가볍다. 테마 코드는 gem으로 받아 쓰고, 내 저장소에는 설정과 글만 남는다.

1. GitHub에서 `cotes2020/chirpy-starter` 저장소를 연다.
2. 템플릿으로 새 저장소를 만드는 버튼을 누른다.
3. 저장소 이름을 **`<GitHub 아이디>.github.io`**로 한다.

이름이 중요하다. 이 이름이면 `https://<아이디>.github.io/` 바로 아래에 블로그가 열린다. 다른 이름이면 `https://<아이디>.github.io/<저장소이름>/`처럼 한 단계 아래로 들어가고, 그때는 `_config.yml`의 `baseurl`도 맞춰야 한다.

이 블로그 저장소의 첫 커밋을 열어 보면 스타터가 무엇을 주는지 보인다.

```bash
git show --stat --format='%ad %s' $(git rev-list --max-parents=0 HEAD)
```

| 파일 | 하는 일 |
|---|---|
| `_config.yml` | 사이트 설정 전부 |
| `Gemfile` | 테마(`jekyll-theme-chirpy`)와 검사 도구(`html-proofer`) |
| `.github/workflows/pages-deploy.yml` | 빌드·검사·배포 |
| `_tabs/` | 사이드바 메뉴(소개, 보관함, 카테고리, 태그) |
| `_posts/` | 글 넣는 곳(처음엔 빈 폴더) |
| `tools/run.sh` | 내 PC에서 미리 보기 |
| `assets/lib` | 정적 파일 묶음(git 서브모듈) |

`Gemfile`은 이렇게 생겼다. 테마 버전은 `~> 7.6`이라 7.x 안에서만 올라간다.

```ruby
gem "jekyll-theme-chirpy", "~> 7.6"
gem "html-proofer", "~> 5.0", group: :test
```

## 2. GitHub Pages 배포 방식을 Actions로

저장소를 만든 다음 저장소 설정의 Pages 화면에서 **배포 소스(Source)를 "GitHub Actions"**로 바꾼다. 기본값인 "브랜치에서 배포"로 두면 GitHub가 자체 Jekyll로 빌드하려 하는데, Chirpy는 그 환경을 전제로 만들어지지 않았다.

제대로 바뀌었는지는 화면 말고 명령으로도 볼 수 있다.

```bash
gh api repos/<아이디>/<아이디>.github.io/pages --jq '.build_type, .https_enforced'
```

이 블로그는 `workflow`, `true`가 나온다. `workflow`가 Actions 배포라는 뜻이다.

## 3. `_config.yml`에서 꼭 바꾸는 것

스타터의 `_config.yml`은 주석이 많아서 처음엔 다 바꿔야 할 것 같다. 실제로 꼭 바꾸는 건 몇 개 안 된다. 이 블로그의 값이다.

```yaml
theme: jekyll-theme-chirpy
lang: ko-KR
timezone: Asia/Seoul

title: 쭈꾸미블로그
tagline: 개발 기록 아카이빙 블로그
description: >-
  근태관리 급여 계산기를 처음부터 다시 만든 개발기 연재와 야간·연차·주휴수당 같은 급여 계산 상식, 블로그 운영 기록을 남기는 개인 개발 블로그입니다.

url: "https://leejuhyeong.pe.kr"
baseurl: ""

github:
  username: LeeJuhyeong424

social:
  name: chosinong
  email: # 연락받을 주소
  links:
    - https://github.com/LeeJuhyeong424

avatar: /assets/img/favicons/web-app-manifest-512x512.png
toc: true
paginate: 10
```

| 항목 | 왜 중요한가 |
|---|---|
| `lang` | 테마 안 `_data/locales`의 파일 이름과 같아야 버튼·날짜가 한국어로 나온다. 다르면 영어로 돌아간다 |
| `timezone` | 글 날짜를 어느 시간대로 볼지. 빠뜨리면 예약 시각이 9시간 어긋날 수 있다 |
| `title`, `description` | 검색 결과·공유 카드·피드에 쓰인다 |
| `url` | 사이트맵, canonical 주소, 피드 링크가 전부 이걸로 만들어진다. **끝에 `/`를 붙이지 않는다** |
| `baseurl` | `<아이디>.github.io` 저장소나 개인 도메인이면 빈 문자열 |
| `social.name` | 글 작성자와 하단 저작권 표시 |

글 주소 모양을 정하는 부분도 같이 봐 두면 좋다.

```yaml
defaults:
  - scope:
      path: ""
      type: posts
    values:
      layout: post
      toc: true
      permalink: /posts/:title/
```

`permalink: /posts/:title/`이라서 `_posts/2026-12-24-tag-pages-noindex.md`는 `/posts/tag-pages-noindex/`가 된다. **파일 이름에서 날짜를 뺀 부분**이 주소다. 글을 올린 뒤에 파일 이름을 바꾸면 주소가 바뀌어서 예전 링크가 깨진다.

`url`은 처음엔 `https://<아이디>.github.io`로 두고, 개인 도메인을 붙인 뒤에 바꾸면 된다. 도메인 연결은 다음 글에서 따로 정리한다.

## 4. GitHub Actions 배포 파일

스타터에 들어 있는 `.github/workflows/pages-deploy.yml`이 `main`에 push할 때마다 사이트를 만들어 올린다. 핵심 단계만 추리면 이렇다.

{% raw %}
```yaml
on:
  push:
    branches: [main, master]
  workflow_dispatch:

jobs:
  build:
    steps:
      - uses: actions/checkout@v7
        with:
          fetch-depth: 0
      - id: pages
        uses: actions/configure-pages@v6
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: 3.4
          bundler-cache: true
      - run: bundle exec jekyll b -d "_site${{ steps.pages.outputs.base_path }}"
        env:
          JEKYLL_ENV: "production"
      - run: |
          bundle exec htmlproofer _site \
            --disable-external \
            --ignore-urls "/^http:\/\/127.0.0.1/,/^http:\/\/0.0.0.0/,/^http:\/\/localhost/"
      - uses: actions/upload-pages-artifact@v5
  deploy:
    needs: build
    steps:
      - uses: actions/deploy-pages@v5
```
{% endraw %}

| 단계 | 하는 일 |
|---|---|
| checkout (`fetch-depth: 0`) | 저장소를 **기록 전체와 함께** 받는다. 마지막 수정일 플러그인이 git 기록을 읽어서 필요하다 |
| setup-ruby | Ruby를 깔고 gem을 받는다. `bundler-cache`로 다음부터 빨라진다 |
| jekyll b | `_site` 폴더에 사이트를 만든다. `JEKYLL_ENV=production`이어야 분석 코드 같은 운영용 부분이 켜진다 |
| htmlproofer | 깨진 내부 링크, 없는 그림을 찾는다. 하나라도 있으면 **배포 안 함** |
| upload / deploy | 만든 사이트를 Pages에 올린다 |

나는 여기에 두 가지를 더 붙였다. 하나는 **예약 실행**(`schedule`)이다. Jekyll은 날짜가 미래인 글을 만들지 않으니, 그 시각이 지나면 누군가 빌드를 다시 돌려 줘야 한다. 다른 하나는 새 글 주소를 검색엔진에 알리는 IndexNow 단계다. 예약 실행이 자주 밀려서 결국 Cloudflare Worker가 시각에 맞춰 빌드를 부르게 바꿨는데, 그 이야기는 [예약 글을 Worker가 올리게 한 글](/posts/series-26-blog-automation/)에 있다.

## 5. 글 쓰는 법

글은 `_posts/` 안에 `YYYY-MM-DD-주소.md` 이름으로 만든다. 맨 위에 앞머리(front matter)를 쓴다. 이 글의 앞머리가 그대로 예시다.

```yaml
---
title: "Chirpy 테마로 GitHub 블로그 시작하기"
description: "검색 결과와 공유 카드에 나올 한두 문장"
date: 2027-01-28 20:30:00 +0900
categories: [블로그 운영기]
tags: [jekyll, chirpy, github-pages]
---
```

| 항목 | 주의 |
|---|---|
| `date` | 시간대(`+0900`)까지 적는다. 이 시각이 지나야 사이트에 나온다 |
| `categories` | 대괄호 안 첫 번째가 상위 카테고리. 이 블로그는 하나만 쓴다 |
| `tags` | 소문자로 맞추는 게 좋다. 대소문자가 다르면 다른 태그 페이지가 생긴다 |
| `description` | 비우면 본문 앞부분이 대신 들어간다. 직접 쓰는 게 검색 결과에서 낫다 |

본문은 그냥 마크다운이다. Chirpy는 여기에 `{: .prompt-tip }` 같은 상자, 그림 캡션, Mermaid 그림 같은 걸 더 지원한다.

하나 조심할 건 **중괄호 두 개**다. Jekyll은 본문도 Liquid로 한 번 해석하기 때문에, 코드 예시에 GitHub Actions 식(`${ { ... } }` 모양)이나 Liquid 태그를 그대로 넣으면 빈칸이 되거나 빌드 오류가 난다. 그런 코드는 `raw` 태그로 감싸야 한다. 위 배포 파일 예시도 그렇게 감쌌다.

내 PC에서 먼저 보고 싶으면 Ruby와 Bundler를 깔고 이렇게 한다.

```bash
bundle install
bash tools/run.sh          # 개발 모드로 띄우기 (127.0.0.1:4000)
bash tools/run.sh -p       # 운영 모드로 띄우기
```

`tools/run.sh`는 결국 `bundle exec jekyll s -l`을 부르는 스크립트다. `-l`이 있어서 파일을 저장하면 브라우저가 알아서 새로 고친다. 날짜가 미래인 글까지 미리 보려면 `bundle exec jekyll s --future`로 띄우면 된다.

## 막히기 쉬운 곳

| 증상 | 흔한 원인 |
|---|---|
| 첫 배포 뒤 테마 없이 글자만 나옴 | Pages 배포 소스가 아직 "브랜치"로 되어 있음 |
| 글을 올렸는데 안 보임 | `date`가 미래이거나, 시간대 없이 써서 9시간 뒤로 잡힘 |
| 배포가 htmlproofer에서 멈춤 | 아직 없는 페이지(예약 글 등)로 링크함 |
| 화면 버튼이 영어 | `lang` 값이 테마 언어 파일 이름과 다름 |
| 링크·사이트맵 주소가 이상함 | `url` 끝에 `/`를 붙였거나 `baseurl`이 안 맞음 |
| 코드 예시 일부가 사라짐 | 중괄호를 Liquid가 먹음 → `raw`로 감싸기 |

htmlproofer에서 멈추는 건 짜증 나지만, 고장 난 사이트가 올라가는 걸 막아 준 거다. 검사를 끄지 말고 원인을 고치는 게 맞다.

## 확인 방법

배포가 됐는지는 Actions 기록과 실제 응답 두 가지로 본다.

```bash
gh run list -L 3
curl -sI https://leejuhyeong.pe.kr/ | grep -iE "^HTTP|last-modified"
```

`gh run list`에서 마지막 실행이 `success`이고, `last-modified` 시각이 방금 push한 시각 근처면 새 사이트가 올라간 거다. 새 글은 주소를 직접 열어 200이 나오는지 본다.

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://leejuhyeong.pe.kr/posts/<주소>/
```

## 해 보니까

- 스타터 템플릿으로 시작하면 저장소에는 **설정과 글만** 남는다. 테마 업데이트는 `Gemfile` 버전으로 받는다.
- 꼭 바꿀 설정은 `lang`, `timezone`, `title`, `description`, `url`, `baseurl`, `social` 정도다. 나머지는 필요해질 때 바꾸면 된다.
- 글 주소는 **파일 이름**에서 나온다. 처음에 잘 정하고 나중에 바꾸지 않는다.
- 배포는 push 한 번이면 되지만, 그 사이에 htmlproofer라는 문이 하나 있다. 실패하면 그 문이 일을 한 거다.
- 테마 파일을 직접 고치기보다 테마가 열어 둔 자리(`_includes/metadata-hook.html` 같은 곳)를 쓰면 테마를 올려도 안 깨진다. 애드센스 코드도 거기에 넣었는데, 그건 따로 정리하겠다.
