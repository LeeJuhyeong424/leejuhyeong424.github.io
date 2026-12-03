# 쭈꾸미블로그

개발하면서 겪은 일과 메모를 남기는 블로그입니다.

🔗 **https://leejuhyeong.pe.kr**

- [Jekyll](https://jekyllrb.com/) + [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy/) 테마([chirpy-starter](https://github.com/cotes2020/chirpy-starter) 기반)
- GitHub Actions로 빌드해서 GitHub Pages에 배포(`CNAME` = leejuhyeong.pe.kr)

## 폴더 구조

```
.
├── _config.yml                 # 사이트 설정(시간대 Asia/Seoul, 글 주소 /posts/:title/)
├── _posts/                     # 글 (YYYY-MM-DD-주소이름.md)
├── _tabs/                      # 사이드바 탭 (about, archives, categories, tags, privacy)
├── _data/                      # 연락처·공유 버튼 설정
├── _plugins/                   # 글 수정 시각(last_modified_at)을 git 기록에서 가져오는 플러그인
├── assets/img/posts/           # 글 그림 (salary-calc/ = 급여 계산기 개발기)
├── tools/run.sh, tools/test.sh # 로컬 실행·검사
├── <32자리>.txt                # IndexNow 키 파일(원래 공개하는 파일)
└── .github/
    ├── workflows/pages-deploy.yml  # 빌드·검사·배포·IndexNow
    ├── scripts/indexnow.py         # 새 글·바뀐 글 고르기, IndexNow로 알리기
    └── blog-scheduler.js           # 예약 글 시각에 빌드를 요청하는 Cloudflare Worker 코드 사본(_posts를 직접 읽음)
```

## 글 쓰기

`_posts/`에 `YYYY-MM-DD-주소이름.md`를 만듭니다. 글 주소는 `https://leejuhyeong.pe.kr/posts/주소이름/`이 됩니다.

```markdown
---
title: 글 제목
description: 검색·미리보기에 나오는 한두 문장 요약
date: 2026-12-10 10:17:42 +0900
categories: [상위카테고리]
tags: [태그1, 태그2]
image:
  path: /assets/img/posts/폴더/그림.png
  alt: 그림 설명
---

본문(마크다운)
```

그림은 `assets/img/posts/` 아래에 넣고 `/assets/img/posts/...`로 씁니다.

## 배포

`.github/workflows/pages-deploy.yml`이 아래 때에 돕니다.

| 언제 | 설명 |
|---|---|
| `main`에 push | `README.md`·`LICENSE`·`.gitignore`만 바뀐 push는 건너뜀 |
| 예약 실행 | 매시 7·27·47분(cron). GitHub 예약 실행은 늦어지거나 빠질 수 있음 |
| 수동 실행 | Actions 탭 또는 `gh workflow run pages-deploy.yml` |

하는 일: Jekyll 빌드 → `htmlproofer`로 링크·HTML 검사(외부 링크 제외) → Pages 배포 → 새 글·바뀐 글을 IndexNow로 알림.

### IndexNow (새 글 알림)

- 빌드 때 지금 공개된 `sitemap.xml`과 새로 만든 `sitemap.xml`을 비교해서, `/posts/` 글 중 새로 생기거나 `lastmod`가 바뀐 주소만 고릅니다(`indexnow.py diff`).
- 배포가 끝나면 그 주소가 실제로 열리는지(200) 확인하고, 열리는 것만 `api.indexnow.org`로 보냅니다(`indexnow.py send`).
- 옛 sitemap을 못 받으면 보내지 않습니다(전부 새 글로 보이는 것을 막음). 이 단계가 실패해도 배포는 성공으로 남습니다.

## 예약 글

- `date`를 앞으로의 시각으로 적으면 그 시각이 지나기 전까지는 빌드에 들어가지 않습니다. **그 시각 뒤에 빌드가 한 번 더 돌아야** 공개됩니다.
- GitHub 예약 실행이 몇 시간씩 밀릴 때가 있어서, Cloudflare Worker(`blog-scheduler`)가 10분마다 깨어나 지난 20분 안에 예약 시각이 지난 글이 있으면 이 워크플로를 실행해 달라고 요청합니다.
- Worker는 예약 시각 목록을 따로 갖고 있지 않습니다. 깨어날 때마다 `_posts`에서 **오늘·어제(한국 날짜) 파일**을 찾아 머리말 `date:`를 읽습니다. 그래서 파일 이름의 날짜와 `date`의 날짜가 같아야 합니다.
- 저장소의 `.github/blog-scheduler.js`는 Cloudflare에 배포된 Worker 코드의 **사본**입니다. Worker 동작을 바꿀 때만 사본을 고친 뒤 Cloudflare에도 같은 내용을 올립니다.
- Worker 주소를 열면 오늘·내일 예약 글과 읽은 시각을 보여 줍니다(빌드 요청은 하지 않음).

**새 예약 글을 쓸 때**

1. 파일 이름 날짜와 같은 날로 글의 `date`에 공개 시각(한국 시각, `+0900`)을 적습니다.
2. `main`에 올립니다. Worker는 고치지 않습니다.

## 연재 "급여 계산기 개발기"

- 카테고리 `[급여 계산기 개발기]`, 제목은 `"[급여 계산기 개발기 #번호] 제목"`.
- 파일 이름: `YYYY-MM-DD-series-NN-주소이름.md` (번호 두 자리. 예: `2026-12-28-series-41-save-order.md`). 초기 글 몇 개는 이 규칙 전 이름을 그대로 씁니다.
- 그림: `assets/img/posts/salary-calc/`.
- 글 첫머리: `[지난 글](/posts/앞-글-주소이름/)` 링크.
- 글 끝: `**다음 글:** 다음 글 제목`. 새 글을 쓰면 바로 앞 글의 이 줄을 새 글 제목으로 맞춥니다.

## 로컬에서 실행

```bash
bundle install
bash tools/run.sh     # = bundle exec jekyll s -l
```

브라우저에서 `http://127.0.0.1:4000`으로 봅니다. `bash tools/test.sh`는 운영 모드로 빌드한 뒤 `htmlproofer`로 검사합니다.

## 라이선스

이 저장소는 [MIT License](LICENSE)를 따르며, 테마 원저작권은 [Cotes Chung](https://github.com/cotes2020)에게 있습니다.
