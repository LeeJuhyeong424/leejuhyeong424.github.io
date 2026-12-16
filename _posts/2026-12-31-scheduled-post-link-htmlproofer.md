---
title: "예약 글로 링크를 걸었더니 블로그 빌드가 멈췄다 — htmlproofer와 '링크는 과거로만' 규칙"
description: "이미 공개된 글에서 아직 날짜가 안 된 예약 글로 링크를 걸었더니 GitHub Actions의 htmlproofer가 '존재하지 않는 페이지'로 빌드를 막았다. Jekyll이 미래 날짜 글을 만들지 않아서 생긴 일이다. 고친 방법과, 올리기 전에 미리 잡는 확인 스크립트를 정리했다."
date: 2026-12-31 20:30:00 +0900
categories: [블로그 운영기]
tags: [jekyll, github-actions, htmlproofer, 예약발행, chirpy]
---

글을 몇 개 새로 쓰고 push했는데 블로그 배포가 실패했다. GitHub Actions 로그 마지막은 이랬다.

```
Checking 396 internal links
Ran on 162 files!

For the Links > Internal check, the following failures were found:

* At _site/posts/annual-leave-pay-no-night/index.html:1:
  internally linking to /posts/weekly-holiday-pay-conditions/, which does not exist

* At _site/posts/night-pay-how-to-calculate/index.html:1:
  internally linking to /posts/overtime-holiday-night-overlap/, which does not exist

HTML-Proofer found 2 failures!
```

"없는 페이지로 링크하고 있다." 그런데 두 글 다 분명히 `_posts` 폴더에 있다. 오타도 아니다.

## 원인: 미래 날짜 글은 아직 없는 페이지다

이 블로그는 글을 미리 써 두고 **날짜를 미래로** 적어 예약해 둔다. Jekyll은 기본으로 **오늘보다 미래 날짜인 글은 만들지 않는다.** 이 블로그는 GitHub Actions 예약 실행으로 한 시간에 세 번 빌드를 다시 돌려서, 날짜가 지난 글을 그때 만든다. 예약 발행이 이렇게 동작한다.

문제가 된 링크는 이런 모양이었다.

| 링크를 건 글 | 날짜 | 링크 대상 | 날짜 |
|---|---|---|---|
| 연차수당 글 | 12/11 (공개) | 주휴수당 글 | 12/18 (예약) |
| 야간수당 글 | 12/06 (공개) | 연장·휴일·야간 겹침 글 | 12/27 (예약) |

글 네 개를 같이 쓰면서 서로 이어 주려고 링크를 걸었다. 쓰는 나한테는 네 개가 다 있으니까 아무 이상이 없어 보였다. 그런데 사이트에는 **앞의 두 개만** 만들어지고, 뒤의 두 개는 아직 없다. 그래서 공개된 글이 없는 페이지를 가리키게 됐다.

htmlproofer가 이걸 막아 준 게 다행이다. 그냥 올라갔으면 독자가 링크를 눌렀을 때 404가 떴을 거다.

## htmlproofer가 뭔가

Chirpy 테마의 기본 배포 워크플로에 들어 있는 검사 도구다. Jekyll이 만든 `_site` 폴더의 HTML을 다 열어서 확인한다.

| 검사 | 내용 |
|---|---|
| Links | 내부 링크가 실제 있는 페이지를 가리키는지, `#제목` 링크가 그 페이지에 있는지 |
| Images | 그림 파일이 있는지, alt 글이 있는지 |
| Scripts | 불러오는 스크립트 파일이 있는지 |

하나라도 실패하면 배포를 안 한다. 깨진 사이트가 올라가는 걸 막는 마지막 문이다.

## 고친 방법

두 가지 방법이 있었다.

| 방법 | 장점 | 단점 |
|---|---|---|
| htmlproofer에서 그 링크를 예외로 둔다 | 링크 유지 | 그날까지 독자는 404를 봄 |
| 링크를 지우고 글로만 남긴다 | 깨진 링크 없음 | 그날이 지나면 다시 링크를 걸어야 함 |

검사를 끄는 건 고친 게 아니라 숨긴 거다. 그래서 두 번째로 했다. 링크 대신 "급여 계산 상식 카테고리의 주휴수당 글에서 따로 정리한다" 같은 문장으로 바꿨다. 카테고리 페이지는 이미 있으니까 독자가 찾아갈 수는 있다.

예약 글이 공개되면 다시 링크를 걸면 된다. 반대 방향, 즉 **나중 글에서 먼저 글로** 가는 링크는 처음부터 문제없다. 12/18 주휴수당 글이 12/11 연차수당 글을 가리키는 건 괜찮다.

## 규칙: 링크는 과거로만

정리하면 규칙은 한 줄이다.

> 글은 **자기보다 먼저 공개되는 글**에만 링크한다.

연재 글의 "다음 글"도 그래서 링크 없이 제목만 적어 왔다. 이번에는 연재가 아닌 글을 한꺼번에 쓰다가 이 규칙을 깜빡했다.

## 올리기 전에 미리 잡기

빌드가 실패하고 나서 알면 늦다. 빌드는 몇 분 걸리고, 그동안 다른 글도 같이 막힌다. 그래서 push 전에 돌려 볼 확인 스크립트를 만들었다.

```python
# 글이 자기보다 늦게 공개되는 글로 링크하는지 찾는다
import glob, re

posts = {}
for f in glob.glob("_posts/*.md"):
    text = open(f, encoding="utf-8").read()
    date = re.search(r"^date:\s*(\S+ \S+)", text, re.M).group(1)
    slug = re.sub(r"^\d{4}-\d{2}-\d{2}-|\.md$", "", f.split("/")[-1].split("\\")[-1])
    posts[slug] = (date, text, f)

for slug, (date, text, f) in posts.items():
    for target in re.findall(r"\]\(/posts/([^/)#]+)/?", text):
        if target in posts and posts[target][0] > date:
            print(f"{f}: {target} 는 {posts[target][0]}에 공개 → 지금은 링크 못 함")
```

하는 일은 단순하다.

1. 글마다 날짜와 주소(파일 이름에서 날짜를 뺀 부분)를 모은다.
2. 본문에서 `/posts/...` 링크를 다 찾는다.
3. 링크 대상의 날짜가 **내 날짜보다 늦으면** 알려 준다.

이 블로그는 주소가 `/posts/:title/`, 즉 파일 이름에서 날짜를 뺀 부분이라 이렇게 짝을 맞출 수 있다. 주소 규칙이 다르면 2번에서 맞추는 방법을 바꿔야 한다.

날짜는 `2026-12-11 20:30:00 +0900` 모양이라 글자 그대로 비교해도 순서가 맞다. 시간대가 다 `+0900`으로 같을 때만 그렇다. 시간대가 섞여 있으면 날짜로 바꿔서 비교해야 한다.

## 해 보니까

- 예약 발행을 쓰면 **"쓴 글"과 "사이트에 있는 글"이 다르다.** 링크는 사이트 기준으로 생각하자.
- 링크는 과거로만. 미래 글은 제목만 적고, 공개된 뒤에 링크를 건다.
- htmlproofer가 실패하면 검사를 끄지 말고 원인을 고치자. 독자한테 404를 보여 줄 뻔한 걸 막아 준 거다.
- 빌드에서 잡히는 건 push 전에 잡을 수 있다. 스크립트 하나면 된다.
