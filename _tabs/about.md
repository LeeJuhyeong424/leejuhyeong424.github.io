---
description: "쭈꾸미블로그 주인 chosinong 소개. 근태관리 급여 계산기와 근무 알람 앱 같은 서비스를 혼자 만들고 운영하며 겪은 개발 과정과 급여 계산 상식을 기록합니다."
# the default layout is 'page'
icon: fas fa-info-circle
order: 4
mermaid: true
---

> 🐙 **쭈꾸미블로그**
> 다리 여덟 개로 이것저것 다 건드려 보는 개발자 기록장
{: .prompt-tip }

## 👋 누구냐면

**chosinong**임. 필요한 거 생기면 일단 만들어 보는 사람.

요즘은 혼자 다 안 하고 AI(Claude Code)를 팀처럼 굴려서 만듦.
내가 팀장한테 시키면 팀장이 DB·서버·웹·앱·테스트 담당 팀원들한테 나눠 주는 식.
그래서 코드 치는 시간보다 "이거 왜 이렇게 했어?", "몇 % 됐어?", "시간 얼마나 걸려?" 묻는 시간이 더 많음 ㅋㅋ

머리는 하나라 금방 까먹어서 알게 된 건 여기 다 적어 둠.

## 🦑 다리별로 하는 거

| 다리 | 뭐 만드는지 | 쓰는 거 |
| :---: | :--- | :--- |
| 🦵 1 | **근태관리 계산기** — 스케줄 근무하는 사람이 달력에 출퇴근 찍으면 이번 달 월급(세전·세후)을 미리 계산해 줌. 옛날 버전 쓰다가 갈아엎는 중이고 곧 다시 나옴 | Next.js, Kotlin, Supabase, Cloudflare Pages |
| 🦵 2 | **돈벌어야지** — 일하는 데가 여러 곳이면 근무일마다 알람 맞추기 귀찮아서 만든 알람 앱. 그날 근무에 맞는 알람만 폰이랑 갤럭시 워치에서 울림 | Kotlin, Android, Wear OS |
| 🦵 3 | **틱톡 라이브 게임** — 방송 보는 사람들 채팅·선물·좋아요로 굴러가는 게임 3개(졸라맨 난투, 세포 키우기, 국가 대항전) | TypeScript, Node, WebSocket, Vite |
| 🦵 4 | **AI 사무실** — 내 PC에서 돌아가는 Claude 팀원들이 지금 뭐 하는지 가상 사무실 그림으로 보여 줌. 팀원들이 날아다니고 순간이동해서 고치는 중 | TypeScript, Vite |
| 🦵 5 | **자동화** — 입금 알림 같은 귀찮은 거 폰이랑 Cloudflare Worker로 알아서 돌게 하기 | Cloudflare Workers, Android |
| 🦵 6 | **웹 개발** — 작은 가게용 관리 프로그램 같은 것도 만듦 | Next.js |
| 🦵 7 | **이 블로그** — 예약 글 올라가는 것까지 자동으로 돌게 해 둠 | Jekyll, GitHub Actions |
| 🦵 8 | **???** — 다음에 꽂힐 거 👀 | |

## 📚 여기 올라오는 글

근태관리 계산기 다시 만들기 연재
: 갈아엎기로 한 이유부터 명세서 먼저 쓰기, 기술 고르기, AI 팀으로 단계별로 만든 과정, 출시까지 순서대로 올라옴

개발 메모·삽질 기록
: 직접 겪은 에러랑 결국 어떻게 해결했는지

만들면서 배운 거
: 앱·웹·서버 만들다 알게 된 거, 다음에 또 까먹을 거

## 🏗️ 블로그는 이렇게 돌아감

```mermaid
flowchart LR
  A["✍️ 마크다운으로 글 씀"] --> B["📦 GitHub에 올림"]
  B --> C["⏰ 예약 시간 되면<br/>Cloudflare Worker가 빌드 요청"]
  C --> D["⚙️ GitHub Actions<br/>Jekyll 빌드"]
  D --> E["🚀 GitHub Pages"]
  E --> F["🌏 leejuhyeong.pe.kr"]
```

- **만드는 도구**: [Jekyll](https://jekyllrb.com/) + [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) 테마
- **올리는 곳**: GitHub Pages
- **도메인**: Cloudflare DNS

## 🎯 하고 싶은 거

- [x] 블로그 열기
- [x] 내 도메인 붙이기
- [x] 예약 글 자동으로 올라가게 하기
- [ ] 근태관리 계산기 새 버전 출시
- [ ] 꾸준히 글 쓰기
- [ ] 애드센스 승인
- [ ] 여덟 번째 다리 정하기 🐙

---

## 📮 연락

- **이메일**: [salarycalculator.app@gmail.com](mailto:salarycalculator.app@gmail.com)
- 글 내용 문의, 틀린 내용 제보, 협업 제안 모두 이메일로 받아요.

> 틀린 거 있거나 궁금한 거 있으면 [GitHub 이슈](https://github.com/LeeJuhyeong424/leejuhyeong424.github.io/issues)나 위 이메일로 남겨 줘. 이슈는 누구나 볼 수 있으니까 개인정보는 적지 말고!
> 쭈꾸미는 피드백 먹고 큼 🍜
{: .prompt-warning }
