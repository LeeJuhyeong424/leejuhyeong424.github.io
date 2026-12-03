// blog-scheduler: 블로그 예약 글 시각에 GitHub Pages 빌드를 요청한다.
// GitHub 예약 실행(schedule)이 몇 시간씩 밀려서 대신 쓴다. 10분마다 깨어나 확인.
// 비밀값 GITHUB_TOKEN: 블로그 저장소 하나, Actions 읽기·쓰기만 있는 토큰(관리자님이 넣음).
// 새 예약 글을 쓰면 아래 POSTS에 시각(KST)을 더한다.
const REPO = "LeeJuhyeong424/leejuhyeong424.github.io";
const WORKFLOW = "pages-deploy.yml";
const WINDOW_MIN = 20; // 지난 20분 안에 예약 시각이 있으면 요청(한 번 빠져도 다음 깨어날 때 다시)

const POSTS = [
  "2026-11-29T11:40:28+09:00", "2026-11-29T18:41:43+09:00",
  "2026-11-30T09:19:18+09:00", "2026-11-30T21:14:33+09:00",
  "2026-12-01T09:23:29+09:00", "2026-12-01T20:37:14+09:00",
  "2026-12-02T09:43:05+09:00", "2026-12-02T19:12:48+09:00",
  "2026-12-03T10:26:05+09:00", "2026-12-03T19:38:34+09:00",
  "2026-12-04T10:27:14+09:00", "2026-12-04T20:43:38+09:00",
  "2026-12-05T11:08:52+09:00", "2026-12-05T20:37:12+09:00",
  "2026-12-06T10:54:36+09:00", "2026-12-06T19:52:41+09:00",
  "2026-12-07T10:26:08+09:00", "2026-12-07T20:47:18+09:00",
  "2026-12-08T12:27:11+09:00", "2026-12-08T21:23:41+09:00",
  "2026-12-09T09:05:49+09:00", "2026-12-09T20:16:52+09:00",
  "2026-12-10T10:17:42+09:00", "2026-12-11T10:42:09+09:00",
  "2026-12-12T10:08:37+09:00", "2026-12-13T10:33:51+09:00",
  "2026-12-14T10:21:16+09:00",
  "2026-12-15T10:12:37+09:00",
  "2026-12-16T10:38:05+09:00",
  "2026-12-17T10:04:51+09:00",
  "2026-12-18T10:27:44+09:00",
  "2026-12-19T10:16:22+09:00",
  "2026-12-20T10:31:09+09:00",
  "2026-12-21T10:09:48+09:00",
  "2026-12-22T10:24:13+09:00",
  "2026-12-23T10:41:27+09:00",
  "2026-12-24T10:18:36+09:00",
  "2026-12-25T10:37:09+09:00",
  "2026-12-26T10:22:51+09:00",
  "2026-12-27T10:45:14+09:00",
  "2026-12-28T10:29:46+09:00",
  "2026-12-29T10:13:22+09:00",
  "2026-12-30T10:34:17+09:00",
  "2026-12-31T10:08:52+09:00",
  "2027-01-01T10:21:45+09:00",
  "2027-01-02T10:27:31+09:00",
];

function due(now) {
  const from = now - WINDOW_MIN * 60 * 1000;
  return POSTS.filter((p) => {
    const t = Date.parse(p) + 60 * 1000; // 예약 시각 1분 뒤부터
    return t > from && t <= now;
  });
}

async function dispatch(env) {
  const res = await fetch(`https://api.github.com/repos/${REPO}/actions/workflows/${WORKFLOW}/dispatches`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${env.GITHUB_TOKEN}`,
      Accept: "application/vnd.github+json",
      "X-GitHub-Api-Version": "2022-11-28",
      "User-Agent": "blog-scheduler",
    },
    body: JSON.stringify({ ref: "main" }),
  });
  return res.status; // 204 = 성공
}

export default {
  async scheduled(event, env, ctx) {
    const hits = due(event.scheduledTime);
    if (hits.length === 0) return;
    if (!env.GITHUB_TOKEN) { console.log("GITHUB_TOKEN 없음"); return; }
    const status = await dispatch(env);
    console.log(`예약 글 ${hits.join(", ")} → 빌드 요청 ${status}`);
  },
  // 시험용: 주소를 열면 다음 예약 시각만 보여 준다(빌드 요청은 하지 않음).
  async fetch(req, env) {
    const now = Date.now();
    const next = POSTS.find((p) => Date.parse(p) > now) || "없음";
    return new Response(`blog-scheduler 동작 중\n토큰: ${env.GITHUB_TOKEN ? "있음" : "없음"}\n다음 예약 글: ${next}\n`, {
      headers: { "content-type": "text/plain; charset=utf-8" },
    });
  },
};
