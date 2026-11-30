"""새로 공개됐거나 바뀐 글만 IndexNow로 알린다(Bing·네이버 등). 비밀값 없음 — 키는 원래 공개하는 파일.

  python indexnow.py diff <옛 sitemap> <새 sitemap>   → 보낼 글 주소를 JSON 한 줄로 출력
  URLS='[...]' python indexnow.py send                → 열리는 글(200)만 보냄
"""
import json, os, re, sys, time, urllib.error, urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

HOST = "leejuhyeong.pe.kr"
PREFIX = f"https://{HOST}/posts/"
UA = {"User-Agent": "blog-indexnow"}


def load(path):
    out = {}
    for u in ET.parse(path).getroot():
        v = {c.tag.split("}")[-1]: (c.text or "").strip() for c in u}
        if v.get("loc", "").startswith(PREFIX):
            out[v["loc"]] = v.get("lastmod", "")
    return out


def diff(old, new):
    try:
        before = load(old)
    except (OSError, ET.ParseError):
        before = {}
    if not before:  # 지금 주소 목록을 못 받았으면 전부 새 글로 보일 수 있어 보내지 않음
        print("옛 sitemap을 못 읽어 건너뜀", file=sys.stderr)
        return []
    return [u for u, m in load(new).items() if before.get(u) != m]


def status(req):
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.status
    except urllib.error.HTTPError as e:
        return e.code
    except OSError:
        return 0


def send(urls):
    urls = [u for u in urls if u.startswith(PREFIX)]
    ok = []
    for _ in range(6):  # 배포가 퍼질 때까지 최대 1분쯤
        ok = [u for u in urls if status(urllib.request.Request(u, headers=UA)) == 200]
        if len(ok) == len(urls):
            break
        time.sleep(10)
    for u in urls:
        print(("보냄 " if u in ok else "안 열려서 뺌 ") + u)
    if not ok:
        return 1
    key = next(p.stem for p in Path(".").glob("*.txt") if re.fullmatch(r"[0-9a-f]{32}", p.stem))
    body = {"host": HOST, "key": key, "keyLocation": f"https://{HOST}/{key}.txt", "urlList": ok}
    code = status(urllib.request.Request(
        "https://api.indexnow.org/indexnow", data=json.dumps(body).encode(),
        headers={**UA, "Content-Type": "application/json; charset=utf-8"}))
    print(f"IndexNow 응답 {code} ({len(ok)}개)")
    return 0 if code in (200, 202) and len(ok) == len(urls) else 1


if __name__ == "__main__":
    if sys.argv[1] == "diff":
        print(json.dumps(diff(sys.argv[2], sys.argv[3])))
    else:
        sys.exit(send(json.loads(os.environ["URLS"])))
