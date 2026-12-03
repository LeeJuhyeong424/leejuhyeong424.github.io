# frozen_string_literal: true

# 읽는 시간(한국어·영어 섞인 글용). 테마의 "글자 수 ÷ 180" 대신 쓴다. _includes/read-time.html에서 부름.
#
# 규칙과 근거 (근거 없는 건 "우리 규칙"이라고 적음)
# - 한글이 든 덩어리(띄어쓰기 단위, "PG사"·"200만" 포함) = 한국어 어절, 1분 202개
#     근거: 정상 시력 성인 42명 묵독 202.3 ± 88.4 WPM (synapse.koreamed.org/articles/1010565)
# - 영어 낱말(글자가 든 덩어리) = 1분 238개
#     근거: Brysbaert 2019, 성인 영어 비소설 묵독 메타분석 238 WPM
# - 숫자만 있는 덩어리("2,000,000", "12/3", "10:27") = 영어 낱말 2.5개만큼의 시간(1분 238 ÷ 2.5 ≈ 95개)
#     근거: de Chambrier 외 2023, Acta Psychologica 237:103942 "Reading numbers is harder than reading words"
#     성인 시선 추적: 짧은 숫자는 짧은 낱말보다 시선 멈춤이 약 2.5배, 멈춤 길이는 거의 같음.
#     긴 숫자는 최대 7배·멈춤 약 300ms(낱말 250ms)지만, 소리 내어 읽기·낱말 하나씩 보여 준 실험이라
#     글 속 묵독엔 크게 잡힐 수 있어 짧은 숫자 값 2.5배만 씀(이 선택은 우리 규칙)
# - 한글이 섞인 숫자("200만", "12월")는 한국어 어절, 영문이 섞인 것("B-0148")은 영어 낱말
# - 기호만 있는 덩어리("—", "→", "|") = 0 — 우리 규칙
# - 코드 블록(<pre>)도 본문과 같은 규칙: 한글 든 덩어리는 한국어, 영문은 영어, 숫자는 숫자, 기호만은 0
#     줄 번호 칸은 뺌
# - 그림 = 첫 장 12초, 한 장마다 1초씩 줄여 3초까지 — Medium 방식으로 널리 알려진 값(Medium 공식 문서엔 없음)
# - 그림 설명(alt)·링크 주소는 화면 글자가 아니라 뺌
# - 합친 초 ÷ 60, 반올림, 최소 1분 — 우리 규칙
require "cgi"

module Jekyll
  module ReadTimeKo
    KO_WPM = 202.0
    EN_WPM = 238.0
    NUM_FACTOR = 2.5
    BLOCK_TAGS = %w[p div li td th tr br h1 h2 h3 h4 h5 h6 blockquote pre table thead tbody ul ol hr figure figcaption dt dd details summary].freeze
    BLOCK_RE = %r{</?(?:#{BLOCK_TAGS.join("|")})\b[^>]*>}i.freeze

    def self.to_text(html)
      s = html.gsub(BLOCK_RE, " ").gsub(/<[^>]*>/, "")
      CGI.unescapeHTML(s)
    end

    def self.analyze(html)
      html = html.to_s
      images = html.scan(/<img\b/i).length
      html = html.gsub(%r{<pre\b[^>]*class="[^"]*lineno[^"]*"[^>]*>.*?</pre>}im, " ")
      code = +""
      html = html.gsub(%r{<pre\b.*?</pre>}im) { |m| code << " " << m; " " }
      ko = en = num = 0
      to_text(html + " " + code).split.each do |t|
        if t.match?(/\p{Hangul}/) then ko += 1
        elsif t.match?(/\p{L}/) then en += 1
        elsif t.match?(/\p{N}/) then num += 1
        end
      end
      image_sec = (0...images).sum { |i| [12 - i, 3].max }
      sec = ko / KO_WPM * 60 + (en + num * NUM_FACTOR) / EN_WPM * 60 + image_sec
      { "minutes" => [(sec / 60.0).round, 1].max, "words" => ko + en + num }
    end
  end

  module ReadTimeKoFilters
    def ko_read_minutes(html)
      ReadTimeKo.analyze(html)["minutes"]
    end

    def ko_read_words(html)
      ReadTimeKo.analyze(html)["words"]
    end
  end
end

Liquid::Template.register_filter(Jekyll::ReadTimeKoFilters)
