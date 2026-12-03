# frozen_string_literal: true

# 읽는 시간(한국어·영어·숫자·기호·그림 섞인 글용). 테마의 "글자 수 ÷ 180" 대신 쓴다.
# _includes/read-time.html에서 부름. 본문(content)만 센다(제목·날짜·태그는 안 셈 — 관리자님 결정).
#
# 화면에 보이는 것은 모두 센다. 띄어쓰기 덩어리 안에 종류가 섞이면 종류별로 나눠 각각 더한다.
#   예) "PG사" = 영어 1 + 한국어 1, "2,000,000원" = 숫자(7자리) + 한국어 1, "(#20)" = 숫자(2자리)
#
# 종류별 시간과 근거 ("우리 규칙"은 직접 근거가 없어 정한 것)
# - 한국어: 한글이 든 덩어리 1개 = 1어절, 1분 202어절
#     근거: 정상 시력 성인 42명 묵독 202.3 ± 88.4 WPM (synapse.koreamed.org/articles/1010565)
# - 영어(한글 아닌 글자 묶음): 1분 238낱말
#     근거: Brysbaert 2019, 성인 영어 비소설 묵독 메타분석 238 WPM
# - 숫자(쉼표·점·콜론·빗금으로 이어진 숫자 묶음): 영어 낱말 시간 × 배수(숫자 자릿수로)
#     근거: de Chambrier 외 2023, Acta Psychologica 237:103942 (PubMed 37210866)
#       4자리: 같은 길이 낱말보다 시선 멈춤 2.5배, 멈춤 길이 거의 같음 → 2.5배
#       8~11자리: 멈춤 최대 7배, 멈춤 약 300ms(낱말 약 250ms) → 7 × 1.2 = 8.4배
#     1자리 = 1배, 4자리 = 2.5배, 8자리 이상 = 8.4배, 그 사이는 직선으로 이음(우리 규칙)
#     한계: 프랑스어 화자 36명, 숫자 하나씩 소리 내어 읽기 실험 → 글 속 묵독은 더 빠를 수 있음
# - 기호만 있는 덩어리("→", "—", "|", 이모지): 시선 한 번 ≈ 0.25초(= 영어 1낱말)
#     기호만 잰 연구는 못 찾음. 위 논문의 낱말 멈춤 약 250ms를 빌림(우리 규칙)
# - 낱말에 붙은 문장부호("다.", "(", ","): 따로 더하지 않음(시선 추적 연구도 옆 낱말에 묶어 봄)
# - 코드 블록·표·그림 설명·링크 글자: 위 규칙 그대로. 코드 줄 번호도 셈(읽는 사람도 있음 — 관리자님 결정)
# - 그림: 첫 장 12초, 한 장마다 1초씩 줄여 최소 3초 — Medium 방식으로 널리 알려진 값(공식 문서엔 "그림 보정"만)
# - 그림 alt는 화면에 안 보여서 안 셈
# - 합계: 분으로 반올림, 최소 1분(우리 규칙)
require "cgi"

module Jekyll
  module ReadTimeKo
    KO_WPM = 202.0
    EN_WPM = 238.0
    WORD_SEC = 60.0 / EN_WPM
    KO_SEC = 60.0 / KO_WPM
    BLOCK_TAGS = %w[p div li td th tr br h1 h2 h3 h4 h5 h6 blockquote pre table thead tbody ul ol hr figure figcaption dt dd details summary].freeze
    BLOCK_RE = %r{</?(?:#{BLOCK_TAGS.join("|")})\b[^>]*>}i.freeze
    LETTERS_RE = /[\p{L}&&[^\p{Hangul}]]+/.freeze
    NUMBER_RE = %r{\p{N}+(?:[.,:/'′]\p{N}+)*}.freeze

    def self.to_text(html)
      CGI.unescapeHTML(html.gsub(BLOCK_RE, " ").gsub(/<[^>]*>/, ""))
    end

    def self.number_factor(digits)
      if digits <= 4 then 1.0 + (digits - 1) * 0.5
      elsif digits < 8 then 2.5 + (digits - 4) * (8.4 - 2.5) / 4.0
      else 8.4
      end
    end

    def self.analyze(html)
      html = html.to_s
      images = html.scan(/<img\b/i).length
      sec = (0...images).sum { |i| [12 - i, 3].max }.to_f
      units = 0
      to_text(html).split.each do |t|
        ko = t.match?(/\p{Hangul}/)
        letters = t.scan(LETTERS_RE)
        numbers = t.scan(NUMBER_RE)
        if ko
          sec += KO_SEC
          units += 1
        end
        letters.each { sec += WORD_SEC; units += 1 }
        numbers.each { |n| sec += WORD_SEC * number_factor(n.scan(/\p{N}/).length); units += 1 }
        if !ko && letters.empty? && numbers.empty?
          sec += WORD_SEC
          units += 1
        end
      end
      { "minutes" => [(sec / 60.0).round, 1].max, "words" => units }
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
