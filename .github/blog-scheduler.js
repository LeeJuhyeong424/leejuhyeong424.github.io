// blog-scheduler: 블로그 예약 글 시각에 GitHub Pages 빌드를 요청한다.
// GitHub 예약 실행(schedule)이 몇 시간씩 밀려서 대신 쓴다. 10분마다 깨어나 확인.
// 비밀값 GITHUB_TOKEN: 블로그 저장소 하나, Actions 읽기·쓰기만 있는 토큰(관리자님이 넣음).
// 예약 시각 목록을 따로 적지 않는다: _posts에서 오늘·어제(KST) 날짜 파일을 찾아 머리말 date:를 읽는다.
// → 새 글을 써도 이 Worker는 고칠 필요 없음.
const REPO = "LeeJuhyeong424/leejuhyeong424.github.io";
const WORKFLOW = "pages-deploy.yml";
const WINDOW_MIN = 20; // 지난 20분 안에 예약 시각이 있으면 요청(한 번 빠져도 다음 깨어날 때 다시)
const UA = "blog-scheduler";

function kstDay(ms) {
  return new Date(ms + 9 * 3600 * 1000).toISOString().slice(0, 10);
}

async function postNames(days, token) {
  // 토큰이 있으면 붙여서(이름 없이 부르면 같은 IP끼리 시간당 60번 제한), 안 되면 토큰 없이 한 번 더.
  const url = `https://api.github.com/repos/${REPO}/contents/_posts?ref=main`;
  const base = { Accept: "application/vnd.github+json", "User-Agent": UA };
  let res = await fetch(url, { headers: token ? { ...base, Authorization: `Bearer ${token}` } : base });
  if (!res.ok && token) res = await fetch(url, { headers: base });
  if (!res.ok) throw new Error(`글 목록 ${res.status}`);
  const list = await res.json();
  return list.map((f) => f.name).filter((n) => days.some((d) => n.startsWith(d)) && n.endsWith(".md"));
}

async function postTime(name) {
  const res = await fetch(`https://raw.githubusercontent.com/${REPO}/main/_posts/${encodeURIComponent(name)}`, {
    headers: { "User-Agent": UA },
  });
  if (!res.ok) return null;
  const head = (await res.text()).slice(0, 2000);
  const m = head.match(/^date:\s*(\d{4}-\d{2}-\d{2})[ T](\d{2}:\d{2}(?::\d{2})?)\s*([+-]\d{2}):?(\d{2})/m);
  if (!m) return null;
  const t = Date.parse(`${m[1]}T${m[2].length === 5 ? m[2] + ":00" : m[2]}${m[3]}:${m[4]}`);
  return Number.isNaN(t) ? null : t;
}

async function todaysTimes(now, token) {
  const days = [...new Set([kstDay(now), kstDay(now - WINDOW_MIN * 60 * 1000)])];
  const names = await postNames(days, token);
  const out = [];
  for (const n of names) {
    const t = await postTime(n);
    if (t !== null) out.push({ name: n, t });
  }
  return out;
}

async function dispatch(env) {
  const res = await fetch(`https://api.github.com/repos/${REPO}/actions/workflows/${WORKFLOW}/dispatches`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${env.GITHUB_TOKEN}`,
      Accept: "application/vnd.github+json",
      "X-GitHub-Api-Version": "2022-11-28",
      "User-Agent": UA,
    },
    body: JSON.stringify({ ref: "main" }),
  });
  return res.status; // 204 = 성공
}

export default {
  async scheduled(event, env, ctx) {
    const now = event.scheduledTime;
    const from = now - WINDOW_MIN * 60 * 1000;
    const hits = (await todaysTimes(now, env.GITHUB_TOKEN)).filter((p) => p.t + 60 * 1000 > from && p.t + 60 * 1000 <= now);
    if (hits.length === 0) return;
    if (!env.GITHUB_TOKEN) { console.log("GITHUB_TOKEN 없음"); return; }
    const status = await dispatch(env);
    console.log(`예약 글 ${hits.map((h) => h.name).join(", ")} → 빌드 요청 ${status}`);
  },
  // 시험용: 주소를 열면 오늘·내일 예약 글만 보여 준다(빌드 요청은 하지 않음).
  async fetch(req, env) {
    const now = Date.now();
    let body;
    try {
      const days = [kstDay(now), kstDay(now + 24 * 3600 * 1000)];
      const names = await postNames(days, env.GITHUB_TOKEN);
      const lines = [];
      for (const n of names) {
        const t = await postTime(n);
        lines.push(`${n} → ${t === null ? "시각 못 읽음" : new Date(t + 9 * 3600 * 1000).toISOString().slice(0, 19).replace("T", " ") + " KST"}`);
      }
      body = `오늘·내일 글:\n${lines.join("\n") || "없음"}`;
    } catch (e) {
      body = `글 목록 읽기 실패: ${e.message}`;
    }
    return new Response(`blog-scheduler 동작 중(글 목록 자동)\n토큰: ${env.GITHUB_TOKEN ? "있음" : "없음"}\n${body}\n`, {
      headers: { "content-type": "text/plain; charset=utf-8" },
    });
  },
};
